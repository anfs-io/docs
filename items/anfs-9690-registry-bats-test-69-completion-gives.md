---
type: item
id: anfs-9690
title: "registry.bats test 69 (completion gives up after 2 s) flakes under load"
kind: bug
state: ready
unit: cli
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T08:18:27+08:00"}
---

# registry.bats test 69 (completion gives up after 2 s) flakes under load

## Spec

Sapphire 2026-12-16, core 5de32be, whole-file run while a VM ran: `not ok 69 lists: completion gives up on a run after 2 s: the stale cache, or nothing` at registry.bats:1212 `(( EPOCHSECONDS - start < 5 ))`; alone with `bats -f` it passed 3/3. A wall-clock bound on a loaded host: widen the margin or measure the completion's own timeout (e.g. a stub that sleeps and assert it was killed), so post-merge (r-20261215-1, r-20261216-1) stops reporting it.
