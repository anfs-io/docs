---
type: document
kind: research
created_at: "2026-12-17T21:55:35+08:00"
---

# anfs-9rxb research: telemetry for an RWS site (Proxmox, TrueNAS, router, site host)

Written 2026-12-17 for [anfs-9rxb](anfs-9rxb-telemetry-for-an-rws-site-proxmox.md). Sources read
that day are at the end; anything taken from memory or a secondary page is marked *unsure*.
Nothing was installed, run or reached over ssh.

Baseline (our side, read first):
- `stack/containers/telemetry` 0.2.0: every file (compose.yml, container.yml, .env.schema,
  otel-collector-config.yaml, tempo.yaml, grafana-datasource.yaml, grafana-dashboards.yaml,
  README.md).
- `stack/containers/glitchtip` 0.4.0 (README, container.yml) and anfs-ytez (the GlitchTip pilot,
  operations unit).
- cim 0.6.0's `telemetry` service kind
  (`stack/packages/cloud-infrastructure-manager/home/.local/lib/cim/kinds/telemetry/`: main.tf,
  variables.tf, outputs.tf, tests/telemetry.tftest.hcl) and `skel/site/services.yml`.
- anfs-k1ur (the RWS production spec, point 7), anfs-xd44 (cim on node2's lab), anfs-p6yf (the
  Debian 13 router kind), anfs-8om8 (ctm, its research's VMID blocks), anfs-avta (OpenBao),
  anfs-g0fl (two identity providers), anfs-vg36 (the tenant console), anfs-40le (what cnfs apps
  need in production, point 7), anfs-fm7r (the telemetry README's stale registry.yml).
- No earlier evaluation of metrics or log stores exists in items/ or notes/ (grep for
  prometheus, victoria, loki: none).

## 1. What we have

### 1.1 The container (stack/containers/telemetry 0.2.0)

```
host app --OTLP--> otel-collector (4317/4318 published) --OTLP--> tempo <--query-- grafana (8080)
```

- **Traces only.** The collector has one pipeline (`traces: otlp -> batch -> otlp/tempo`); its
  comment says "no metrics pipeline because the CNFS bridge emits only spans + span events".
  A metric or log sent to it today is refused (no pipeline for the signal).
- Tempo 3.0.2 monolithic, local filesystem, **1 h retention**; Grafana 11.6.16 with only the Tempo
  datasource, anonymous Viewers with Explore, a dev admin password; otelcol-contrib 0.128.0.
- One dashboards seam (`GRAFANA_DASHBOARDS_DIR`), meant for one project's dashboards.
- container.yml: no `memory`, no `license`, no `url`. README: "throwaway, local-only".
- Pins behind upstream (GitHub API, 2026-12-17): Grafana v13.4.0 (2026-12-08), Tempo v3.1.2
  (2026-12-10), otelcol-contrib v0.167.0 (2026-12-10). `pcm outdated` / `pcm upgrade` own that.
- Known doc debts: README names `~/.config/pcm/registry.yml` (anfs-fm7r) and
  `podman compose --pcm logs` (pcm has `pcm logs`).

### 1.2 cim's telemetry kind (cim 0.6.0) is ahead of the container

- `services.yml` entry `telemetry: {kind: telemetry, receiver: bp1}` creates, through the bpg
  provider, a Proxmox metric server of type **opentelemetry**: `server` = the receiver's address,
  port 4318, path `/v1/metrics`, gzip, timeout 5, resource attributes `cim.site` and
  `deployment.environment`.
- Its outputs promise `otlp_http`, `otlp_grpc` and **`syslog` (UDP 514)**: the container has no
  syslog receiver, and a rootless podman cannot publish 514 unless the host lowers
  `net.ipv4.ip_unprivileged_port_start` (Debian's default is 1024, *unsure* for the site host).
- `deployment.environment = "lab"` is hard-coded in main.tf: wrong on a production site.
- The header says the hosts' own agents (logs, host metrics) are the hosts layer's, and the
  stack on the receiver is "the backplane play's (pcm)"; it cites `backplane/docs/cim-services.md`,
  which does not exist in any source (rws's `stacks/backplane` is empty).
- Its tofu test is offline (mocked provider); nothing has pushed to a collector yet.

## 2. What each part of the site publishes

### 2.1 Proxmox VE 9

**External Metric Server** (Datacenter -> Metric Server; `pvesh create /cluster/metrics/server/<id>`).
Every node's `pvestatd` pushes every **10 s** (`$updatetime = 10`). Three types (wiki):

| Type | Transport | Defaults | Notes |
|---|---|---|---|
| Graphite | UDP (default) or TCP | port 2003, path `proxmox` | MTU setting |
| InfluxDB | UDP (default), or HTTP/HTTPS to the v2 API | UDP example 8089; org and bucket `proxmox`; token; timeout 1 s; max-body-size 25 MB | line protocol |
| **OpenTelemetry** | **OTLP/HTTP, JSON only** (no protobuf, no gRPC) | proto `https`; path `/v1/metrics`; gzip; timeout 5 (1-10); max body 10 MB; verify-ssl 1; headers and resource attributes as base64 JSON, ≤ 1024 chars | new in **PVE 9.0** (the roadmap, quoted in the forum) |

The OpenTelemetry plugin, from its source (`PVE/Status/OpenTelemetry.pm`, HEAD):

- **Metric names** `proxmox_node_*` (uptime, cpustat, memory, blockstat, PSI),
  `proxmox_node_network_*` (attr `device`), `proxmox_node_storage_*` (attr `storage`),
  `proxmox_vm_*` (QEMU and LXC; attrs `vmid`, `node`, `name`, `type`), `proxmox_storage_*`
  (attrs `node`, `storage`). Counters (net and disk I/O, cpustat, packets, errors) are cumulative
  monotonic **sums** with `_total`; the rest gauges; units inferred from the key name.
- **Resource attributes**: `service.name=proxmox-ve`, `service.version`, `proxmox.cluster`,
  `proxmox.node`, plus the configured ones (cim adds `cim.site`).
- **No pool and no tags**: `tags` is in the skip list; `pool` appears nowhere. A tenant cannot
  be told from these metrics except by its VMID (ctm's VMID block, 10000 + index × 100).
- Quirk: with `otel-protocol http` the default port is **4317** (the gRPC port) although the
  plugin speaks only HTTP; set the port explicitly (cim does: 4318).
- Guests carry `cpu`, `cpus`, `mem`, `maxmem`, `memhost` (QEMU), `disk`, `maxdisk`, `netin`,
  `netout`, `diskread`, `diskwrite`, `uptime`, PSI (`pressurecpusome` ...); storages `total`,
  `used` (inactive storages skipped) (pvestatd source).
- Community confirmation: forum users report it working with SigNoz; Grafana dashboard 23855
  ("uses the new OpenTelemetry metrics server from proxmox 9") queries
  `proxmox_node_cpustat_cpu_percent`, `proxmox_vm_mem_bytes`, `proxmox_storage_used_bytes` ...:
  the Prometheus translation of these OTLP names (unit suffixes added). No Proxmox staff
  statement or admin-guide section was found for it (a forum user notes it is missing from the
  PDF guide).

The **InfluxDB** plugin tags: nodes `object=nodes,host=<node>`, guests
`object=qemu|lxc,vmid=,nodename=,host=<name>`, storages `object=storages,nodename=,host=<id>,type=`;
measurement per nested key (`system`, `cpustat`, `memory`, `nics` with `instance`, `blockstat`
...); no pool or tags either.

**API (pull)**: `GET /nodes/{node}/rrddata`, `/nodes/{node}/qemu|lxc/{vmid}/rrddata`,
`/nodes/{node}/storage/{storage}/rrddata` (`timeframe=hour|day|week|month|year`,
`cf=AVERAGE|MAX`): the same series pvestatd writes to RRD, kept by Proxmox itself, **readable
with a pool-scoped token** (ACLs) (*unsure* of the exact privilege, `VM.Audit` per guest in
past versions). `/cluster/resources` carries each guest's `pool` and `tags`. `/cluster/tasks`
and `/nodes/{node}/tasks` list tasks; `/cluster/log` the cluster log.

**pve-exporter** (prometheus-pve/prometheus-pve-exporter, Apache-2.0, v3.12.0 2026-11-15): a
Prometheus exporter polling the API; `pve_up`, `pve_guest_info{tags="a;b"}` (tags yes, **pool not
documented**), recommended dashboard 10347. Redundant with the OTel push for v1; useful later for
HA state and guest info by tags.

**Ceph** (if it comes, anfs-7rg7): `ceph mgr module enable prometheus`, `/metrics` on **9283**
from the active mgr only (standbys answer a stub page). Daemon perf counters moved to
`ceph-exporter`, which cephadm deploys but **Proxmox's Ceph does not** (pveceph, not cephadm): set
`exclude_perf_counters false` or do without them. Dashboards and alert rules: ceph's
`monitoring/ceph-mixin` (`dashboards_out/`, `prometheus_alerts.yml`), under Ceph's LGPL-2.1/3.

**Logs**: Proxmox VE 9 is Debian 13; logs are in journald (pveproxy, pvedaemon, pvestatd,
corosync, pmxcfs, qemu-server, ha-lrm/crm); no rsyslog by default (*unsure* for PVE's ISO
install). Shipping is a host agent's job: `systemd-journal-upload` (Debian's
`systemd-journal-remote` package) to a journald-export endpoint, an rsyslog forwarder, or an
OTel collector agent with the journald receiver (alpha; needs `journalctl` in its image, which the
contrib image lacks: the receiver's README recommends a custom image or the host's binary).

**Tasks and events**: Proxmox's notification system (sendmail, SMTP, Gotify, **webhook** targets)
raises `vzdump` (backup ok/failed), `replication` (failed), `fencing` (node fenced),
`package-updates`, `multipath`, `system-mail`, with `hostname`, `job-id`, severity. A webhook
target pointed at the operations unit's webhook receiver makes these `io.anfs.ops.*` events with
no polling. Tasks themselves are pull-only (the API).

### 2.2 TrueNAS 27

- **Reporting exporters**: "At present, only **GRAPHITE** is available" (27 docs, modified
  2026-03-18). TrueNAS collects with Netdata internally and exports Netdata's data as Graphite
  (name, IP, port, prefix, namespace, enable). The built-in Netdata UI was removed in 25.04;
  Netdata can be installed as an app. **No OpenTelemetry, no Prometheus endpoint** in 26 or 27's
  docs; the nightly (28) docs mention JSON exporters (development, *unsure*).
- A Graphite push lands in the collector's carbon receiver (contrib, *unsure* of its stability
  level today) or straight in VictoriaMetrics' Graphite listener. Metric names are Netdata's
  chart paths under the prefix: dashboards are ours to write (the community ones target
  graphite_exporter mappings, e.g. Supporterino/truenas-graphite-to-prometheus, not read).
- Logs: a remote syslog server in Advanced Settings (*unsure* of 27's form and transports; from
  memory of earlier SCALE versions). Alerts: its own alert services (email and others; *unsure*
  whether a generic webhook exists).
- Configured through its API (`reporting.exporters` *unsure* of the exact method name), which is
  how cim would set it.

### 2.3 Debian hosts and the router (anfs-p6yf)

- **node_exporter** (prometheus/node_exporter, Apache-2.0, v1.13.1): Debian's
  `prometheus-node-exporter` package, `:9100/metrics`, scraped by the collector's prometheus
  receiver; its textfile collector takes nftables counters, keepalived state or FRR peers from a
  small timer script. Dashboard: Node Exporter Full (1860, rfmoz/grafana-dashboards, Apache-2.0).
- **The collector's hostmetrics receiver**: the same metrics as OTLP but needs a collector agent
  on each host (a binary we do not package; the contrib .deb exists upstream, *unsure* of a
  Debian repo). Heavier to own than two Debian packages.
- **Logs**: journald, shipped as above. The router's FRR and keepalived log to journald.
- FRR has no first-party Prometheus endpoint (*unsure*; community frr_exporter not read);
  keepalived has SNMP and a JSON dump (*unsure*). The textfile route covers v1.

### 2.4 The site host's pcm services

postgres, OpenBao, authentik and the telemetry stack itself: node_exporter on the host, the
containers' own metrics where they have them (OpenBao `/v1/sys/metrics` Prometheus format,
authentik `:9300/metrics`, postgres through postgres_exporter: all *unsure*, not read), and
`pcm logs` (podman's journald log driver on Linux, *unsure*) shipped with the host's journal.

## 3. Stores compared

Size of the problem: 3 nodes, ~30-100 guests, ~5 Debian hosts, one NAS. Proxmox's push is
roughly 60-100 series per guest and a few hundred per node; node_exporter ~500-1500 per host.
Order of **10-30 k active series** and a few GB of logs a week (estimates, not measured).

| Candidate | Licence (GitHub, 2026-12-17) | Latest | Ingest relevant here | Multi-tenant (OSS) | Footprint at this size (*estimate*) | Verdict |
|---|---|---|---|---|---|---|
| **VictoriaMetrics single** | Apache-2.0 (enterprise extras exist: downsampling, per-tenant limits *unsure*) | v1.158.0 2026-12-07 | OTLP, Prometheus remote write, scrape, **Influx line (HTTP/TCP/UDP)**, **Graphite** | single-node: no accountID (labels via vmauth `extra_label`); cluster: accountID | ~100-300 MB RAM, one binary; retention flag, default 31 d | **metrics: yes** |
| Prometheus 3 | Apache-2.0 | v3.17.0 2026-12-11 | scrape, remote-write receiver, OTLP receiver behind a flag (*unsure* of the flag's name today) | none | ~0.5-1 GB at this size | fine; larger, no Influx/Graphite |
| Mimir | AGPL-3.0 | 3.2.7 | remote write, OTLP | X-Scope-OrgID, per-tenant overrides | 1 GB+ even monolithic | too big for a site host |
| InfluxDB 3 Core | Apache-2.0/MIT | v3.12.3 | Influx line | no | small | only Proxmox's push; a second query language; no |
| **VictoriaLogs single** | Apache-2.0 | v1.56.0 2026-12-11 | OTLP logs, **journald** (`/insert/journald`, systemd-journal-upload), syslog, Loki push, ES bulk | **AccountID/ProjectID headers even single-node** | ~100-300 MB | **logs: yes** |
| Loki 3 | AGPL-3.0 | v3.7.11 | OTLP, push | X-Scope-OrgID, per-tenant limits | ~0.3-1 GB monolithic | fine; heavier, AGPL |
| Tempo (have) | AGPL-3.0 | v3.1.2 | OTLP | X-Scope-OrgID | as today | keep for traces |
| Alertmanager | Apache-2.0 | v0.35.1 | | | ~30 MB | **alerts: yes** |
| vmalert | Apache-2.0 | (VM's) | PromQL/LogsQL rules | | ~30 MB | **alerts: yes** |

**AGPL**: Grafana, Tempo, Loki and Mimir are AGPL-3.0. Running them unmodified, even for
tenants over a network, obliges nothing; modifying and offering them would oblige publishing the
changes. We already run Grafana and Tempo; the recommendation adds no new AGPL component.

**Pipeline**: everything enters the collector except what is better sent straight:
- Proxmox OTLP/HTTP -> collector `otlp` receiver -> `prometheusremotewrite` exporter -> VM.
  Remote write applies the Prometheus name translation, which is what dashboard 23855 expects
  (`_bytes`, `_ratio`, `_total`). OTLP straight into VM is possible; its naming flag
  (`-opentelemetry.usePrometheusNaming`, *unsure*) would have to match.
- node_exporter and Ceph: the collector's `prometheus` receiver scrapes them (one place for
  targets), or VM's own `-promscrape.config` (*either*).
- TrueNAS Graphite: VM's Graphite listener (`-graphiteListenAddr`), simplest; or the collector's
  carbon receiver.
- Journald: hosts' `systemd-journal-upload` straight to VictoriaLogs `/insert/journald` (TLS
  *unsure*), no agent to build. Syslog (TrueNAS, anything else): the collector's syslog receiver
  on a high port (1514) -> `otlphttp` to VictoriaLogs `/insert/opentelemetry`.
- Traces: unchanged.

**Alerts**: vmalert evaluates rule files (node-exporter mixin, ceph-mixin's alerts, ours for
Proxmox: node down, quorum, storage > 85 %, guest OOM/PSI, backup failed), sends to Alertmanager;
Alertmanager routes: (1) a webhook to the operations unit's receiver (anfs-ytez's), which puts
`io.anfs.ops.alert.*` on the bus; (2) email over SMTP, which does not depend on the bus; (3) an
always-firing Watchdog to a heartbeat **off the site** (a dead-man's switch: a site that is down
cannot alert about itself). Grafana alerting (already in the container) could do the same but
keeps rules in Grafana's database and couples alerting to the UI; rule files in git fit cim.
**GlitchTip's role**: application errors (Sentry SDKs) and the pilot's issue webhooks; it is not
an infrastructure monitor (its uptime checks, *unsure*, could probe the site's public endpoints).

## 4. Tenants

### 4.1 One service or two

The argument is anfs-g0fl's for identity: the operator's telemetry holds every tenant's guests,
the hosts' logs, and alerts that page the operator. A tenant must not see it, a tenant must not
see another tenant's data, and a tenant's flood (an app logging in a loop) must not fill the
disk or slow the queries the operator's alerts depend on. Hence **two instances**:

- **Operator telemetry**: on the site host, on the management network only, no tenant data
  pushed into it, its alerts first.
- **Tenant telemetry** (when offered): a separate instance, internet-facing ingest with
  authentication, per-tenant isolation; better as a guest on the cluster than on the site host
  (the operator's monitor should not share a box with the thing tenants can load). pcm runs one
  service of a name per machine, so a second instance on one host would need a second definition
  name: another reason to put it elsewhere.

### 4.2 Isolation in a multi-tenant tenant store

- **Ingest**: one OTLP endpoint; a token per tenant. The collector authenticates (basic auth from
  an htpasswd file, or bearer tokens; *unsure* how cleanly one collector maps many tokens to
  tenant ids: the `headers_setter` extension with `include_metadata`, or a vmauth / gateway in
  front) and sets the tenant header: `X-Scope-OrgID` (Tempo, Loki, Mimir), `AccountID` (VictoriaLogs,
  VictoriaMetrics cluster). VictoriaMetrics **single-node has no tenants**: a forced `tenant`
  label through vmauth, or the cluster version (three components), or Mimir.
- **Query**: a Grafana organisation per tenant (OSS) with datasources pinned to its tenant id,
  logins from the tenants' authentik (anfs-g0fl); or panels in the tenant console (anfs-vg36)
  served through ctm, never a query endpoint the tenant can widen.
- **Limits and retention per tenant**: Tempo/Loki/Mimir have per-tenant overrides in OSS;
  VictoriaMetrics' per-tenant limits are enterprise (*unsure*). This is the one place where
  Grafana's stores beat VictoriaMetrics for the tenant product. Quotas (series, GB/day,
  retention) belong in ctm's tenant.yml (anfs-8om8) and are rendered into the store's overrides.
- **Credentials**: ctm mints the tenant's ingest token, stores it in OpenBao (anfs-avta), hands
  it to the tenant (console, or a bind-like output), rotates it.

### 4.3 The tenant's view of its own guests

No agent in the tenant's guests is needed:
- **v1**: ctm reads Proxmox's `rrddata` for the tenant's guests **with the tenant's own token**,
  scoped by Proxmox's ACLs to its pool: CPU, memory, disk, network history for the console and
  usage against quota, isolation by Proxmox itself, no telemetry coupling. Quotas are
  allocation (`maxmem`, `cpus`, `maxdisk`), which ctm already reads live (anfs-8om8's verify).
- **Later**: the operator's collector labels Proxmox's guest metrics with `tenant` from the VMID
  block (OTTL transform: `Int(attributes["vmid"])` in `[10000+i*100, 10000+i*100+99]`, rendered
  by cim from ctm's tenants; the push carries no pool or tags) and **copies** the tenant's series
  to the tenant store (routing connector). Tenants never query the operator's store.

### 4.4 CNFS apps

They already speak OTLP to pcm's telemetry in development (localhost:4318). In RWS the same SDK
reads `OTEL_EXPORTER_OTLP_ENDPOINT` and `OTEL_EXPORTER_OTLP_HEADERS` (the tenant's token): no
code change, a different endpoint (anfs-40le point 7). A `bind` hook on the telemetry definition
(`pcm bind telemetry --as <app>` -> `OTLP_HTTP`, `OTLP_GRPC`, later `HEADERS`) gives dev the same
keys production will give.

## 5. Dashboards

| Dashboard | Source | For | Licence |
|---|---|---|---|
| 23855 "Proxmox VE Dashboard" (spagno, rev 1, 2025-08-08) | grafana.com | PVE 9's OTel push, PromQL | **none stated** |
| 10347 "Proxmox via Prometheus" (Pietro Saccardi, rev 5) | grafana.com | pve-exporter | none stated |
| 10048 "Proxmox" (undergrid), 15356 "Proxmox Cluster [Flux]" (mephisto) | grafana.com | InfluxDB push | none stated |
| 1860 "Node Exporter Full" (rfmoz, rev 46, 2026-10-31) | github.com/rfmoz/grafana-dashboards | node_exporter | **Apache-2.0** |
| Ceph mixin `dashboards_out/` | github.com/ceph/ceph `monitoring/ceph-mixin` | Ceph mgr prometheus | LGPL-2.1/3 (Ceph's COPYING) |
| TrueNAS | none suitable read | Graphite names | write our own |

grafana.com dashboards carry no licence: do not vendor them into a source; fetch by id and
revision at provision time (pinned, checksummed), or write our own from them as reference. The
container's single `GRAFANA_DASHBOARDS_DIR` seam needs a second provider (site dashboards beside
a project's).

## 6. The lab (node2)

node2 is both the nested cluster's host and the site host (10.40.0.1 on `mgmt`). Provable there:
the OTel push from pve1-3 (`cim service apply telemetry` with `receiver: node2`), its names in VM,
dashboard 23855 rendering, node_exporter and journald from pve1-3 and node2, an alert from a
drill (stop pve3: node down, quorum still ok; fill a storage), the webhook to a receiver and the
email route, tenant labelling by VMID block on a test guest, ctm's rrddata read with a pool token.
Not provable there: TrueNAS until anfs-ug4q's VM exists (then Graphite is provable), Ceph until
anfs-7rg7, the router until anfs-p6yf, real hardware signals (SMART, IPMI, temperatures, NIC
errors), realistic volumes and footprint, and the off-site heartbeat (needs a second place).

## Sources (read 2026-12-17)

- https://pve.proxmox.com/wiki/External_Metric_Server
- https://git.proxmox.com/?p=pve-manager.git;a=blob_plain;f=PVE/Status/OpenTelemetry.pm;hb=HEAD
- https://git.proxmox.com/?p=pve-manager.git;a=blob_plain;f=PVE/Status/InfluxDB.pm;hb=HEAD
- https://git.proxmox.com/?p=pve-manager.git;a=blob_plain;f=PVE/Service/pvestatd.pm;hb=HEAD
- https://lists.proxmox.com/pipermail/pve-devel/2025-July/072868.html (the plugin's first patch)
- https://forum.proxmox.com/threads/opentelemetry-server.172861
- https://pve.proxmox.com/wiki/Notifications
- https://grafana.com/grafana/dashboards/23855-proxmox-ve-dashboard/ and grafana.com/api/dashboards/{23855,22559,10347,10048,15356,1860,2842}
- https://github.com/prometheus-pve/prometheus-pve-exporter
- https://docs.ceph.com/en/latest/mgr/prometheus/ ; https://github.com/ceph/ceph/tree/main/monitoring/ceph-mixin ; ceph COPYING
- https://www.truenas.com/docs/scale/27/reporting/configreports/ (and a search over the 26 and nightly docs)
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-collector-contrib/main/receiver/influxdbreceiver/README.md
- https://raw.githubusercontent.com/open-telemetry/opentelemetry-collector-contrib/main/receiver/journaldreceiver/README.md
- https://docs.victoriametrics.com/victoriametrics/single-server-victoriametrics/
- https://docs.victoriametrics.com/victorialogs/data-ingestion/ and .../journald/
- GitHub API (licence, latest release): prometheus-pve-exporter, grafana, loki, mimir, tempo,
  prometheus, alertmanager, node_exporter, VictoriaMetrics, VictoriaLogs,
  opentelemetry-collector-contrib, influxdb; rfmoz/grafana-dashboards and
  VictoriaMetrics/victorialogs-datasource LICENSE files (Apache-2.0)
