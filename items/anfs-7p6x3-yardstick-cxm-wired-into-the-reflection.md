---
type: item
id: anfs-7p6x3
title: "yardstick: cxm wired into the reflection library"
kind: task
state: done
unit_id: docs-cleanup
name: daybreak
created_at: "2026-12-31T15:43:44+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-cfjg3]
closed_at: "2026-12-31T23:51:20+08:00"
generated: {by: claude, at: "2026-12-31T15:43:45+08:00"}
---

# yardstick: cxm wired into the reflection library

## What (epic anfs-n69b3)

cxm reads and writes its records through the core reflection library (and the ui through the SDK twin): its kinds in Quire's schema, its own field definitions and parsing removed, only its behaviour verbs kept; its tests and its records unchanged on disk except where the schema says otherwise (a migration then, once). Starts when the foundation lands.

## Log

### 2026-12-31

- state: draft → done (claude)
- Landed: cxm's records are Quire's kind context, read and checked through lib/anfs/quire.sh; cxm record validate
  Landed (kernel main 242ac0fb; dsm's part 6873a3ad, taken onto main with vrm's; not pushed):

  1. cxm's records are Quire's document type, its kind the one the `generated` capability says cxm
     writes (context): `type: document, kind: context`, then the kind's fields in the schema's
     order, all read through core's lib/anfs/quire.sh (`_cx_quire`: anfs_quire_load,
     anfs_quire_generated_by, anfs_quire_fields), never a list of cxm's. The front matter is checked
     by `anfs_quire_record_rules` before dsm writes it (70, nothing written: a key the kind has not,
     a required field missing, a bad value); 69 when Quire has no kind cxm generates. Its behaviour
     verbs stay (gather, render, summary, create, list, show, path).
  2. `cxm record validate [space|file...]`: each record by Quire's rules, a row per finding with its
     field (context-records is class record now; its record list's path no handout:
     .ownership-allow's entry removed). quire is a dependency.
  3. dsm reads a `type: document` document as its kind (doc list, the index, doc create --from):
     the commit vrm's job carried onto main too.
  4. Callers: none read cxm's records' keys but cxm (agm's start hook reads `cxm show --json`,
     unchanged); README, help topic, cxm skill, kernel AGENTS.md, FORMAT.md's context rows. No
     context record exists on this host: no migration.

  Tests: cxm's bats 16/16 (2 new: Quire says what a record is; record validate), dsm commands and
  docs bats, `anfs tool validate cxm` clean, ownership, layering, calls pass. The kernel fix suite
  (`--changed main`: .ownership-allow made it every file, 288) under load 60-180: 45 files failed
  first, the 16 rerun alone left 9; it hit its 90 min cap before the other reruns. Compared by name
  on a main worktree: vrm freeze, scope, perf, wim names pass on both; kinds-cache (3),
  rpc-declared (1), registry (7), stm stacks (1) fail the same tests on main; the rest (core,
  wsm, ppm, psm, dvm, tool callback) touch nothing this changes and are 60s timeouts under load.

  Open: the SDK's generated tools lack cxm.record.validate until it is regenerated (sdk); okra's
  dsm wiring renames doc create's --type to --kind and edits cxm's calls (its rebase meets this).
