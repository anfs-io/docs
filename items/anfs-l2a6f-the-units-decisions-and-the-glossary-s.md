---
type: item
id: anfs-l2a6f
title: "The units' decisions and the glossary's items read through wim, by dsm's declared route"
kind: task
state: ready
unit_id: dsm
blocked_by_ids: [anfs-1vgw0]
name: island
created_at: "2026-12-28T19:14:07+08:00"
generated: {by: claude-code, at: "2026-12-28T19:13:58+08:00"}
---

# The units' decisions and the glossary's items read through wim, by dsm's declared route

The second of sagebrush's three (padlock, anfs-60e8g, Q12), a follow-up of
[pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md): after bangle
(anfs-1vgw0), between [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s
phase 1 and phase 2.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

dsm stops reading wim's fields for its documents' commands; it asks wim, by the route optic
builds (padlock Q1 b: dsm reaches a kind's tool by its declaration, as core's git hook runner
does, declared in wim's `meta:`; anfs-akuyt's spec).

- **The units' decisions** (`format/docs.sh:381-391`): read from wim (`wim decision list`), never
  parsed by dsm.
- **The glossary's items** (`format/glossary.sh:200-211`, the vocabulary check choosing items by
  state): the items and their states from wim's commands.
- Each line leaves resin's (anfs-tzel4) allow-list in the same commit.
- The ADRs' statuses and numbering in `docs.sh` are not in padlock Q12's split: they stay dsm's
  until a decisions tool exists (pasture section 7's rounds).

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

## Log

### 2026-12-28

- Filed from padlock (anfs-60e8g) Q12: sagebrush (anfs-89xei) split in three; this is the second, the units' decisions and the glossary's items through wim by Q1's route. After bangle; the standard paragraph (Q12, Q16, Q17).
