---
type: item
id: anfs-gzh5w
title: "One naming standard, Rails conventions, for front matter and dsm's index: mapping, migration, order"
kind: plan
state: ready
unit_id: 1y234rcrkc
name: acorn
created_at: "2026-12-29T10:04:46+08:00"
generated: {by: claude, at: "2026-12-29T10:04:37+08:00"}
---

# One naming standard, Rails conventions, for front matter and dsm's index: mapping, migration, order

The person's decision (2026-12-29): one naming standard, Rails conventions, for both a document
store's front matter (Quire's format: FORMAT.md, kernel `packages/dsm/FORMAT.md`) and the metadata
dsm derives into its index (`~/.cache/anfs/tools/dsm/<store id>.sqlite3`). Front matter is what a
person writes, the truth (Quire's); metadata is derived from the files and git, dsm's, in SQLite
only, never written to a file. The rules: snake_case; a record's key is `id`; a reference
`<singular>_id`, a list of them `<singular>_ids`; datetimes `_at`, dates `_on`; booleans without
`is_`; tables plural; join tables named for both sides. The first new table under the rule is elk's
(anfs-m8uj0) Q16 c, `record_changes`. The change goes to main; the stores of anfs, rws and cnfs are
migrated after it; the quire-orm spike (sdk branch `quire-orm`, `spikes/quire-orm/`, its sandbox)
must not diverge.

Read against kernel main 520008cf, sdk main e35bfb4 and quire-orm 83f91ae, the document store at
00c77f2, the live index (schema 17). Plan only: no code, no store data changed. The decisions it
leaves open are Q1-Q16 at the end.

## Spec

1. **The mapping** below is the one table of old and new names. It becomes the standard (part 4)
   and the migration's map, the only place an old name lives once FORMAT 3 lands.
2. **`dsm migrate --to 3`** rewrites a store's front matter (records, documents, attachments,
   `.qa.yml`, notices) by the map in one commit, and sets `format: "3"` in `.anfs/store.yml`. It
   is idempotent: a second run finds nothing and says so. `-n` lists every change, and bodies stay
   byte for byte.
3. **The readers** read only the new names. A store below format 3 is refused, an error naming
   `dsm migrate --to 3`, as `[lint: migrate]` refuses an unmigrated store today: never a silent
   wrong read, never a reader of both names (nothing is in production: no shims).
4. **The index** moves to schema 18 with the new tables and columns. A schema change rebuilds it
   (`_idx_state`, index.sh:203), so no index data migrates.
5. When it is done, every front-matter key and index column follows the standard or is a named
   exception of it. `dsm validate` and `wim validate` pass on the three migrated stores, and the
   spike's schema, attributes and sandbox carry the same names.

## 1. The mapping

### Front matter

R renamed (or dropped), K kept. The fields from FORMAT 2.1-2.12, wim's `WM_ITEM_FIELDS` and
`WM_UNIT_FIELDS` (`wim.sh:31-32`), dsm's `FMT_DOC_FIELDS` (`format/docs.sh:27`) and the qa and
notice shapes. In use: files with the key in the anfs / rws / cnfs stores (front matter only).
The table follows the Decided line (section 5), which settles every question: where an earlier
proposal differed, the Decided line won (the first rule: OKF's fields keep OKF's names and shapes,
Rails for the rest).

