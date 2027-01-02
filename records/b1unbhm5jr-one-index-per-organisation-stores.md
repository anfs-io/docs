---
type: item
id: b1unbhm5jr
title: "One index per organisation: stores.sqlite3, a table per schema, records keyed by store and id"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: pewter
created_at: "2027-01-02T18:47:41+08:00"
blocked_by_ids: [ztg5mmiqo0]
generated: {by: claude, at: "2027-01-02T18:47:42+08:00"}
---

# One index per organisation: stores.sqlite3, a table per schema, records keyed by store and id

## What

The person, 2027-01-02, after feeds (rhino nz6w7f3k91): instead of one SQLite index per document store (~/.cache/anfs/tools/dsm/<store-id>.sqlite3), one per organisation: ~/.cache/anfs/organizations/<org>/stores.sqlite3 (the paths register's organization cache), holding every store of the organisation's spaces. Each schema is a table with a `store_id` column; records are keyed (store_id, id) and reference each other with composite keys, so an organisation's spaces can depend on each other in SQL (marketing waiting on technical's epic). Not one database for all organisations: intermingling them is wrong even in a cache, and the organisation is the right boundary. Across organisations, references stay as today (unresolved when the other store is not here).

## Spec

Read against beret-engine (kernel b1666355: gadget 1o6wghg85q's schema-driven loader, bobbin 0ny367akjt's `dsm index validate`). Paths are the kernel's. Q1 and Q2 answered yes; Q3 to Q5 below.

### The file, its scope and the register

