---
type: item
id: anfs-mky5c
title: "Doc drift: four docs name commands or keys that don't exist (quire, dsm, wsm, pmm)"
kind: bug
state: done
unit_id: docs-cleanup
name: metro
created_at: "2026-12-30T15:34:29+08:00"
closed_at: "2026-12-30T18:03:07+08:00"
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

## Log

### 2026-12-30

- state: draft → done (claude)
- Fixed the four against each command's help; dsm's was no drift (its -h flag list omits --type)
  Fixed against each command's help (kernel 53f31c60):
  1. quire: `quire show <type>` everywhere a person reads it (quire's README, QUIRE.md, data headers, its help's example and next hint; wim's and rsm's READMEs, help and package.yml; core AGENTS.md; detail.sh), and wim's and rsm's own calls and their test stubs (the long form still parses). Left: dsm's FORMAT.md:179 (dsm is sagebrush-q5's now) and the sdk's generated descriptions (they follow at its next generate).
  2. dsm: no drift. `dsm list --type` exists (works, and `dsm list --help` describes it); only `-h`'s flag list omits it (`--type` is no `--opt` in dsm's `record list`): dsm's to add, not done here.
  3. wsm README and core AGENTS.md: anfsd's `routes` (was `rules`), agm's `routes` named beside it; migrate's line says `rules` moves in as `routes`. Seen, not changed: wsm's migrate text step maps a leftover `dispatch:` to `anfsd.rules` (bin/wsm, `blk=anfsd new=rules`), likely meant `routes`.
  4. pmm help resource: `pmm apply` (was `pmm provision`).
  Tests: quire type.bats, wim quire.bats, rsm run.bats and rsm.bats pass; ownership, layering, calls 0; anfs tool validate fails as on main.
