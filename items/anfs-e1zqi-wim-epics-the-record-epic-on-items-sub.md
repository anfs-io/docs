---
type: item
id: anfs-e1zqi
title: "wim epics: the record, epic: on items, sub-epics, their order, derived progress, the commands"
kind: plan
state: draft
unit_id: dsm
blocked_by_ids: [anfs-s38n0]
needs: person
name: crag
created_at: "2026-12-27T13:56:36+08:00"
generated: {by: claude-code, at: "2026-12-27T13:56:29+08:00"}
---

# wim epics: the record, epic: on items, child epics, their order, derived progress, the commands

The epic as a record the store knows, the second axis venture (anfs-pfjaa) Q30 decided: a
**unit** is a part of the project (long-lived, its decisions and feature catalog), an **epic** an
outcome that crosses units, ordered against other epics, done when its items are (derived); an
item has one unit and at most one epic; an epic's groups are **child epics**. The words are in the
glossaries and FORMAT.md 2.2 states the two axes; nothing of the record is built.

**Waiting on:** the items round of pasture (anfs-s38n0) (its section 7, venture's moved there): how an epic is
stored is one of its open choices (an item kind the document store adds, or a record kind of its
own), and it waits on pasture Q7 (tools bind to a state's category, venture's Q29) and its
workflow spike (job venture-workflow, kernel 0e57b93e, never merged).

## What it covers

- **The record**: what an epic is on disk, its fields (a title, a one-sentence outcome, `state` as
  intent only, as a unit's), its body (what done means, checkable).
- **`epic:` on items**: one field naming one epic or child epic, at most one; `[lint: ref]`;
  `wim update <id> epic=<name>`; `wim list --epic <name>`.
- **Child epics**: an epic with `parent: <epic>`; a cycle an error.
- **Order between epics**: `after:` as items have, the person's ordering (shale, anfs-n1et1);
  what of a later epic's work may start early stays its items' own `after:`.
- **Derived progress**: an epic is done when every item in it and in its child epics is done or
  dropped, read by Q29's categories, never written; counts by state on its show.
- **The commands**: `wim epic create|list|show|update|remove`, one noun (cowbell, anfs-gptfs,
  Q28), their RPC methods `wim.epic.<verb>`, `wim show <epic>` as for a unit.
- **The ui** (shale): the epics in order with their progress and child epics, an Epic facet on the
  items list; the commands first, the ui plugin on top through RPC.
- **DELIVERABLE's milestones migrated**: M1-M8 become epics, each `Done when` its body, the
  person's `Status` dropped for the derived one; the units' `milestones:` field goes (an item, not
  a unit, serves an epic); DELIVERABLE.md retired. The four plans titled "Milestone:" (anfs-rdnl3,
  anfs-djez2, anfs-c5s5e, anfs-uay60) become epics too, the open items and units that name them
  "the milestone" reworded (`dsm validate`'s vocabulary rows list them).

## Questions

**Needs the person:**

1. The storage: (a) a record kind of its own, `epics/<name>.md` beside `units/`, items naming it
   in `epic:`; (b) a kind the store adds to items (Q29's store-defined values), items naming it in
   `parent:`. An epic has no lifecycle of its own (done is derived) and is named by a word, as a
   unit is, so it is a unit's sibling, not an item. Rec: a.
2. `epic:` on an item names the narrowest it is in (a child epic, when the epic has them), one
   value; the parent's progress counts it. Rec: yes.
3. A child epic is the same record with `parent: <epic>`, its depth not limited by the format, a
   cycle an error. Rec: yes.
4. Epics are ordered by `after:` on the epic, the graph and its checks as items have (blocked,
   the ready queue, cycles); an epic's `after:` orders the roadmap and never blocks its items,
   whose own `after:` does. Rec: yes.
5. An epic's `state` is intent only (`idea`, `active`, `paused`, `dropped`, as a unit's); done is
   derived from its items and child epics by state category, never written. Rec: yes.
6. The commands `wim epic create|list|show|update|remove` (`update` its fields: title, outcome,
   state, `parent=`, `after=`), RPC `wim.epic.*`, `wim list --epic`; built and tested before the
   ui. Rec: yes.
7. The ui is shale's (anfs-n1et1), after this one: the epics in order, each with its progress and
   child epics, the roadmap's page in place of `ROADMAP*.md` and `DELIVERABLE.md`. Rec: yes.
8. DELIVERABLE's M1-M8 become epics with `wim epic create`, their open items given `epic:` by
   `wim update` from a mapping you review first, and the four "Milestone:" plans (anfs-rdnl3,
   anfs-djez2, anfs-c5s5e, anfs-uay60) likewise, their items given `epic:`; the units'
   `milestones:` field removed from the format and the units; DELIVERABLE.md retired, no
   compatibility. Rec: yes.

When these are answered and the items round has settled the storage, the work is filed as child
items: the record and its lint (FORMAT.md), the commands, the migration, then shale.
