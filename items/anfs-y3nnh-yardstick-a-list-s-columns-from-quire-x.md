---
type: item
id: anfs-y3nnh
title: "yardstick: a list's columns from Quire (x-quire-summary), one definition of a field"
kind: task
state: draft
unit_id: docs-cleanup
name: trinket
created_at: "2027-01-01T00:15:17+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-ax51s, anfs-blxeo, anfs-7p6x3]
generated: {by: claude, at: "2027-01-01T00:15:18+08:00"}
---

# yardstick: a list's columns from Quire (x-quire-summary), one definition of a field

## What (cove anfs-cfjg3 Q8 a; the epic anfs-n69b3)

One definition of a record's fields: Quire's. Today a tool's list repeats them by hand, with their types (wim's `WM_TABLE_ITEM`, `WM_TABLE_UNIT`; most likely rsm's, dsm's, cxm's and vrm's too), so a field added to or removed from Quire changes no list and nothing says so.

1. Quire declares each kind's default columns, in order: `x-quire-summary` (the CLI's table, the ui's list and the SDK show the same default).
2. A list's stored columns and their types come from Quire: `cli_cmd --table-kind <kind>` (and a kind's `--table`) with no columns is Quire's; `x-anfs-kinds` and the SDK's command schema follow from it (the SDK regenerated after a Quire change, a check failing when it is stale).
3. Computed columns (an item's progress, blocks, url, commits; a unit's open, done) are the tool's, declared as computed; `anfs tool validate` fails a tool that declares a field Quire has.
4. Applied across wim, rsm, dsm, cxm and vrm in one pass, after treasure, okra and daybreak land; cumin (anfs-clelr) reads the same.
5. Quire's schema carries no extension prefix but `x-quire-`: a quire test holds it (cove Q5, as restated).

## Log

### 2027-01-01

- Q1, Q2 done and merged (kernel 88372f4a, sdk c09096d): the SDK model reads every field from the view's row; wim unit/feature/decision and cxm record list on Quire by Quire's names (id, item_id, unit_id, title, summary_by); dsm decision list's unit is unit_id; SDK regenerated and vendored. dsm doc list and decision list not moved to Quire: superseded_by, generated, verified differ in shape (asked).
- trinket-ledger (kernel, not merged): Quire's x-quire-summary; cli_cmd --quire takes a list's columns from Quire (wim list, rsm list); anfs tool validate's quire row. wim and rsm lists' tables unchanged, --json gains Quire's fields. Stopped at the SDK: regenerated, the model's 'field the view lacks' tests fail (12); the unit/feature/decision, dsm and cxm lists' keys alias Quire's (unit, item, record): both handed back as questions.