- The paths register (`distro/lib/anfs/paths`) shall have `stores  cache  organizations/<org>/stores/<store>.sqlite3|organizations/<org>/stores.sqlite3  -- A document store's index: its organisation's file, or the store's own under the store scope`. The cache's directories are the scope: its root the machine (`feeds.sqlite3`, rhino), `organizations/<org>/` an organisation (`stores.sqlite3`), `tools/<tool>/` a tool's own. `dsm index --path` prints the file.
- The scope (Q2) is `ANFS_DSM_INDEX_SCOPE`, set in the organisation's config (`~/.config/anfs/organizations/<org>/`): `organization` (the default) or `store`. It decides only which file a store's rows go to: one path function, `_idx_file <store>` (replacing `_idx_usable`'s naming), of the scope and the store. The tables, the keys and every query are the same in both; a store alone in its file is a one-store organisation.
- A store's organisation is its space's: `dsm store list`'s space (`anfs/technical`) names it, as the register's `space` template does (`organizations/<org>/spaces/<path>`). A store in no space, and a source no store has (today's `<directory>-<hash>.sqlite3`), stay in `tools/dsm/` (a tool's own cache).
- A job's worktree of a store (the same store id from another source) is Q4: its own file in the job's cache, `organizations/<org>/jobs/<job>/stores.sqlite3`, removed with the job.

### The tables and keys

- Every table of today's index gets `store_id TEXT NOT NULL` first: the delegated types as on beret-engine (`records`; its type tables `items`, `documents`; the kind tables `units`, `features`, `decisions`, `reports`, `adrs`, `releases`, `contexts`; their list and map tables `<owner>_<field>`; `x_keys`) and dsm's own (`docs`, `doc_links`, `attachments`, `questions`, `notices`, `notice_responses`, `repos`, `commits`, `commit_items`, `commit_trailers`, `branches`, `branch_records`, `events`, `links`, `bad_refs`, `record_links`, `record_changes`, `internal_metadata`).
- Keys: `(store_id, id)` for records and every type and kind table; every PRIMARY KEY and UNIQUE takes `store_id` first (`records(store_id, path)`, `internal_metadata(store_id, key)`), and every index too, so `WHERE store_id = ?` is an index's prefix in every table. An INTEGER PRIMARY KEY (`docs.id`, `questions.id`, `commits.id`, `record_changes.id`) stays a file-wide rowid, allocated by the writer, so the FTS5 tables (`records_fts`, `docs_fts`, `questions_fts`, `notices_fts`, `commits_fts`) stay one each, content-linked by rowid.
- Two columns already named `store_id` (found in the prototype): dsm's `links.store_id` (the store a reference names) becomes `target_store_id` beside `target_id`; anfs/report's field `store_id` (the store it is written in) is the key itself. A schema field named `store_id` means the record's own store, nothing else: `dsm schema validate` refuses another (Q5).
- Tables per schema version: the file's tables are built from the union of the resolved schema sets of the stores in it (each store's `store.yml` `schemas:`, resolved through the machine's catalog, so each address has one version on the machine and so in the organisation). A type table's columns are the union of its fields across the stores (measured: `documents` has 15 to 20 columns in the five stores' files today, `reports` 27 or 28); a store whose schemas lack a column leaves it NULL. The schema key (`_idx_schema_key`) is the hash over the union. The stores' own declarations are values (the schema is the migration: `skills/dsm/SKILL.md`) and never shape a table.
- A store adding a schema adds its tables or columns in place (CREATE TABLE, ALTER TABLE ADD COLUMN: no other store reloaded), then reloads that store. A changed schema (its content hash, or a source update) rebuilds the tables it shapes and reloads the stores that use it. A table no store uses any more stays until the file's next full build.
- The `record_fields` view and wim's `views.sql` join on `(store_id, id)` and take the store as a parameter (`temp.dsm_params`' store), as every read of `counts.sh`, `search.sh`, `validate.sh` and `format/*.sh` does (`WHERE store_id = :store`).

### References

- Within a file (an organisation, or a store alone): a reference is `(target_store_id, target_id)`; a record id is unique across stores, so a bare id resolves in the file, and the resolved store is written into `target_store_id`. The cross-store join is one query (measured below: 2.1 ms over the five stores, against 23.8 ms ATTACHing the files).
- Into another file (another organisation, or any other store under the store scope): unresolved, as across organisations today; dsmd's `dsmd.scope` keeps its meaning (`organisation` the default).

### Rebuilding one store

- A store's full build is made aside, as today's (`index.sh`: its own temp file), then copied in one transaction: `DELETE FROM <t> WHERE store_id = ?` in every table (the FTS triggers firing) and `INSERT ... SELECT` from the attached build. Measured for anfs: 0.91 s for the copy (0.26 s of it the delete), against 0.18 s for today's `.restore`. The parse (anfs 29 s) is the same either way and holds no lock.
- An incremental refresh is today's, scoped to the store's rows. `internal_metadata` is per store (its head, dirty, generation, cursor), so each store's freshness check and version (`dsm index --json`'s, dsmd's) stay the store's.

### The writer

- Today every dsm process writes the index: any read brings it current first (`_idx_ready`, `_idx_refresh` under `<index>.lock`, `anfs_lock`, waiting `ANFS_DSM_INDEX_WAIT`), as do `dsm index [--rebuild]`, `dsm migrate` and a write's refresh; dsmd has no write method and refreshes by running `dsm index`. Nothing else writes the file (no tool but dsm opens it: grep of the kernel, the ui and the sdk; the ui's model reads through the gateway).
- Q1 said dsmd the one writer. The measurements do not force it: two processes writing one WAL file with busy_timeout 10 s wait p99 3.4 ms. Q3: keep dsm's processes as the writers, one lock per file (`<file>.lock`, a refresher at a time) under SQLite's own write lock, dsmd read-only and optional as it is; dsmd becomes the writer with its writes (after zinc).
- WAL, with `busy_timeout` 10000 on every connection. Today's index is in rollback (DELETE) mode only because dsmd cannot open a WAL file (flannel; anfs-48dbt). In one shared file DELETE mode starves a writer (measured: 5.0 s while another store reloaded) and lets readers delay commits; so anfs-48dbt (dsmd reads WAL: read-write with `query_only`, or the `readonly_shm` URI) lands first, and the file is WAL.

### dsmd, the sdk and the ui

