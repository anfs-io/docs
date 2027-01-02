---
type: document
kind: standard
id: zrh8r64lhz
name: naming
title: "Naming: front matter and metadata, Rails conventions"
description: "One naming standard for a document store's front matter and dsm's index: Rails' conventions, OKF's fields as OKF names them, and the named exceptions"
status: stable
unit_id: 1y234rcrkc
item_ids: [anfs-gzh5w]
generated: {by: claude-code, at: "2026-12-29T11:40:00+08:00"}
created_at: "2026-12-29T11:39:11+08:00"
---

# Naming: front matter and metadata, Rails conventions

For developers of anfs's document stores, their tools and every reader of them.

One standard names both what a person writes and what dsm derives: a store's **front matter**
(Quire's format, kernel `packages/dsm/FORMAT.md` 3: the truth, in the files) and its
**metadata** (what dsm derives from the files and git into its index, SQLite only, never written to
a file). The person decided it on 2026-12-29 (acorn, [anfs-gzh5w](anfs-gzh5w-one-naming-standard-rails-conventions.md)), with the OKF evaluation's
ten recommendations ([its research](anfs-gzh5w-one-naming-standard-rails-conventions.research.md)). How the two are kept is the
[developer page](36bqb2xr9p-document-store-internals-for-developers.md).

## The rules

1. **OKF's fields keep OKF's names and shapes.** A key OKF v0.3 defines is written as OKF writes
   it, whatever the rules below would make of it: `type`, `generated: {by, at}`, `verified:
   [{by, at}]`, `status`, `tags`, `superseded_by`, the `x-` prefix. Rails' conventions name the
   rest.
2. **snake_case**, every key and every column: `decision_makers`, never `decision-makers`.
3. **A record's own key is `id`.** In the index, a table's `id` is the record's own id where it has
   one (as in its file: text); a table with none gets `id INTEGER PRIMARY KEY`.
4. **A reference is `<singular>_id`, a list of them `<singular>_ids`**: `unit_id`, `item_ids`,
   `poster_id`, `after_ids` (the format's word kept, not `after_item_ids`). A column naming a
   table keyed otherwise is `<singular>_<key>` (`repo_path`, `commit_sha`), as Rails'
   `foreign_key:` and `primary_key:` allow.
5. **A datetime is `_at`, a date `_on`**: `created_at`, `closed_at` (quoted ISO 8601 with an
   offset), `comments_due_on`, `expires_on`.
6. **A boolean has no `is_`**: `counted`, `final`, `merged`.
7. **An actor is `<verb>_by`**, its value OKF's actor string (`<harness>/<version>`, `human:<id>`,
   `team:<id>`, `process:<id>`): `posted_by`, `answered_by`, `withdrawn_by`.
8. **A count is `_count`, a place `position`**: `unblocks_count`, `tasks_count`; never `k`, `ord`
   or `pos`.
9. **Tables are plural; a join table is named for both sides**: `commit_items` (commits and
   records), `branch_records`; the store's own settings table is Rails' `internal_metadata`.
10. **An index is `index_<table>_on_<columns>`**: `index_records_on_id_and_path`.
11. **No nested map for a pair of our own**: `asked_by` and `session_id`, not `asked_by:
    {harness, session}`; a notice's four roles `responsible_ids`, `accountable_ids`,
    `consulted_ids`, `informed_ids`; `withdrawn_at`, `withdrawn_by`, `withdrawn_space_id`,
    `withdrawn_reason`. OKF's maps stay maps (rule 1).
12. **The commands say the fields' names.** `--json`'s `fields` carry the front matter's keys; a
    derived key follows the same rules (`blocked_by_ids`, `unblocks_count`, `ready_next_ids`, `name`);
    `wim set` and `dsm update` take a field by its name (`wim set <id> unit_id=dsm`). A flag and the
    ui's query words stay words: `--unit` filters `unit_id`, `?unit=`.

## The named exceptions

- **OKF's fields** (rule 1): `type` (the only key OKF requires; a record's class, never Rails'
  STI column), `generated` and `verified` as OKF's maps (`generated.at` OKF's last meaningful
  change; `created_at` the creation), `status` (settledness, never work state), `tags`,
  `superseded_by` (on the older document; `superseded_ids` on the newer one), `x-<name>` (a key
  another tool shares is `x-anfs-<name>`).
