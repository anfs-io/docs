---
type: item
id: anfs-mky5c
title: "Doc drift: four docs name commands or keys that don't exist (quire, dsm, wsm, pmm)"
kind: bug
state: draft
unit_id: docs-cleanup
name: metro
created_at: "2026-12-30T15:34:29+08:00"
generated: {by: claude, at: "2026-12-30T15:34:29+08:00"}
---

# Doc drift: four docs name commands or keys that don't exist (quire, dsm, wsm, pmm)

## Why

Found by mountain's agent (anfs-fk39q, 2026-12-30) while writing skills: docs that name commands or keys that do not exist.

1. READMEs say `quire type show`; the command is `quire show report`.
2. Docs name `dsm list --type`, which does not exist.
3. wsm's README says anfsd `rules`; the schema uses `routes`.
4. `pmm help resource` names a `pmm provision` that `pmm -h` does not list.

Each fixed in its README or help text, the command's real name checked against `<tool> -h`.
