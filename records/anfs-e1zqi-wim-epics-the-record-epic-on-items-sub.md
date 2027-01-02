---
type: item
id: anfs-e1zqi
title: "wim epics: the record, epic_id on items, child epics, their order, derived progress, the commands"
kind: plan
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-6blnc]
needs: person
name: crag
created_at: "2026-12-27T13:56:36+08:00"
generated: {by: claude-code, at: "2026-12-27T13:56:29+08:00"}
---

# wim epics: the record, epic_id on items, child epics, their order, derived progress, the commands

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
- **`epic_id` on items**: one field naming one epic or child epic, at most one; `[lint: ref]`;
  `wim update <id> epic_id=<name>`; `wim list --epic <name>`.
- **Child epics**: an epic with `parent_id: <epic>`; a cycle an error.
- **Order between epics**: `blocked_by_ids` as items have, the person's ordering (shale,
  anfs-n1et1); what of a later epic's work may start early stays its items' own `blocked_by_ids`.
- **Declared in Quire** (seaside, anfs-2ie2u, section 7 and its Decided lines of 2026-12-29): the
  reference fields with `x-quire-association`, in hearth's schema (anfs-vpwr0): an item's
  `epic_id` `{class_name: epic, inverse_of: items}`, an epic's `parent_id` `{class_name: epic,
  name: parent, inverse_of: children}` and its `blocked_by_ids` `{class_name: epic, name:
  blocked_by, inverse_of: blocks}`; the macros from the fields' shapes. The models built from the
  schema at load then give `item.epic`, `epic.items`, `epic.parent`, `epic.children`; an epic's
  items through its child epics is the through form, seaside's Step B. A model needs a list and a
  show, so Q6's `wim epic show` serves it (and Q1 a's record kind its own schema).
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
   in `epic_id`; (b) a kind the store adds to items (Q29's store-defined values), items naming it
   in `parent_id`. An epic has no lifecycle of its own (done is derived) and is named by a word, as a
   unit is, so it is a unit's sibling, not an item. Rec: a.
2. `epic_id` on an item names the narrowest it is in (a child epic, when the epic has them), one
   value; the parent's progress counts it. Rec: yes.
3. A child epic is the same record with `parent_id: <epic>`, its depth not limited by the format, a
   cycle an error. Rec: yes.
4. Epics are ordered by `blocked_by_ids` on the epic, the graph and its checks as items have
   (blocked, the ready queue, cycles); an epic's `blocked_by_ids` orders the roadmap and never
   blocks its items, whose own `blocked_by_ids` does. Rec: yes.
5. An epic's `state` is intent only (`idea`, `active`, `paused`, `dropped`, as a unit's); done is
   derived from its items and child epics by state category, never written. Rec: yes.
6. The commands `wim epic create|list|show|update|remove` (`update` its fields: title, outcome,
   state, `parent_id=`, `blocked_by_ids=`), RPC `wim.epic.*`, `wim list --epic`; built and tested before the
   ui. Rec: yes.
7. The ui is shale's (anfs-n1et1), after this one: the epics in order, each with its progress and
   child epics, the roadmap's page in place of `ROADMAP*.md` and `DELIVERABLE.md`. Rec: yes.
8. DELIVERABLE's M1-M8 become epics with `wim epic create`, their open items given `epic_id` by
   `wim update` from a mapping you review first, and the four "Milestone:" plans (anfs-rdnl3,
   anfs-djez2, anfs-c5s5e, anfs-uay60) likewise, their items given `epic_id`; the units'
   `milestones:` field removed from the format and the units (done since: FORMAT 3 dropped it,
   acorn); DELIVERABLE.md retired, no
   compatibility. Rec: yes.

When these are answered and the items round has settled the storage, the work is filed as child
items: the record and its lint (FORMAT.md), the commands, the migration, then shale.

**Decided:** (the person, 2026-12-30) Q1, reversing its Rec (a): an epic is an item kind, `kind: epic` in Quire's `item.yml` beside plan, bug, idea and task; in `items/` with OKF front matter (`type: item`, `kind: epic`), an id and a name; its own rules per kind in the item schema (no unit: it crosses units; state as intent, done derived: Q5); items point at it with `epic_id`. Why: an epic moves through the work's workflow (the graph, blocking, waiting on you, stats); documents have none. The rule for Quire: a new sort of record is an item kind when it moves through the workflow, a document type when it doesn't; neither costs code (Q10).

**Decided:** (the person, 2026-12-30) Q2 a, with Q3 folded in: `parent_id` always points at an item of the same kind (a child epic, a subtask, a sub-plan), the Rails self-reference; belonging to another kind is an association named for it (`<kind>_id`), declared per kind in the item schema: plan, bug, idea and task may have `epic_id`. `epic_id` names the narrowest epic; progress rolls up through the epics' `parent_id`; a subtask inherits its parent's epic; cycles refused. Weighed against Jira's and Azure DevOps's one parent across kinds (b). The rule for Quire: `parent_id` for the same kind, `<kind>_id` for another, each declared.

**Decided:** (the person, 2026-12-30) Q10, revised from "the standard verbs generated per type": wim has one fixed set of verbs (create, show, list, update, validate, log) for every type, by reflection (Rails' columns_hash and reflect_on_all_associations): the type taken from the record (ids are unique in a store), `--type` only where there is no record yet; fields, allowed values, required fields and references (`<x>_id` checked against its target's type; has-many found through the foreign key) read from the type's schema at run time, for help, completion and validation. Behaviour is declared as capabilities (workflow, log, rollup), never keyed by a type's name: wim's code knows "workflow", never "item", "component" or "epic". The per-type commands (unit, feature, decision, promote, verify) go, no aliases. The ui and the SDK use the same reflection (one list, show and form for any type). So a new type, or a rename, costs a schema, a migration and labels, never commands.

**Decided:** (the person, 2026-12-30) Q4: epics are ordered by their own `blocked_by_ids`, no rank field; the person's rule: the same field across the types ("if that's what we're doing, we should keep doing it"), so the graph, ready now and the board work for epics unchanged.

**Decided:** (the person, 2026-12-31) Q13 a: OKF compliance kept: `type:` is the document type, as OKF names it; the sort of record inside it is `kind:` (STI's role, inside the type). An epic's own record has only `id`; `epic_id` is on the items that belong to it (`belongs_to :epic`), Rails' naming across the board. Also confirmed: Quire ships the schema (the types, every field, kinds, states, capabilities); a store's `quire.yml` configures what Quire offers (which kinds, its state names, tags, an offered field made required, values narrowed), never adds a field, kind or association; cnfs's required epic (Q9) is such configuration. Component is the decided word for unit (anfs-ootps, its rename deferred).

**Decided:** (the person, 2026-12-31) Q14, "100% yes": two document types, `type: item` (the workflow) and `type: document` (none); every sort is a `kind:` inside one: item kinds task, bug, plan, idea, epic; document kinds component, feature, report, glossary, adr, note. A kind may carry a lifecycle `status` field with declared values (an ADR proposed to accepted, a component active to retired); the workflow (states with their categories, blocking, the queue, done) is the item type's alone. Each kind's fields are declared in Quire's schema; reflection works over (type, kind). Reverses report as a type of its own and unit as a type.

**Decided:** (the person, 2026-12-31) Q12, "100% yes": the extensible store is a plan of its own: Quire's schema with the two types and every kind (Q14), wim's one set of verbs by reflection with capabilities (Q10), a store's `quire.yml` declaring over the schema (what it declares, and its name, in Rails' nomenclature: Q15). crag becomes the epics on top (the epic kind, `epic_id`, the rollup). The first slice, today, for cnfs: the epic kind and `epic_id` in Quire's schema, `quire.yml`'s presence validation, cnfs's store requiring `epic_id` on open items, `wim list --epic_id` and `wim update <id> epic_id=` through the item verbs; reflection and the document kinds after Friday.

**Decided:** (the person, 2026-12-31) Q15: a store's `quire.yml` is its **model** over Quire's **schema** (Rails: db/schema.rb and the model's declarations). It declares, in Rails' words, `kinds` (the STI kinds in use), `enums` (a field's named values, each mapped: states to their categories), `defaults`, and `validates` (presence, inclusion, format, length, with `if:`/`unless:` by category); never a field, a kind or an association (no migrations). `Anfs::Model` and wim apply it. cnfs's rule: `item: {validates: {epic_id: {presence: true, if: open}}}`. Schema and model go into the glossary.

**Decided:** (the person, 2026-12-31) Q5: an epic uses the item workflow's states, no new ones; the person sets intent (draft, ready, dropped); done is derived, never set by hand: an epic is done when every item and child epic under it is done or dropped, its progress (n/m) shown from them; declared as the `rollup` capability on the epic kind (Q10), not coded for epics. Q6 is settled by Q10 (no `wim epic` commands: `wim list --type epic`, `--epic_id`) and Q9 by Q12 and Q15 (cnfs's model: `epic_id: {presence: true, if: open}`).

**Decided:** (the person, 2026-12-31) Q7: the epics' ui is shale's (anfs-n1et1), after yardstick's first slice: the epics in order with their progress, an epic's page with its items by state, an item's page naming its epic, the board filtered by epic; by reflection (Q10) the generic list and show pages over kind epic, with the rollup's progress bar, never pages of their own.

## Log

### 2026-12-31

- Q2, Q5 and Q10's update built (kernel db60e964, sdk 671c946; ui vendored 68f28e74): a subtask with no epic_id is in its parent's epic, derived (Quire's x-quire-inherit: parent_id on epic_id): wim show says it (from its parent), wim list --epic_id matches it (effective_epic_id), a store's validates presence counts it, an own epic other than its parent's a warning. An epic's rollup is Quire's capability (item.yml capabilities.rollup, kinds [epic], under [epic_id, parent_id]): PROGRESS n/m in show and list --kind epic, done derived when all under it are done or dropped (none: not done), state=done refused, a hand-written done a warning. wim update takes kind= (the new kind's rules by reflection; promote by the same rule) and title= (the file renamed by the place rule in the same commit; dsm record update's moved_from). Anfs::Model: inherited_value, rollup, derived_state.
- Epics are in (yardstick step 1, kernel 25cd0b5c): kind epic, epic_id on plan/bug/idea/task (wim update <id> epic_id=<epic>, wim list --epic_id <epic>, wim show), parent_id for child epics and subtasks (never a cycle, never across kinds). Requiring an epic is a store's quire.yml: item: {validates: {epic_id: {presence: true, if: open}}}.

### 2026-12-30

- Q11 (unit renamed component, with display labels) deferred by the person (2026-12-30): its own item anfs-ootps, tagged deferred; the value now is reflection (Q10).

### 2026-12-29

- Amended to seaside (anfs-2ie2u, section 7 and its Decided lines of 2026-12-29): epic_id, an epic's parent_id and blocked_by_ids declared in hearth's schema with x-quire-association (class_name epic; inverse_of items, children, blocks), macros from the shapes, the models built at load giving item.epic, epic.items, epic.parent, epic.children, the through form Step B's, wim epic show the model's show; the old words renamed in the spec, the questions and the title (epic: to epic_id, parent: to parent_id, after: to blocked_by_ids); Q8 notes FORMAT 3 already dropped milestones:.
