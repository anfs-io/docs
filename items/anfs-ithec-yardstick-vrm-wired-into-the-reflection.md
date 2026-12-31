---
type: item
id: anfs-ithec
title: "yardstick: vrm wired into the reflection library"
kind: task
state: done
unit_id: docs-cleanup
name: garden
created_at: "2026-12-31T15:43:34+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-cfjg3]
closed_at: "2026-12-31T22:28:12+08:00"
generated: {by: claude, at: "2026-12-31T15:43:34+08:00"}
---

# yardstick: vrm wired into the reflection library

## What (epic anfs-n69b3)

vrm reads and writes its records through the core reflection library (and the ui through the SDK twin): its kinds in Quire's schema, its own field definitions and parsing removed, only its behaviour verbs kept; its tests and its records unchanged on disk except where the schema says otherwise (a migration then, once). Starts when the foundation lands.

## Log

### 2026-12-31

- state: draft → done (claude)
- Landed: vrm's release record is Quire's kind release, through core's reflection library; vrm migrate, vrm validate
  Landed (kernel main 5d8e8d11..53fc218f, not pushed): 6873a3ad (dsm reads Quire 3's `type:
  document` as its kind: daybreak's commit 7d3de190, cherry-picked identical so whichever lands
  second drops it), a1ce3d68, 2496f501, 53fc218f.

  - vrm's record is Quire's document kind `release`: the kind found by the `generated`
    capability's `by: vrm` (never by name); its front matter built from the release's state, put in
    the schema's order (`anfs_quire_fields`), checked by `anfs_quire_record_rules` before dsm
    writes it (any row refuses it, exit 1, naming the field). The old jq that defined the record's
    type is gone; only vrm's behaviour (what the state means) stays.
  - The last record (the cut's window) is read by that kind (`dsm doc list --type release
    --front-matter`, one call, not one `dsm show` per record); one written before Quire 3 stops the
    cut, naming `vrm migrate`.
  - `vrm migrate [-n] [--item] [--no-commit]`: a store's `type: release` records written as
    `type: document, kind: release`, nothing else changed, one commit.
  - `vrm validate [release...]` (was a skip row): the resource's rules (release.yml), then the
    store's records of it by Quire's rules; the resource alone under `--at`/`--staged` (the gate now
    shows a `release ok` row for a part holding release.yml).
  - Quire: the release kind requires release, version, tag, window, parts, gate, steps, frozen
    (`x-quire-required`), frozen a date-time. vrm depends on quire.
  - Callers and docs: vrm's README, the releases skill, kernel AGENTS.md, QUIRE.md, FORMAT.md.
    No ui page reads release records.
  - This store's two records moved with `vrm migrate --item anfs-ithec` (docs 13c6f882); `vrm
    validate anfs` all ok, `vrm cut anfs -n` starts from anfs-0.52.0.md, `dsm validate` 0 fails.

  Tests: vrm's bats, 10 files, 55 tests (record.bats new: migrate, validate rows, the kind by
  capability; freeze.bats: Quire's kind and order, a schema the record breaks refuses it), quire's
  type and data, dsm commands, docs, active, index: pass. `anfs tool validate vrm`: no fail (one
  help-time warn, 213 ms). ownership, layering, calls, store-side: pass. Kernel fix suite
  (`--changed main`, 71 files): 15 tests fail, each failing on main by name in the job's
  environment (registry 7, isolation 2, wsm list 3, rpc-declared, system, settings); vrm perf
  and scope flaky under load (passed alone). rws/technical's store has two release records
  written before Quire 3: a note sent to run `vrm migrate` there.
