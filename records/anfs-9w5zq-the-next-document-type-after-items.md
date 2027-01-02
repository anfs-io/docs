---
type: item
id: anfs-9w5zq
title: "The next document type after items: reports, the space's first, then a person's on hrm's seats"
kind: plan
state: draft
unit_id: uotja1xh2r
needs: person
tags: [kiv]
name: scholar
created_at: "2026-12-30T06:05:52+08:00"
generated: {by: claude, at: "2026-12-30T06:05:53+08:00"}
---

# The next document type after items: reports, the space's first, then a person's on hrm's seats

## Goal

The person (2026-12-30): dsmd and wim have landed for items, with one document type for them
(Quire's item type: hearth anfs-vpwr0, lifeboat anfs-sujq3, keel anfs-klmu0). The release
manager, the reports, the context manager and hrm's people feel as though they would have one too
and follow wim's footsteps. Which tool has enough meat on the bones for a solid one next? The
person's guess is reports. With fleet come people (hrm), people have roles (who is the CEO), and
reports tie in: the CEO receives one by mail (the address on his person record) or on his own
dashboard in the ui; a space's reports are independent of people; hrm would need a type too.

## What the review found

The review is this item's attachment: [the review](anfs-9w5zq-the-next-document-type-after-items.review.md).
Read only: no code changed.

- **Reports (rsm) are the most ready**: 1,900 lines and 32 tests, one writer, a record already
  written seven times in this store (`reports/`, `type: report`) with the richest front matter
  after items, four definitions in core, the entries' JSON Schema in `space.yml` already, and
  plain associations (its items, its store and space, a rollup's reports, and, to come, the people
  it goes to). What it lacks: a place in the toolkit API (rsm has no `rpc: true`, so the ui cannot
  reach it), cowboy's key renames (anfs-stvz8), an id, and an audience that is a role never
  resolved to a person.
- **Releases (vrm) are next**: as rich, two records, but one release and no reader beyond it.
- **hrm's people and seats are the prerequisite, not the next type**: the record is small and
  settled (singer, anfs-ox8dn) and the seats have a JSON Schema already, but no person record
  exists anywhere yet, they are an organisation's records in `.anfs` rather than a document
  store's, and hrm is not in the toolkit API either. A person's report waits on them.
- **Not yet**: cxm's contexts (none kept anywhere), fleet's nodes, fleet devices and fleet
  services (badger, anfs-gu7u9, and wombat, anfs-imyze, still open; no node joined), agm's
  messages (runtime state whose shape is the events spec's), gam (no records: GAM7 for
  Google Workspace, the mail and the accounts later).
- **Two kinds of report, one document type**: a space's report (about a space, for its readers in
  the store, no people) and a person's report (the same record with recipients, seats or people,
  sent by mail or shown on the person's own page in the ui).
