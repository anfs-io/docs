---
type: item
id: anfs-ax51s
title: "yardstick: rsm wired into the reflection library"
kind: task
state: done
unit_id: docs-cleanup
name: treasure
created_at: "2026-12-31T15:43:14+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-cfjg3]
closed_at: "2027-01-01T01:44:19+08:00"
generated: {by: claude, at: "2026-12-31T15:43:15+08:00"}
---

# yardstick: rsm wired into the reflection library

## What (epic anfs-n69b3)

rsm reads and writes its records through the core reflection library (and the ui through the SDK twin): its kinds in Quire's schema, its own field definitions and parsing removed, only its behaviour verbs kept; its tests and its records unchanged on disk except where the schema says otherwise (a migration then, once). Starts when the foundation lands.

## Log

### 2027-01-01

- state: draft → done (claude)
- Landed: rsm on Quire's document kind report through core's reflection library; rsm migrate; report-type gone
  Kernel main 6c6a4bc0..e2adb5be, sdk main abcd9cd..ee4dfc2 (agm job merge; not pushed).

  1. rsm on Quire by reflection (kernel 7c9c0bfc): rsm reads the document type's kind report through
     core's lib/anfs/quire.sh (anfs_quire_load document: the kind's fields and their order, each
     field's shape, generated_by rsm checked). It writes a report as `type: document, kind: report`,
     its front matter checked by anfs_quire_record_rules before dsm writes it. `rsm validate` gives
     each report's quire.* rows (a `type: report` one a warn naming `rsm migrate`). `rsm show` by
     reflection over the kind's fields. New `rsm migrate [-n] [--commit] [--item id]` moves a store's
     `type: report` reports once (dsm record update --if). `rsm report-type show` and the state kind
     report-types are gone (no alias). Callers: AGENTS.md, the rsm-reports skill, the reports guide,
     FORMAT.md's tree, rsm's README.
  2. dsm (kernel 450d2bf3): a record of a document kind is written with its id after its kind
     (Quire's order type, kind, id); okra's record create took it after its type. My earlier --from
     change was dropped on the rebase: okra's (RQ_TYPE/RQ_KIND) does it.
  3. Quire (kernel 37cafb41): report.yml and report.schema.yml removed: two types, item and document.
     QUIRE.md's report is the kind's; the tests read it from document.schema.yml.
  4. SDK (sdk 740ffc7, ee4dfc2; vendored kernel e2adb5be): Report is built from the document type's
     kind report (Gateway::KINDS part:), like Unit; rsm.report_type.show no longer read; an inverse
     named for the type's records (item_ids' documents) is, from a kind, that kind's (item.reports);
     a kind Quire says is generated is refused on save, naming its tool. Schema exported from the
     job's kernel (main's drift since included: agm, anfs, pcm, pmm, cxm, dsm, wim). The rsm and wim
     ui plugins' fakes and fixtures moved to the document type.

  Tests: rsm bats 39/39; quire 40/40 with dsm store-records; dsm commands, wim workflow ok; ui plugin
  tests rsm 9/9, dsm 48/48, wim 151/152 (dimple_Q1 fails on main too); rubocop as main; anfs tool
  validate rsm/quire: one warn, on main too; ratchets ok; SDK model 162 runs and ruby 106 runs, 0
  failures. Kernel fix suite (all --changed main --rerun: 240 files): 88 fail, each also failing in
  okra's run on main's base (by name), none new.

  Live: this store's 7 reports moved with `rsm migrate --commit --item anfs-ax51s` (docs 639e6186).
  rws/technical's store has 2 reports written type: report: `rsm migrate` there is its own. The
  running ui keeps the old vendored models (no Report: reports pages empty, item pages without
  reports) until `anfs ui restart`.
