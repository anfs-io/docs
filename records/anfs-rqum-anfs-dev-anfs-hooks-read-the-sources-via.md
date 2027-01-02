---
type: item
id: anfs-rqum
title: "anfs-dev anfs-hooks: read the sources via anfs src list --json, not the .list files"
kind: task
state: done
unit_id: vyc5p2ov6a
blocked_by_ids: [anfs-xe2c]
created_at: "2026-12-16T16:14:48+08:00"
closed_at: "2026-12-16T17:41:26+08:00"
generated: {by: claude-code, at: "2026-12-16T16:14:17+08:00"}
---

# anfs-dev anfs-hooks: read the sources via anfs src list --json, not the .list files

Found landing anfs-xe2c (core@0dd745a). `anfs-dev/packages/dev/home/.local/bin/anfs-hooks`
(`_hooks_target_repos`, `_hooks_aliases_in`) reads `$ANFS_SYSTEM_LIST` and `$ANFS_USER_LIST` as
"<url> <alias>" lines; those are now `system.yml` and `user.yml` (YAML). Read them through anfs
instead (`anfs src list --json`: `.source`, `.list` user/system), so the format is anfs's alone;
`install.sh`'s comment, the `--all` help ("Your user.list repos") and `tests/hooks.bats`,
`tests/helper.bash`, `tests/roundtrip` (which write user.list) with it. The old .list is still
read by anfs until a host converts, so nothing breaks before then.

## Log

### 2026-12-16

- state: draft → done (claude-code)
anfs-dev@b9ed63d (anfs-dev/dev 0.1.25): `anfs-hooks` sources `lib/anfs/sources.sh` and reads the
lists with `gitsrc_user_list_read`/`gitsrc_system_list_read` + `gitsrc_read_list` (in process,
rather than `anfs src list --json`, which computes every source's git state), so the old `.list` is
still read until a host converts. **Decided:** an inactive source (`active: false`; a source both
lists name is as active as your list says) is wired only when named; `uninstall --all` takes the
hooks out of every one, since one may have been wired while active. Help, `install.sh`, AGENTS.md
and `tests/helper.bash`, `hooks.bats`, `roundtrip` write YAML; new tests for inactive sources and the
old `.list`. hooks.bats 22/22, work.bats 24/24.