| Record | Now | FORMAT 3 | | In use | Note |
|---|---|---|---|---|---|
| every | `type` | `type` | K | all | OKF's one required key (Q8a, OKF 1) |
| every | `generated: {by, at}` | `generated: {by, at}` | K | 863 / 23 / 124 | OKF's map, a named exception (OKF 2); `at` the last meaningful change (OKF 3) |
| every | `verified: [{by, at}]` | `verified: [{by, at}]` | K | 0 / 0 / 0 | OKF's list of events (OKF 2) |
| every | `tags` | `tags` | K | 197 / 11 / 27 | OKF's (Q8e) |
| every | `status` | `status` | K | 47 / 3 / 21 | OKF's settledness |
| every | `x-<name>` | `x-<name>` | K | 0 / 0 / 0 | OKF's reserved prefix; `x-anfs-<name>` for a shared key (OKF 4) |
| unit | `id`, `title`, `objective`, `state` | the same | K | | |
| unit | `milestones` | (dropped) | R | 0 / 0 / 0 | epics replace them (Q9) |
| unit | `v1_status` | (dropped) | R | 41 units | format 1's (Q9) |
| unit | `refs` | `refs` | K | | entries as items' |
| item | `id`, `title`, `kind`, `state`, `objective`, `priority` | the same | K | | |
| item | `unit` | `unit_id` | R | 975 / 22 / 153 | |
| item | `after` | `after_ids` | R | 189 / 5 / 14 | not `after_item_ids` (Q3); entries `<store id>:<id>` unchanged |
| item | `needs: person` | `needs: person` | K | 113 / 2 / 17 | an enum, not a boolean (Q4) |
| item | `created` (date) | `created_at` (datetime) | R | 1032 / 20 / 167 | ISO 8601 with offset, quoted; past times from git (Q2) |
| item | `closed` (date) | `closed_at` (datetime) | R | 330 / 2 / 63 | the first commit that set done or dropped (Q2) |
| item | `repos` | `repo_names` | R | 23 / 0 / 34 | old names rewritten to today's labels (Q8d) |
| item | `report` | (dropped) | R | 22 / 0 / 0 | an old name: kept in git only (Q5, Q9) |
| item | `issue` | (dropped) | R | 0 / 0 / 0 | no file uses it (Q8f) |
| item | `alias` (a list) | `name` (one word, a string) | R | 732 / 20 / 111 | its word; the old names dropped, kept in git (Q5) |
| item | `assignee` | (dropped) | R | 0 / 0 / 0 | no file uses it (Q8g) |
| item | `v1_status` | (dropped) | R | 71 items | (Q9) |
| item | `refs` | `refs` | K | 25 / 0 / 0 | a list of references keeps its name (Q7) |
| item (seaside) | `epic` (spike only) | `epic_id` | R | spike | comes with crag; named now so the spike agrees |
| refs entry | `{store, id}` | `{store_id, record_id}` | R | 25 / 0 / 0 | an array of maps; the string form `<store id>:<id>` still read (Q7) |
| document | `title`, `description`, `status` | the same | K | | |
| document | `date` | `created_at` | R | 181 / 3 / 16 | one name for every dated type, a time from git (Q2) |
| document | `unit` | `unit_id` | R | (with items') | |
| document | `items` | `item_ids` | R | 7 / 0 / 0 | |
| document | `decisions` | `decision_ids` | R | 0 / 0 / 0 | paths and unit anchors as ids (Q10) |
| document | `supersedes` | `superseded_ids` | R | 0 / 0 / 0 | on the newer document (Q10) |
| document | `superseded_by` | `superseded_by` | K | 0 / 0 / 0 | OKF's, on the older (OKF 5) |
| document | `decision-makers` | `decision_makers` | R | 2 / 3 / 5 | snake_case (Q10) |
| report, release, context | their tools' keys | (their tools') | K | | the shared keys above apply; theirs are Q14's follow-ups |
| attachment | `type`, `description`, `created_at`, `generated` | as documents' | | | `dsm doc create --attach` writes them |
| qa file | `type: qa`, `rounds` | the same | K | 12 / 0 / 1 | |
| qa file | `item` | `record_id` | R | | an item's or a notice's: polymorphic |
| qa round | `round`, `asked_at` | the same | K | | |
| qa round | `asked_by: {harness, session}` | `asked_by`, `session_id` | R | | our own map flattened (Q6) |
| question | `id`, `prompt`, `options`, `state`, `value`, `note`, `answered_by`, `answered_at` | the same | K | | `_by` an actor, OKF's strings (Q8c) |
| question | `type` | `kind` | R | | not a record's class |
| notice response | `space` | `space_id` | R | 0 notices anywhere | |
| notice response | `role` | `role` | K | | |
| notice | `type`, `id`, `title`, `summary`, `posted_at`, `posted_by`, `state`, `audience`, `final_at` | the same | K | 0 | `audience` kept (Q8h) |
| notice | `poster` | `poster_id` | R | 0 | a space's id |
| notice | `document: {store, id}` | `document: {store_id, record_id}` | R | 0 | entries as refs' (Q7) |
| notice | `raci: {responsible, ...}` | `responsible_ids`, `accountable_ids`, `consulted_ids`, `informed_ids` | R | 0 | flattened (Q6) |
| notice | `comment_by` (date) | `comments_due_on` | R | 0 | `_by` is an actor's suffix |
| notice | `supersedes` | `superseded_id` | R | 0 | |
| notice | `expires` (date) | `expires_on` | R | 0 | |
| notice | `withdrawn: {at, by, space, reason}` | `withdrawn_at`, `withdrawn_by`, `withdrawn_space_id`, `withdrawn_reason` | R | 0 | flattened (Q6) |

Out of the standard's reach, unchanged: `.anfs/store.yml`'s keys (`format`, `prefix`, `planned`,
`priorities`, `docs`, `glossary`: settings, already snake_case), space.yml's `dsm:` block, the
glossaries' `- Avoid:` lines (body labels), and the values (`<store id>:<id>`, `human:<id>`, `Q<n>`).
A store's root `index.md` (OKF's bundle fields: `okf_version`, `title`, `description`) is written
by the migration when the store has none; `index.md` and `log.md` are reserved names (OKF 7).

The one name map (Q12) is a file of dsm's (`format/names3.tsv`): the renames, the drops and the
repos' old labels, read by `dsm migrate --to 3` and by the history indexer (elk's step 3), never
copied.

### The index (schema 17 to 18)

Every table and column of `IDX_SCHEMA_SQL` (index/index.sh:128-175).

