---
type: document
kind: guide
id: 36bqb2xr9p
name: document-store-internals-for-developers
title: "A document store's internals, for developers"
description: "What a document store is inside: front matter against metadata and who owns each, the files, dsm's index (its tables, how it is built and rebuilt, read by dsm only), the naming standard, changing a field, and the code to read first."
status: stable
unit_id: 1y234rcrkc
item_ids: [anfs-gzh5w]
generated: {by: claude-code, at: "2026-12-29T11:45:00+08:00"}
created_at: "2026-12-29T11:39:12+08:00"
---

# A document store's internals, for developers

Since 2026-12-29 (acorn, [anfs-gzh5w](anfs-gzh5w-one-naming-standard-rails-conventions.md): format 3 and index schema 18). A sibling of
[a job's sandbox](b9jp836k47-job-sandbox-for-developers.md). For a person's side, kernel's
`docs/guides/dsm.md`; for the rules, kernel `packages/dsm/FORMAT.md`; for the names,
[the naming standard](zrh8r64lhz-naming.md).

## 1. In one line

A store is Markdown and YAML files in git, and dsm's index is a cache of what those files and git
say: deleting the index loses nothing.

## 2. Front matter and metadata

Two kinds of data, never mixed:

- **Front matter** is what a person (or an agent for them) writes at the top of a record or a
  document: the truth, in the file, Quire's types (FORMAT.md 2). An item's `state`, `unit_id`,
  `after_ids`, `created_at`, `name`; a document's `type`, `superseded_ids`. Each record kind's
  fields are its tool's: an item's and a unit's are wim's (its `package.yml`'s kinds), a
  document's, a question's and a notice's dsm's. dsm's store engine writes the bytes for every one
  of them (`dsm record create|update`), and no tool reads another's files: it asks the owner's
  commands (anfs-860hm Q5).
- **Metadata** is what dsm derives from the files and git into its index: an item's progress
  (active, merged), blocked, its depth, what names it (backlinks), a superseded document's
  successor, a field's history (`record_changes`, elk's step 3). It lives in SQLite only and is
  never written to a file: written down, it would be a second truth that drifts.

Three pairs show the line: `state` (written: the intent) against progress (derived from the
trailers); `created_at` (written: the creation) against `record_changes.changed_at` (derived: when
each field changed); `superseded_ids` (written on the newer document) against the successor
(derived for the older one; OKF's `superseded_by` kept only when someone wrote it).

## 3. The files

- **The layout** (FORMAT.md 1): `units/<unit>.md`, `items/<id>-<slug>.md`, the documents' homes
  (`adr/`, `standards/`, `notes/`, `guides/`, `reports/`, `releases/`, `context/`), `GLOSSARY.md`,
  the root `index.md` (OKF's bundle fields), `.anfs/id` and `.anfs/store.yml` (the store's own
  settings, its `format:`).
- **A record and its sidecars**: anything in `items/` starting with `<id>-` is the item's: its
  `.log.md`, its `.research.md` and other attachments, an attachment directory; `<id>.qa.yml` its
  questions (FORMAT.md 2.10), written by dsm only.
- **What is generated and committed**: a unit's list of its items, between its `dsm:items`
  markers (`wim unit render`), and `.anfs/commits-map.tsv`. Nothing else generated is committed.
- **The trailer** `Dsm-Item: <id>` on every commit for an item, in any repo of the space, is how
  its progress is known.

## 4. The index

- **Where**: one SQLite database per store, `~/.cache/anfs/tools/dsm/<store id>.sqlite3` (the id
  is `.anfs/id`), never in the repo. `dsm index --path` prints it; `dsm index show` its state.
- **Its tables, in groups** (schema 18, the standard's names):
  - records and documents: `records` (a record of a type dsm keeps: its id, `name`, title, its
    front matter whole as JSON in `front_matter`, markers, `done_tasks_count`, `tasks_count`,
    body), `record_links` (its fields' references), `docs`, `attachments`;
  - git: `repos` (the store's tree and the store itself), `commits`, `commit_trailers`,
    `commit_items` (the `Dsm-Item:` ones as progress reads them), `branches`, `branch_records`;
  - references: `links` (what each file names, its `store_id` and `target_id`), `bad_refs`;
  - questions and notices: `questions`, `notices`, `notice_responses`;
  - events: `events`, the event log's lines of the store's spaces, in CloudEvents' names;
  - full text: `records_fts`, `docs_fts`, `questions_fts`, `notices_fts`, `commits_fts` (FTS5);
  - history: `record_changes` (id, `record_id`, `commit_id`, field, `old_value`, `new_value`,
    `changed_at`), filled by elk's step 3;
  - and `internal_metadata`, what the index was built from.
- **How it is built**: every read brings it current first, cheaply (one git status of the store,
  one for-each-ref per repo, one stat of the event log), and reads again only what changed: the
  paths changed since the indexed HEAD and those dirty now or then, a repo's commits since its
  default branch was indexed, the event log from its cursor. One transaction, guarded by a
  `generation`: a refresh another finished first is thrown away and done again. A full build
  (no index, another schema, `--rebuild`) is made aside and moved in.
- **`internal_metadata`'s keys**: `schema_version`, `source_head`, `source_dirty`, `generation`,
  `built_at`, and `top`, `repos_key`, `repo_paths`, `repo_list`, `scopes`, `event_cursor`,
  `prefixes`, `map`, `types`, `build_ms`, `build_kind`. A change of the stores' prefixes, the
  commits' map or the record types declared (the kinds register) reads it all again.
- **Rebuilt**: a new schema version rebuilds it by itself on the next read (no index data
  migrates); `dsm index --rebuild` does it by hand.
- **Read across stores**: a reader ATTACHes every store's index to find what names a record
  (refs.sh: backlinks, a notice's statuses).
- **Read by dsm only**: every other tool asks dsm's commands (`--json`), never the database
  (anfs-860hm Q5).

## 5. The naming standard

One standard names front matter and metadata alike: snake_case, `id`, `<singular>_id` and
`_ids`, `_at` and `_on`, booleans without `is_`, `_by` for an actor, plural tables, a join named
for both sides, and OKF's fields as OKF names them (`type`, `generated`, `verified`, `x-`,
`superseded_by`). The rules, the named exceptions and the full mapping are
[the standard](zrh8r64lhz-naming.md).

## 6. Changing a field

1. Quire's schema and FORMAT.md say the field: its name by the standard, its type, its rule and
   its lint.
2. A rename goes in the one name map, `format/names3.tsv` (a later format a map of its own), and a
   migration (`dsm migrate --to <n>`) rewrites every store's front matter in one commit, bodies
   byte for byte.
3. The readers switch in the same kernel merge: dsm's `format/*.sh`, wim's `WM_ITEM_FIELDS` and
   jq, the ui plugins, the skills, the tests and fixtures; a store below the format is refused, the
   migration named (no reader of both names).
4. A new or renamed column moves the index's schema version (`IDX_SCHEMA`); the next read
   rebuilds it.
5. `dsm validate` (`[lint: field]` names an unknown key) and `wim validate` over every store after
   its migration.

## 7. Its limits today, and the code to read first

- `record_changes` is empty until elk's step 3 builds it; history before a store's format 3
  commit is read through `names3.tsv`.
- The store engine still reads items' fields itself in places (`format/format.sh`'s loader) rather
  than asking wim: the dashed arrows of kernel's `docs/architecture/document-layers.md`.
- Read first: `packages/dsm/home/.local/lib/anfs/tools/dsm/format/format.sh` (the loader, lint),
  `format/records.sh` (the store engine: types, find, create, update), `index/index.sh` (the
  schema, freshness, the build), `format/migrate.sh` (the migration), and wim's
  `packages/wim/home/.local/lib/anfs/tools/wim/wim.sh` (its fields and what it derives).
