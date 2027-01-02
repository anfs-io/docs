---
type: item
id: anfs-3corl
title: "wsm ls: a declared space never installed here shows '- - no id'; say 'not installed'"
kind: task
state: done
unit_id: 5lzols7sd3
created_at: "2026-12-23T04:09:52+08:00"
closed_at: "2026-12-23T05:57:31+08:00"
generated: {by: claude-code, at: "2026-12-23T04:09:40+08:00"}
---

# wsm ls: a declared space never installed here shows '- - no id'; say 'not installed'

Found 2026-12-23 (the person, restructuring the anfs space with wsm by hand): `wsm ls` listed
`anfs/orig  -  -  no id`. It is not stale state: `anfs/anfs/spaces/orig/space.yml` declares a
sub-space (earlier code, read only: anfs-io/marketplace and anfs-io/ans) that was never installed
here; a space's id comes at install. `rjayroach/evals`, `lgat/orig` and `roteoh` show the same.
Read as breakage. Fix: the STATUS column says `not installed` (and DIR stays `-`), and the last
column is empty rather than "no id" for a space not installed; "no id" only for an installed one
missing it.

## Done (2026-12-23, kernel@a0810e0)

- `wsm ls`: STATUS `not installed` (the tool's existing word, as `repo ls` spells it; no
  columns.yml change: it holds headers, not values), DIR `-`, NOTE without `no id` for a space not
  installed (`invalid id` and `duplicate id` stay: the source's problem either way). The same in
  `--json` (`"status":"not installed"`, was null) and `wsm show`. The ui's spaces kind already
  named a null status `not installed`: unchanged. Completion shows no status.
- Added the same day (the person): completion of a bare name. Every command taking one SPACE
  (show, path, cd, install, remove/rm, new) offers the bare names it would resolve, through one
  kernel function, resolve.sh's `anfs_complete_scoped`; `show` completes every defined space,
  installed or not. Checked in zsh and bash.
- Added the same day (the person's e2e run): `wsm show marketing` in `~/spaces/anfs/marketing`
  showed `anfs`. scope.sh's `anfs_scope_name <name> <exists>` now walks up: a child, the space
  itself, a sibling, ... the organisation's; wsm always says the id it took, and fails (exit 1)
  naming what was tried instead of falling back to the space around you. A space the name is as
  written (an organisation's root, `wsm cd rws`) is still taken; a bare last segment of a space
  elsewhere (`wsm cd spikes` from inside anfs, ANFS_SCOPE=directory) no longer is: name it.
- Tests: wsm's ids, manage, skills, scope bats (209 ok); anfs scope.bats. `anfs tool check wsm`
  as on main (18 ok, 3 skip, 1 warn: description).

## Log

### 2026-12-23

- state: draft → done (claude-code)