| Table now, then | Kept | Renamed (old to new) | Note |
|---|---|---|---|
| `meta`, then `internal_metadata` | `key`, `value` | | Rails' own name for it, without `ar_`. Its keys: `schema` to `schema_version`, `src_head` to `source_head`, `src_dirty` to `source_dirty`, `gen` to `generation`; `built`, `indexed_at` and `build_at` (epoch) are one instant, so one `built_at`; the rest kept (`top`, `repos_key`, `repo_paths`, `repo_list`, `scopes`, `event_cursor`, `prefixes`, `map`, `types`, `build_ms`, `build_kind`) |
| `docs` | `path`, `type`, `title`, `description`, `body` | `n` to `id`; `item` to `record_id` (what it is attached to, an item or a unit); `blob` to `blob_sha`; `"commit"` to `commit_sha`; `fm_unit` to `unit_id`; `fm_items` to `item_ids` | a document's identity is its path (FORMAT 2.9) |
| `attachments` | `path`, `part`, `type` | `item` to `record_id`; `blob` to `blob_sha`; `"commit"` to `commit_sha` | |
| `questions` | `path`, `round`, `prompt`, `options`, `state`, `value`, `note`, `asked_by`, `asked_at`, `answered_by`, `answered_at` | `n` to `id`; `k` to `position`; `item` to `record_id`; `qid` to `label` (`Q1`); `type` to `kind`; `session` to `session_id`; `blob` to `blob_sha`; `"commit"` to `commit_sha` | (Q11) |
| `notices` | `path`, `id`, `title`, `summary`, `state`, `posted_at` | `n` to the rowid; `poster` to `poster_id`; `supersedes` to `superseded_id`; `expires` to `expires_on`; `doc` to `data`; `blob` to `blob_sha`; `"commit"` to `commit_sha` | |
| `notice_qa`, then `notice_responses` | `path` | `id` to `notice_id`; `doc` to `data`; `blob` to `blob_sha`; `"commit"` to `commit_sha` | |
| `repos` | `path` | `ord` to `position`; `label` to `name`; `common` to `common_dir`; `counts` to `counted`; `def` to `default_branch`; `def_sha` to `default_branch_sha`; `refs` to `git_refs` | keyed by its path (Q11) |
| `commits` | `sha`, `merged`, `author`, `subject` | `n` to `id`; `repo` to `repo_path`; `short` to `short_sha`; `pos` to `position`; `time` to `committed_at` | its value stays epoch seconds: a name, not a type change |
| `commit_items` | `kind` | `repo` to `repo_path`; `sha` to `commit_sha`; `k` to `position`; `ref` to `record_id` (an item's id, or a catalog row's slug) | a join of commits and records, named for both |
| `commit_trailers` | `key`, `value`, `final` | `repo` to `repo_path`; `sha` to `commit_sha`; `k` to `position` | |
| `branches` | `name`, `sha` | `repo` to `repo_path`; `ord` to `position` | |
| `branch_ids`, then `branch_records` | | `repo` to `repo_path`; `name` to `branch_name`; `k` to `position`; `id` to `record_id` | a join, named for both sides |
| `events` | `id`, `time`, `type`, `subject`, `source`, `actor`, `spacepath`, `severity`, `data` | | CloudEvents' names, an outside standard's (an extension name has no `_`) (Q8) |
| `links` | `path`, `line`, `via` | `store` to `store_id`; `target` to `target_id` | |
| `ref_bad`, then `bad_refs` | `path`, `line`, `text` | | plural noun |
| `records` | `path`, `type`, `id`, `title`, `markers`, `body` | `n` to the rowid; `word` to `name` (the item's one name, Q5); `aliases` and `aliases_json` dropped (no list of names any more); `fields` to `front_matter`; `tasks_done` to `done_tasks_count`; `tasks_total` to `tasks_count`; `ids` to `names` (the FTS column of id and name); `blob` to `blob_sha`; `"commit"` to `commit_sha` | `id` is the record's own id, as in its file (Q11) |
| `record_links` | `path`, `field` | `k` to `position`; `target` to `target_id` | |
| `records_fts`, `docs_fts`, `questions_fts`, `notices_fts`, `commits_fts` | their names, the columns of their tables | follow their tables' renames | |
| (new) `record_changes` | | `id`, `record_id`, `commit_id`, `field`, `old_value`, `new_value`, `changed_at` | elk's Q16 c, built by elk's step 3 on these names; `commit_id` is `commits.id` (Q12) |

The indexes become Rails' `index_<table>_on_<columns>` (`records_id` becomes `index_records_on_id_and_path`).

Counted: 17 tables (and 5 FTS) plus `record_changes`; 4 tables renamed, 13 kept. 129 columns:
67 renamed, 62 kept; 7 new.

### The commands' names, which follow (Q13)

`--json`'s `fields` carry the new keys by construction. The derived keys follow the same rule:
`blocked_by` becomes `blocked_by_ids`, elk's `ready_next` `ready_next_ids`, `unblocks` (a count)
`unblocks_count`, and `alias` (the word) `name`; `aliases` goes (one name, Q5). The CLI's word
follows: the lists' ALIAS column is NAME, `--alias` is `--name`, "alias" in help and messages is
"name". `wim set` and `dsm update` keys, and `--where` and `--keys`, take the fields' names
(`wim set <id> unit_id=dsm`, `name=falcon`). The other flags and the ui's query words stay words
(`--unit`, `--needs`, `?unit=`). rsm's own `aka` is its follow-up's (anfs-stvz8, Q14).

## 2. The inventory

What reads or writes the names. The method: lines naming a renamed field as a key (`unit:`), an
access (`.unit`, `.fields.unit`, `I_UNIT`, `:unit`), or a quoted key; and, for the index,
dsm's column and table names. `rg -L` from the space's root, 2026-12-29. The figures are upper
bounds: the paging cursor `after:` in the sdk and the ui (about 370 lines), `"commit"` and `date:`
of other things, and core's events (`spacepath`, kept) are in them.

| Place | Files | Field lines | Index lines |
|---|---|---|---|
| dsm lib and bin (`format/*.sh`, `index/*.sh`, `bin/dsm`) | 12 | 163 | 109 |
| dsm tests (and `synth.bash`, the bench's fixture generator) | 9 | 27 | 18 |
| dsm ui plugin (views, fixtures) | 23 | 1079 | 6 |
| dsm FORMAT.md | 1 | 66 | 0 |
| dsm README, package.yml | 2 | 3 | 1 |
| wim lib and bin | 6 | 107 | 5 |
| wim tests | 9 | 39 | 3 |
| wim ui plugin | 27 | 233 | 36 |
| wim README, package.yml (`fields: [state, needs, alias, closed]`, `alias:`, `links: [after]`) | 2 | 9 | 0 |
| rsm (`aka`, its items' lists) | 6 | 17 | 1 |
| cxm | 2 | 9 | 0 |
| vrm | 2 | 3 | 0 |
| agm (its ui plugin, hooks) | 18 | 47 | 10 |
| core (lib, bin, tests; most are events' `spacepath`, kept) | 77 | 87 | 65 |
| anfsd, wsm, pcm, pmm, hrm, fleet, tsm | 27 | 60 | 4 |
| core ui (`containers/ui`, its vendored sdk aside) | 74 | 697 | 95 |
| core ui's vendored sdk (regenerated, never edited) | 57 | 660 | 87 |
| kernel docs | 3 | 8 | 0 |
| kernel skills, psm installs them (wim, dsm, orient, ...) | 2 | 2 | 0 |
| extensions skills | 3 | 3 | 0 |
| extensions packages | 50 | 76 | 5 |
| the space's `.claude/skills` (security-audit aside, its own words) | 33 | 147 | 27 |
| sdk `schema/anfs.openrpc.json` (exported) | 1 | 351 | 131 |
| sdk ruby (`generated/`, its tests) | 20 | 611 | 82 |
| sdk model | 16 | 40 | 21 |
| sdk ui-kit | 42 | 61 | 5 |
| the quire-orm spike (`git grep` on its branch: schema, `front_matter.rb`, `index.rb`, tests) | 11 | 48 | 4 |
| the document store's notes, guides, standards, GLOSSARY.md | 19 | 62 | 2 |
| hearth's plan (anfs-vpwr0: the 23 field names of `WM_ITEM_FIELDS`, its item.schema.yml) | 1 | 5 | 0 |
| seaside (anfs-2ie2u: Q4's names) | 1 | 22 | 0 |
| elk and dill-1's plan (anfs-m8uj0, its research) | 2 | 11 | 0 |
| cnfs `testbed/anfs-console` (a Rails app on anfs's commands: read only) | 27 | 65 | 1 |
| cnfs `partitia/anfs` (notes: read only) | 7 | 8 | 0 |
| rws (no tool of its reads a store; its infra's matches are other words) | 0 | 0 | 0 |
| **Total** | **588** | **4788** | **718** |

The data the migration rewrites (front matter only): the anfs store, 1222 of 1359 `.md` files
(with `v1_status` in 112), and 12 `.qa.yml`; rws, 23 of 30; cnfs, 192 of 275, and 1 `.qa.yml`;
notices, none anywhere. The spike's sandbox copies: anfs-docs 1208 and rws-docs 17 (clones at
a19a935). The bench makes its stores from `dsm/tests/synth.bash`, so the fixtures change with it.
Item bodies are not rewritten: a done item's prose is history, and an open plan that names a field
is brought up to date by its own agent when it is built (hearth, elk, seaside, pasture).

## 3. The order

In one line: the standard and FORMAT 3 decided here, then one kernel merge (migration, readers,
index 18, ui plugins), the anfs store migrated straight after it, then the sdk regenerated and
vendored, then rws's and cnfs's stores by their coordinators, then the spike. All of it before
hearth, whose schema starts on the new names.

0. **The decisions** (this item's Q1-Q16). The standard (part 4) written from the mapping, in the document
   store. Undo: a revert of its commit.
1. **Merge A, kernel**, a job of its own (`agm job path <job> kernel`), live at once on merge
   (the tools are links):
   - FORMAT.md 3: 2.1-2.12's tables on the new names, a 3 entry in 11, and 6's one section of the
     departures from OKF (OKF 8: an ADR's MADR status, an item's `state`, our bare keys,
     `decision_makers`, no per-directory `index.md`); `index.md` and `log.md` reserved (OKF 7).
   - The standard (`records/zrh8r64lhz-naming.md`) and the developer page (part 4), in the document store.
   - dsm: `format/migrate.sh` gains `--to 3`, the map one file beside it (`format/names3.tsv`,
     read by the history indexer too: Q12). It rewrites the front matter of every record,
     document, attachment, `.qa.yml` and notice, takes `created_at`/`closed_at` from git (the commit
     that added the file; the first that set done or dropped) with 14:00 local on the recorded day
     where git has none (its log counts them), rewrites `repo_names`' old labels to today's, writes
     a root `index.md` when there is none, sets `format: "3"`, and makes one commit per store with
     `--commit --item <id>`. `-n` lists each file's renames. A second run reports "already 3" and
     exits 0. A key the map does not name is left alone (`[lint: field]` reports it).
   - The readers: the rest of dsm (`format/*.sh`, `refs.sh`, `qa.sh`, `notice.sh`, `docs.sh`,
     `records.sh`, `index/*.sh` at schema 18), wim (`WM_ITEM_FIELDS`, `WM_UNIT_FIELDS`,
     `WM_KEY_ORDER`, items.sh's jq, write.sh, lint.sh, graph.sh, `package.yml`'s
     `fields`/`alias`/`links`), rsm, cxm, vrm, agm, the dsm, wim and agm ui plugins and core ui
     (on the RPC's JSON, before the sdk), the kernel skills and docs, and every test and fixture.
   - A store below 3 is refused by dsm's store resolution, one error naming `dsm migrate --to 3`.
   - Checks: the named bats files, `bats packages/dsm/tests`, `bats packages/wim/tests` and `bats
     packages/rsm/tests` (small), `tests/calls.sh`, `tests/layering.sh`, `tests/ownership.sh`,
     `anfs tool validate`, the plugins' `bin/plugin-test` and the ui's suite in its dev image
     (brief rules). New: `packages/dsm/tests/migrate3.bats`, covering every row of the map, a
     second run's no-op, bodies byte for byte, `-n` writing nothing, and a 2.6 store refused by
     `wim list` and `dsm show` with the command named.
2. **The anfs store, straight after Merge A**: `dsm migrate --to 3 --commit --item anfs-gzh5w` in the
   document store (one commit, `Dsm-Item:`), then `dsm index` (schema 18 rebuilds), `dsm validate`,
   `wim validate`. Until it runs, every wim and dsm call there is refused, the coordinator's hooks
   included: minutes, and said in the brief. Undo: `git revert` the migration commit, then Merge
   A's revert on kernel main (`git revert --no-edit <before>..<after>`), back to back; the index
   rebuilds at schema 17 by itself.
3. **Merge B, sdk** (after A, whose RPC `bin/export-schema` reads): `bin/export-schema &&
   bin/generate`, the ui-kit's readers, then `cd ruby && bundle exec rake`, `cd model && bundle
   exec rake`. Undo: a revert on sdk main.
4. **Merge C, kernel**: `containers/ui/bin/vendor-sdk <sdk> main`, the ui's suite, the plugins'
   tests. The live ui is restarted only after C (the person's or the coordinator's, never the
   job's). Undo: a revert of C, then the ui restarted.
5. **rws's store, then cnfs's**, each its own tier-3 go (a write in rws-io's or cnfs's repo beyond
   `.anfs`). Each space's coordinator runs `dsm migrate --to 3 --commit` on its own store; a
   register notice names rws/technical and cnfs/technical Responsible (Q15). cnfs's
   `testbed/anfs-console` (27 files) is cnfs's own item. Their tools refuse their stores between
   Merge A and their migration, so A's merge waits until both coordinators have the command. The
   second Mac's stores are the person's (another host). Undo: a revert of the migration commit,
   in their store, by them.
6. **The spike** (sdk branch `quire-orm`, never merged): `schema/items.schema.json` on the new
   names (`unit_id`, `after_ids`, `epic_id`, `created_at`, `closed_at`, `name`, `repo_names`,
   `generated: {by, at}` as OKF's map, refs' `{store_id, record_id}`). The attributes keep the keys' names, which are now Rails' (seaside
   Q4); the associations keep theirs (`item.unit`, `after_items`). Then `index.rb` on the index's
   18 names, `test/*.rb`, and the sandbox rebuilt: its anfs-docs and rws-docs copies re-cloned
   from the migrated stores, `bin/seed`, `bin/sandbox` (`agm job path quire-orm scratch -p`).
   Undo: the branch's commit reverted, the old clones re-cloned at a19a935.
7. **Then hearth** (anfs-vpwr0): its `item.schema.yml` written on the new names from its first
   version; its Plan's "23 names of `WM_ITEM_FIELDS`" read from FORMAT 3. elk's step 3 (`wim stats
   show`, `record_changes`) is built on the new names; dill-1's steps 1-2 may land before or after
   this, and their new keys (`ready_next`, `in_scope`, `recommended`, `reason`) are named by the
   standard either way.

**The smoke** (padlock, anfs-60e8g, Q16), after A and before 2, on a scratch clone of the store at
the commit then current, in hearth's `pinned.sh` isolation (a temp HOME, the stubs, events off):
the front matter of twenty items saved; `dsm migrate --to 3 -n`, then the migration, then again
(nothing); every file's body hashed before and after (equal); the twenty diffed against the map
(only its renames); OKF's validator once on the copy, from a local checkout if it runs offline
with no install (OKF 10); `wim create`, `wim update state=ready`, `wim log create` (new keys only),
`wim validate` and `dsm validate` (no fail, main's warns); `wim show`, `wim list --json` and `dsm
show --json` of three items against main's on the unmigrated clone, the names mapped (equal). The
same on rws's and cnfs's clones before their go.

**The timings** (padlock Q17), best of 3, the raw rows in the job's scratch `timings/`:
(a) `packages/wim/bench/run -r 3` at 1k and 5k, and dsm's `bench/scale` (its `run` fails on main:
anfs-f6vqn); (b) the pinned set (hearth's, on a pinned clone): main's checkout on the 2.6 clone
against the branch's on the same clone migrated, the reads, the three writes and `wim item
validate --staged`; (c) the live set under `ANFS_JOB` after A, reads only, and the ui's pages warm
after C. New: the migration's own time on the pinned clone (1222 files: a budget of 60 s) and the
index's full rebuild at schema 18 against 17's (within 25%). A read over 25% slower stops that
merge for the person.

## 4. The developer page, and the standard's place

The standard: `records/zrh8r64lhz-naming.md`, type `standard`, unit dsm (`dsm doc create --type
standard --unit dsm "Naming: front matter and metadata, Rails conventions"`; the store keeps two
standards there today). It opens "For developers of anfs's document stores, their tools and every
reader of them." It holds the rules, the exceptions this item settles (CloudEvents' names, actors'
`_by`, composite references, `type`), and the mapping as its reference table. `decisions:` names
this item's log. Written once Q1-Q16 are answered, before Merge A.

The page: a sibling of `records/b9jp836k47-job-sandbox-for-developers.md`, at
`records/36bqb2xr9p-document-store-internals-for-developers.md`, type `guide` (FORMAT 2.9.1: "how something
works inside"), unit dsm. Its outline:

1. In one line: a store is files in git, and dsm's index is a cache of what they and git say.
2. Front matter and metadata: what a person writes (the truth, Quire's types; wim's and dsm's
   fields) against what is derived (progress, blocked, depth, backlinks, the successor, a field's
   history), which tool owns each, and why derived data never goes in a file. Examples:
   `state`/progress, `created_on`/`record_changes.changed_at`, `superseded_ids`/the successor.
3. The files: a store's layout, a record's file and its sidecars, what is generated and committed
   (a unit's list), the trailer.
4. The index: where it is (`~/.cache/anfs/tools/dsm/<store id>.sqlite3`); its tables in groups
   (records and documents; git's repos, commits, trailers and branches; references; questions and
   notices; events; full text; history); how it is built (a full build against an update from what
   changed, `internal_metadata`'s keys) and rebuilt (a schema version, `dsm index --rebuild`); read
   across stores (ATTACH); read by dsm only, every other tool through its commands (anfs-860hm
   Q5).
5. The naming standard, a summary linking `records/zrh8r64lhz-naming.md`.
6. Changing a field: Quire's schema, FORMAT, the migration's map, the readers, the index's schema
   version, what lint checks.
7. Its limits today, and the code to read first (`format/*.sh`, `index/index.sh`, wim's
   `wim.sh`).

Written by Merge A's job once A lands, in the document store, with this item's trailer.

## 5. Questions

**Decided:** (the person, 2026-12-29) Q2 b, revised: `created_at` and `closed_at` (documents' `date` too: `created_at`), exact instants from now on (ISO 8601 with offset); the migration takes past times from git (the commit that added the file; the first that set done or dropped), falling back to 14:00 local on the recorded day where git has none, its log counting the fallbacks. Q5 revised: `alias` becomes `name`, one word (a string), and the old names (`secrets/04`, `factory-e2e/04`, format 1's, catalogs', bug reports' ids) are dropped, kept only in git: no `former_names`; the glossary term "alias" becomes "name" (alias under its Avoid), the CLI's words and `--json`'s `word` follow as `name`; title and name side by side is no confusion (the person). Q1 yes (FORMAT 3). Q4 keep `needs` (`requires` and `waiting_on` weighed: needs says the item waits on the person, requires reads as a prerequisite, which `after_ids` is). Q6 yes. Q7 taken again after the rest. Q8 split into Q8a-Q8h at the person's asking (below); Q8b yes: the events table keeps CloudEvents' names (the spec). The OKF evaluation's recommendations 1-10 yes (y all; the attachment `.research.md`): the standard's first rule is that OKF's fields keep OKF's names and shapes, Rails for the rest; so `type` kept (Q8a: OKF requires it); `generated: {by, at}` and `verified: [{by, at}]` kept as OKF's maps, a named exception like CloudEvents (Q6 reversed for these two; our own maps still flatten); `generated.at` takes OKF's meaning, the last meaningful change, and `created_at` is the creation; OKF's `x-` prefix kept, `x-anfs-<name>` for shared keys (Q10's `x_` reversed); `superseded_by` kept, out of Q9's drops; actors in OKF's form (`<harness>/<version>`, `human:<id>`, `process:<id>`); a root `index.md` per store, `index.md` and `log.md` reserved; FORMAT 3 lists its remaining departures from OKF in one section; `stale_after`, `sources` and OKF's trust levels filed as ideas; OKF's validator run once in the migration's smoke. Q8c yes: `_by` kept with OKF's actor strings; actors as records an idea, revisited at fleet. Q8d yes: `repos` becomes `repo_names`, the migration rewriting old names to today's labels (kernel, extensions). Q8e yes: `tags` kept (OKF's). Q8f yes: `issue` dropped (no file uses it). Q8g yes: `assignee` dropped (no file uses it). Q8h yes: `audience` kept. Q9 yes: `report`, `v1_status` and `milestones` dropped (`superseded_by` kept, above). Q10 yes: `decision_ids`, `superseded_ids` (the newer document's; OKF's `superseded_by` stays on the older), `decision_makers`. Q11 yes. Q12 yes. Q15 yes. Q16 yes: "metadata" a developers' term beside "front matter". Q17 yes (new, the person asked): OKF's validator in the release manager's checks (vrm's release steps), on each store's format and the sdk's schema, a fail blocking the release, once it is confirmed to run offline and safely.

Q14 yes, the split: the shared keys (type, title, description, created_at, generated, item_ids) change in this merge; rsm's, vrm's and cxm's own keys each a follow-up item, filed now, after this item and before hearth (anfs-vpwr0). Q3 yes: `after_ids`. Q13 yes. Q7 yes: `refs` (and a notice's `document`) an array of maps `{store_id, record_id}`, the string form `<store id>:<id>` still read; one reference alone would be fields, a list of them is this (the person).

**Decided:** (the person, 2026-12-29) Q15 amended: anfs/technical's coordinator migrates rws/technical's and cnfs/technical's stores itself, not their coordinators: the person takes rws/technical's session offline for the migration (cnfs/technical's has none running), the coordinator runs `dsm migrate --to 3` on each store here (each a tier-3 write in their repos, its own go at the time), the person restarts rws/technical, and a note tells it what changed only if its work needs it. Two tags (the person): tag 1 when the updater and lizard land (BP1's fresh install); tag 2 with this, its migrations, the spike and the ui on the models, which BP1 takes through its updater.

**Decided:** (the person, 2026-12-29) the go for the migrations of rws/technical's and cnfs/technical's stores: rws/technical's session is suspended; as soon as Merge A lands and this store is migrated, the coordinator migrates both (`dsm migrate --to 3`, validated), then tells the person, who brings rws/technical back up.

**Decided:** (the person, 2026-12-29) Merge A pre-approved: the coordinator merges it as soon as the agent reports, unless its report shows a bug, a failing test that is not a known fail on main, or a trial migration that does not validate; then it is the person's.

1. **The version.** Renaming fields breaks every reader of 2.x, so FORMAT 3, not 2.7. Quire 1
   (hearth) encodes 3. Rec: yes.
2. **Dates or times.** `created`, `closed` and documents' `date` are whole days today. a) They
   become dates, `created_on` and `closed_on` (one name for every dated document), and the exact
   instant is metadata (`record_changes.changed_at`; the index may derive `created_at` and
   `closed_at` from git). b) They become datetimes, `created_at`, with times the migration would
   have to invent for 1,400 files. Rec: a.
3. **`after` becomes `after_ids`.** Rails would derive `after_item_ids` from `has_many
   :after_items`; `after_ids` keeps the format's word (FORMAT 7.1) and is the brief's own example.
   seaside's association stays `after_items` (the paging cursor is `after`). Rec: `after_ids`.
4. **`needs: person` is kept**, an enum (Rails' `enum` attribute takes a plain noun), its list form
   still open to a second need. The alternative is `needs_person: true`, a boolean that touches the
   flag, the marker's lint and the ui. Rec: keep.
5. **`alias` becomes `aliases`.** It is a list, and `alias` is a Ruby keyword, so no model can have
   an `alias` attribute. The derived word is `word` (the index has it already), and `--json`'s
   `alias` becomes `word`. Rec: yes.
6. **No nested maps for pairs.** `generated: {by, at}` becomes `generated_by` and `generated_at`;
   `verified` becomes `verified_by` and `verified_at`, the latest review, with earlier ones in
   `record_changes`; qa's `asked_by: {harness, session}` becomes `asked_by` and `session_id`;
   notices' `raci` and `withdrawn` flatten too. OKF's `generated` map becomes a mapping (FORMAT 6),
   and no adapter is built. Rec: yes.
7. **Composite references across stores.** Rails has no rule for a reference that is a pair. `refs`
   and a notice's `document` keep their names; their entries' `{store, id}` become `{store_id,
   record_id}`; the one-string forms (`<store id>:<id>`) stay. Rec: yes.
8. **Kept on purpose?** Split (the person, 2026-12-29), one question each:
   - 8a. `type` (a record's or document's class: item, unit, research, note...): the person would avoid
     `type` in front matter unless the sdk implements STI. Open.
   - 8b. The events table's CloudEvents names (`type`, `time`, `source`, `subject`, `spacepath`):
     kept, the spec's. Decided yes.
   - 8c. `_by` for an actor (`posted_by`, `answered_by`, `generated_by`): actors are no store's
     records yet; whether they should be is to explore first. Open.
   - 8d. `repos` (repo paths). Open.
   - 8e. `tags` (plain words). Open.
   - 8f. `issue` (an outside tracker's reference). Open.
   - 8g. `assignee` (an actor). Open.
   - 8h. `audience` (who a document is for). Open.
9. **Dropped by the migration.** `report` (its value moves into `aliases`, where it is read
   already), `v1_status` (112 anfs files; the values stay in git), `milestones` (no store uses it;
   epics replace it) and `superseded_by` (derived, so metadata; no store writes it). Rec: yes.
10. **Documents' references.** `decisions` becomes `decision_ids` and `supersedes` `superseded_ids`
    (a document's id is its path; a unit decision's its anchor), a notice's `supersedes`
    `superseded_id`, `decision-makers` `decision_makers`, and OKF's `x-<name>` becomes `x_<name>`
    (no store uses one). Rec: yes.
11. **The index's keys.** A table's `id` is a record's own id where it has one (`records`,
    `notices`: text, as in its file, so `unit_id` in a file and in the index hold the same value);
    the integer `n` there becomes SQLite's rowid (the FTS tables' `content_rowid`). A table with
    no id of its own gets `id INTEGER PRIMARY KEY` in place of `n` (`docs`, `questions`,
    `commits`). A column naming a table keyed otherwise is `<singular>_<key>` (`repo_path`,
    `commit_sha`, as Rails' `foreign_key:`/`primary_key:` allow). `k`, `ord` and `pos` become
    `position`, counts take `_count`, `meta` becomes `internal_metadata`, and a question's `Q1` is
    `label`. Rec: yes.
12. **A field's history across the rename.** The migration commit changes every key, so
    `record_changes` would record 1,222 false changes. The indexer reads the commits before a
    store's FORMAT 3 commit through the migration's map: one map in one file, read by `migrate`
    and by the history indexer only. The migration commit records no change. Rec: yes.
13. **The commands' names follow** (1, "The commands' names"): `--json`'s derived keys
    (`blocked_by_ids`, `ready_next_ids`, `unblocks_count`, `word`), rsm's `aka`, and `wim set`'s,
    `dsm update`'s, `--where`'s and `--keys`' field names, in the same merge, so the sdk's
    attributes have one name each. The flags and the ui's query words stay. Rec: yes.
14. **Reports', releases' and contexts' own keys.** Their shared keys (`created_on`,
    `generated_*`, `item_ids`) follow in FORMAT 3. Their tools' own keys (rsm's `window: {from,
    to}`, `counts`, `scores`; vrm's `steps`, `parts`; cxm's) are a follow-up item for each tool, as
    Quire takes their families (hearth Q2). Rec: yes.
15. **The order and who migrates.** This lands before hearth (hearth's `after:` gains this item)
    and before elk's step 3. It goes as one kernel merge, with the anfs store migrated straight
    after it. rws's and cnfs's coordinators each run the migration on their own store, each under
    its own tier-3 go, told by a register notice that names both Responsible. The merge waits until
    both have the command. Rec: yes.
16. **The word "metadata".** The developers' glossary avoids it: there it is a wrong word for
    `meta`, the `meta:` part of a package's `package.yml` (anfs-pfjaa Q37). The decision uses
    "metadata" for what dsm derives from the files and git into its index. a) "metadata" becomes a
    developers' term with that meaning, beside a new "front matter" term (what a person writes,
    Quire's), and `meta` keeps "manifest" under its Avoid. b) Another word for the derived data
    ("derived data", "the index's data"), so "metadata" stays avoided. Each term goes in the
    developers' `GLOSSARY.md`, written once you answer (domain-modeling). Rec: a, since it is your
    word and Rails' (`internal_metadata`).

Q18 answered (the person, 2026-12-29: Q18 a, below); nothing waits on the person.

18. **cnfs's engagement registers named `index.md`.** FORMAT 3 reserves `index.md` for the
    store's root (OKF recommendation 7, decided): any other `index.md` is a `reserved` fail of
    `dsm validate`. cnfs's experts unit keeps each engagement's register as
    `experts/<engagement>/index.md` (one today, `experts/e1-marketing/index.md`, named in
    `experts/README.md`, its `brief.internal.md`, the experts unit and cnfs-oryu). Migrated,
    cnfs's store fails validate on it. a) The coordinator renames it `register.md` in cnfs's
    migration step (one commit after the migration's, its four mentions changed with it, the
    experts unit's convention with them); b) `reserved` becomes a warn, and cnfs renames it when
    it chooses. Rec: a.

**Decided:** (the person, 2026-12-29) Q18 a: the coordinator renames cnfs's `experts/e1-marketing/index.md` to `register.md` in cnfs's migration step, its mentions with it.

## Log

### 2026-12-29

- Q18 a (the person, 2026-12-29, already decided): cnfs's engagement register is register.md; done in cnfs/technical's store (experts/e1-marketing/register.md, no index.md left).
- Step 6, the spike: sdk branch quire-orm rebased on main 065cc7d (fd2df77, clean), then 5269fa9 (not merged, the person's spike): schema, attributes, SQLite index and times on FORMAT 3's names (item.unit, item.after_items, epic.parent kept), sandbox variables after the renames; 101 tests pass, RuboCop as the branch was. Sandbox rebuilt from clones of the migrated anfs and rws stores (1052 and 52 items), seeded, bin/bench run on every adapter; README's try-it steps updated. Its commits carry Dsm-Item: anfs-2ie2u only, so acorn's done is not held by the unmerged branch.
- Merge C merged (kernel 306ac1cd, ff-only from fa7e4e28): the ui vendors sdk 065cc7d (452226f1); the wim and dsm ui plugins read the typed fields by FORMAT 3's names (74c04ac2, 306ac1cd: name, unit_id, after_ids, blocked_by_ids, unblocks_count, created_at/closed_at, the task counts, item_ids, decision_ids, poster_id; the Assignee filter and Also found by gone), their fixtures FORMAT 3's output. ui suite 413 runs, the 4 fails main has (StatusMeaning, HelpContents, AppRunningJob, AppActions; telemetry_test's request log flaky on main too); wim plugin 115 runs and dsm 41, each main's one fail; agm, core plugins as main; RuboCop clean. The live ui is not restarted (the coordinator's).
- cnfs/technical's store migrated (eb04f0e, 184 files, 3 times at the fallback), its register renamed register.md per Q18 a (9d722b3, 7 mentions), units rendered (a07c465); dsm and wim validate clean; cnfs/technical told (agm note).
- Merge B merged (sdk 065cc7d, ff-only from e35bfb4): the schema and stubs regenerated from kernel fa7e4e28 (FORMAT 3's keys; anfs upgrade -y/--tonight, anfs updates show|update, the --now/--policy methods gone), and a result field named as an object method is <name>_ (config list's class is class_; Result.wire_key). sdk ruby 96 runs 0 failures (RuboCop's 2 line-length offenses in fake.rb and fake_test.rb are main's), model 32 runs 0 failures, RuboCop clean; the ui-kit reads no renamed key.
- Merge A merged by the coordinator under the person's pre-approval (rebased on 5fa31404; vrm 44/44, dsm 110/110, wim 70/70, upgrade 27/27): kernel fa7e4e28. Migrated: anfs/technical's store (34ea590, 1280 files, 125 times at the fallback; units 30e701a; dsm validate 0 fails, wim validate 21 warns), rws/technical's (401e91a, ee4e3d7; clean); rws/technical told (agm note 4ee67219). cnfs/technical's waits for Q18. Merge B and C in job acorn-bc.
- Merge A built on kernel branch acorn (9 commits, rebased on main 58c51733, not merged): FORMAT 3, names3.tsv and dsm migrate --to 3, the index at schema 18, dsm, wim, the ui plugins' keys, rsm/vrm/cxm/agm, docs, skills; dsm 110/110, wim 70/70. Trial on copies: anfs 1276 files in 15 s, 125 times at the 14:00 fallback (16 days), validate clean; rws 55 files, 0; cnfs 184 files, 3 (1 day), its index.md register a reserved fail (Q18). Filed anfs-qlnau, anfs-y2mkd, anfs-0443o.
- The mapping, the commands' names and the Plan brought to the Decided line before Merge A: OKF's type, generated, verified, x- and superseded_by kept; created_at and closed_at from git; name for alias, no former names; repo_names; issue and assignee dropped; after_ids; refs as {store_id, record_id}; the one name map a file (names3.tsv); a root index.md and the reserved names in Merge A.
- state: draft → ready (claude)
- OKF v0.3 checked against FORMAT 3 (research attachment): a FORMAT 3 store stays a conformant OKF bundle; keeping type, generated/verified as OKF's maps, the x- prefix and superseded_by keeps OKF's meaning; 10 recommendations there.
