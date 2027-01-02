---
type: document
kind: review
title: "Review: the next document type after items"
description: "Reports (rsm) are the next document type: one record written by one tool, a settled shape and plain references; the space's report first, a person's once hrm's people and seats are typed and filled, with mail through a command and the person's own page"
created_at: "2026-12-30T06:07:27+08:00"
generated: {by: claude, at: "2026-12-30T06:07:27+08:00"}
---

# Review: the next document type after items

For [anfs-9w5zq](anfs-9w5zq-the-next-document-type-after-items.md) (scholar). Read only: no code
changed; the only commands run were reads (`rsm list`, `rsm entry list`, `cxm list`, `hrm ls`,
`hrm seat list`, `fleet node ls`, `vrm list`).

Read at kernel `c3f6b5db`, sdk `2fb9c4d9`, extensions `c14a9078`, runtime `e5c5ea7a` (main each)
and this store at `c057810`: how items got their type (hearth anfs-vpwr0, its `QUIRE.md`,
`item.schema.yml` and `quire type show`; lifeboat anfs-sujq3 and keel anfs-klmu0; seaside
anfs-2ie2u; `records/shjd31brgi-dsmd-for-developers.md`; the sdk's `model/lib/anfs/model`, its Quire models and
its generated models), dsm's FORMAT 3.1 (1, 2.9's types), pasture anfs-s38n0 (sections 2 and 7),
cream anfs-d9ylx, wombat anfs-imyze; then each candidate's package (`package.yml`, README, `bin/`,
its libraries, its tests), its items (relic anfs-esvxe, cowboy anfs-stvz8, singer anfs-ox8dn,
collie anfs-pz4sy, guppy anfs-3u87v, badger anfs-gu7u9, oboe anfs-mh1cm, whisk anfs-lafvf) and the
records each keeps on this machine.

## Summary

- **Recommended next: reports (rsm).** It is the one candidate with a record already written
  many times by one writer, a shape set by code and tests, its settings' JSON Schema in place, and
  associations that are plain references to records that have a type or will soon (items, stores,
  spaces, other reports, then people).
- **One document type, two kinds of report**: a space's report (about a space, read in its store
  and the ui, no people) and a person's report (the same record with recipients, resolved from a
  space's seats or named, sent by mail or shown on the person's own page).
- **The space's report needs nothing new**: cowboy's renames, rsm in the toolkit API, Quire's
  report type, the ui's pages after dill. **A person's report needs four things first**: hrm's
  person and seat typed and in the toolkit API, the records filled (fleet's people), the signed-in
  person in the ui (guppy), and a way to send mail (a command; gam's for a Google Workspace
  organisation).
- **hrm is the prerequisite, not the next type**: small and settled, but empty (no person record
  exists), and its records are an organisation's in `.anfs`, not a document store's: whether Quire
  covers them is Q2.
- **The rest wait**: releases (vrm) are nearly as ready and next after reports; contexts (cxm)
  have no record anywhere; fleet's records are being designed (badger, wombat); agm's messages are
  runtime state; gam keeps nothing.

## 1. How items got their type, the footsteps

What a family needs to follow wim, read from hearth, lifeboat and keel:

1. **A document type in Quire** (`packages/quire`): the specification (`QUIRE.md`), the JSON Schema
   of the record's stored front matter (`item.schema.yml`, every field typed and described, the
   references declared with `x-quire-association`), and the standard type's values (`item.yml`:
   kinds, states in categories, defaults, tags), read through one command (`quire type show item`).
2. **The family's tool reads it** through that command, never its files (wim's `_wim_quire`), and
   serves it as the store applies it (`wim item-type show`, RPC `wim.item_type.show`).
3. **dsm keeps the bytes** (the record's files, its index, its commits), knowing no field's
   meaning; dsmd holds the index in memory and runs the tool's declared views (wim's `views.sql`).
4. **anfs-model builds the models** from the type at load (the sdk's `Anfs::Model::Quire`: fields,
   associations, GlobalIDs, `strict_loading`), every call through the gateway; the ui's pages are on
   the models.
