---
type: item
id: anfs-h054w
title: "agm guard: a failed or empty discovery is cached as no spaces and guards nothing"
kind: bug
state: done
unit_id: 65cb1y2n5d
name: beacon
created_at: "2026-12-28T10:25:51+08:00"
closed_at: "2026-12-28T10:41:49+08:00"
generated: {by: claude-code, at: "2026-12-28T10:25:41+08:00"}
---

# agm guard: a failed or empty discovery is cached as no spaces and guards nothing

## What was seen

`~/.cache/anfs/tools/agm/guard.tsv` was written 2026-12-28 09:49 with its header and watched
paths and no `#s` line. Until it was rebuilt at 10:23, `agm guard ls` printed nothing and `agm
guard check` exited 0 for every path, the default branches included (found by anfs-0zvi6's
audit). That morning planet (anfs-384f5) moved every space.

## Suspected cause

`_agm_wsm_spaces_json` turns a failed `wsm ls --space all --json` into `[]` (and `_ag_discover`
a failed `wsm repo ls` the same), `_ag_discover` writes what it found, no spaces, and
`_ag_fresh` keeps that cache until a watched path changes: the guard fails open.

## Wanted: fail closed

- A failed or empty discovery is never cached as "no spaces".
- The guard then uses the last good cache, or refuses with one line when there is none.
- `agm guard ls` says when it runs on a stale or failed discovery.

## Log

### 2026-12-28

- state: ready → done (claude-code)
- Cause confirmed: a failed or empty wsm ls (or repo ls) was cached as no spaces (guard.bats reproduced it: check exit 0 on main). Fixed in kernel 0b36b847: never cached; the last good cache stands, said stale by guard ls/show and validate installed; with none, every repository's default branch is refused in one line (machine overrides still the escape); an empty ls is believed only when no organisation has a space on disk. Last-good over refusing: the guard covers what it last knew, the cache's own design (found again when stale). extensions cd8d4b9: claude failsafe's agm-missing step really removes agm; claude guard.bats's stub answers ls --space all (its tests 1-4 failed on main). Suites: agm guard 21/21, hooks 8/8, agm 25/25, claude guard+failsafe 17/17, ownership, layering, calls, anfs tool validate agm: pass.
