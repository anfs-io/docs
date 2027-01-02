---
type: item
id: anfs-klmu0
title: "The ui's base in one merge: dsmd, anfs-model's models, the items list and an item's page"
kind: plan
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-vpwr0]
name: keel
created_at: "2026-12-30T01:41:48+08:00"
closed_at: "2026-12-30T07:35:16+08:00"
generated: {by: claude, at: "2026-12-30T01:41:49+08:00"}
---

# The ui's base in one merge: dsmd, anfs-model's models, the items list and an item's page

## Goal

The person (2026-12-30): the chain from the quire-orm spike to the real ui, re-planned around
**one merge** that lands the ui's base: (1) dsmd in runtime (Go, modernc.org/sqlite: lifeboat Q12
a), its package `anfs/dsmd`, with anfsd's forward and cache of the store engine's methods; (2) the
models in the sdk (anfs-model: the seam, the associations from Quire's schema), taken from the
spike; (3) the real ui's (kernel `packages/wim/ui`, `containers/ui`) items list and item page on
the models: the two views. The rest of the ui's pages follow on top, page by page. The spike
proved it (sdk branch `quire-orm`, `spikes/quire-orm`: its README, `app/ui`, `dsmd/`; lifeboat,
anfs-sujq3: its Spec, Decided Q1-Q12, Plan, log and `perf.tsv`): items warm 19 ms against the
ui's 49 (its cache), 80 ms after a commit against 8.6-16.1 s; an item 3 ms, 37 after a commit
against 2.7-10.0 s; lifeboat's budgets all pass in the spike.

## Spec

Written 2026-12-30 against kernel main 01a13556 (hearth's second merge landed: `wim item-type
show`), sdk main a5369f2, runtime main f5c2a82, the spike at ff10ba9 (read only) and the items as
filed. The design is lifeboat's (its 2-10, as decided) and seaside's (anfs-2ie2u, its **Decided:**
lines of 2026-12-29); this item says what of it lands now, where, and in what order.

### What lands, by repo

1. **runtime** (anfs-io/runtime, Go):
   - `go/cmd/dsmd` and `go/internal/dsmd`: the spike's dsmd ported (`engine.go`, `watch.go`,
     `reads.go`, `server.go`, `client.go`, `frontmatter.go`, `git.go`; `sqlite.go` on
     modernc.org/sqlite, `CGO_ENABLED=0` kept, once the probe passes: Q12 a). Each store's snapshot
     is dsm's SQLite index in memory (lifeboat Q7), wim's declared views run on it (Q3 below); the
     watcher and the 30 s reconcile, blobs not mtimes, `fresh: true`, "not loaded" for a store in
     doubt (lifeboat Q5, its 8). Its read socket only (Q4); its scope from `machine.yml` (lifeboat
     Q3: `host`, `organisation`, `space`; default `organisation`, this Mac `host`).
   - anfsd's **forward** (`go/internal/rpc`): a method a package's table entry declares as served
     by a resident server is sent to that server's socket under the grant anfsd already checks; a
     refused connection or "not loaded" runs the tool, as now (lifeboat Q4). anfsd names no tool
     and no server: the declaration is dsm's (haven's principle, anfs-1e99h).
   - anfsd's **cache** by store version (lifeboat Q4): a forwarded read, and a tool's read declared
     cacheable, answered from the cache while every store it names is at the version it was read
     at (dsmd gives the versions in one call); never stale; one run per key; the reads asked in the
     last ten minutes run again in the background after a version moves; the tools' versions in
     the key.
2. **kernel, the tools**:
   - `packages/dsmd` (`anfs/dsmd`, layer `agents`, depends `dsm` and `linger`, in the `bus` stack
     beside anfsd): its pinned binary or `ANFS_DSMD_BIN`; `post_install` writes and loads launchd
     `io.anfs.dsmd` or systemd user `dsmd.service`; `post_remove` unloads and deletes them and its
     state; the paths register's entry for its socket; `anfs bus status`'s `dsmd` row (lifeboat
     its 7).
   - dsm's `package.yml` declares the engine methods dsmd serves (`dsm.record.list`,
     `dsm.record.show`, `dsm.record.resolve`, `dsm.index`, `dsm.store.list`, `dsm.store.show`,
     `dsm.question.list`).
   - `dsm record list --view <tool>`: a tool's declared views over the index (Q3), the command
     first; wim's `package.yml` declares its `views.sql` (lifeboat step 1's, unchanged).
   - `cli_cmd --cache store` (core's cli.sh and the method table): the reads anfsd may keep by
     version (Q7): `wim count`, `dsm count`, `wim graph show`, `dsm question list`.
   - `wim unit show` (robin's 6, Q6).
3. **sdk**: anfs-model on the spike's ORM. The models built at load from the store's item type
   (`wim.item_type.show`, hearth Q1 d, cached by the store's version); `Item::Relation`, the
   delegation to the model, scopes, `to_cli`; the associations from `x-quire-association` (the
   macro from the field's shape: `belongs_to`, has many by ids, their inverses), `preload` only,
   lazy otherwise; `strict_loading` with Rails' names; GlobalID for `external_blocked_by`, the
   `Store` model, `StoreNotReachable`; `update`, `update!`, reflections; the seam with **one RPC
   adapter** (Q2): its reads the store engine's methods with wim's view, its writes the tools'
   (`wim.item.update`, ...). The spike's fix that reads dsm's scalars back by the schema's type
   (`priority "1"`) comes with it. Units stay a generated model (Q6). `bin/models-dump` (Q8).
4. **kernel, the ui**: `containers/ui` vendors anfs-model beside anfs-sdk and gains activemodel
   and globalid in its Gemfile (the person reviews it: the Gemfile's rule); wim's ui plugin's
   items list (its facets as today: state, kind, unit, priority, needs, blocked, tags) and an
   item's page (its unit, `blocked_by`, `blocks` and `external_blocked_by` preloaded, its graph
   both ways, its questions) on the models, under `strict_loading` in the tests, with a call
   budget per page (seaside Q8); the ui's 15 s/600 s stale cache goes for the reads anfsd keeps
   by version (lifeboat Q4). Every other page stays on the SDK's raw results until it moves
   (cloud).

### The order of merges inside it

One job, four branches, each rebased onto main just before its merge, `git merge --ff-only`, its
exit checked (Q1):

1. **runtime**: nothing live changes (anfsd is not rebuilt, dsmd not installed).
2. **kernel, the tools**: live at once (the tools are links) but additive: a new flag, a new
   command, declarations nothing reads until anfsd is rebuilt; `anfs/dsmd` not installed. The
   smoke after it (padlock Q16).
3. The person's steps (Q9): `ppm install anfs/dsmd` (shown first with `-n`), `machine.yml`'s
   scope, anfsd rebuilt and restarted. From here a forwarded read is dsmd's.
4. **sdk**: the models, its version tagged locally (never pushed).
5. **kernel, the ui**: the two views; live with `anfs ui restart` (the person's).

### The read-only start

Writes stay through the tools until zinc (anfs-o3ny7) lands (lifeboat Q6): `wim update` (Quire's
checks, `--if`) then `dsm record update` and its commit, as now; dsmd sees the commit through its
watcher (lifeboat its 4: under 1 s) and anfsd's cache misses on the moved version. dsmd ships no
write method and no write socket in this merge (Q4): its writer, ported from the spike with the
bytes test against `dsm record update` on twenty items, comes after zinc, when wim hands the
store engine values, so the Go and bash writers write from the same values. No better way was
found: a write through dsmd before zinc would take wim's whole-file text (a second path to remove
later), or put wim's checks in the client (the spike's `bin/wim-update`, a stand-in: the rule
stays the tool's). What the read-only start costs is in the budgets (Q4).

### How a read flows

The ui (in its container) calls the toolkit API on its one connection, as today. A model's read
is one CLI method (`dsm.record.list` with `view: wim`, a `where` and the ids of a preload); anfsd
answers it from its cache when the store's version is the one it was read at, else forwards it to
dsmd (~1 ms), else runs `dsm record list --view wim --json` (dsmd down or the store not loaded:
slower, never wrong; lifeboat its 8). The answer is the same all three ways: the down test. The ui
never opens a file, a socket of dsmd's or the SQLite index (the document layers; seaside Q12).

### Diagrams

For the person's reading of Q2 and Q3 (2026-12-30). Solid arrows are calls; dotted ones are what
a part reads to stay current.

**The layers.** Top to bottom: who asks, the one door (anfsd), what answers, what is stored. Git
is the truth; the SQLite index is a cache of it on disk; dsmd's snapshot is that cache in memory.

```mermaid
flowchart TB
  subgraph clients["Clients"]
    ui["the ui (container): wim's ui plugin, items list and item page"]
    models["anfs-model: Item, Unit, Store; associations, preload, strict_loading"]
    sdk["anfs-sdk: the typed RPC client"]
    shell["a person or an agent in a shell: wim, dsm"]
    ui --> models --> sdk
  end
  subgraph api["Toolkit API"]
    anfsd["anfsd (Go): grants, the method table, the forward, the cache by store version"]
  end
  subgraph answer["What answers"]
    dsmd["dsmd (Go service): each store's snapshot, the index in memory, wim's views on it"]
    wim["wim (bash): items' rules, Quire's checks, views.sql"]
    quire["quire: the item type and its schema"]
    dsm["dsm (bash): the store engine: records, the index, commits"]
  end
  subgraph stored["What is stored"]
    index[("dsm's SQLite index, ~/.cache/anfs/tools/dsm/STORE.sqlite3: a cache")]
    repo[("the docs store: a git repo of Markdown files with front matter: the truth")]
    counted[("the counted repos' .git: commits and their Dsm-Item trailers")]
  end
  remote[("GitHub: the store's remote; push and pull are the person's")]

  sdk -->|"one socket, one token"| anfsd
  shell --> wim
  shell --> dsm
  anfsd -->|"a read: forwarded"| dsmd
  anfsd -->|"dsmd down, or a write: runs the tool"| wim
  anfsd --> dsm
  wim --> quire
  wim --> dsm
  dsm --> index
  dsm -->|"reads files, writes and commits"| repo
  dsm -.->|"trailers"| counted
  dsmd -.->|"warm start"| index
  dsmd -.->|"watches files and .git"| repo
  dsmd -.-> counted
  repo <-->|"push, pull"| remote
```

**Q2: one adapter, not two.** The spike's models had two ways out: one to dsmd's socket, one to
the tools through anfsd, and the client chose. In keel the models have one, to anfsd, which
chooses per call; the ui's container reaches nothing but anfsd anyway.

```mermaid
flowchart LR
  subgraph spike["The spike: two adapters, the client chooses"]
    m1["models"] -->|"dsmd adapter"| d1["dsmd's socket"]
    m1 -->|"tools adapter, when dsmd is down"| a1["anfsd"] --> t1["wim, dsm"]
  end
  subgraph keel["keel: one RPC adapter, anfsd chooses"]
    m2["models"] -->|"RPC adapter"| a2["anfsd"]
    a2 -->|"up"| d2["dsmd"]
    a2 -->|"down or not loaded"| t2["dsm record list --view wim"]
  end
```

**A read** (the items list: `Item.where(state: "ready").preload(:unit)`), its three paths. The
answer is the same on each; only the time differs.

```mermaid
sequenceDiagram
  participant UI as the ui
  participant M as anfs-model
  participant A as anfsd
  participant D as dsmd
  participant T as dsm, wim
  participant G as the git repo and index
  UI->>M: Item.where(state: ready).preload(:unit)
  M->>A: dsm.record.list {view: wim, where, then the units' ids}
  alt the cache: the store's version unchanged
    A-->>M: the rows kept at that version (~1 ms)
  else dsmd up and the store loaded
    A->>D: forward the call
    D->>D: wim's views over the snapshot in memory
    D-->>A: rows and the store's version (~1-20 ms)
    A-->>M: rows, kept by version
  else dsmd down or the store not loaded
    A->>T: dsm record list --view wim --json
    T->>G: the views over the index on disk
    T-->>A: rows (~250-450 ms)
    A-->>M: rows
  end
  M-->>UI: Item records, each with its unit
```

**A write** in keel's read-only start (Q4): always through the tool, as today; dsmd only sees it.

```mermaid
sequenceDiagram
  participant UI as the ui
  participant M as anfs-model
  participant A as anfsd
  participant W as wim
  participant Q as quire
  participant S as dsm
  participant G as the git repo
  participant D as dsmd
  UI->>M: item.update(state: "active")
  M->>A: wim.item.update {id, state, if: the version read}
  A->>W: wim update anfs-xxxxx state=active --if ...
  W->>Q: the item type: is the state allowed, the fields valid
  W->>S: dsm record update
  S->>G: write the file, commit with its trailers
  S-->>A: done, the event on the bus
  A-->>M: the item as saved
  G-->>D: a file event
  D->>D: reload that store's snapshot, its version moves
  Note over A,D: the next read misses anfsd's cache and gets the new rows (under 1 s)
```

**Q3, the two ways the models read items.** (a) is the spike's measured path: the rules are SQL
that runs wherever the index is. (b) keeps today's commands and leans on anfsd's cache.

```mermaid
flowchart LR
  subgraph a["a) wim's views over the index (Rec)"]
    ma["models"] --> aa["anfsd"]
    aa --> da["dsmd: views.sql in memory, 19 ms warm, 80 ms after a change"]
    aa -.->|"down"| ta["dsm record list --view wim: views.sql on disk"]
  end
  subgraph b["b) wim's own commands, cached"]
    mb["models"] --> ab["anfsd's cache"]
    ab -->|"miss: after any change"| wb["wim item list, wim item show: bash, 250-450 ms a call"]
  end
```

### Left out, and where it goes

- dsmd's writes and the save's budget: after zinc (a follow-up filed when this lands).
- The tools reaching dsmd through `dsmd call` (lifeboat its 3: their freshness check one call):
  a follow-up; the forward and the cache serve the ui without it.
- The warm tool workers (lifeboat Q9): their own item after this, as decided.
- The other pages, `path(record)` made final, questions' and documents' shows: cloud and piglet,
  page by page on top.
- The gem's extraction as quire-record (seaside Q10, Q11): after cloud.

## The chain, item by item

| Item | Here | Why |
|---|---|---|
| lifeboat (anfs-sujq3) | **folds** | the production work its Done-when names (dsmd in runtime, anfsd's forward and cache, `anfs/dsmd`) and its open ends (the kernel bench sets' `dsmd` set, the live set on a pinned docs commit); its writes (its 5) wait on zinc |
| seaside (anfs-2ie2u) | unchanged | the scope: its Step A is cabbage, its Step B robin |
| hearth (anfs-vpwr0) | **lands before** (blocks this) | `wim item-type show` is how the models read Quire's item type (Q1 d); its step 6's sdk regeneration first |
| zinc (anfs-o3ny7) | lands after | the read-only start; dsmd's writer follows it |
| optic (anfs-akuyt) | lands after, unchanged | the two views read local associations, already in `record_links`; its `store_id` column is not needed to show `external_blocked_by` (resolved per store through `Store`) |
| cabbage (anfs-wh6md) | lands after, unchanged | the preloads' filters exist (`wim list --blocked-by`, `--blocks=`); its lint, the external field's writes and `links:` leaving `package.yml` stay after optic |
| flicker (anfs-ts6zw) | lands after, unchanged | the models are built from Quire at load (no generated model files) and call only names already final (Q5); flicker regenerates once after its five |
| cowbell (anfs-gptfs), parrot (anfs-g2buy), haven (anfs-1e99h), ledger (anfs-l0jgc) | unchanged | flicker's blockers, off this path |
| anfs-98gdy | done | |
| robin (anfs-8a2g5) | **folds** | its 1-5, 7, 8 from the spike; its 6 as `wim unit show` (Q6); its `quire models dump` as anfs-model's `bin/models-dump` (Q8) |
| cloud (anfs-7dl17) | **folds in part** | its two pages on the models, `strict_loading`, the call budget; the rest of the pages and `path(record)` made final stay, after piglet |
| piglet (anfs-j46zc) | lands after, unchanged | the item page lists its questions (`dsm.question.list`); the question and document shows are the later pages' |
| dill (anfs-l3ntf) | lands after | its pages (graph, board, stats, search) on the models, page by page |
| leapfrog (anfs-ntfog) | lands after, unchanged | after cloud, when the ui has transition buttons |

**Proposed `blocked_by_ids` changes** (not made; the person's, Q5 and Q8):

- this item: `[anfs-vpwr0]`.
- robin: `[anfs-ts6zw, anfs-wh6md]` to `[]`, done when this lands (its commits carry its trailer).
- cloud: `[anfs-j46zc, anfs-ts6zw, anfs-8a2g5]` to `[anfs-j46zc, anfs-klmu0]`.
- dill: gains `anfs-klmu0`.
- lifeboat: none; done when this lands.
- The follow-up for dsmd's writes, filed then: `[anfs-o3ny7, anfs-klmu0]`.

## Questions

**Decided:** (the person, 2026-12-30, after the diagrams) Q1-Q9 yes, every Rec: one job, four merges in order; one RPC adapter, anfsd choosing (the models' word for it settled in a domain-modeling round before the sdk's commit); Q3 a, wim's views over the index; the read-only start and its budgets; flicker off the path; Q6 a, units a generated model with `wim unit show`; anfsd's cache for the rail's reads; lifeboat and robin close with keel; the person's steps asked one at a time at their point. dsmd's core lands here; its optimisation is independent (log, 2026-12-30).

1. **One merge, four branches, in order.** One job; branches in runtime, kernel (the tools),
   sdk and kernel (the ui), ff-merged in that order, each after a rebase; nothing live before the
   kernel tools' merge, and that one additive; the person's steps between the tools and the sdk.
   Rec: yes.
2. **One RPC adapter, not two.** The spike's dsmd and tools adapters become anfs-model's one RPC
   adapter on the toolkit API: whether dsmd or the tool answers is anfsd's choice per call (its
   forward, the tool when refused), the same answer either way, so the fallback lives in anfsd,
   not in the client (the container reaches nothing but anfsd anyway). The word "adapter" here is
   seaside's; the developers' glossary's adapter is a stack package's side of a contract: a
   domain-modeling round names the models' one before the sdk's commit. Rec: yes.
3. **wim's rows over dsmd.** a) wim declares its `views.sql`; `dsm record list --view wim` runs it
   over the index (the command first), dsmd runs the same views on its snapshot (lifeboat Q2 b:
   wherever the index is); the models read items through it, the derived fields wim's SQL (the
   spike's measured path: 19 and 80 ms). b) the models call `wim.item.list` and `wim.item.show`,
   kept by anfsd's cache; a miss runs wim (~250-450 ms a call after a change). Rec: a.
4. **The read-only start and its budgets.** dsmd has no write method or socket in this merge;
   writes through the tools, seen by its watcher. lifeboat's 11 as failing tests, but "the first
   list after a save" under 1 s (the watcher and `dsm index`, ~0.5 s) rather than 300 ms, and "a
   save" held to main's tool path within padlock's 25%; both tighten to 300 and 200 ms in dsmd's
   writes after zinc. Rec: yes.
5. **flicker off the path.** The merge calls `wim.item_type.show`, `wim.item.list`,
   `wim.item.update`, `wim.unit.list`, `wim.unit.show`, `dsm.record.list`, `dsm.record.show`,
   `dsm.store.list` and `dsm.question.list`: names final under cowbell. robin and cloud drop flicker
   from `blocked_by_ids`; flicker stays, regenerating once after its five. Rec: yes.
6. **The Unit model.** a) Units stay a model generated from the OpenRPC (`wim.unit.list`, a new
   `wim unit show`), the built Item's `belongs_to :unit` resolving to it by `class_name`; built and
   generated models side by side until Quire describes units; b) Quire gains a unit type in this
   merge. Rec: a.
7. **The rail and the item page's other reads.** anfsd's version cache in this merge also for the
   tools' reads declared `cli_cmd --cache store` (`wim count`, `dsm count`, `wim graph show`, `dsm
   question list`: the rail's counts are on every page), so the two pages meet "< 100 ms" with
   the layout; the ui's stale cache goes for them. Else the rail pays ~0.8 s after each change.
   Rec: yes.
8. **What closes with it.** The merge's commits carry `Dsm-Item:` for this item and, where theirs,
   lifeboat and robin; both done when it lands; cloud narrowed to the rest of the pages;
   the blocked_by changes above made. robin's `quire models dump` ships as anfs-model's
   `bin/models-dump` until quire-record's extraction gives it an executable of its own (quire,
   the kernel's tool, has no Ruby). Rec: yes.
9. **The person's steps**, each asked at its point, never batched: the Go module fetched
   (modernc.org/sqlite into runtime's `go.mod`: the network); `ppm install anfs/dsmd` and
   `machine.yml`'s `dsmd` scope `host`; anfsd rebuilt and restarted; the ui's Gemfile reviewed;
   `anfs ui restart`. The push stays the person's. Rec: yes.

## Plan

Job `keel`: worktrees by `agm job path keel runtime|kernel|sdk`; the timings and
copies in its scratch (`agm job path keel scratch -p`); a clone of this store and of
rws/technical's, their `origin` removed (the spike's sandbox, `bin/sandbox build`), never a real
store; the page budgets on the job's own ui on its own port, its own anfsd and dsmd in the job's
sandbox (padlock Q5, dill's Proven), never the live bus.

0. **The baseline** on main, label `before-base` in lifeboat's `perf.tsv` (Q11's row shape): the
   bench sets (`packages/wim/bench/run`, `packages/dsm/bench/run`, best of 3, 1k and 5k), the live
   set on a pinned docs commit, the live ui's `/anfs/technical/items` and an item's page by GET
   (warm, and after a store commit), each page's calls.
1. **The probe** (runtime, Q12 a; after Q9's fetch): `go/internal/dsmd/sqlite_test.go` on
   modernc.org/sqlite: serialize, deserialize read-only on a shared image, the authorizer (safe
   mode, a write refused), FTS5, wim's `views.sql` on an image byte-equal to `dsm record list
   --sql`, and its time against the spike's native ~30 ms (at most 2x). A fail stops the job and
   goes back to the person (Q12 b).
2. **runtime**: dsmd ported; `store_test.go` (load, filters, ids in bulk, pages), `watch_test.go`
   (a hand edit, a commit in a counted repo, a pull, a lost event's rescan), `snapshot_test.go`
   (a reader mid-refresh keeps its snapshot), `views_test.go` (the declared views over the
   snapshot equal `dsm record list --view wim --json` on every item of both copies), `wire_test.go`
   (the token line, the errors, a write method refused), `budget_test.go` (cold start with a
   current index < 1 s; an outside change visible < 1 s); anfsd's `forward_test.go` (a declared
   method forwarded under its grant; refused or "not loaded" runs the tool; the answers equal) and
   `cache_test.go` (a hit at the same version, a miss after it moves, one run per key, a tool's
   version in the key, the background run after a move); `go test ./...`, gofmt, the layering
   test.
3. **kernel, the tools**: new `packages/dsmd/tests/dsmd.bats` (install `-n` shows the binary,
   the unit and its load; `post_remove`; the bus status row; the scope setting), new
   `packages/dsm/tests/views.bats` (`--view wim` read-only, its rows equal `wim list --json`'s),
   `packages/wim/tests/commands.bats` (`wim unit show`), `packages/core/tests/rpc-declared.bats`
   (the table's `served_by` and `cache`; its known fails), `packages/wim/tests/records.bats`,
   `packages/dsm/tests/index.bats`; `tests/calls.sh`, `tests/layering.sh`, `tests/ownership.sh`,
   `anfs tool validate dsm`, `wim`, `dsmd`; `ppm validate`. The bench sets gain their `dsmd` set.
   Merged, then the smoke on a scratch clone (`wim create`, `wim update`, `wim log create`, `wim
   validate`, `dsm validate`, twenty items' front matter diffed: none changed).
4. **The person's steps** (Q9), then the live checks: `anfs bus status` has dsmd's row; a
   forwarded `dsm.record.list` with `view: wim` equals `dsm record list --view wim --json`; dsmd
   stopped, the same call answers through the tool.
5. **sdk**, anfs-model: the spike's tests ported, `model/test/orm_test.rb`,
   `rails_parity_test.rb` (Store, strict_loading, preload's calls, update, reflections, the
   extension file, the dump), `relation_test.rb` (the named relation, delegation, `to_cli` against
   `dsm list --help`'s flags), `global_id_test.rb`, `adapter_conformance_test.rb` (the seam's query
   and write tests over `Transport::Fake`), `down_test.rb` (the tool's answers in place of
   dsmd's: equal), `views_conformance_test.rb` (on the sandbox: the models' rows equal `wim list
   --json` on every item); `generated_test.rb`, `drift_test.rb`; RuboCop. Tagged locally.
6. **kernel, the ui**: `packages/wim/ui/test/items_test.rb`, `graph_test.rb`, `questions_test.rb`
   (the pages on the models, `strict_loading` raising, each page's call budget: the list 2 calls,
   an item 6, the rail's beside them) by `bin/plugin-test`; `containers/ui/test/plugin_test.rb`,
   `rail_test.rb` and the suite in the dev image (the README's Test); new
   `containers/ui/test/budget_test.rb`, skipped unless pointed at a ui, run against the job's own
   ui, best of 3, the budgets as failures: the list page warm < 100 ms, an item's page < 100 ms,
   the first list after a save < 1 s (Q4), a save within 25% of main's, an outside change visible
   < 1 s; dsmd's cold start < 1 s is runtime's `budget_test.go`. The headless check (1440x900 and
   390x844, light and dark): counts, a filter, a sort, an item's page, no console errors.
7. **Measured** after `anfs ui restart`: the live ui's two pages, warm and after a commit, and
   their calls, label `base` in `perf.tsv`, against step 0; padlock's rule (a live read 25% slower
   than the last recorded run stops the merge for the person).

**Done when:** every test named above green; the budgets pass on the job's own ui; the views equal
on every item of both copies; the down test equal; the live ui's items list and item page on the
models, measured against step 0; `wim validate` and `dsm validate` with no fail; the follow-ups
filed (dsmd's writes after zinc; the tools through `dsmd call`; the warm workers).

**Undo**, newest first: the ui's merge reverted on kernel main (`git revert --no-edit
<before>..<after>`), then `anfs ui restart` (the person's); the sdk's reverted, its local tag
deleted; `ppm remove anfs/dsmd` (its unit unloaded, its state deleted: rebuildable from git), then
anfsd rebuilt from the reverted runtime and restarted (the person's); the tools' merge reverted;
runtime's reverted. At every step dsmd down means the tools answer (lifeboat its 8): the ui keeps
working throughout. The merge writes no document-store data but this item's own records.

Size: large (four repos, two services, the models, two pages); one job, its merges in order.

## Log

### 2026-12-30

- state: draft → done (claude)
- Every budget passes; closed with lifeboat and robin (Q8). Reads, live ui after anfs ui restart (kernel cfee6dec, sdk 6f9ceca, runtime 3bc3584): the list warm 40-62 ms (<100), an item's page 17-41 (<100), /anfs's root pages 73-162 / docs 8-20 / questions 9-24 (q78qb), the first list after another agent's commit 0.04-0.52 s (<1 s; cupboard, anfs-a58qo: the units through wim.units, anfsd's watch on dsmd's version, reruns four at a time). Writes, on a sandbox of this store with its own dsmd, anfsd and ui (budget_test, ANFS_UI_BUDGET_WRITES=1; 6 runs, best of 3 each, load 7-15): the first list after a save 41-97 ms (<1 s; one run 1,052), a save 5.2-5.5 s against wim update's 4.4-4.7 s on the same store (1.14-1.21x, within padlock's 25%), an outside change visible 609-888 ms (<1 s); dsmd's cold start, runtime's budget_test.go, in go test ./... with a store copy (pass). Known: the save is wim's own time (4-6 s under load: its unit render and hooks); tightening to 300/200 ms is dsmd's writes, after zinc.
- Steps 5-6: the Gemfile (activemodel ~> 8.1, globalid ~> 1.5; the person's yes) and its lock; the dev image rebuilt for the tests (c2414ab22f75); the live ui's host bundle given the gems before the restart (bundle install into ~/.local/share/anfs/tools/anfs-ui/bundle, frozen; bundle check ok). Sdk ui-kit merged ff 2fb9c4d (on the host, anfsd's socket when its resident marker is there, else the pipe: the host ui's gateway goes through tcp://127.0.0.1:47100, so it gets the forward and the cache). Kernel ui merged ff into kernel main f4fced95..f1e23af3 (6 commits: the Gemfile, anfs-model vendored at sdk d4df4cb with bin/vendor-model, KeptByVersion with no stale cache for x-anfs-cache reads, wim's items list and item page on the models, budget_test). Tests: plugin-test packages/wim/ui 125 runs 1 failure (hides kind first: no id header, failing on main too); plugin_test 37/0, rail_test 10/0, kept_by_version 5/0 in the dev image; the job ui's budget_test best of 3: list 35.6 ms, item 22.9 ms; headless check at 1440x900 and 390x844, light and dark: no console errors. anfs ui restart: running, answering, no errors in ui.log. Live: the first GET after the restart 19.5 s; warm /anfs/technical/items 39-88 ms, the item page 25-37 ms (step 0: 50 and 19); right after another agent's store commit the list 3.87, 0.24 and 3.72 s, the item 1.82, 0.03 and 1.59 s (step 0: 34.3 and 7.5 s, 11.1 and 3.5 s). The first list after a commit is over the 1 s budget: filed as anfs-a58qo. Keel is not closed: the after-commit budget and the save and outside-change budgets (budget_test's writes, not run on a sandbox) are open.
- How dsmd works, lifted from this item and lifeboat into the developers' page records/shjd31brgi-dsmd-for-developers.md (docs a277ef6; the ui as the code stands: wim's plugin still on the SDK's raw reads, the host ui on a pipe to anfs rpc, so no forward or cache); linked from the docs README, kernel packages/dsmd/README.md (kernel 5380b8c3) and runtime AGENTS.md (runtime 9470ac7), ff-merged, not pushed.
- Step 4, the live ui (not restarted; still on its own reads until step 6): GET /anfs/technical/items the first time after a store commit (62c078f) 9.19 s, then 0.75 s, warm 52 and 56 ms (step 0: 34.3 s at load ~70, 7.5 s at load ~6; warm 50 ms). The pages move onto the models and anfsd's cache in step 6, after the Gemfile review (step 5).
- Step 4: anfsd rebuilt from runtime main 300529b (the previous binary kept: scratch backup/anfsd.before) and restarted (anfs bus restart anfsd); anfs bus status: nats, jetstream, anfsd (pid 40098, dev), dsmd ok. Live checks through anfsd's TCP API (read grant): dsm.record.list {view: wim, store: anfs} forwarded, 1,096 rows equal to dsm record list --view wim --json (691 ms as a tool); 91 ms the first call, 1.4 ms from the cache, 5-7 ms after the store moved; ids in bulk (where id=, 2 rows) 59 ms then 0.5-7 ms; state=ready 95 rows equal. dsmd stopped by its unit (launchctl bootout io.anfs.dsmd): the same call answered through the tool, 378-430 ms, equal; started again (bootstrap), ok.
- Step 3 (the person's go, run by the coordinator's agent): dsmd built from runtime main 300529b (CGO_ENABLED=0, offline) to ~/.local/share/anfs/tools/dsmd/dev/dsmd (12.0 MB, sqlite 3.54.1); ANFS_DSMD_BIN in ~/.config/anfs/tools/dsmd/dsmd.local.env; machine.yml's dsmd: {scope: host} (undo: yq -i 'del(.dsmd)'); ppm install -n then ppm install anfs/dsmd (with wsm, dsm, linger to 0.52.0): launchd io.anfs.dsmd loaded; anfs bus status dsmd: ok, pid 36342, socket ~/.local/state/anfs/sockets/dsmd.sock. anfsd's binary before step 4 kept in the job's scratch (backup/anfsd.before).
- Glossary: gateway (stop 2, the person's yes; docs 542cf99), adapter left out of its Avoid (adapter is a term: dsm validate's rule) and named in its definition instead. Sdk merged ff into sdk main 09f8c69..d4df4cb (3 commits): the schema and stubs from kernel main 4eaca47b, Client#call_raw, anfs-model on the spike's ORM with Anfs::Model::Gateway. Tests (RUBYLIB unset, ANFS_SDK_LIVE=0): model/ 10 files and ruby/ 10 files 0 failures (live and views_conformance skip), RuboCop clean. Not tagged.
- Runtime merged ff into runtime main f5c2a82..300529b (9 commits): dsmd read only (go/cmd/dsmd, go/internal/dsmd), anfsd's forward and cache (go/internal/rpc), dsmd's default socket the register's, and go.mod's modernc.org/sqlite v1.64.0 from the module cache, no fetch (stop 1, the person's yes). go test ./... (CGO_ENABLED=0, TMPDIR in the scratch, DSMD_TEST_STORE a store copy): 19 packages ok, cmd/anfsd's TestRunPostMerge failing as on main. Not live until anfsd is rebuilt and dsmd installed (the person's steps).
- The person (2026-12-30): stop 1 yes (modernc.org/sqlite v1.64.0 into runtime's go.mod, from the module cache, no fetch); stop 2 yes (the models' one way to the toolkit API is the gateway: avoid adapter, transport, backend).
- Kernel tools merged ff into kernel main b48d4d7e..4eaca47b (11 commits; additive): cli_cmd --cache store (x-anfs-cache), a package's meta.served_by (x-anfs-served-by, __rpctable's servers; dsm's names dsmd for 6 reads), the paths register's socket activity (runtime base), dsm view list and record list --view (wim declares views.sql), wim unit show, packages/dsmd (not installed; its service only with ANFS_DSMD_BIN), anfs bus status's dsmd row, the bench sets' dsmd set. Tests: views.bats 5/5, dsmd.bats 8/8, rpc.bats 45/45, wim commands.bats 6/6, records 18/18, dsm index 7/7, path 13/13; rpc-declared 14/15 and system 14/15 (their fails anfs-78f4t's); calls, layering, ownership 0. Live checks: wim list --json, wim show, wim item validate --staged, dsm validate all 0; --view wim's ready rows 95 = wim list's. Smoke on a sandbox clone: wim create, update, log create, wim and dsm validate 0, twenty items' front matter unchanged. runtime keel-build (dsmd and anfsd's forward and cache, 7 commits to edbc7c3) waits on modernc.org/sqlite in go.mod.
- Step 0, the baseline (perf.tsv beside lifeboat, label before-base, docs 3dc2c8d; kernel b48d4d7e, best of 3): wim show 555/628 ms (1k/5k), list 258/397, list.page 239/302, validate 982/2670; dsm show 362/396, list 387/1370, list.page 363/1284, search 441/2666, validate 1908/10763 (bench/scale without search.common, anfs-lxe87). Live on docs 43bde05 (1,082 items): wim list --json 447, --up 440, show anfs-klmu0 --json 1475, graph show 494, count (3 stores) 887; dsm count (3 stores) 671, question list 287. The ui by GET: /items 50 warm, an item 19; the first GET after another agent's commit 34.3 s and 11.1 s (43bde05, load ~70), 7.5 s and 3.5 s (9418dd7, load ~6); after this baseline's own commit 298 and 17 (served from the ui's cache). Calls per page not measured: the ui exposes none by GET.
- Q1 yes (the person, 2026-12-30). Q2 and Q3 wait on diagrams in the item: a layered one (where dsmd, anfsd, the tools, the index and the git repo sit) and sequences (a read, a write, dsmd down).
- The person (2026-12-30): dsmd's core lands in keel with the sdk's models and the ui's two pages (the point of keel); dsmd's optimisation is independent and blocks nothing: the memory budget and tuning (anfs-z8pas), warm tool workers (lifeboat Q9), dsmd's writes after zinc, the bench fix (anfs-lxe87), the stale indexes (chalet, anfs-ose59).
- Filed (the person, 2026-12-30): the chain from the quire-orm spike to the real ui re-planned around one merge (runtime, kernel's tools, sdk, kernel's ui); Spec, the chain's fold table, proposed blocked_by changes, Q1-Q9 (needs: person), Plan. Read: lifeboat, seaside, hearth (main 01a13556), zinc, optic, cabbage, flicker and its five, robin, cloud, piglet, dill, leapfrog; the spike at ff10ba9.
