---
type: item
id: anfs-jn9z
title: "core anfsd inbox.bats: the toolkit API test fails on main"
kind: bug
state: draft
unit_id: 4oxn1ouk65
name: vase
created_at: "2026-12-15T19:46:31+08:00"
generated: {by: claude-code, at: "2026-12-15T19:45:43+08:00"}
---

# core anfsd inbox.bats: the toolkit API test fails on main

Found 2026-12-15 while preparing runtime v0.5.0 ([anfs-l00k](anfs-l00k-one-bus.md)).

- **Expected:** `bats packages/anfsd/tests` passes on core's main (4f2d732).
- **What happened:** inbox.bats, "the toolkit API: ls and show are reads; approve, refuse,
  redispatch and dismiss refused under --grant read", fails at line 370:
  `[ "$(cat "$STUB/anfsd.calls")" = "inbox answer $A1 approve --actor shell:t --via cli --wait 60" ]`.
  The 48 other tests pass. It fails the same on the branch `anfsd-050` (only pins.yml and
  anfsd.bats change there), so it is not the pin.
- **Reproduce:** in core, `bats -f "toolkit API" packages/anfsd/tests/inbox.bats </dev/null` on
  this Mac (core/anfs 0.27.0 installed, 0.31.0 in the source; perhaps the installed anfs's rpc).
