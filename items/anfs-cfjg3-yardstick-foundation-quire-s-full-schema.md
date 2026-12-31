---
type: item
id: anfs-cfjg3
title: "yardstick foundation: Quire's full schema, one core reflection library, its SDK twin, wim on it"
kind: task
state: done
unit_id: docs-cleanup
name: cove
created_at: "2026-12-31T15:43:05+08:00"
epic_id: anfs-n69b3
closed_at: "2026-12-31T19:56:43+08:00"
needs: person
generated: {by: claude, at: "2026-12-31T15:43:05+08:00"}
---

# yardstick foundation: Quire's full schema, one core reflection library, its SDK twin, wim on it

## What (yardstick steps 2-3; epic anfs-n69b3)

1. Quire's schema: `type: item|document`; every kind declared (item: task, bug, plan, idea, epic; document: component, feature, report, glossary, adr, note, and the kinds rsm, dsm, vrm and cxm keep: releases, context records); a kind's lifecycle `status`; capabilities (workflow, log, rollup, generated) declared per kind, never keyed by type name; associations (`parent_id` same kind, `<kind>_id`, `blocked_by_ids`). A store's quire.yml stays its model (kinds, enums, defaults, validates), never extending.
2. One reflection library in core (lib/anfs, sourced by every tool): fields, values, required, references and capabilities of (type, kind) at run time; the generic verbs (create, show, list, update, validate, log) built on it; a tool registers only its behaviour verbs.
3. Its SDK twin: `Anfs::Model` reading the same schema at load (no regeneration step for data).
4. Proven on wim: its verbs by reflection; the per-type commands (unit, feature, decision, promote, verify) folded into the verbs or the kinds' capabilities; the type from the record, `--type` only when there is none.

**Needs the person:** answer Q1-Q7 (round 1: what is wim's, part kinds, a unit's lifecycle
field, where Quire's data lives, the new words, data-only library; round 2: this store's `wim
migrate`). Rec: yes to each, Q3 later, Q4 a. The words of Q5 go to the developers' glossary
once settled (domain-modeling).

- Decided (the person, 2027-01-01): Q8 (asked in conversation: where a list's default columns are chosen) a: Quire declares each kind's default columns (`x-quire-summary`); a list's stored columns and types come from Quire, computed columns are the tool's. The work is its own item in the epic.

## Log

### 2026-12-31

- state: draft → done (claude)
- Landed: Quire 3, core's reflection library (lib/anfs/quire.sh), the SDK's models on it, wim on it with its per-type commands folded; merged, not pushed
  Landed (kernel main 0bdcc8c9..60e3f71e, sdk main 2f8bb2d..59eeca1, extensions 3d83c80; not pushed):

  1. Quire 3 (kernel d70a86f4, d5275964): two types, item (workflow) and document (kinds with
     lifecycles; capabilities index, part, sections, workflow, log, generated, attached, frozen, per
     kind). A unit is `type: document, kind: unit`; feature and decision are its part kinds. A
     unit's items are the inverse of item.unit_id (item_ids is every document kind's but unit's).
  2. The reflection library, core's `lib/anfs/quire.sh` (b510c3e0, 8bc6f588, 60e3f71e): a tool
     calls `anfs_quire_load <type>`, then `anfs_quire_kinds|fields|required|attr|refs|values|
     lifecycle|capable|capability|capability_json|generated_by` for (type, kind), `anfs_quire_check`
     and `anfs_quire_assign` for a write (77 for an agent on a person's field), and
     `anfs_quire_record_rules "<types>" <front matter JSON>` for validate. `cli_cmd --table-kind
     <kind>=<columns>` with `cli_table_as <kind>` gives a list several kinds' rows (e1de8038), and
     the schema says each kind's keys (`x-anfs-kinds`). core/tests/quire.bats proves a made-up type
     (gadget) needs no code.
  3. The SDK twin (sdk 6809f85, f70e276, 58cc6d7, 59eeca1): the registry reads wim.type.show for
     the item and the document types and builds Unit from the document type's kind unit (the
     generated Unit and other_kinds gone); each kind's view fields from x-anfs-kinds; the generator
     emits `ListResult.kinds`. Vendored into the ui (bc0df011, 58d03e9c).
  4. wim on it (e15160c7, d1d50784): fields, values and checks by reflection; `unit list`,
     `feature list`, `decision list` are `wim list --kind unit|feature|decision`; `unit show` is
     `wim show`; `unit render` is `wim render`; `item-type show` is `wim type show [item|document]`;
     `promote` is `wim update <id> kind=plan` and `wim create --from <unit>#<slug>`; `verify` is
     `wim update <id> verified=...` (the person's). No aliases. `wim migrate [-n]` moves a store's
     units to Quire 3 once; `wim validate` warns on one not moved. Callers updated: dsm, rsm, the
     wim, dsm and rsm ui plugins, the skills (kernel, extensions), docs.

  Tests: wim's bats (all 16 files), quire's, core quire.bats and table.bats, dsm store-records,
  views, rows, asks, meaning, docs, rsm facts: pass. SDK model rake 164 runs and RuboCop clean; the
  Ruby SDK's tests 106 runs pass (bundle exec fails there: the lock's gems are not installed for
  ruby 4.1, run with plain ruby). ui plugins: rsm 9, dsm 48 pass; wim 152 runs, 1 failure that fails
  on main too (dimple Q1's "no id header"). The ui's own rake: 4 fail, the same 4 on main. The
  kernel fix suite (`--changed main`: cli.sh and .calls-allow make it every file, 238 run): 37 files
  fail in the job's environment, every test by name failing on main too, or (wsm scope, list,
  active, repo-move; tool's kinds timeout, iso's tab budget, vrm perf) passing as main does when
  run outside the job's variables (ANFS_SPACE makes the directory-scoped lists differ). The
  ratchets (ownership, layering, calls, store-side) pass. `wim validate` on this store: 0 fails
  after 60e3f71e (a unit's generated map, as the index keeps it, was checked as an assignment).

  `anfs ui restart` done (the brief's); its pages answer.

  Open: Q1-Q6 (round 1) and Q7 (this store's migrate). dsm's `record create --type units` still
  writes `type: unit` and refuses `--from` with type document (okra's). runtime's views_test.go
  comment names `wim unit list`. dsmd serves the views from its own start: the units' rows gain
  `kind` once it restarts (the person's).
