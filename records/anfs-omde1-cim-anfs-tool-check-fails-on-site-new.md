---
type: item
id: anfs-omde1
title: "cim: anfs tool validate fails on site new and device define --help (too long, too wide)"
kind: bug
state: dropped
unit_id: mgjj62c0y0
name: shelter
created_at: "2026-12-17T23:00:09+08:00"
closed_at: "2026-12-29T11:18:26+08:00"
generated: {by: claude-code, at: "2026-12-17T22:59:20+08:00"}
---

# cim: anfs tool validate fails on site new and device define --help (too long, too wide)

Found in anfs-k1ur: `tests/linux/run check` (anfs tool check) in cim's bench fails, on main
before cim 0.7.0 as after it: `command-help: site new --help 63/60, device define --help 63/60
(lines/limit)`, `help-width: wider than 80: site new --help 96`. The help of those two commands
needs trimming (core's limits).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-zu8c (merged) (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
