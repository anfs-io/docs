---
type: item
id: anfs-bk7mp
title: "pim and hrm find their instances through wsm repo find: flagged repositories only"
kind: task
state: draft
unit_id: wsm-spaces
name: pinwheel
created_at: "2026-12-30T07:52:20+08:00"
generated: {by: claude, at: "2026-12-30T07:52:21+08:00"}
---

# pim and hrm find their instances through wsm repo find: flagged repositories only

wombat (anfs-imyze) built the helper and rewired fleet; pim and hrm still read their own way.

1. **pim** (extensions, `lib/anfs/tools/pim/deployments.sh`): its deployments are read from every
   space's repository (`wsm repo list`), so a code repository's own `deployments/` is read as the
   organisation's. Read `wsm repo find deployments --space <org>` (the union) instead, and write a
   new deployment where `wsm repo find deployments --write` says, else `--repository`.
2. **hrm** (kernel): a person's record is `people/<handle>/person.yml` in the sources; read
   `wsm repo find people` too (its default holder `.anfs` included), and write through
   `--write` (`.anfs` unless a flagged repository has `people/`).

Tests on a fake wsm, as fleet's; the READMEs.