- **The order**: the space's report first (cowboy, rsm in the toolkit API, Quire's report type, the
  ui's pages), then hrm's person and seat (a JSON Schema, an `email`, in the toolkit API, the
  records filled with fleet's people), then a person's report (recipients, the signed-in person's
  page after guppy anfs-3u87v, mail through a command gam's package offers).

## Needs the person

**Decided:** (the person, 2026-12-30) Q1: reports next, the space's report first: Quire's second document type, a JSON Schema for reports beside the item's. Q2 deferred (kiv): hrm, people and seats are kept out of the discussion for now, and with them what rests on them (a person's report, recipients, mail: Q3, Q5-Q9 wait).

**Decided:** (the person, 2026-12-30) Q4, reversing its Rec: no meaning in the id. A report gets an id allocated by the store, as an item does (the primary key); its name is derived from its fields, as Rails would: `generated.at` and its report definition ("Release notes, 2026-12-29"), never stored as the key.

**Decided:** (the person, 2026-12-30) Q4's file name: `reports/<id>-<slug>.md`, as items. And a rule for Quire (to write into QUIRE.md): every record a Quire document type keeps in git is `<type's plural>/<id>-<slug>.md`: the type's directory (items, reports, ...), the store-allocated id, then a slug for people browsing; tools go by the front matter's `id`. Q10: cowboy folds into the reports round. Q11: `report definition` a consumers' term, "document type" never "schema" (`recipient` waits with people). Q12: after reports, releases (vrm), then contexts (cxm), then fleet's records; agm's messages stay the events spec's.

**Decided:** (the person, 2026-12-30, "go") Quire's types are stored as JSON: `item.schema.json` (converted from item.schema.yml, its comments moved into `description`, maintainers' notes into `$comment`), `item.json` for its values, `report.schema.json` and `report.json` new; the principle into QUIRE.md: each file in its ecosystem's native format (HCL for OpenTofu, YAML for what people edit, JSON for contracts between programs); the toolkit's settings schemas (`section.schema.yml`, `space.schema.yml`) stay YAML. The reports build goes: cowboy, Quire 2's report type, rsm's report list and show in the toolkit API, rsm's views for dsmd, anfs-model's Report, the 7 reports migrated to ids and `reports/<id>-<slug>.md`; the ui's report pages after dill.

**Decided:** (the person, 2026-12-30, reversing the JSON line above) Quire's types stay YAML (JSON Schema 2020-12 written in YAML): item.schema.yml and item.yml as they are, report.schema.yml and report.yml new; the JSON question is left to revisit one day. QUIRE.md keeps the file rule, without the format principle.

Q3, Q5-Q9 wait with Q2 (deferred). (Q3, Q5-Q9 wait with Q2). The questions as asked:

1. Reports next: the space's report first, a person's once hrm's people and seats are filled.
   Rec: yes.
2. Quire's scope: (a) Quire stays the document stores' types; hrm's person and seat a JSON Schema
   of hrm's own using Quire's association keyword, read by anfs-model the same way; (b)
   Quire grows to the organisation's records. Rec: a.
3. One report type, two kinds by its entry: a report with recipients is a person's; no kind field.
   Rec: yes.
4. A report's id is its file's name (`<date>T<hhmm>-<entry>`), unique in its store, never reused.
   Rec: yes.
5. An entry's `recipients:` names seats or people; the report records the people resolved when it
   is written (`recipient_ids`). Rec: yes.
6. A role stays a seat's word: an organisation's roles (its CEO) are its root space's seats; no
   role record. Rec: yes.
7. The person's page lists the reports naming them, across the stores; no copy, no agm message,
   "inbox" still avoided. Rec: yes.
8. A person's record gets `email`, where mail goes; identities only recognise. Rec: yes.
9. Mail: rsm names no mailer: a command setting as the narrative's, gam's package offering one
   for a Google Workspace organisation (Rotio's). Rec: yes.
10. cowboy (anfs-stvz8) folds into the reports round: rsm's keys renamed once, with its type.
    Rec: yes.
11. The words: `recipient` (consumers'), `report definition` for rsm's resource, "document type"
    not "schema". Rec: yes.
12. After reports: releases, then contexts once a space keeps one, fleet's after badger's first
    piece; agm's messages stay the events spec's. Rec: yes.

## Plan

Written 2026-12-30 before any code, against kernel main 0006b966, sdk main d04b918, runtime main
3bc3584 and this store at 5cb0caa. Job `scholar-reports` (`agm job path scholar-reports
kernel|sdk`); runtime joins it only if dsmd's code must change (it should not: dsmd runs any
package's declared view). Paths are kernel's unless named.

**What follows from the decisions** (the agent's reading, said here so it can be reversed):

- A written report becomes a record type of rsm's, kept by dsm as wim's items are: rsm's
  `package.yml` declares the kind `reports` (`class: record`, `store: dsm`, `files:
  ["reports/*.md"]`, `place: "reports/{id}-{slug}.md"`, `id: prefix`), its first kind, so `rsm
  list` and `rsm show` are the written reports (`rsm report list`, `rsm report show`). dsm's
  document types lose `report` (FORMAT 2.9.1's row; `docs.sh`'s types, home and tool-written
  lists; the docs kind's `reports/*.md` glob).
- The kinds register keys a kind by its name, and a resource kind's name is its folder in a
  source, so the report definitions' kind cannot stay `reports`: it becomes `report-definitions`
  (noun `definition`, manifest `report.md`), core's four move from `reports/<name>/` to
  `report-definitions/<name>/`, and their commands are `rsm definition list|show|validate`
  (scholar Q11's term). `rsm output list|validate` go: `rsm report list|validate`.
- The models read the report type through rsm, never quire (hearth Q1 d's way): `rsm
  report-type show` (kind `report-types`, class state; `rsm.report_type.show`).
- The slug is the derived name's (`release-notes-2026-12-29`); the name ("Release notes,
  2026-12-29": the definition's title and `generated.at`'s date) is in `rsm report list|show`,
  never stored. `title` stays the definition's title.

**The record's keys** (cowboy, under acorn's standard; FORMAT 3.1's shared keys unchanged):
`type id title description created_at generated item_ids report_definition entry space_id
store_id audience window_from_at window_from_commits window_to_at window_to_commits
done_item_ids dropped_item_ids added_item_ids decisions_count claims_count backed_count
commits_count trailered_count blocking_count minor_count findings missed_findings
claim_accuracy docs_accuracy coverage misses_count docs_checked child_report_ids`. Renamed:
`report` to `report_definition` (`<source>/<name>`, `anfs/release-notes`), `space`/`store` to
`space_id`/`store_id` (the store's id, `vl3fvukzbv`, as 2.11's `store_id`), `window: {from, to}`
flattened, `claims: {done, dropped, added, decisions}` to the `_item_ids` lists and
`decisions_count`, `counts` to `<x>_count`, `findings: {blocking, minor, missed, list}` to
`blocking_count`, `minor_count`, `missed_findings` and `findings` (the list), `scores` flattened
(`misses` to `misses_count`), a rollup's `subspaces` to `child_report_ids` (external refs; the glossary avoids "subspace": child space).
Associations: `item_ids` `{class_name: item, inverse_of: reports}`; `done_item_ids`,
`dropped_item_ids`, `added_item_ids` `{class_name: item}`; `child_report_ids` `{class_name:
report, external: true}`. `report_definition`, `entry`, `space_id`, `store_id`, `audience` are
plain values (no record of a store holds them). Required: `type id title`; rsm writes every key.
The window's commit maps (`{repo: sha}`) stay maps: values, not a pair of our own.

1. **Quire's types as JSON** (kernel, `packages/quire`). `item.schema.yml` to `item.schema.json`
   (the file's notes into a top-level `$comment`; no field has a comment of its own; `$id`
   kept), `item.yml` to `item.json` (its notes into `$comment`); `quire` reads
   `<type>.schema.json` and `<type>.json` with one jq (no yq); QUIRE.md gains the format
   principle (each file in its ecosystem's native format: HCL for OpenTofu, YAML for what people
   edit, JSON for contracts between programs) and the file rule (every record a Quire type keeps
   in git is `<type's plural>/<id>-<slug>.md`; tools go by the front matter's `id`); README and
   package.yml say JSON. The toolkit's settings schemas stay YAML. Check: `quire type show item
   --json` and `quire show item` before and after, equal byte for byte but the schema's new
   `$comment`. Tests: `packages/quire/tests/data.bats`, `type.bats` (their reads by jq).
2. **Quire 2: reports.** `report.schema.json` (2020-12, `additionalProperties: true`, the keys
   above, each described) and `report.json` (no kinds, no workflow: a snapshot; `$comment` on
   why). `quire type show report`; its unknown-type message lists both. QUIRE.md's "Quire 2:
   reports" part (the record's table, its associations, what is derived: its name, an item's
   reports). FORMAT.md 2.9.1: `report` leaves the documents (a record of rsm's, Quire's type).
   Tests: data.bats gains the report's (the schema reads in `anfs_schema_check`, descriptions,
   associations' keys, QUIRE.md's table names exactly its fields), type.bats `quire type show
   report`.
3. **rsm** (`packages/rsm`). `package.yml`: `depends` adds quire; `rpc: true`; kinds `reports`
   (record, first), `report-definitions` (resource), `report-types`, `entry`, `fact`,
   `activity` (state; `report-outputs` gone); `meta.dsm.view: {sql:
   home/.local/lib/anfs/tools/rsm/views.sql, rows: rsm_report_list_json}`. `rsm report list`
   (`--cache store`; its rows `dsm record list --view rsm --json`'s, the one implementation, which
   dsmd answers through anfsd's forward of `dsm.record.list {view: rsm}`), `rsm report show <id>`
   (`--json`: the record's fields, its name, path, url), `rsm report validate` (output
   validate's rules), `rsm report-type show` (quire's report type passed through), `rsm
   definition list|show|validate` (today's `list|show|validate`). rsm reads the type once a
   process through `quire type show report --json` (the front matter's key order, the findings'
   checks and severities), never its file; missing: 69 with `ppm install anfs/quire`. The writer:
   `dsm record create --type reports --from <file> --slug <slug> [--commit]` (the store gives the
   id); the readers (`_rs_written`, `entry list`, a rollup's subspaces, `report validate`) read
   `dsm record list --type reports --json`'s fields. Kernel's `reports/` moved to
   `report-definitions/`. Tests: `bats packages/rsm/tests` (rsm, run, facts, rollup, validate)
   updated, and a new `packages/rsm/tests/records.bats` (the id given by the store, the file
   `reports/<id>-<slug>.md`, the keys and their order from Quire, `report list`'s rows equal to
   `--view rsm`'s, `report show`, `report-type show`, no quire: 69); `anfs tool validate rsm` and
   `quire`.
4. **Its readers.** vrm (`rsm report list --json`: `window_to_at`, `path`; its release record's
   `notes:`), cxm (its context's reports), core's `tests/source.bats` (the kinds' lines),
   kernel `docs/guides/reports.md`, AGENTS.md, `packages/rsm/README.md`, `skills/dsm/SKILL.md`.
   The consumers' glossary (`docs/concepts/glossary.md`): `report definition` (scholar Q11), and
   `report` said as the written one with its id; `document type` checked (it is a term already:
   "schema" its Avoid). Tests: `bats packages/vrm/tests/vrm.bats`, `packages/cxm/tests`, dsm's
   `docs.bats` and `views.bats`, wim's `records.bats` and `quire.bats`, `tests/calls.sh`,
   `tests/layering.sh`, `tests/ownership.sh`, the kernel's changed set (a fail counts only if
   main lacks it: anfs-78f4t).
5. **The sdk.** After the kernel merge: `bin/export-schema && bin/generate` (rsm's methods, the
   typed client); anfs-model: the Registry builds from every type it is given (the item type
   through `wim.item_type.show`, the report type through `rsm.report_type.show`), `Report` with
   `items` (and `item.reports`, its inverse), read through `dsm.record.list {view: rsm}`, no
   writes (rsm writes a report once). Tests: `model/test/*` and `ruby/test/*` (RUBYLIB unset,
   ANFS_SDK_LIVE=0), RuboCop; a new `model/test/report_test.rb`.
6. **The migration** (this store's 7 reports; cnfs and rws hold none: `dsm store list`, their
   `reports/` empty): a one-off step in the job's scratch, run after the kernel merge, each file
   given an id by the store's rule (`dsm record create`'s, no meaning in it), its keys renamed as
   above, renamed `reports/<id>-<slug>.md`; the links to them (`records/lhk2mal9p6-anfs-0-51-0.md` and
   `anfs-0.52.0.md`, their `notes:` and links; pfjaa, 8xxb and its log, h88yz's research, the
   1502 tech report) updated; one commit, `Dsm-Item: anfs-stvz8` and `anfs-9w5zq`. The five hand-
   written reports of 2026-12-15 (chorus's samples) keep what they have, with an id.
7. **The glossary** (developers', this store): nothing new; the consumers' terms go with step 4's
   kernel commit (domain-modeling's rule: with the docs change that uses the word).

**Landing.** Kernel: rebased on main just before, `git merge --ff-only`, its exit checked (live at
once: the tools are links; anfsd's 15-minute `rsm run --due -a` finds no entry in any space, so
nothing is written). Then the migration (step 6), then the sdk (rebased; regenerated after the
rebase, dill-1 and cupboard-fix touch it too), then the live checks: `quire type show report
--json`, `rsm report list`, `dsm.record.list {view: rsm}` and `rsm.report.list` through anfsd.
dsmd: no code change, so no rebuild; anfsd's method table gains rsm's methods only at its next
start (the person's: never restarted here).

**Undo**, newest first: the sdk commits reverted; the store's migration commit reverted (the
7 files back under their old names and keys); kernel main's merge reverted (`git revert --no-edit
<before>..<after>`: quire back on YAML, rsm on dsm's documents and `rsm output list`).

**Done when:** `quire type show item --json` equal to before (but `$comment`) from JSON files;
`quire type show report --json` from `report.schema.json` and `report.json`; rsm writes
`reports/<id>-<slug>.md` with the keys above in Quire's order; `rsm report list|show` (`--json`)
and `rsm report-type show` in the toolkit API; `dsm record list --view rsm` equal to `rsm report
list --json`; the sdk's Rsm methods generated and `Report` with `items`; this store's 7 reports
migrated and `dsm validate`/`wim validate` 0 fails; cowboy done; the tests above pass but main's
known fails.

## Bears on

hearth (anfs-vpwr0), seaside (anfs-2ie2u), keel (anfs-klmu0), lifeboat (anfs-sujq3), pasture
(anfs-s38n0, section 7), cream (anfs-d9ylx), relic (anfs-esvxe), cowboy (anfs-stvz8), acorn
(anfs-gzh5w), singer (anfs-ox8dn), collie (anfs-pz4sy), guppy (anfs-3u87v), wombat (anfs-imyze),
badger (anfs-gu7u9), oboe (anfs-mh1cm), cowbell (anfs-gptfs), whisk (anfs-lafvf), crag
(anfs-e1zqi).

## Log

### 2026-12-30

- Reports ui built on the job scholar-ui (kernel and sdk branches scholar-ui, not merged): rsm's ui plugin (a space's Reports, a report whole, an item's reports), checks and screens in the review's Reports ui; the merge waits on the coordinator (it vendors the sdk and model again, which main reverted at f6519fe8)
- Reports landed as Quire 2's second type: kernel, docs and sdk merged (YAML kept, per the person)
  Landed (ff-merged, not pushed):

  - kernel c9896916: Quire 2's report type, `report.schema.yml` and `report.yml` (JSON Schema
    2020-12 in YAML, as the item's: the person's change of 2026-12-30, the JSON move dropped);
    the item's files and `quire type show item --json` as before (byte-equal); QUIRE.md keeps the
    file rule (`<type's plural>/<id>-<slug>.md`), no format principle.
  - kernel f5e850e5: rsm writes reports as records (`dsm record create --type reports`,
    `reports/<id>-<slug>.md`), the keys flat (cowboy); `rsm report list|show` (`--json`) through
    its `views.sql` (`dsm record list --view rsm`), `rsm report-type show`, `rsm definition
    list|show`, `rsm report validate`; rpc: true. The resource kind is `report-definitions`; FORMAT
    3.1 drops the report doc type; vrm and cxm read the new keys. `anfs source show`: a kind's `-`
    is its key's `_` (it broke vrm's gate). Glossary: report, report definition, document type.
  - kernel e3b8b0ab: report validate read a null event subject (a jq stop on every window with
    one); a report written by hand is a skip.
  - docs 96be03ee: the store's seven reports migrated to ids (`anfs-5cij3`, `anfs-z1p4t`,
    `anfs-qwydf`, `anfs-b9br6`, `anfs-0zdh2`, `anfs-86cxh`, `anfs-ekk2k`), links updated; the cnfs
    and rws stores have no reports.
  - sdk 54b48f9: anfs-model's Report from the store's report type, `items` (and done, dropped,
    added) by `item_ids`, `item.reports` the inverse, read only; the schema and typed client
    regenerated (rsm in the SDK).

  Checked: the packages' suites (quire, rsm, dsm, wim, vrm, cxm, core source), the changed set (its
  failures all main's too), tool validate, the ratchets, dsm and wim validate; live: `quire type
  show report --json`, `rsm list`, the SDK's models over the toolkit API (the last report's 176
  items; an item's reports). rsm reinstalled so the API's tool table has it; anfsd not restarted
  (the API is served by the pipe here). The ui's report pages wait for dill.
- Plan written before code (job scholar-reports, kernel and sdk): Quire's types as JSON, Quire 2's report type, rsm's reports a record type (reports/<id>-<slug>.md, rsm report list|show|report-type show in the toolkit API, views.sql for dsmd), definitions as report-definitions (rsm definition ...), cowboy's keys, the sdk's Report, the 7 reports migrated; its undo and done-when
