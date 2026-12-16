---
type: item
id: anfs-rqum
title: "anfs-dev anfs-hooks: read the sources via anfs src list --json, not the .list files"
kind: task
state: draft
unit: machines
after: [anfs-xe2c]
created: 2026-12-16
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
