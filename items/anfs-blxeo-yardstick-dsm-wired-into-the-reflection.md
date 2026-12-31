---
type: item
id: anfs-blxeo
title: "yardstick: dsm wired into the reflection library"
kind: task
state: done
unit_id: docs-cleanup
name: okra
created_at: "2026-12-31T15:43:23+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-cfjg3]
needs: person
closed_at: "2027-01-01T00:28:57+08:00"
generated: {by: claude, at: "2026-12-31T15:43:24+08:00"}
---

# yardstick: dsm wired into the reflection library

## What (epic anfs-n69b3)

dsm reads and writes its records through the core reflection library (and the ui through the SDK twin): its kinds in Quire's schema, its own field definitions and parsing removed, only its behaviour verbs kept; its tests and its records unchanged on disk except where the schema says otherwise (a migration then, once). Starts when the foundation lands.

## Done

dsm's documents are Quire's document type (format 3.2): kinds, fields, lifecycles and capabilities
read through core's `lib/anfs/quire.sh`, dsm's own lists removed; validate and `doc create --from`
run Quire's rules; the commands say kind (`dsm doc list --kind`, `dsm doc create --kind`, `kind` in
`--json`); `dsm record create` writes a kind's records with Quire's type and kind (cove's finding);
`dsm migrate --to 3.2` moves a store's documents written before Quire 3, read until then with a
warning. Quire's document gains `log` and `transcript` (capability `raw`) and `created_at` required
on its dated kinds. wim, vrm, cxm, rsm, the dsm and wim ui plugins, the SDK (sdk@abcd9cd, vendored),
skills and docs updated. The live ui shows a document's kind once it is restarted (`anfs ui
restart`).

**Needs the person:** Q1 (run `dsm migrate --to 3.2 --commit` in this store; Rec: yes) and Q2 (the
word `raw`; Rec: yes), in `anfs-blxeo.qa.yml`; push kernel, extensions and sdk; `anfs ui restart`.

## Log

### 2027-01-01

- state: draft → done (claude)
- Merged: kernel 242ac0fb..2e74da39 (7 commits: Quire's document by reflection in dsm, its callers, the ui, migrate --to 3.2), extensions 1470ccf, sdk abcd9cd; dsm's bats, the touched tools' bats, the ui plugins' tests, ownership/layering/calls pass; the fix suite before the rebase: 5 new names, 3 fixed (wim quire.bats), 2 failing on main too; every store validates 0 fails. Q1, Q2 asked; push and anfs ui restart the person's.
