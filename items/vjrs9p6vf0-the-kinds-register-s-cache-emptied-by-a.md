---
type: item
id: vjrs9p6vf0
title: "The kinds register's cache, emptied by a half-run test helper, stays fresh and empties every index"
kind: bug
state: done
unit_id: docs-cleanup
name: canal
created_at: "2027-01-02T09:17:56+08:00"
closed_at: "2027-01-02T11:10:59+08:00"
generated: {by: claude, at: "2027-01-02T09:17:57+08:00"}
---

# The kinds register's cache, emptied by a half-run test helper, stays fresh and empties every index

## What

2027-01-02 08:58 +08: the real `~/.local/state/anfs/kinds/declared` was emptied by a test helper run
outside its env (the spigot-build agent's perf probe on wim's tests/helper.bash): `dsm_setup`
set HOME, stopped at its "HOME is not a temp dir" check, and the real XDG_STATE_HOME and PATH stayed
in force, so `: > "$XDG_STATE_HOME/anfs/kinds/declared"` and seed_kinds wrote the real register.
Then `_anfs_kinds_fresh` (distro/lib/anfs/kinds.sh) counted the 0-byte file as fresh (newer than
ppm's tracker, no `#watch` lines), so it was never rebuilt, and every index built from it had 0
records (dsm answer, question list, wim list: "no record has that id") until the file was moved
aside by hand (09:16; it rebuilt itself, 14.6 KB).

## Wanted

1. The test helpers set every XDG path and PATH before HOME, or check all of them before any
   write, so a setup that stops halfway writes nothing real.
2. The kinds cache is never fresh when empty or without its header (the register always has
   core's and ppm's kinds): an empty or malformed file is rebuilt.
Each with a test.

## Log

### 2027-01-02

- state: draft → done (claude): kernel ce5147a8, 55f191cb
- fixed in kernel ce5147a8, 55f191cb
  - fixed: job canal-fix, kernel ce5147a8 (test helpers: guard before HOME, callers stop; dsm, wim, rsm, cxm, hrm, the schema package's, dvm) and 55f191cb (kinds.sh: an empty or malformed register cache is rebuilt). Coordinator's rerun after rebase: dsm helper-guard 3/3, wim helper-guard 1/1, hrm identity 4/4, core kinds-cache 12/15 (9-11 fail at main too, in manifest_declaring: filed on sz90dzelby). The real register unchanged (14597 bytes). 2027-01-02.
