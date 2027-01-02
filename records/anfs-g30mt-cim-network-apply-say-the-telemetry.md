---
type: item
id: anfs-g30mt
title: "cim network apply: say the telemetry needs re-applying when the LAN's node_exporter agents change"
kind: task
state: dropped
unit_id: mgjj62c0y0
created_at: "2026-12-18T02:35:55+08:00"
closed_at: "2026-12-29T15:38:02+08:00"
generated: {by: claude-code, at: "2026-12-18T02:09:53+08:00"}
---

# cim network apply: say the telemetry needs re-applying when the LAN's node_exporter agents change

Found on node2 (2026-12-18): when `cim network apply` adds an entry with agents (the router's
node_exporter, its lan_hosts), nothing says that the site's pcm-telemetry has to be applied again
to scrape the new target. The apply's next: line should name `cim service apply telemetry`.

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): moved to rws/technical (it owns cim)

### 2026-12-24

- state: ready → done (claude-code)

### 2026-12-18

- stack@9fd4f0a (cim 0.11.0, on main, not pushed): `cim network apply` compares the LAN's
  agents (lan_hosts with node_exporter) before and after; when they changed and the site has a
  pcm-telemetry entry it prints `next: cim service apply telemetry  # its scrape of the agents on
  the LAN changed: ...`. Tests: router, noun and apply tests, 3/3. (claude-code)

Closed done by the coordinator (2026-12-24, triage of the ready items): say telemetry needs re-applying: Done: extensions 9fd4f0a (cim 0.11.0).