- **CloudEvents' names** in the index's `events` table: `id`, `time`, `type`, `subject`, `source`,
  `actor`, `spacepath`, `severity`, `data`, the spec's (an extension name has no `_`).
- **Actors are strings, not records**: `_by` holds OKF's actor string; actors as records are an
  idea for fleet.
- **A composite reference across stores** is a map, `{store_id, record_id}`; `refs` (and a
  notice's `document`) keeps its name as an array of them, the string form `<store id>:<id>` still
  read. One reference alone would be a `<singular>_id` field.
- **`needs: person`** stays an enum, not a boolean (`needs_person`): the item waits on the person.
- **The kinds register's `alias:` key** in a package's `package.yml` (the rule dsm follows for the
  fields that hold a record's name) keeps its name: it is a declaration's key, and `name:` is the
  kind's own name there. Only the item's field is renamed.
- **Out of reach**: `.anfs/store.yml`'s settings (`format`, `prefix`, `planned`, `priorities`,
  `docs`, `glossary`: already snake_case), space.yml's `dsm:` block, the glossaries' body labels
  (`- Avoid:`), and the values (`<store id>:<id>`, `human:<id>`, `Q<n>`).

## The front matter (FORMAT 3)

R renamed (or dropped), K kept. "In use" counts files with the key in the anfs / rws / cnfs stores
when the standard was decided.

| Record | Before 3 | FORMAT 3 | | In use | Note |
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


The one name map is a file of dsm's, `format/names3.tsv` in anfs/dsm: the renames, the drops and
the repos' old labels (`core` to `kernel`, `stack` to `extensions`), read by `dsm migrate --to 3`
and by the history indexer, which reads a store's commits before its format 3 commit through it.
No old name lives anywhere else.

## The index (schema 18)

| Table before 18, then | Kept | Renamed (old to new) | Note |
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


## The commands' keys

- `wim list` and `wim show`: `name` (was the word's `alias`; the list `aliases` is gone),
  `unit_id`, `after_ids`, `created_at`, `closed_at`, `repo_names`, `blocked_by_ids`,
  `unblocks_count`, `done_tasks_count`, `tasks_count`; a document's entry `created_at`. `assignee`
  is gone. The list's column is NAME.
- `wim graph show`: `unit_id`, `after_ids`, `blocked_by_ids`, `unblocks_count`.
- `dsm record list` and `show`: `name`, `done_tasks_count`, `tasks_count`; a document's
  `created_at`, `unit_id`, `item_ids`, `decision_ids`, `superseded_ids`.
- `dsm doc list`: `unit_id`, `item_ids`, `decision_ids`, `superseded_ids`, `created_at` (DATE is its
  day, a derived column).
- `dsm question list`: `record_id`, `kind`, `session_id`. `dsm notice list` and `show`:
  `poster_id`, `responsible_ids`, `consulted_ids`, `informed_ids`, `comments_due_on`,
  `expires_on`, `superseded_id`.
- Derived keys not yet renamed (`blocks`, `merged`, `unmerged`, `pending`) follow the rules when
  their tool next changes them. rsm's, vrm's and cxm's own keys are their follow-ups (anfs-stvz8,
  anfs-59uxm, anfs-lafvf).

## Changing a name

A name changes in Quire's schema, FORMAT.md, the migration's map, the readers and the index's schema
version together, in one kernel merge, and every store is migrated straight after it (FORMAT.md 11).
Nothing is in production: no reader of both names, no shim.
