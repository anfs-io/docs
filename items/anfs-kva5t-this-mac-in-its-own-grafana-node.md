---
type: item
id: anfs-kva5t
title: "This Mac in its own Grafana: node_exporter on macOS through ppm, scraped by local telemetry"
kind: plan
state: ready
unit: operations
created: 2026-12-19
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
