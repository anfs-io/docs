---
type: item
id: anfs-9q1t
title: "anfs: a stack record's claims migration fails forever on a package no source has any more"
kind: bug
state: ready
unit: config
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T17:23:25+08:00"}
---

# anfs: a stack record's claims migration fails forever on a package no source has any more

Found 2026-12-16 upgrading bp1 (anfs-jw4h) from anfs 0.2.19: install.sh exited 1 with
"rws/backplane's record is not migrated yet ... tried again next time". The record's `before:`
names stack/op (since renamed stack/1password; rws/stacks/backplane already says so), so
`stacks.sh`'s migration runs `ppm install --if-missing stack/op`, which fails "not found", every
run. Expected: a claimed package no source has any more is skipped with a warning (or mapped when
a successor is declared), and the migration completes; install.sh does not exit 1 for it.
Workaround used: edit the record's `stack/op` to `stack/1password`.
Also from the same run: psm refuses when `~/.claude/skills/<name>` is a plain directory from an
older install ("in the way"); an upgrade path could move a pre-psm copy aside with a backup.
