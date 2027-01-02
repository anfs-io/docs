---
type: item
id: anfs-dmui
title: "ppm's check.bats sets HOME without unsetting ANFS_WORK and a run's variables (isolation.bats fails)"
kind: bug
state: done
unit_id: n4ok7gfm9t
created_at: "2026-12-17T00:59:41+08:00"
generated: {by: claude-code, at: "2026-12-17T00:59:17+08:00"}
---

# ppm's check.bats sets HOME without unsetting ANFS_WORK and a run's variables (isolation.bats fails)

`timeout 300 bats packages/anfs/tests/isolation.bats` fails on core main (7cc425a, before
anfs-7834): test 9, "a suite that sets HOME unsets ANFS_WORK, a run's variables and CLAUDE*",
names `packages/ppm/tests/check.bats` (added in cf08b9f, core/ppm 0.13.0, anfs-f1sx). The fix is
the two `unset` lines every other suite has at its top.

## Log

### 2026-12-17

Fixed in core@c737635 (anfs-2uq4): check.bats has the unset lines; isolation.bats 12/12.
