---
type: item
id: anfs-9rxb
title: "Telemetry for an RWS site: Proxmox, TrueNAS, router into pcm's telemetry (metrics, logs, alerts)"
kind: plan
state: done
unit_id: operations
created_at: "2026-12-17T21:55:35+08:00"
closed_at: "2026-12-24T17:42:05+08:00"
generated: {by: claude-code, at: "2026-12-17T21:52:23+08:00"}
---

# Telemetry for an RWS site: Proxmox, TrueNAS, router into pcm's telemetry (metrics, logs, alerts)


## Spec

The person, 2026-12-17, on [anfs-k1ur](anfs-k1ur-rws-production-cluster-what-the-lab-must.md)
point 7: leverage pcm's telemetry service; check it is compatible with what Proxmox publishes, and
say what it should implement to support Proxmox better. Added the same day: does RWS offer
telemetry to its tenants, and if so, one service or two, isolation, the tenant's view of its own
guests, v1 or later, and how CNFS apps fit. Focus: incorporate (what to add) and gaps. The site:
3 PVE 9 nodes, TrueNAS 27, the Debian 13 router ([anfs-p6yf](anfs-p6yf-router-a-debian-13-router-kind-in-cim.md)),
pcm services on a site host; Ceph possibly later.

## Plan

The research, with what each part publishes, the stores compared, the tenant design and the
sources: [anfs-9rxb-telemetry-for-an-rws-site-proxmox.research.md](anfs-9rxb-telemetry-for-an-rws-site-proxmox.research.md).

### Verdict

**Compatible at the door, empty behind it.** PVE 9 has an OpenTelemetry metric server (OTLP/HTTP
JSON, gzip, every 10 s from each node: `proxmox_node_*`, `proxmox_vm_*`, `proxmox_storage_*`), and
cim 0.6.0's `telemetry` kind already points the cluster at the collector's :4318. But the
container is traces only: the collector has no metrics or logs pipeline, there is no metrics or
logs store, no alerting, Grafana has only Tempo, retention is 1 h and auth is anonymous. Add
**VictoriaMetrics** (metrics) and **VictoriaLogs** (logs), both Apache-2.0 single binaries, and
**vmalert + Alertmanager** (Apache-2.0): about 0.3-0.7 GB more RAM at this size (*estimate*), no new
AGPL component, every signal of the site accepted (OTLP, Influx, Graphite, scrape, journald,
syslog). TrueNAS 27 exports **Graphite only**; Debian hosts and the router take two Debian
packages (node_exporter, systemd-journal-upload) and no agent of ours. Tenants: **two instances**,
operator now, tenant telemetry later as a ctm resource kind; v1's tenant view is Proxmox's own
`rrddata` read with the tenant's pool-scoped token.

