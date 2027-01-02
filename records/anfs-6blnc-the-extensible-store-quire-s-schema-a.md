---
type: item
id: anfs-6blnc
title: "The extensible store: Quire's schema, a store's model, wim's verbs by reflection"
kind: plan
state: draft
unit_id: 1y234rcrkc
name: yardstick
created_at: "2026-12-31T06:19:16+08:00"
generated: {by: claude, at: "2026-12-31T06:19:16+08:00"}
---

# The extensible store: Quire's schema, a store's model, wim's verbs by reflection

## Why

crag (anfs-e1zqi) Q12, the person (2026-12-31): the store is extensible by declaration, never by code. Decided on crag: Q10 (one set of verbs by reflection, behaviour as capabilities), Q13 (`type:` OKF's document type), Q14 (two types, item and document, every sort a kind), Q15 (a store's `quire.yml` is its model over Quire's schema: kinds, enums, defaults, validates with if/unless; never a field, kind or association). Read crag's Decided lines first.

## What

1. **The first slice, today, for cnfs** (crag Q12): the epic kind and `epic_id` (with `parent_id` same-kind, Q2) in Quire's item schema; `quire.yml`'s `validates` (presence with `if:` by category to begin, inclusion, format, length) applied by wim and `Anfs::Model`; `wim list --epic_id` and `wim update <id> epic_id=` through the item verbs. cnfs writes its own `quire.yml`.
2. Quire's schema: `type: item|document`, every kind declared (item: task, bug, plan, idea, epic; document: component, feature, report, glossary, adr, note), a kind's lifecycle `status`.
3. wim's verbs by reflection over (type, kind): fields, values, required and references from the schema at run time; capabilities (workflow, log, rollup); the per-type commands go.
4. The ui and the SDK by the same reflection.
5. The glossary round: Quire, schema, model, document type, kind, workflow, status, capability, reflection, component, epic.

Steps 2-5 after Friday. The rename unit to component is anfs-ootps (deferred).

**Decided:** (the person, 2026-12-31) Q1, required for every tool, "so everybody does it exactly the same way": every tool that keeps records in a store (wim, rsm, dsm, vrm, cxm) declares its kinds in Quire's schema and the store's model applies to all; records are read and written through one reflection library (core for the CLI, the SDK for the ui); wim's generic verbs serve `type: item`, dsm's serve `type: document`; the specialist tools keep only their behaviour's verbs (rsm generates, vrm cuts, cxm gathers); a kind its tool writes carries the `generated` capability (the generic update refuses it, naming the tool). Reverses dsm's package.yml kinds as the definition.

**Decided:** (the person, 2026-12-31) Q2: steps 2-5 built now for 0.53.0, as an epic: the schema; one reflection library (core for the CLI, the SDK for the ui) that every tool is wired into for its data, never its own copy (the person: "the tool just needs to be wired into that; its actions are different, but that's not the schema"); wim; rsm, dsm, vrm and cxm in parallel once the library lands; the ui; the glossary round back to the person.

## Log

### 2026-12-31

- Steps 2-3 landed (cove, anfs-cfjg3): Quire 3, core's reflection library, the SDK's models on it, wim on it; the four tools' items unblocked
  Steps 2-3 landed through cove (anfs-cfjg3; kernel 60e3f71e, sdk 59eeca1): Quire 3 (item and
  document types, kinds with lifecycles and capabilities), core's `lib/anfs/quire.sh` (what a tool
  calls: `anfs_quire_load`, then a (type, kind)'s fields, values, required, refs, capabilities, and
  `anfs_quire_check|assign|record_rules`), `cli_cmd --table-kind` for a list of several kinds'
  rows, the SDK's models built from both types, and wim on it with its per-type commands folded
  (no aliases; `wim migrate` moves a store's units). The four tools' items are unblocked: daybreak
  (cxm), treasure (rsm), okra (dsm: also its `record create --type units` still writes type: unit),
  garden (vrm), and cumin (the ui's record pages). Each now needs: its kinds' fields and
  capabilities in Quire's document type where not yet there (report, release, context are
  declared), its reads and writes through the library (anfs_quire_check before a write,
  anfs_quire_record_rules in validate), its list's kinds by --table-kind where it lists several,
  and its callers. Cove's Q1-Q7 wait on the person.
- Step 1 done (job yardstick-slice, kernel 25cd0b5c 3d11df08, sdk 2f2bbc0; merged, not pushed): Quire's item gains kind epic, epic_id (x-quire-association kind: epic; x-quire-kinds) and parent_id (same_kind, cycles refused); a store's quire.yml item.validates (presence, inclusion, format, length; if/unless a category; only Quire's fields, else refused naming it), applied by wim create/update (1, naming the field) and wim validate (validates rows), and by Anfs::Model as Rails validations; wim list --epic_id, show's items/children and Epic; FORMAT.md and QUIRE.md; SDK regenerated, ui re-vendored and restarted. Not built: a subtask taking its parent's epic, an epic's progress derived from its items.
