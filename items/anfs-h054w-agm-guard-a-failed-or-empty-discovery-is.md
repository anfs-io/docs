---
type: item
id: anfs-h054w
title: "agm guard: a failed or empty discovery is cached as no spaces and guards nothing"
kind: bug
state: ready
unit: agm
alias: [beacon]
created: 2026-12-28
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
