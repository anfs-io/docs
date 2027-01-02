---
type: document
kind: research
created_at: "2026-12-19T16:57:17+08:00"
description: "Upstream maintains fitting dashboards for node_exporter, VictoriaMetrics/Logs, postgres_exporter, redis_exporter (Valkey), NATS exporter and authentik; none for Proxmox's OTel push, TrueNAS Graphite or our logs, which stay ours; mixins need a render with our job labels."
generated: {by: claude-code, at: "2026-12-19T16:55:25+08:00"}
---

# Research: Evaluate: Grafana dashboards and mixins upstream vs our telemetry dashboards (adopt, replace)

For [anfs-b4njp](anfs-b4njp-evaluate-grafana-dashboards-and-mixins.md).

Read 2026-12-19. Baseline: anfs-9rxb's research, section 5 (Dashboards, 2026-12-17) and
anfs-9m4r (the site provider, `dashboards/sources.json`, `vendor`, `check`). Since then: nothing
new for Proxmox's OTel push upstream; the mixin route was not surveyed then. Numbers are the
grafana.com API's (`/api/dashboards?filter=`, `/api/dashboards/<id>`) and GitHub's API or raw
files; anything else is marked *unsure*.

## 1. What we have (stack/containers/telemetry 0.5.x)

| File | Source | schemaVersion | Panels (types) |
|---|---|---|---|
| site/node-exporter-full.json | rfmoz 974cb9e (v105), Apache-2.0 | 41 | 110 timeseries, stat, gauge, bargauge |
| telemetry/victoriametrics.json | VM v1.158.0, Apache-2.0 | 42 | 65 timeseries, stat, table |
| telemetry/victorialogs.json | VL v1.56.0, Apache-2.0 | 42 | 55 timeseries, stat, table |
| site/site-overview.json | ours | 39 | node_*, proxmox_node, logs |
| site/proxmox-ve.json | ours (23855 as reference) | 39 | 14 `proxmox_*` series, logs |
| site/truenas.json | ours | 39 | Graphite paths via label_replace |

No Angular panel anywhere. Jobs in VM: `cim-node` (cim's hosts and the router), `host-node` (this
machine, the Mac), `victoriametrics`, `victorialogs`, `otel-collector`. Not scraped today:
OpenBao, PostgreSQL, Valkey, authentik, NATS, Tempo, Grafana, podman (none of their pcm
definitions exposes or binds a `scrape=`): a dashboard for them waits on an exporter or a
metrics endpoint being scraped first.

## 2. grafana.com, per source (top by downloads; licence: grafana.com states none for any)

