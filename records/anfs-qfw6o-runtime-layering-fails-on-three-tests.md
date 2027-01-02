---
type: item
id: anfs-qfw6o
title: "runtime: layering fails on three tests naming claude (vrm gate, 0.52.0)"
kind: bug
state: done
unit_id: m27p3ccolk
name: privet
created_at: "2026-12-29T15:22:15+08:00"
closed_at: "2027-01-02T21:26:37+08:00"
generated: {by: claude, at: "2026-12-29T15:22:15+08:00"}
---

# runtime: layering fails on three tests naming claude (vrm gate, 0.52.0)

vrm gate for 0.52.0: runtime go/ layering fails, 7 rows naming claude in pause_test.go, land/inbox_test.go and land/state_test.go (tests added after the ratchet). land's two use neutral names (agent:<id>, harness); pause_test.go needs anfsd's real harness adapter, so it joins the allowlist under anfs-6g8un.

## Log

### 2027-01-02

- state: ready → done (claude)
- already fixed
  - already fixed: runtime 6087a96 on main; kernel/tests/layering.sh runtime go passes