| Area | They (what is published) | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| PVE metrics | OTel push (9.0+), Influx, Graphite; no pool/tags attrs | cim kind `telemetry` (deploy, anfs-xd44); container: no metrics pipeline | large | **integrate**: otlp -> VictoriaMetrics | the push cim already configures |
| PVE API rrddata | per node/guest/storage, ACL-scoped | ctm (anfs-8om8) | small | **integrate** in ctm | tenant graphs and usage with no store |
| PVE events | notifications: webhook target (vzdump, fencing, replication, updates) | anfs-ytez's receiver (operations) | medium | **integrate** | events onto the bus, no polling |
| pve-exporter | Apache-2.0, guest info with tags | none | n/a | **watch** | redundant with the push for v1 |
| Ceph | mgr prometheus :9283; no ceph-exporter on pveceph | anfs-7rg7 | later | **integrate** when Ceph lands | scrape + ceph-mixin |
| TrueNAS 27 | Graphite only (Netdata inside) | anfs-ug4q, cim cluster layer | medium | **integrate**: Graphite -> VM | the only exporter |
| Hosts, router | node_exporter, journald | cim hosts layer; anfs-p6yf | medium | **adopt** Debian packages | no collector agent to build |
| Metrics store | VM, Prometheus, Mimir, InfluxDB | none | large | **adopt** VictoriaMetrics | Influx+Graphite+OTLP in one, smallest |
| Logs store | VictoriaLogs, Loki | none | large | **adopt** VictoriaLogs | journald endpoint, tenants single-node |
| Alerts | vmalert+Alertmanager; Grafana alerting | operations unit (webhook receiver) | large | **adopt** vmalert+Alertmanager | rule files in git; bus, email, off-site heartbeat |
| Dashboards | 23855 (OTel), 1860, ceph-mixin | one seam, zero shipped | medium | **integrate** as files | licences below |
| Tenant telemetry | multi-tenant ingest and query | ctm (anfs-8om8), console (anfs-vg36) | large | **later**, design kept open | trust separation (anfs-g0fl's argument) |

### What pcm's telemetry should implement (to support Proxmox and the site)

1. A **metrics pipeline**: `otlp` -> `prometheusremotewrite` -> VictoriaMetrics (Prometheus name
   translation, which dashboard 23855's queries expect); a `prometheus` receiver for node_exporter
   and Ceph targets from a file cim renders; VM's Graphite listener for TrueNAS.
2. A **logs pipeline**: VictoriaLogs with `/insert/journald` exposed for the hosts, and a
   `syslog` receiver on **1514** (not 514: rootless podman) -> VictoriaLogs.
3. **Alerts**: vmalert (rules from files) and Alertmanager (routes from a file: webhook to the
   operations receiver, SMTP, Watchdog to an off-site heartbeat).
4. **Grafana**: VM as a Prometheus datasource, the VictoriaLogs plugin (Apache-2.0), a second
   dashboards provider for site dashboards; anonymous off and retention up under a site setting.
5. A **bind hook** printing `OTLP_HTTP`, `OTLP_GRPC` (later `HEADERS`), so apps get dev and
   production endpoints the same way (anfs-40le points 1 and 7).
6. container.yml `memory`, `license`, `url`; README fixes (anfs-fm7r, `pcm logs`); pins brought
   up by `pcm upgrade` (Grafana 11.6 -> 13.4, Tempo 3.0 -> 3.1, otelcol 0.128 -> 0.167).

### Ideas to lift

1. Proxmox's VMID block as the tenant key: the push has no pool or tags, but ctm's
   `10000 + index × 100` makes `tenant` derivable in the collector (OTTL), rendered by cim.
2. Proxmox's notification webhook as the event source for backups, fencing and replication.
3. ceph-mixin's and node-mixin's alert rules as the starting rule files.

### Risks

- The OTel plugin is new (9.0), JSON only, undocumented in the admin guide; names may change
  between minors (dashboards pinned to its names). The http default port is 4317 (a gRPC port).
- VictoriaMetrics is open-core: per-tenant limits and downsampling are enterprise (*unsure*);
  fine for the operator, a question for the tenant product.
- The collector's OTLP ports are published with no auth: on the site host they must bind to the
  management network only (cim's network layer), until TLS and tokens.
- A site that is down cannot alert about itself: the off-site heartbeat is not optional.
- grafana.com dashboards state no licence: fetched by id at provision time, not vendored.
- cim's kind: `deployment.environment` is hard-coded `"lab"`; its `syslog` output (514) has no
  listener; its cited `backplane/docs/cim-services.md` does not exist.

Was needed from the person: answer each (answered 2026-12-17, below) (yes to all is valid).

1. Grow `stack/containers/telemetry` into the site's operator telemetry (one resource, dev
   defaults kept, a site profile through `local.env` set by cim), rather than a second resource?
   Recommendation: yes.
2. Metrics in VictoriaMetrics single-node (Apache-2.0), over Prometheus 3 or Mimir? Recommendation: yes.
3. Logs in VictoriaLogs (Apache-2.0), over Loki (AGPL, heavier)? Recommendation: yes.
4. Alerts by vmalert + Alertmanager with rule files in git, routed to the bus (the operations
   receiver), email, and an off-site heartbeat; Grafana alerting not used? Recommendation: yes;
   say where the heartbeat lives (Sapphire, a hosted free check) and the email address.
5. Hosts and the router ship with Debian's `prometheus-node-exporter` and
   `systemd-journal-upload`, installed by cim's hosts layer, not an OTel collector agent?
   Recommendation: yes.
6. cim configures each source: the PVE metric server (exists; fix environment and syslog port),
   PVE's notification webhook, TrueNAS's Graphite exporter (cluster layer), Ceph's mgr module
   (with anfs-7rg7); the telemetry resource only gains receivers? Recommendation: yes.
7. Dashboards as files: 1860 and ceph-mixin vendored (Apache-2.0, LGPL); 23855 fetched by
   pinned id at provision time; TrueNAS and Proxmox overview written by us? Recommendation: yes.
8. Tenant telemetry: **operator only for v1**; tenant telemetry later as a ctm resource kind
   (`telemetry`, like buckets), on a separate instance (not the site host), multi-tenant by
   tenant id on ingest (`X-Scope-OrgID`/`AccountID`), ctm minting ingest tokens into OpenBao,
   quotas in tenant.yml; the store for it chosen then (Grafana's stores lead on per-tenant
   limits)? Recommendation: yes.
9. The tenant's view of its guests in v1: ctm reads Proxmox `rrddata` with the tenant's own
   token for the console and usage; later, the operator's collector copies a tenant's labelled
   series to the tenant store, never shared queries? Recommendation: yes.
10. CNFS apps: no change; the same OTLP, the endpoint and a token header from the environment;
    the telemetry `bind` hook gives dev the same keys? Recommendation: yes.
11. Prove it on node2 (receiver node2, pve1-3 pushing, a drill alert to the bus), TrueNAS when
    anfs-ug4q's VM exists; Ceph and router later? Recommendation: yes.

### Slices (proposed, not filed)

1. telemetry 0.3.0: VictoriaMetrics + metrics pipeline + Grafana datasource + bind hook + README
   and container.yml fixes (plan, pcm or operations). `pcm validate`, `pcm up` healthy, a synthetic
   OTLP metric read back.
2. telemetry 0.4.0: VictoriaLogs, syslog on 1514, journald endpoint, VictoriaLogs plugin (plan).
3. telemetry 0.5.0: vmalert + Alertmanager, rule files, routes (plan, operations).
4. cim: telemetry kind fixes; hosts layer installs node_exporter and journal-upload; PVE
   notification webhook; TrueNAS Graphite exporter (plan, deploy).
5. Dashboards: the site provider, vendored and fetched dashboards (task, operations).
6. Lab run on node2 with a drill (task, deploy, after 1-5).
7. Later: tenant telemetry as a ctm resource kind (idea, deploy).

**Follow** (for anfs-pu32, proposed): "follow Proxmox's OpenTelemetry metric server: admin-guide
docs, protobuf/gRPC, pool or tags as attributes, renamed metrics."

### Not verified

Footprints (estimates, nothing run); TrueNAS 27's syslog form and API method; Prometheus 3's
OTLP flag and VM's OTLP naming flag; VM's per-tenant limits being enterprise; journal-upload TLS
to VictoriaLogs; the rrddata privilege for a pool-scoped token; the collector's many-token
tenant mapping; FRR and keepalived exporters. No lab access was used.

## The person's answers (2026-12-17)

Yes to 1, 6, 7, 8, 9 and 11 (node3 after the lab); 5 and 10 noted.
- **2 VictoriaMetrics: stands**, the person asking whether Prometheus apps change: they don't.
  The Rails apps expose Prometheus's text format (OpenMetrics, an open standard), which
  VictoriaMetrics scrapes as Prometheus does (Prometheus's scrape config is accepted); it also
  takes Prometheus remote_write and Pushgateway's import format, and answers PromQL (MetricsQL is
  a superset), so Grafana's Prometheus data source and existing dashboards work unchanged. If the
  person prefers Prometheus itself after all, slice 1 swaps the store and nothing else changes.
- **4 Alerts: deferred.** When built, **alerts go to agents first**, not email: the bus, where
  an always-on operations agent (anfs-xfuc, anfs-ytez) receives them, so alerting exercises the
  embedded-agents infrastructure. Email, the heartbeat and Alertmanager's other routes come later.

- Confirmed (2026-12-17): the recommendations stand (VictoriaMetrics, VictoriaLogs); the person has no preference for Prometheus or Loki, only that it works.

Closed done by the coordinator (2026-12-24, triage of the ready items): Answered 2026-12-17; slices filed (wesi, ae0v, 9m4r done; gw0g, sizg, soew, 5l2i).

## Log

### 2026-12-24

- state: ready → done (claude-code)
