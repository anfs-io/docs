---
type: item
id: anfs-9q1t
title: "anfs: a stack record's claims migration fails forever on a package no source has any more"
kind: bug
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T17:23:25+08:00"
closed_at: "2026-12-16T17:44:27+08:00"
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

## Log

### 2026-12-16

- state: ready → done (claude-code)
Fixed in core@acde068 (anfs 0.37.1, psm 0.6.0). Root cause: `_stack_migrate` ran `ppm install
--if-missing` for every claimed package still installed (`stack_actual` counts ppm's `gone` as
installed), so a package no source has (stack/op) failed "not found" every run and the record
never migrated. `stack_have_load` now keeps ppm's gone packages (`STACK_GONE_PACKAGES`); the
migration skips each with "anfs: <stack> claims <pkg>, which no source has any more: skipped" and
completes (`claims: true`). No successor mapping: no source declares one.

Pre-psm skill dirs: psm's `_link_skill` moves a plain directory of the skill's name in the shared
place or a harness folder (`~/.claude/skills/<name>`) into
`$PSM_STATE_HOME/backup/<time>/<path under ~>` when it is recognized as a copy: it has a SKILL.md
and each file is byte for byte a version of that path in the source's git history (any branch) or
as it is now; a link in it must point at the same path of the source's skill. Anything else (a
changed file, one the source never had) is left, and the in-the-way message names that file.

Tests (temp HOME): anfs stacks.bats (43, new: a gone claim skipped, migration completes, once),
psm skills.bats (31, new: an older-version copy moved to the backup then linked; a changed file or
an extra one left, saying which).
