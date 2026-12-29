---
type: item
id: anfs-b4njp
title: "Evaluate: Grafana dashboards and mixins upstream vs our telemetry dashboards (adopt, replace)"
kind: plan
state: draft
unit_id: operations
needs: person
name: bracken
created_at: "2026-12-19T16:57:17+08:00"
generated: {by: claude-code, at: "2026-12-19T16:55:22+08:00"}
---

# Evaluate: Grafana dashboards and mixins upstream vs our telemetry dashboards (adopt, replace)

## Spec

The person, 2026-12-19: "like published Terraform modules, a dashboard someone else maintains is
a dependency but one less thing we own. Find what's maintained upstream and recommend what to
adopt, instead of writing our own." Survey grafana.com, the upstream projects' own dashboards,
monitoring mixins (dashboards plus alerts, for anfs-soew's vmalert rules) and the tooling, for
each of our sources and services. Focus: incorporate (adopt) and replace (theirs instead of ours).
Ours: stack/containers/telemetry `dashboards/` (sources.json, vendor, check; anfs-9m4r).

## Plan

**Verdict.** Our three own dashboards stay ours: nothing maintained upstream speaks Proxmox VE 9's
OpenTelemetry names (23855 is rev 1 from 2025-08, no licence, no repo, filters `node`), TrueNAS's
Graphite paths (stale 2022-2024 uploads, a GPL bridge) or our site, so there is nothing to
replace. The wins are for what we run but do not yet scrape: postgres_exporter, redis_exporter
(Valkey 7-9), the NATS exporter, authentik and Grafana each maintain their own Apache or MIT
dashboard in their repo, which fits sources.json as it is, the day each is scraped. grafana.com
itself is the weak source (no licence, many Angular uploads that Grafana 12 cannot render:
OpenBao's 23725, PostgreSQL's 9628). Mixins are the right source for alert rules (node-mixin's 26,
postgres's 15, VictoriaMetrics' own vmalert files), but the rendered copies hard-code `job="node"`:
they need one render with our labels, at vendor time. Grizzly and grafanactl are archived; no
dashboards-as-code tool is worth adopting for six files.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| node_exporter, Linux, router | 1860 (rfmoz, Apache) | vendored (anfs-9m4r) | none | adopt (done) | the router is Debian + node_exporter |
| node_exporter, macOS | node-mixin `nodes-darwin` (Apache) | none (anfs-kva5t) | small | adopt, rendered | `host-node`, not `node` |
| Proxmox VE 9 OTel | 23855 only, unmaintained, no licence | proxmox-ve.json | none | keep ours; watch | no replacement exists |
| TrueNAS Graphite | stale uploads; GPL bridge | truenas.json | none | keep ours | names differ by TrueNAS version |
| Logs (journald, syslog) | generic VictoriaLogs explorers | site-overview, proxmox-ve | none | keep ours | our fields |
| VictoriaMetrics, VictoriaLogs | vendored; vmalert 14950, `alerts-*.yml` | vendored | small | adopt vmalert's with anfs-soew | same repo, same tag |
| PostgreSQL | postgres_mixin JSON + alerts (Apache) | not scraped | medium | adopt when scraped | maintained, 2026-08 |
| Valkey | redis_exporter contrib (MIT) + redis-mixin | not scraped | medium | adopt when scraped | supports Valkey |
| NATS | prometheus-nats-exporter walkthrough (Apache) | not scraped | medium | adopt when scraped | changed 2026-12-14 |
| authentik | repo `grafana-dashboard.json` (MIT) | not scraped | medium | adopt when scraped | the maintainers', 2026-03 |
| OpenBao | 23725 Angular; vault-mixin `vault_*` | not scraped | medium | try vault-mixin; watch dc-tec | names *unsure* |
| otel-collector | jsonnet-libs mixin (Apache); 15983 GPL | scraped, no dashboard | small | adopt the mixin, rendered | GPL is ideas only |
| Tempo | tempo-mixin (Apache), microservices labels | not scraped | small | watch | single binary misfits |
| Grafana | grafana-mixin (Apache) | not scraped | small | adopt when scraped | |
| podman | 21559, no licence | none | small | ignore for now | nothing vendorable |
| Alerts | node, postgres, redis, ceph mixins; VM's rules | anfs-soew | large | adopt mixin rules, rendered | anfs-soew starts from them |
| Tooling | jb + jsonnet; grafonnet; gcx (preview) | sources.json, vendor, check | small | lift jb's lock idea; ignore the rest | Grizzly, grafanactl archived |

Details, numbers and licences: the research attachment.

**Ideas to lift**

1. A `mixin` entry in sources.json: repo, path, commit, our `_config` (selectors), rendered at
   vendor time with jsonnet (jb's lock as the pin) into committed JSON and rule files; never at
   provision time. Lands: stack/telemetry `dashboards/vendor`.
2. An update check, `dashboards/vendor --outdated`: per entry, the newest commit touching its
   path (GitHub API) or the tag its env pin follows (VM_TAG, VL_TAG), and grafana.com's revision
   where `grafana_com` is set; `current`/`outdated`, like ppm outdated. Lands: the same script.
3. A static check refusing Angular panel types (`graph`, `singlestat`, `table-old`, Angular
   plugins) in any vendored file. Lands: tests/dashboards.bats.

**Our distinct ground**: one pin file with sha256 and licence for every dashboard; the datasource
fixed to the provisioned uid; `dashboards/check` proving every panel's query headlessly. Nobody
upstream does the last. **Behind**: no dashboards or alerts for the services we run, because
they are not scraped yet.

**Risks**: grafana.com licences (none stated: keep them out); GPL dashboards (15983, the TrueNAS
bridge: ideas only); Angular on Grafana 12+; Grafana 13's resource model for classic files
(*unsure*: prove with `check` on 13.4 before anfs-9rxb's upgrade); rendered mixins lag upstream
(monitoring.mixins.dev re-rendered node-exporter 2026-07-09) and need recording rules; a vendored
dashboard is a dependency whose queries can change under a pin move (review the diff, run check).

**Needs the person:**

1. Keep proxmox-ve.json, truenas.json and site-overview.json as ours, with 23855 only a
   reference? Recommendation: yes; revisit if Proxmox or a maintained repo publishes one.
2. Vendor each service's upstream dashboard (postgres_mixin, redis_exporter's, the NATS
   exporter's, authentik's, grafana-mixin's) through sources.json in the same change that makes
   the service scraped, and not before? Recommendation: yes.
3. Adopt mixins for alerts and the dashboards that need our labels (node-mixin incl. nodes-darwin,
   postgres, redis, otel-collector, later ceph and kubernetes), rendered at vendor time with our
   `_config` and committed (options: a: render with jsonnet at vendor time; b: take
   monitoring.mixins.dev's rendered assets and rewrite `job`; c: hand-copy rules)?
   Recommendation: a; anfs-soew's first rules come from node-mixin and VM's `alerts-*.yml`.
4. Add `dashboards/vendor --outdated` (idea 2), run by hand and by the operations agent on a
   schedule, reporting to the bus? Recommendation: yes, by hand first.
5. Add the Angular check (idea 3) and a Grafana 13.4 proof (`dashboards/check` on every vendored
   file) as a gate on anfs-9rxb's upgrade? Recommendation: yes.
6. Adopt no dashboards-as-code tool (grafonnet, Grizzly, grafanactl, gcx) now? Recommendation:
   yes; jsonnet only as the mixin renderer.
7. OpenBao: try vault-mixin's dashboard once OpenBao is scraped, else write ours; never 23725?
   Recommendation: yes.

**Follow-ups proposed** (not filed)

- task, operations: `dashboards/vendor --outdated` and the Angular check in dashboards.bats.
- task, operations: the `mixin` entry kind in sources.json, node-mixin first (nodes-darwin, rules).
- task, operations: scrape the services (postgres_exporter, redis_exporter, prometheus-nats-exporter,
  authentik :9300, Grafana, OpenBao's /v1/sys/metrics) with their dashboards vendored.
- task, operations: a Grafana 13.4 dashboards proof before anfs-9rxb's `pcm upgrade`.

**Follow** (for anfs-pu32, proposed): "follow Proxmox VE dashboards for the OpenTelemetry metric
server: a maintained, licensed one would retire proxmox-ve.json; also gcx leaving preview."

**Sources**: the research attachment's list, read 2026-12-19.