5. **CLI first, then the ui** (the space's AGENTS.md, 2026-12-22): the tool's commands, tested and
   in the toolkit API, then the ui plugin over them.

So a candidate is ready when it has a record (files a tool writes, many of them, of a settled
shape), one tool that keeps it, references to other records worth declaring, and a reader (the ui,
another tool) waiting on it. A family that has none of these gains nothing from a type yet.

## 2. The candidates, ranked by readiness

| Rank | Candidate | Records today, and where | How many (this machine) | Stable | Who reads them | Relations | In the toolkit API |
|---|---|---|---|---|---|---|---|
| 1 | **rsm: reports** | the report, `reports/<date>T<hhmm>-<entry>.md` in a space's document store (`type: report`, written by `dsm doc create --from`); the definition, a source's `reports/<name>/report.md` (front matter settings, a body); the entry, `space.yml`'s `rsm.reports` (`section.schema.yml`) | 7 reports in anfs/technical, 4 definitions in core, no entry yet | one writer, 32 tests; cowboy's renames to come | `rsm output list`, cxm (`rsm output list`), vrm (the release notes), dsm (a report beside its items), the ui's documents page | items (`item_ids`), its store and space, the definition and entry, a rollup's reports in other stores, the audience a seat's role | no (`rpc` unset) |
| 2 | vrm: releases | the release's record, `releases/<release>-<version>.md` (`type: release`); the definition, `releases/<name>/release.yml`; its state and `perf.tsv` | 2 records, 1 definition | one writer, 45 tests | vrm (the next window), rsm (the gate) | items, the release notes report, its parts (repositories), its tags | no |
| 3 | hrm: people and seats | `people/<handle>/person.yml` in a source (the organisation's `.anfs` by default, wombat Q3); seats in each `space.yml`'s `hrm.people` (`section.schema.yml`) | 0 people, 0 seats | small, settled (singer's slice 1), 28 tests; invite and revoke to come | none yet: rsm's audience, dsm's `answered_by`, the ui's signed-in person, fleet's devices are all to come | a seat's person and space; a fleet device's person; a report's recipients | no |
| 4 | cxm: contexts | the record, `context/` in a space's store (`type: context`); `CONTEXT.md` beside `space.yml`; the definition, `space.yml`'s `cxm.context` | 0 records, 0 spaces with a context | 14 tests; whisk's renames to come | agents (`cxm show --json`), `CONTEXT.md` | its space, its window's items and reports | yes |
| 5 | fleet: nodes, fleet devices, fleet services | `fleet/fleet.yml`, `fleet/nodes/<node>/node.yml` and its `machine.yml` in a space's repository; devices and services designed, not built | 0 nodes (this machine is in no fleet) | in design: badger's first piece, wombat Q3 and Q4 open | the fleet's ui pages, pim's tailnet values | a node's organisation, a device's person, a service's node | yes |
| 6 | agm: messages | `~/.local/state/anfs/tools/agm/messages/<id>.json`, anfsd's KV for approvals; the register's notices (`notices/<id>.yml`, no register yet) | 77 files of messages; 0 notices | the events spec's shape (anfs-io/events), not a document's | `agm message ls`, the ui's rail, anfsd | a space, a job, a session | yes |
| 7 | gam | none: a person-layer package installing GAM7 (`~/.config/gam7`, its CSV exports) | 0 | | | Google Workspace's users and groups to hrm's people, later | no |

What each would buy:

- **Reports**: dsmd's index and the models give the ui a reports list and a report's page (a
  space's, its findings, its scores, the items it names, a rollup's reports, a link from an item to
  the reports naming it); validation of a record that is generated today and checked only by rsm's
  own code; and the reference a person's page needs (the reports naming a person).
- **Releases**: the same for a releases page; small demand (one release, one reader).
- **hrm**: a person's page, the seats of a space, the identity behind "who decided", a report's
  recipients and a fleet device's owner, once there are people.
- **Contexts, fleet, messages, gam**: nothing yet: no records (contexts), a shape still being
  decided (fleet), a shape that is the events spec's (messages), no records at all (gam).

Not a candidate here, but the same footsteps inside wim: units (FORMAT 2.2) and crag's epics
(anfs-e1zqi). The item type's `unit_id` already names `class_name: unit`, and the `Unit` model is
the one generated from wim's OpenRPC (attributes only, no associations). That is wim's next round
and runs beside reports, not before them.

## 3. Why reports, and what they lack

**Ready**: rsm is 1,900 lines (`bin/rsm` 644, `report.sh` and `facts.sh` 1,269) with 32 tests. The
record has one writer and its front matter is the richest after items: `type title description
created_at generated item_ids report entry space store audience window claims counts findings
scores docs_checked subspaces`. It is generated, so its shape is the code's and it does not drift
by hand. The entries already have a JSON Schema (`packages/rsm/section.schema.yml`, composed by
wsm). Relic (anfs-esvxe) made the audience a seat's role (`audience: EA`) and singer (anfs-ox8dn)
listed "rsm's audience from the seats" as hrm's first consumer: the people link is already in the
design.

**Lacking**:

1. **The toolkit API**: rsm's `package.yml` has no `rpc: true`, and neither do hrm and vrm (the
   ones that have it: agm, cxm, dsm, fleet, quire, tsm, wim); no `rsm.*` method is in the sdk's
   `anfs.openrpc.json`, so the ui cannot reach rsm at all.
2. **The keys**: cowboy (anfs-stvz8, blocked by acorn anfs-gzh5w) renames rsm's own keys under the
   naming standard (`window`, `counts`, `scores` flattened; `space` and `store` as `space_id` and
   `store_id`). A type written before it would be written twice (Q10).
3. **An id**: a report has none; a model's `find` and a GlobalID (`gid://<store_id>/Report/<id>`)
   need one. Its file's name is unique in its store (rsm refuses the same end, 73) and stable (Q4).
4. **People**: the audience is a role the narrative is written for ("Its reader: the space's
   owner"); nothing resolves it to a person, and nothing sends a report anywhere but the store
   (`--notify` tells the machine's own person).

## 4. The two kinds of report

| | A space's report | A person's report |
|---|---|---|
| What it is about | a space (its window's claims, evidence, findings), or a parent space's rollup | the same: a report is always about a space |
| Who it is for | its audience, a role the narrative is written for (default the owner) | the same audience, and its recipients: seats of the space (`CEO`) or people (`acme/jdoe`) |
| Where it is read | its store (`reports/`), `rsm output list`, the ui's reports page | the same, and sent: by mail, and on the recipient's own page in the ui |
| What it needs | nothing new beyond section 3 | hrm's people and seats, their `email`, the signed-in person (guppy), a mail command |

One document type serves both: a person's report is a space's report whose entry names recipients
(Q3). A report for the CEO about the whole organisation is a rollup of its root space, held in the
root space's store: no store of a person's own, and no second family.

## 5. A first sketch: Quire 2, reports

Written as hearth wrote Quire 1; the field names follow the naming standard and are cowboy's to
settle where they rename today's keys (marked *cowboy*). Nothing below is built.

**The package's data** (`packages/quire`, beside the item's): `report.schema.yml` (JSON Schema
2020-12 in YAML, `additionalProperties: true`), `report.yml` (the standard type's values), and
`QUIRE.md` gains a "Reports" part. `quire type show report` serves both; rsm reads it through that
command and serves it as the store applies it (`rsm report-type show`, RPC by cowbell's grammar).

**The record: `report`** (held in the space's document store, `reports/`; dsm keeps the bytes as
today).

| Field | Required | What it means | Association |
|---|---|---|---|
| `type` | yes | always `report` | |
| `id` | yes | its file's name, `<YYYY-MM-DD>THHMM-<entry>` (Q4) | |
| `title`, `description` | yes | the definition's title; one sentence of its counts | |
| `created_at`, `generated` | yes | when and by what it was written (`{by: rsm, at}`) | |
| `report_definition` | yes | the definition it ran (`<source>/<name>`) | *a definition in a source, not a record: a plain value (Q2)* |
| `entry` | yes | the space's entry that ran it | *a row of `space.yml`, not a record: a plain value* |
| `space_id` | yes | the space it is about | `{class_name: space}` (wsm's; the `Space` model exists) |
| `store_id` | yes | the store it is written in | `{class_name: store}` |
| `audience` | yes | the role the narrative is written for (default `owner`) | *a seat's role: a plain value* |
| `recipient_ids` | no | the people it was sent to, resolved from the entry's `recipients:` when written (Q5); none: a space's report | `{class_name: person, external: true, inverse_of: reports}` (hrm's) |
| `item_ids` | no | the items done and dropped in its window | `{class_name: item, inverse_of: reports}` |
| `subspace_report_ids` | no | a rollup's: the reports of the spaces below it it read | `{class_name: report, external: true}` (`{store_id, record_id}`) |
| `window_from_at`, `window_to_at`, `window_to_commits` | yes | the window, and each repository's commit at its end | *cowboy* |
| `claims`, `counts`, `findings`, `scores`, `docs_checked` | yes | what was claimed, counted, found and scored | *cowboy* |

**The standard type's values** (`report.yml`): no kinds and no workflow (a report is written once,
a snapshot: FORMAT 2.9.1's class), the checks (`trace`, `internals`, `percent`), the findings'
names and severities (`claim`, `untrailered`, `unknown-item`, `undocumented`, `silent`,
`narrative`; `blocking`, `minor`), the scores' names: today's constants in rsm's code, as wim's
kinds and states were.

**Not Quire's, rsm's own JSON Schemas** (settings, not records):

- **The entry**: `section.schema.yml` gains `recipients:` (a list, each a seat's role of the space
  or a person, `acme/jdoe`) and `via:` (`[ui]` the default; `mail`).
- **The definition** (`reports/<name>/report.md`'s front matter): a `definition.schema.yml` that
  `rsm validate` reads instead of its code's list (`RS_SETTINGS`). A small step; not required for
  the record.

**Derived, never stored** (rsm's, as wim derives `blocks`): an item's `reports` (the reports
naming it, which dsm shows beside it today), a person's `reports` (the reports whose
`recipient_ids` name them: their page), whether a report holds a release's gate.

**Where its records are held** (wombat's `holds:`): a report in the document store of the space it
is about (the store is its holder: no `holds:` needed, dsm's `reports/`); a definition in a source
(`reports/<name>/`); an entry in its space's `space.yml`; the people it names in the holder of
`people` (wombat Q3: `.anfs` by default).

**The ui** (after dill): a space's reports list and a report's page on the models (its findings
with their fixes, its scores, its items, a rollup's reports), an item's page listing the reports
naming it, and a person's own page listing their reports.

### hrm's sketch, for the recipients (the prerequisite)

Under Q2's Rec (a), a JSON Schema of hrm's own using Quire's association keyword, served by `hrm
person-type show` (cowbell's grammar), anfs-model reading it as it reads the item type.

- **`person`** (`people/<handle>/person.yml`, held in the holder of `people`): `name`,
  `identities` (`git` a list, `github`, `tailscale`; `google` added for a Workspace organisation's
  login, gam's), `email` (new, Q8: where mail goes), `level` (one of `ANFS_HRM_LEVELS`),
  `timezone`. Its id is `<source>/<handle>`. Derived: `seats`, `reports`, `fleet_devices`.
- **`seat`** (a row of a `space.yml`'s `hrm.people`, its JSON Schema there already): `role`,
  `person` (`{class_name: person}`), `owner`. Its key is the space, the role and the person; no id
  of its own.
- **No role record** (Q6): a role is a seat's word (anfs-5biq8 left "role" as hrm's word for a
  person's seat); an organisation's roles are its root space's seats (its CEO).

## 6. What a person's report depends on

| Dependency | What it gives | Where it stands |
|---|---|---|
| fleet's people | person records filled for an organisation (real names in a private source: `.anfs` may be private, talc anfs-xd0jk) | none exists; with fleet |
| hrm in the toolkit API, typed | the ui and the models reach people and seats | not built (Q2, the sketch above) |
| wombat Q3 | where people are held | being discussed |
| guppy (anfs-3u87v) | who is signed in to the ui (Tailscale's identity, resolved by `hrm show --identity`) | draft, needs the person |
| a mail command | rsm sends a report to a recipient's `email` | not built: no tool sends mail to a person; `anfs notification send` notifies only the machine's own person and the browsers that asked |
| gam (extensions) | a mail command for an organisation on Google Workspace (Rotio's), and Workspace's users beside hrm's people later | the package installs GAM7 only; its first send is the person's (an outside service) |

**The person's page, not an inbox.** The glossary avoids "inbox" (it is `message`'s Avoid), and an
agm message is something that may ask for an answer, which a report does not. The page lists the
reports naming the signed-in person, across the stores dsmd holds (`dsm.record.list {type:
reports, where: recipient_ids=<person>}` once the field is indexed), never a copy of them (Q7). A
push to the browsers that asked can say a report arrived; tying a browser to a person is guppy's.

**Mail.** rsm names no model or agent for its narrative (`ANFS_RSM_NARRATIVE`, a command line); a
mailer is the same: a setting naming a command that takes the report and an address, and gam's
package (an extension, so core never names it) offering one that sends through the organisation's
Workspace (Q9).

## 7. The order

1. **cowboy** (anfs-stvz8, after acorn anfs-gzh5w): rsm's keys under the naming standard, folded
   into this round (Q10).
2. **rsm in the toolkit API**: `rpc: true`, its reads (`rsm output list`, `entry list`, a report's
   show) with their results declared, the sdk's schema regenerated.
3. **Quire 2, reports**: the type (section 5), rsm reading it through `quire type show report`,
   `rsm report-type show`; the report's id; `rsm validate` and dsm's checks over the record.
4. **The ui: a space's reports** on the models (after dill). The space's report is done here.
5. **hrm typed**: the person's JSON Schema with `email`, the seat's associations, hrm in the
   toolkit API, a person's page; the records filled with fleet's people (the person's hand: real
   names).
6. **Recipients**: an entry's `recipients:` and `via:`, `recipient_ids` on the record, resolved
   through `hrm seat list --json` and `hrm show --json`.
7. **Delivery**: the person's page after guppy; mail through the command, gam's for a Workspace
   organisation, its first send the person's.

Then, by the same footsteps: releases (vrm), contexts (cxm) once a space keeps one, fleet's
records after badger's first piece (Q12).

## 8. The words

Proposed, not written into either glossary (the domain-modeling skill's: the person settles):

- **recipient** (consumers'): a person a report is sent to, named by a seat of its space or by
  their record. Avoid: subscriber, addressee.
- **report definition** (consumers'): what rsm runs to write a report, a source's
  `reports/<name>/report.md`. Today rsm's commands call it a report (`rsm list`, `rsm show`) and
  the written one an output (`rsm output list`), while the glossary's `report` is the written one.
  Avoid: report (for the definition), output, resource (alone). Renaming rsm's commands is
  cowbell's (anfs-gptfs), not this item's.
- **document type**, not "schema": the consumers' glossary avoids "schema" for it (JSON Schema's
  word). A type's JSON Schema is one of its files.
- **"report" is said three ways**: rsm's reports, `anfs report` (an issue filed with diagnostics)
  and `agm message send --kind report` (a bug report). The glossary has `report` and `bug report`;
  `anfs report`'s files are bug reports too. A message's kind `report` cannot also carry rsm's
  reports, which is one more reason a delivered report is not a message (Q7).

## 9. Questions for the person

Q1. **Reports next.** Quire's second document type is reports (rsm): the space's report first
(section 7, steps 1-4), a person's once hrm's people and seats are filled (steps 5-7).
Rec: yes.

Q2. **Quire's scope.** (a) Quire stays the document stores' types (items, reports, then releases);
hrm's person and seat are a JSON Schema of hrm's own using Quire's `x-quire-association`, served
by hrm, and anfs-model reads both the same way; (b) Quire grows to the organisation's
records (people, then fleet's), served by `quire type show person`.
Rec: a: a person record is no document store's, and hrm keeps it (singer Q1).

Q3. **One type, two kinds.** A report with recipients is a person's report; no `kind` field, no
second family.
Rec: yes.

Q4. **A report's id** is its file's name (`<YYYY-MM-DD>THHMM-<entry>`), unique in its store and
never reused; no id allocated by the store.
Rec: yes.

Q5. **Recipients.** An entry's `recipients:` names seats of its space (`CEO`) or people
(`acme/jdoe`), and `via:` (`ui` the default, `mail`); the report records the people resolved when
it is written (`recipient_ids`), so it says who it went to after a seat changes.
Rec: yes.

Q6. **Roles.** A role stays a seat's word: an organisation's roles (who is its CEO) are seats of
its root space; no role record.
Rec: yes.

Q7. **The person's page.** It lists the reports naming the signed-in person, across the stores;
no copy, and no agm message (a report asks no answer); "inbox" stays avoided. It waits on guppy.
Rec: yes.

Q8. **An address.** A person's record gets `email`, where mail goes; `identities` only recognise a
person (a git email may be GitHub's no-reply one).
Rec: yes.

Q9. **Mail.** rsm names no mailer: a setting names a command (as `ANFS_RSM_NARRATIVE` does), and
gam's package offers one for an organisation on Google Workspace (Rotio's).
Rec: yes.

Q10. **cowboy folded in.** cowboy (anfs-stvz8) is built in the reports round: rsm's keys renamed
once, with its type, not twice.
Rec: yes.

Q11. **The words** (section 8): `recipient` and `report definition` as consumers' terms; "document
type", never "schema", in the items that follow.
Rec: yes.

Q12. **After reports.** Releases (vrm) next, then contexts (cxm) once a space keeps one, fleet's
records after badger's first piece; agm's messages stay the events spec's.
Rec: yes.

## Reports ui

Built 2026-12-30 on the job scholar-ui (`agm job cd scholar-ui kernel`; kernel branch
`scholar-ui`, sdk branch `scholar-ui`), not merged yet. rsm's ui plugin (`packages/rsm/ui`), on
dill's parts (ListPage, FilterSidebar, ListTable, Peek, ChartFrame and its charts), reading only
through the toolkit API: anfs-model's Report (rsm's view's rows, a report's front matter, its
items' rows), `dsm record show` for its text, and the SDK's Store object for which segment is an id.

- **`/<org>/<space>/reports`**: written day, report definition, window, done, dropped, added and
  findings (blocking in red); facets Definition and Window; newest first; a row's name opens its
  peek ([the list](anfs-9w5zq-the-next-document-type-after-items.review/ui-01-reports-list-1440-light.png),
  [on a phone](anfs-9w5zq-the-next-document-type-after-items.review/ui-02-reports-list-390-dark.png),
  [its Filters sheet](anfs-9w5zq-the-next-document-type-after-items.review/ui-03-reports-filters-390-light.png),
  [a hand-written report's peek](anfs-9w5zq-the-next-document-type-after-items.review/ui-04-reports-peek-1440-dark.png)).
- **`/<org>/<space>/reports/<id>`**: the figures (done, dropped, added, commits, findings,
  coverage), the charts (its items; commits with and without an item; findings by severity, each
  with Show data), its markdown, its findings, its properties, its done, dropped and added items
  linked to their pages and peeks, and child spaces' reports
  ([a report](anfs-9w5zq-the-next-document-type-after-items.review/ui-05-report-1440-light.png), [on a phone](anfs-9w5zq-the-next-document-type-after-items.review/ui-06-report-390-dark.png),
  [an item's peek from it](anfs-9w5zq-the-next-document-type-after-items.review/ui-07-report-item-peek-1440-light.png)).
- **An item's page** lists the reports naming it, newest first (`item.reports`, one more read)
  ([anfs-0326r's](anfs-9w5zq-the-next-document-type-after-items.review/ui-08-item-reports-1440-dark.png)).
- **The rail**: Reports under the space's work entries.

Along the way: rsm's list rows now carry `generated_at` and the done, dropped and added ids (the
view and `report list`, tested in run.bats), and anfs-model kept a field named `store_id` from
replacing a record's own store (a hand-written report read its items from no store; sdk
`cbf9e84`, with its test). Until the kernel merges, the live rsm's rows have no `generated_at`, so
the preview's Written column shows "-" and the list is in the view's order, not newest first.

Checks: rsm's plugin tests 9 runs, 0 failures, RuboCop clean. wim's plugin tests 151 runs, 1 failure
(dimple Q1's "no id header", which also fails on main). The ui's own suite 430 runs, 3 failures and 1
error, the same four as main. anfs-model 147 runs, 0 failures. rsm's run.bats and vrm/cxm passed. The
headless check ran against the preview on 9316 (off the bus) at 1440 and 390, light and dark:
ticking a definition (2 of 7, Clear), sorting by Done, a row's peek, the report (6 figures, 3 charts, no
horizontal overflow), an item's peek, an item's reports; no page errors. Warm timings against the
live ui (main), best of 3 to 10: Items 0.057 s live, 0.047 s preview; an item's page 0.018 s live,
0.014 s preview; Home 0.030 s live, 0.025 s preview (within the 25% budget). Reports list 0.022 s,
a report 0.052 s.
