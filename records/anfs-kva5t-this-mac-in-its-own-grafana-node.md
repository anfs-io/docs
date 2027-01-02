---
type: item
id: anfs-kva5t
title: "This Mac in its own Grafana: node_exporter on macOS through ppm, scraped by local telemetry"
kind: plan
state: done
unit_id: ov6mkzcl1q
created_at: "2026-12-19T13:44:45+08:00"
closed_at: "2026-12-19T13:52:30+08:00"
generated: {by: claude-code, at: "2026-12-19T13:44:44+08:00"}
---

# This Mac in its own Grafana: node_exporter on macOS through ppm, scraped by local telemetry

The person (2026-12-19): the local telemetry (anfs-wt5vv) holds only its own metrics; show this
machine. node_exporter for macOS declared through ppm (a package, or the existing node_exporter
package gaining a brew side), run as a user service (brew services / launchd), listening on
127.0.0.1 only; the local VictoriaMetrics scrapes it (host.containers.internal) with a `host`
label; the vendored "Node Exporter Full" dashboard shows CPU, memory, disk, network for this Mac.
Linux hosts keep cim's hosts layer; nothing there changes. Opt-in per machine (a setting), off on
sites.

## Done (2026-12-19)

- **stack/node-exporter 0.1.0** (macOS only, `brew: [node_exporter]`): post_install writes and
  loads a launchd agent through core's lib/anfs/service.sh (`io.anfs.node-exporter`), brew's
  binary with `--web.listen-address=127.0.0.1:9100`; post_remove unloads and deletes it. Not
  brew services: its args live in Homebrew's prefix, and service.sh is how anfs runs a user's
  services (nats, anfsd, bitwarden). Linux is untouched: cim's telemetry_agents role keeps
  Debian's prometheus-node-exporter.
- **stack/telemetry 0.7.0**: `TELEMETRY_SCRAPE_HOST` (enum true/false, default false) picks
  which file compose mounts at `/etc/victoriametrics/scrape-host.yml` (`scrape-host.true.yml`,
  the job `host-node`; `scrape-host.false.yml`, `[]`), added to vm-scrape.yml's
  `scrape_config_files`. The target (`TELEMETRY_HOST_TARGET`, host.containers.internal:9100)
  and the `host` label (`TELEMETRY_HOST_LABEL`, default `exec('./host-label')`: ANFS_HOST, else
  the short host name, lower-cased) reach the file as VictoriaMetrics' `%{...}` from the
  container's environment. A site (node2) sets nothing and is unchanged (an empty list); cim's
  definition hash changes, so its next services apply recreates telemetry once.
- Tests: containers/telemetry/tests/scrape-host.bats, packages/node-exporter/tests/node-exporter.bats.
- Docs: telemetry README "This machine", node-exporter README, core
  docs/guides/grafana-on-the-tailnet.md step 4.
- Live on this Mac: `TELEMETRY_SCRAPE_HOST=true` in telemetry's local.env; 596 node_* series,
  `host="mbp2"` (ANFS_HOST), `nodename="Roberts-MBP-2"`. Node Exporter Full through the tailnet
  URL (headless Chrome via serve) shows CPU, load, network, disk and uptime; the memory panels
  stay empty on macOS (the dashboard reads Linux's node_memory_MemTotal_bytes and friends).

## Log

### 2026-12-19

- state: ready → done (claude-code)

**The person (2026-12-19):** the Mac stays as built (Grafana at /grafana, this Mac's metrics) and moves no further: the Mac sidecar and a macOS memory dashboard are not to be done.
