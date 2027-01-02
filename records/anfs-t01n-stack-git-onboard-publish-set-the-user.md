---
type: item
id: anfs-t01n
title: "stack/git onboard publish: set the user entry's url in user.yml, not awk on user.list"
kind: task
state: done
unit_id: vyc5p2ov6a
blocked_by_ids: [anfs-xe2c]
created_at: "2026-12-16T16:14:48+08:00"
closed_at: "2026-12-16T17:41:25+08:00"
generated: {by: claude-code, at: "2026-12-16T16:14:17+08:00"}
---

# stack/git onboard publish: set the user entry's url in user.yml, not awk on user.list

Found landing anfs-xe2c (core@0dd745a). `stack/packages/git/install.sh` `onboard_publish` (`--repo
new`) rewrites `$ANFS_USER_LIST` with awk (`$1 == dir && $NF == alias`) to list the new GitHub repo
by URL. `$ANFS_USER_LIST` is now `~/.config/anfs/user.yml`: the awk matches no YAML line, so the
file is rewritten unchanged and the repo stays listed by its local path (never pulled). Fix: `A=$alias
U=$url yq '.sources[strenv(A)].url = strenv(U)'`, written through the link (not `yq -i`, which
replaces a link with a file), or a `gitsrc` helper; the commit message `user.list: ...` too, and
the comment at line 182. `packages/git/tests/onboard.bats` writes user.list.

## Log

### 2026-12-16

- state: draft → done (claude-code)
stack@b4bc278 (stack/git 0.4.2): `onboard_publish` checks `gitsrc_list_writable` on your list
before `gh repo create` (an old-format list stops it with "your repo stays local"), then re-lists
the source with `gitsrc_remove` + `gitsrc_add --top` (anfs's writers, through the link), checks
`onboard_user_repo_url` gives the new URL, and `anfs_die`s with the commands to run by hand when
not; commit message `user.yml: ...`. **Decided:** remove + add --top rather than a yq edit here:
sources.sh has no public "set a source's url" writer; the own repo is at the top already
(gitsrc_add_own), so the position holds. A `gitsrc_set_url` (or `anfs src set-url`) in core would
make it one atomic write: for core, not done here. `tests/onboard.bats` writes user.yml/system.yml,
plus a test for the unwritable list: 25/25.

Sweep of core, stack and anfs-dev for readers of `user.list`/`system.list` outside sources.sh's
fallback (tests' fixtures aside, which anfs still reads): only this and anfs-rqum read the format.
Left: stack/chorus `project/project.sh:37` watches `$ANFS_USER_LIST`/`$ANFS_SYSTEM_LIST` (the .yml
paths) for its cache, so an unconverted host's `.list` edits don't invalidate it (minor, until
hosts convert); core tests still write `.list` fixtures; stack README's `system.list` fixed here.
