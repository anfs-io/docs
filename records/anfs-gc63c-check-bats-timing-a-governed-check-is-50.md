---
type: item
id: anfs-gc63c
title: "check.bats timing: a governed check is ~50 ms on a loaded Mac, the 50 ms limit fails on main too"
kind: bug
state: dropped
unit_id: mwuwe6que9
created_at: "2026-12-20T07:59:27+08:00"
closed_at: "2026-12-24T02:43:10+08:00"
generated: {by: claude-code, at: "2026-12-20T07:59:19+08:00"}
---

# check.bats timing: a governed check is ~50 ms on a loaded Mac, the 50 ms limit fails on main too
Found by anfs-hgiui phase 1. `tests/check.bats`'s "timing: check of a governed path is under 50
ms (best of 5)" measured 50 ms on stack main (4557501) on this machine under load, which fails
`-lt 50`; chorus 0.33.0 (two caches: the finder's `stores.tsv`, the guard's `projects.tsv`)
measures 51-56 ms. Either take a few ms out of check's path (read the guard's cache alone when
both are fresh; one mapfile for both) or set the budget from a quiet machine's figure.

## Log

### 2026-12-24

- state: draft → dropped (claude-code): obsolete: chorus's check and check.bats are deleted; agm guard check has its own tests (anfs-ov2uo)