- dsmd loads one block per file (measured: the five-store file into memory in 17 ms, anfs's alone 12 ms) and swaps it on any store's change; its answers are kept per (store, the store's version), not per block, so a swap for one store keeps the others' answers warm.
- The sdk: `Anfs::Model.load(organization:)` builds one class per schema (`<Source>::<Schema>`) from the union of the organisation's stores' schemas, once; `Model.in(store)` is `where(store_id:)`, a parameter of the same reads (`dsm.record.list` with its store); a store's values (states, moves, validates) are read per record's store, as beret's sdk reads them. The ui builds the classes when the person selects an organisation and never on switching spaces within it (Q1's note). Under the store scope the classes are the same; only dsmd's blocks and the unresolved references differ.

### dsm index validate

- Over the file, per store (`dsm index validate [<store>]`, bobbin's): each store's rows equal its files and schemas; no row of a store not in the file's organisation (or, under the store scope, of another store); the file's schema key the hash of the union; each store's `internal_metadata` present. Under the organisation scope with no store named, every store of the organisation.

### The scope setting's cost

- Tests: dsm's index suites (the 11 bats files that read the index file) run under both values: their time doubles. Under `store`, a cross-store reference is unresolved, so the reference tests assert both outcomes.
- The sdk and the ui: no difference in classes; dsmd keeps one block per file, so one per store under `store` (today's memory), one per organisation otherwise.
- The code: one path function; nothing else branches on the scope.

### The migration

- It is a cache: nothing to carry. On update (dsm's install, or the first read after it) the file is built from git and today's files are removed: `tools/dsm/<store-id>.sqlite3` and the stale `<directory>-<hash>.sqlite3` (on this Mac: 19 files, 394 MB, most of them old worktrees'), with their `.lock`, `.renames` and `.sql` beside them. Another machine rebuilds on its update. Today each of the five stores here is alone in its organisation (anfs, cnfs, rws, roteoh, rjayroach), so each file starts with one store.

### Stages, each with its tests

0. Before: beret track B lands; anfs-48dbt (dsmd reads WAL), its test on a WAL index, and dsmd's restart (the person's).
1. The key column: `store_id` in every table, the keys and indexes store_id-first, `links.target_store_id`, the report's field as the key, every query and view scoped by store; still one file per store (`tools/dsm/`). Tests: dsm's whole suite (`bats packages/dsm/tests </dev/null`), dsmd's and runtime's with the new columns; `dsm schema validate` refusing another meaning of `store_id`.
2. The path function, the register's `stores`, `ANFS_DSM_INDEX_SCOPE` (both values), a store's organisation from its space, a job's worktree per Q4. Tests: `anfs path show stores` per scope; a store in no space; a worktree's file in the job's cache, removed with the job.
3. The organisation file: tables from the union, the schema key over it, a schema added in place, a store reloaded in one transaction, per-store `internal_metadata`, WAL and busy_timeout, the lock per file. Tests (both scopes): two stores in one organisation, reloading one leaves the other's rows and answers; a schema added by one store; two stores' refreshes at once (no failure, rows equal); a cross-store reference resolved under `organization`, unresolved under `store`; copies of the five stores, rows per (table, store) equal to their own files'.
4. dsmd: a block per file, answers per (store, version). Tests: runtime's dsmd suite with two stores in one file; a change in one store keeps the other's answers.
5. The sdk and the ui: `Model.load(organization:)`, `where(store_id:)`, built on organisation select. Tests: the model's suite; the ui's pages 200; switching spaces builds nothing.
6. `dsm index validate` over the file. Tests: a row of a foreign store, a missing store, a stale key, each a finding.
7. The migration on this host (the person's standing go on migrations): the files built, the old removed, `dsm validate` and reads checked in each store, the ui checked.

### Measurements

Copies of the five stores (their docs clones copied into the scratch), indexes built with beret-engine's dsm in a temp HOME (every XDG_* and ANFS_STATE_HOME in the scratch; no counted repos, so commits are the store's own: the live anfs index, with its repos, is 47.8 MB), merged into one file with every table keyed by store_id (a prototype script: ATTACH, copy, indexes store_id-first, FTS rebuilt). Rows per (table, store) equal to each store's own file; integrity ok. Load average 5 to 8 throughout (the host busy). The store scope is today's files.

| What | Organisation file (five stores) | Store files (today) |
|---|---|---|
| Size | 45.7 MB (44.0 vacuumed), 91 tables | 46.7 MB in five (anfs 35.2, cnfs 5.9, rws 3.5, roteoh 1.3, rjayroach 0.7), 63 to 87 tables each |
| Build from git (dsm, full) | the same parse, 38.6 s, then 0.72 s to copy in | anfs 28.7 s (1289 records, 4451 commits), cnfs 3.9, rws 3.3, roteoh 1.5, rjayroach 1.2 |
| Reload one store, one transaction | anfs 911 ms (delete 260); rws 103 ms (delete 16) | `.restore` of a built file: anfs 178 ms, rws 19 ms |
| dsmd's load into memory | 17 ms | anfs 12 ms, rws 5 ms |
| List by kind and state (anfs plans, draft: 171 rows), p50 / p99 | 0.36 / 0.58 ms | 0.30 / 0.48 ms |
| A record by id | 0.01 ms | 0.01 ms |
| FTS, scoped to rws | 0.06 ms (the match runs over the file) | 0.01 ms |
| A read as dsm makes it (a sqlite3 process) | 13.0 ms | 13.1 ms |
| Cross-store reference join (every reference, all five stores) | 2.1 ms, one query | 23.8 ms, each file ATTACHing the others (none cross today: five organisations) |
| Two writers, a small write each every 2 ms for 5 s, WAL: lock wait p50 / p99, transaction p99 / max | 0.02 / 3.4 ms; 9.7 / 56 ms | 0.02 / 0.16 ms; 2.9 / 19 ms |
| The same, DELETE (today's mode) | 0.03 / 3.6 ms; 9.4 / 101 ms | 0.03 / 0.12 ms; 2.9 / 20 ms |
| anfs reloading whole (6 times, about 1.05 s each) while rws writes every 2 ms: rws wait p50 / p99 / max | WAL: 0.02 / 1029 / 1379 ms; DELETE: 0.04 / 0.16 / 5035 ms (starved) | 0: separate files |

What they say: reads, size and snapshot are the same; a cross-store join is ten times faster than ATTACH; the cost is the shared write lock, small writes' p99 three times (3 to 10 ms) and a whole-store reload blocking the organisation's other writers for about a second (anfs; within busy_timeout). DELETE mode starves a writer in a shared file: WAL is required, so anfs-48dbt first.

## Consequences

- A schema's version is consistent within an organisation (its stores move together), never required across organisations.
- Rebuilding one store: delete its rows (`WHERE store_id = ?`, indexed) in every table and reload, in one transaction; the file stays a cache, rebuilt from git.
- One writer per organisation (SQLite, WAL: readers never blocked); dsmd the writer. Measure contention against today's per-store files before switching.
- The sdk and the ui: one connection per organisation, classes built once per organisation; switching space within it is `where(store_id:)`, no rebuild.
- Feeds (rhino) stay machine-wide (~/.cache/anfs/feeds.sqlite3) for now: models are not an organisation's data; an organisation's own feeds (almond's news) may move under it later.

## When

Spec now; build after beret track B (beret-engine: gadget 1o6wghg85q, bobbin 0ny367akjt) lands, since it rewrites the loader.

## Log

### 2027-01-02

- build waits for pageant
  - The person, 2027-01-02: the build waits for pageant (ztg5mmiqo0)'s research on rewriting the toolkit; pewter reshapes the index a rewrite would port.
- Q3 waits on pageant
  - The person, 2027-01-02, on Q3: asked for both the tools and dsmd reading and writing with a setting, then for dsm in Go with dsmd as dsm serve, then widened it: a rewrite of the whole toolkit, whether and in which language, researched in pageant (ztg5mmiqo0). Q3 stays open until pageant settles; pewter builds with today's writers (dsm's processes) meanwhile.
- the cache's paths show the scope
  - The person, 2027-01-02: the cache's paths show each database's scope, as config/, share/ and state/ do: the root of ~/.cache/anfs is the machine (feeds.sqlite3, beside images/ and isos/), organizations/<org>/ an organisation (stores.sqlite3), tools/<tool>/ a tool's own. One name at every scope: an organisation's own feeds later are organizations/<org>/feeds.sqlite3. Both go in the paths register.
