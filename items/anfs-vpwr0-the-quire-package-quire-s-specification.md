---
type: item
id: anfs-vpwr0
title: "The quire package: Quire's specification, JSON Schema and standard document types"
kind: plan
state: ready
unit: dsm
after: [anfs-0zvi6, anfs-3bcqh, anfs-5q0ek]
alias: [hearth]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:19:27+08:00"}
---

# The quire package: Quire's specification, JSON Schema and standard document types

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the
first of the Quire chain after pigeon, pug and weasel.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

The quire package: Quire written down, the brand of anfs's standard document types (pasture Q1,
Q20), apart from the tool that serves it and the store engine that keeps it.

- **The package** (Q3; padlock Q7): `quire`, its own, at `packages/quire` in kernel, layer
  `agents`, with no dependencies. wim depends on it (and on dsm); dsm never does; the stack ships
  both quire and wim.
- **Items only** (padlock Q6 a): Quire's first version covers items, FORMAT.md 2.3-2.5, which
  become its encoding (trowel Q4). The questions (FORMAT 2.10, dsm's kind), references
  (`format/refs.sh`) and attachments (`dsm doc create --attach`) stay dsm's until a later round,
  once optic's route (padlock Q1 b) says how dsm reaches a document type's tool.
- **What it holds** (Q3, Q5): the specification, the JSON Schema (the one source) and the standard
  document types for items: the item's fields (their names, types, which are required, their valid
  values), its item kinds, its workflow states each with its category (Q7), and the default tag
  vocabulary. Its starting text is river's definition (pasture section 1), but an id's grammar,
  which is the store engine's (padlock Q3): Quire says only that an id is unique in its document
  store, stable and never reused.
- **Its scope** (Q2): every family's document types, items first; the other families' (reports,
  releases, decisions and the rest) come with their tools, one round at a time.
- **Rules are data** (Q4 a): quire holds data and its specification, no library; the computed
  rules (a cycle in `after:`, blocked, depth, progress) stay in wim, the code that reads quire for
  items; a quire library only when a second Quire tool needs it.
- **One read command** (padlock Q7): quire ships one command that gives its schema and standard
  types as JSON (a command is not a library, so Q4 a holds; its name by the REST grammar,
  anfs-gptfs). wim and the sdk's generator read quire through it, never its files: a package loads
  no library but its own and core's (kernel AGENTS.md), and `tests/calls.sh` fails on another
  package's library directory. The ui reads Quire only through wim's commands (pasture Q10, Q14),
  never the schema itself.
- **Where today's meaning moves from** (pasture section 1): wim's `WM_KINDS` and `WM_STATES`
  (`wim.sh`), the kinds' declarations in wim's `package.yml`, and the sdk's schema
  (`sdk/schema/anfs.openrpc.json`'s `wim.item.show`) read quire's, through its command, instead of
  holding their own.

**Plan, undo and timings** (padlock, anfs-60e8g, Q12, Q16, Q17). Before any code, its agent
writes this item's Plan (the steps, the bats files by name, done-when) and logs it. Its undo: a
`git revert` of its merge on kernel main, and a revert of any document-store commit it made; after
its merge, before the next job starts, a smoke on a scratch clone of the document store (`wim
create`, `wim update`, `wim log create`, `wim validate`, `dsm validate`, the front matter of twenty
items diffed before and after). Its timings: the bench sets (`packages/wim/bench/run`,
`packages/dsm/bench/run`, best of 3) and the live set on a pinned docs commit (`wim validate`, `dsm
validate`, `wim graph show --json`, `wim show`, `dsm show`, `wim list`, `dsm search`, `dsm store
show --json`, agm's prompt hook; the writes `wim create`, `wim update`, `wim log create`; the
pre-commit `wim item validate --staged`), on main first and then the branch's under `ANFS_JOB`,
and the ui's item pages cold and warm; the before and after in its log and its merge. A regression
over 25% on a live read stops that merge for the person.

## Plan

1. The package and its manifest at `packages/quire` (layer `agents`), `ppm validate` clean; wim's
   `depends:` gains it.
2. The specification and the JSON Schema from river's definition, field by field, items only;
   FORMAT.md 2.3-2.5 pointing at it as their source.
3. The standard document types as data: kinds, states with categories, the tag vocabulary.
4. Its one read command (the schema and the standard types as JSON), with bats.
5. wim reading them through that command (its kinds, states and lint), its tests unchanged in what
   they assert; the sdk's generator reading the same command for `wim.item.show`'s schema.

## Log

### 2026-12-28

- padlock (anfs-60e8g) applied: items only (Q6 a: the questions, references and attachments stay dsm's); one read command, `packages/quire` in kernel, wim and the sdk's generator through it, the ui only through wim (Q7); its undo and smoke (Q16) and timings (Q17) in the standard paragraph; the Plan gains the command's step; the Quire chain line.