| Source | Best candidates (id, downloads, rev, updated) | Fit to our names |
|---|---|---|
| node_exporter (Linux) | 1860 Node Exporter Full, 152.8 M, rev 46, 2026-10-31 (rfmoz; GitHub Apache-2.0) | fits; vendored |
| node_exporter (macOS) | none maintained (12918 is InfluxDB, 2020) | node-mixin's `nodes-darwin` (section 4) |
| Proxmox VE 9 OTel | 23855 Proxmox VE Dashboard, 4,106, rev 1, 2025-08-08 (spagno), the only one on `proxmox_*` names | its 21 names match ours (`proxmox_node_cpustat_*`, `proxmox_vm_*_bytes_total`, `proxmox_storage_*`), but filters `node`, rev 1, no repo, no licence |
| Proxmox, other | 10347 (pve-exporter) 85,578, rev 5, 2023-04-20; 24550 (pve-exporter) 2,688, 2025-12-17; 10048, 15356, 25819 InfluxDB; 25034 (Pulse, `pve_*`) | wrong names (`pve_*`, InfluxDB) |
| TrueNAS Graphite | 20439 "TrueNAS Scale - Graphite" 1,549, rev 1, 2024-02-14; 16745, 14520 (2022); 12921 InfluxDB (2020) | stale; TrueNAS 24.10+ exports Netdata charts, paths differ by version |
| Router (Debian 13, cim's `vyos` kind) | 10383 "Vyos Node Exporter Full" 831, 2019; 12564 InfluxDB | it is node_exporter: 1860 covers it; FRR: 22943 (tynany frr_exporter, *unsure* activity) if FRR is scraped |
| journald, syslog (VictoriaLogs) | 22759 VictoriaLogs Explorer (andrii29) 16,901, rev 9, 2026-05-11; 25747 (VM, k8s logs) | generic explorers; our fields (`_stream`, host, unit) are ours |
| OTLP traces | none needed: Grafana's Tempo datasource (Explore, service graph) | n/a |
| VictoriaMetrics | 10229 single (VM org, our vendored file); 14950 vmalert 937,352, rev 23, 2026-11-27 | fits; vmalert's for anfs-soew |
| VictoriaLogs | 22084 single 45,613, rev 13, 2026-12-14 (vendored) | fits |
| OpenBao | 23725 (openbao org) 7,379, rev 1, 2025-07-15 | **13 Angular `graph` panels and `grafana-piechart-panel`**: broken on Grafana 12+ |
| Vault | 12904 3.06 M, rev 2, 2020-10-09 | Angular era; names `vault_*` (OpenBao keeps `vault.` names) |
| authentik | 14837 (beryju, the maintainer) 120,323, rev 2, 2021-09-16 | superseded by the repo's copy (section 3) |
| PostgreSQL | 9628 13.97 M, rev 8, 2024-12-06 (schemaVersion 19: 15 `singlestat`, 17 `graph`); 14114 (grafana org) 13.5 M, 2021 | 9628 is Angular; use the mixin |
| Redis/Valkey | 763 (oliver006) 462,489, rev 6, 2024-02-17; 11835 28.3 M, 2020; 24733 Valkey 713 | the exporter's repo copy is newer |
| NATS | 13707 26,394, 2021; 2279 2017; 14862 JetStream 2021 | stale; the exporter's repo copy is maintained |
| otel-collector | 15983 (monitoringartist) 2.93 M, rev 31, 2026-09-25 | fits `otelcol_*`; its GitHub repo is **GPL-3.0** |
| Tempo | 23242, 22784 (app-side APM, 2025) | not for Tempo itself |
| podman | 21559 podman exporter 13,939, rev 1, 2024-07-21 (`podman_container_*`) | the exporter ships none in its repo; no licence |
| Grafana itself | 3590 Grafana Internals 2017 | grafana-mixin (section 4) |
| Ceph (later) | 2842 3.3 M, rev 18, 2024-09-04 | ceph-mixin (anfs-9rxb) |

## 3. Upstream projects' own dashboards

| Project | Own dashboard | Licence | Last change | Notes |
|---|---|---|---|---|
| Proxmox VE | none (the wiki documents the metric server only) | | | |
| TrueNAS | none (25.10 docs: Graphite is the only exporter type) | | | Supporterino/truenas-graphite-to-prometheus (218 stars, GPL-3.0, 2026-12-13) maps to Prometheus names and ships dashboards: GPL, ideas only, and adds a graphite_exporter |
| VyOS / our router | none (VyOS docs point to node_exporter, frr_exporter) | | | ours is Debian: node_exporter |
| OpenBao | none in openbao/openbao (MPL-2.0); 23725 on grafana.com by its org | MPL repo; dashboard none stated | 2025-07-15 | dc-tec/openbao-observability (Apache-2.0, 2 stars, one maintainer, pushed 2026-12-18) generates dashboards and alerts: watch |
| authentik | `website/static/monitoring/grafana-dashboard.json`, linked from its monitoring docs | MIT (repo; enterprise dirs aside) | 2026-03-30 (#21254) | schemaVersion 42, no Angular, metrics on :9300 |
| postgres_exporter | `postgres_mixin/` (dashboards JSON committed, alerts) | Apache-2.0 | 2026-08-24 | 15 alerts |
| redis_exporter (Valkey 7-9 supported) | `contrib/grafana_prometheus_redis_dashboard.json`, `contrib/redis-mixin/` | MIT | dashboard 2025-12-20 | schemaVersion 39, `__inputs` (vendor fixes those) |
| NATS | prometheus-nats-exporter `walkthrough/grafana-nats-dash.json`, `grafana-jetstream-dash.json`; nats-surveyor's dashboards | Apache-2.0 both | exporter 2026-12-14 (#468) | surveyor's overview is schemaVersion 26 with a `graph` panel; NATS itself serves /varz, not Prometheus: needs the exporter |
| otel-collector | none in collector-contrib; grafana/jsonnet-libs `opentelemetry-collector-mixin` (jsonnet only, alerts) | Apache-2.0 | jsonnet-libs pushed 2026-12-18 | 15983's repo is GPL-3.0 |
| Tempo | `operations/tempo-mixin-compiled/` (dashboards, alerts.yaml, rules.yaml) | Apache-2.0 (Tempo's LICENSING.md: `operations/`) | | queries `job=~"$namespace/$component"`: microservices labels; a single binary needs relabelling |
| podman exporter | none in containers/prometheus-podman-exporter (Apache-2.0, pushed 2026-12-19) | | | 21559 on grafana.com only |
| Grafana | `grafana-mixin/` in grafana/grafana (dashboards JSON committed) | Apache-2.0 (LICENSING.md lists `grafana-mixin/`; the repo is AGPL) | | |
| VictoriaMetrics | `dashboards/` and `deployment/docker/rules/alerts-*.yml` (health, single-node, vmalert, vmagent) | Apache-2.0 | follows VM_TAG | the alert files are vmalert-native |

## 4. Monitoring mixins

- **monitoring.mixins.dev** (monitoring-mixins/website, Apache-2.0, pushed 2026-12-18): 106 mixins
  listed; it commits **rendered** output, `assets/<mixin>/{alerts,rules}.yaml` and
  `assets/<mixin>/dashboards/*.json` (node-exporter last re-rendered 2026-07-09: it lags its
  upstream). Rendered with each mixin's **default config**: node-exporter's assets hard-code
  `job="node"` (29 times in nodes-darwin, 58 in alerts.yaml); ours is `cim-node` / `host-node`.
  So rendered assets do not fit as they are; a render with our `_config` does.
- **node-mixin** (prometheus/node_exporter `docs/node-mixin`, Apache-2.0): 26 alerts, 15 recording
  rules, dashboards `nodes`, `nodes-darwin` (Node Exporter / MacOS), `nodes-aix`, USE method;
  dashboards depend on its recording rules (`instance:node_*`), which need vmalert.
- **kubernetes-mixin** (moved to kubernetes-sigs/kubernetes-mixin, Apache-2.0, 2,503 stars,
  pushed 2026-12-17): for later, if Kubernetes lands.
- **grafana/jsonnet-libs** (Apache-2.0 by its LICENSE; GitHub shows "Other"): Grafana Labs' mixins,
  the source of Grafana Cloud's integration dashboards (*unsure* for every integration):
  `vault-mixin` (dashboards_out, `vault_*`), `redis-mixin`, `postgres-exporter`,
  `opentelemetry-collector-mixin`, `snmp-mixin`, `ceph-mixin`, `docker-mixin`, `ruby-mixin`,
  `node-exporter`. Integration dashboards installed in Grafana Cloud are under Cloud's terms;
  the jsonnet source is Apache-2.0.
- **ceph-mixin** (ceph/ceph `monitoring/ceph-mixin`, LGPL; 109 alerts): anfs-9rxb's choice for later.
- Mixin alerts are Prometheus rule files: vmalert reads them unchanged (MetricsQL is a superset
  of PromQL; *unsure* for every rule, `vmalert -dryRun` checks them).

## 5. Tooling

| Tool | Licence | State (2026-12-19) | Use to us |
|---|---|---|---|
| jsonnet-bundler (`jb`) | Apache-2.0 | pushed 2025-10-02, slow but stable | pins mixins by commit (jsonnetfile.lock.json), the mixin analogue of sources.json |
| go-jsonnet + mixtool | Apache-2.0 | maintained | renders a mixin with our `_config` to JSON and YAML |
| grafonnet | Apache-2.0 | pushed 2026-12-14, generated from Grafana's schema | write our own dashboards as code; heavy for six files |
| Grizzly | Apache-2.0 | **archived**: moved to grafana-cold-storage, superseded by grafanactl | do not adopt |
| grafanactl | Apache-2.0 | **archived** (grafana-cold-storage), superseded by **gcx** | do not adopt |
| gcx | | public preview, Grafana 12+, no SLA (Grafana docs) | watch; file provisioning covers us |

**Schema, 11.6 to 13.x.** Grafana 12 removed Angular for good (no toggle): `graph`, `singlestat`,
`table-old` and Angular plugins (`grafana-piechart-panel`) stop rendering; auto-migration
(`autoMigrateOldPanels`) converts core ones in the browser but a provisioned dashboard cannot be
saved, so the fix is in the file. Grafana 12.2-13.x add a Kubernetes-style resource (v1, and
v2 for dynamic dashboards, experimental, behind `kubernetesDashboards` and dynamic dashboards);
the file provider still takes classic JSON (the provisioning docs' example), and v2 needs the
resource format. Exports offer "Classic" for 12.4 and older. Which model 13.x's file provider
defaults to for a classic file is *unsure*: prove it with `dashboards/check` on 13.4 before the
`pcm upgrade`. `schemaVersion` migrations run on load (ours are 39-42).

## 6. Fit per source

| Source | Maintained upstream that fits our names | Replace ours? |
|---|---|---|
| node_exporter Linux | 1860 (vendored) | n/a (already upstream) |
| node_exporter macOS | node-mixin `nodes-darwin` (render with `host-node`) | n/a (we have none; 1860 half-empty on Darwin, *unsure* how much) |
| Proxmox VE 9 OTel | none maintained: 23855 rev 1, no licence, `node` not `proxmox_node` | **no**: keep proxmox-ve.json |
| TrueNAS Graphite | none maintained; GPL bridge only | **no**: keep truenas.json |
| Router | 1860 (node_exporter); frr_exporter's 22943 when FRR is scraped | n/a |
| journald, syslog | generic explorers only | **no**: our log panels stay |
| Site overview | nothing upstream can know our site | **no**: ours by nature |
| VictoriaMetrics, VictoriaLogs | VM's (vendored); add vmalert's with anfs-soew | n/a |
| otel-collector | jsonnet-libs mixin (Apache, needs render); 15983 GPL | none today: render the mixin |
| Tempo | tempo-mixin-compiled (Apache) but microservices labels | watch; Tempo is not scraped |
| OpenBao | none fit (23725 Angular); vault-mixin `vault_*` *unsure* for OpenBao's names | when scraped: vault-mixin, checked with `dashboards/check` |
| authentik | repo's `grafana-dashboard.json` (MIT) | when scraped: vendor it |
| PostgreSQL | postgres_mixin (Apache, JSON committed) | when an exporter runs: vendor it |
| Valkey | redis_exporter contrib (MIT) | when an exporter runs: vendor it |
| NATS | prometheus-nats-exporter walkthrough (Apache) | when the exporter runs: vendor it |
| podman | 21559 only, no licence | own or skip |
| Grafana | grafana-mixin (Apache) | when Grafana is scraped: vendor it |

## Sources (read 2026-12-19)

- grafana.com API: `https://grafana.com/api/dashboards?filter=<term>&orderBy=downloads` for every
  source above; `/api/dashboards/{23855,23725,14837}`; `/revisions/latest/download` of 23855,
  23863, 25034, 23112, 24550, 23725, 14837, 9628, 763, 21559, 15983
- https://github.com/rfmoz/grafana-dashboards ; https://github.com/VictoriaMetrics/VictoriaMetrics (dashboards/, deployment/docker/README.md)
- https://github.com/prometheus/node_exporter/tree/master/docs/node-mixin (README, dashboards/node.libsonnet, alerts)
- https://github.com/prometheus-community/postgres_exporter/tree/master/postgres_mixin
- https://github.com/oliver006/redis_exporter (README, contrib/)
- https://github.com/nats-io/prometheus-nats-exporter/tree/main/walkthrough ; https://github.com/nats-io/nats-surveyor
- https://github.com/goauthentik/authentik/blob/main/website/docs/sys-mgmt/ops/monitoring.mdx and website/static/monitoring/grafana-dashboard.json
- https://github.com/openbao/openbao ; https://openbao.org/docs/internals/telemetry/metrics/all/ ; https://github.com/dc-tec/openbao-observability
- https://github.com/grafana/tempo/blob/main/LICENSING.md ; operations/tempo-mixin, tempo-mixin-compiled
- https://github.com/grafana/grafana/blob/main/LICENSING.md ; grafana-mixin/
- https://github.com/grafana/jsonnet-libs (LICENSE; vault-mixin, opentelemetry-collector-mixin, redis-mixin, snmp-mixin)
- https://github.com/monitoring-mixins/website (mixins.json, assets/)
- https://github.com/kubernetes-sigs/kubernetes-mixin ; https://github.com/containers/prometheus-podman-exporter
- https://github.com/monitoringartist/opentelemetry-collector-monitoring (GPL-3.0)
- https://github.com/Supporterino/truenas-graphite-to-prometheus (GPL-3.0); https://www.truenas.com/docs/scale/25.10/scaletutorials/configreportsscale/
- https://docs.vyos.io/en/1.5/configuration/service/monitoring.html ; https://github.com/tynany/frr_exporter
- https://github.com/grafana/grafonnet ; https://github.com/grafana/grizzly (README: deprecated) ; grafana-cold-storage/grafanactl (archived) ; https://grafana.com/docs/grafana/latest/as-code/observability-as-code/grafana-cli/gcx/
- https://github.com/jsonnet-bundler/jsonnet-bundler
- https://grafana.com/docs/grafana/latest/administration/provisioning/ ; https://grafana.com/docs/grafana/latest/as-code/observability-as-code/schema-v2/ ; https://grafana.com/blog/angularjs-support-will-be-removed-in-grafana-12-what-you-need-to-know/
