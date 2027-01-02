---
type: document
kind: note
id: shjd31brgi
name: dsmd-for-developers
title: "dsmd, for developers"
description: "What dsmd is and is not, where it sits, how a read and a write flow, how its index in memory stays true, anfsd's forward and version cache, the gateway, the budgets and the numbers, and what is left out."
unit_id: 1y234rcrkc
item_ids: [anfs-sujq3, anfs-klmu0, anfs-z8pas, anfs-550zy]
created_at: "2026-12-30T04:56:33+08:00"
---

# dsmd, for developers

dsmd is the store engine kept resident: a service on a host that holds each document store's
index in memory and answers the store engine's reads on a unix socket in milliseconds, equal to
what the tools answer. For the rest of the store engine, [a document store's
internals](36bqb2xr9p-document-store-internals-for-developers.md); for the layers it sits in, kernel's
`docs/architecture/document-layers.md`; for installing and running it, kernel's
`packages/dsmd/README.md`; for the Go code, runtime's AGENTS.md (`go/cmd/dsmd`,
`go/internal/dsmd`, `go/internal/rpc`).

## 1. What dsmd is, and what it is not

- **It is** dsm's SQLite index, per store, loaded into memory and kept current, with the
  tools' declared views (wim's `views.sql`) run over it. Its answers are byte for byte what
  `dsm <command> --json` prints through `anfs rpc`.
- **It is read only.** It has one socket, the reads'. Every write is the tool's (`wim update`,
  then `dsm record update` and its commit); dsmd sees the commit through its file events.
- **It is a cache of a cache.** Git is the truth; dsm's SQLite index is a cache of it on disk;
  dsmd's copy is that index in memory. Deleting dsmd's state, or stopping it, loses nothing.
- **It knows no field's meaning.** A kind's states, blocked, progress and counts are wim's SQL
  (`views.sql`), which dsmd runs as `dsm record list --view wim` runs it on disk: one
  implementation of the rules, wherever the index is.
- **It is not a second implementation of a tool.** A request it cannot answer equal to the tool
  (a param it does not take, a page, `--up`, `--at`, `--sql`, a store it is unsure of) is error
  69, "not answered here", and the caller runs the tool.
- **It is not reachable from a container or another host.** It never listens on TCP; anfsd is
  the one door, and the grants are anfsd's.
- **It is not required.** With dsmd down or not installed, every read runs the tool, slower and
  never wrong.

## 2. The layers

Solid arrows are calls; dotted ones are what a part reads to stay current.

```mermaid
flowchart TB
  subgraph clients["Clients"]
    ui["the ui: wim's ui plugin"]
    models["anfs-model: Item, Unit, Store and their associations"]
    gw["the gateway: anfs-model's one way to the toolkit API"]
    sdk["anfs-sdk: the RPC client"]
    shell["a person or an agent in a shell"]
    ui --> models --> gw --> sdk
  end
  subgraph api["The toolkit API"]
    anfsd["anfsd: grants, the method table, the forward, the version cache"]
    pipe["anfs rpc on a pipe: the host's own, no anfsd"]
  end
  subgraph answer["What answers"]
    dsmd["dsmd: each store's index in memory, wim's views over it"]
    wim["wim: the items' rules, Quire's checks, views.sql"]
    dsm["dsm: the store engine, the index on disk, commits"]
  end
  subgraph stored["What is stored"]
    index[("dsm's SQLite index: a cache")]
    repo[("the document store: Markdown and front matter in git, the truth")]
    counted[("the counted repos' .git: Dsm-Item trailers")]
  end
  sdk -->|"a socket: the container, or a host client given one"| anfsd
  sdk -.->|"no socket: a pipe"| pipe
  shell --> wim
  shell --> dsm
  pipe --> wim
  pipe --> dsm
  anfsd -->|"a declared read: forwarded"| dsmd
  anfsd -->|"refused, down, or a write: the tool"| wim
  anfsd --> dsm
  wim --> dsm
  dsm --> index
  dsm -->|"reads files, writes and commits"| repo
  dsm -.->|"trailers"| counted
  dsmd -->|"dsm index, dsm view list, dsm store list"| dsm
  dsmd -.->|"loads"| index
  dsmd -.->|"file events, the reconcile"| repo
  dsmd -.-> counted
```

Only a client on anfsd's socket gets the forward and the version cache. The SDK on a pipe
(`exec:`, no `ANFS_RPC_URL`) runs `anfs rpc --grant write`, which runs the tool for every call:
the ui run on the host takes that path today (below, The gateway, and the ui today).

## 3. A read's three paths

A read of a store's items as a model makes it: one call, `dsm.record.list` with `view: wim`, a
`where` (state, or the ids of a preload) and the store. anfsd answers it one of three ways, the
answer the same on each.

```mermaid
sequenceDiagram
  participant C as a client on anfsd's socket
  participant A as anfsd
  participant D as dsmd
  participant T as the tool, dsm
  participant I as the index on disk
  C->>A: dsm.record.list, view wim, where, store
  A->>D: dsm.index.list, the stores the read names
  D-->>A: their versions, a store not sure left out
  alt every store at the version a kept answer was read at
    A-->>C: the kept answer
  else dsmd up and the store loaded and sure
    A->>D: the same request, forwarded
    D->>D: wim's views over the index in memory
    D-->>A: the rows
    A-->>C: the rows, kept under the versions
  else dsmd down, the store not loaded, or error 69
    A->>T: dsm record list --view wim --json
    T->>I: the views over the index on disk
    T-->>A: the rows
    A-->>C: the rows, kept when versions were given
  end
```

- **The cache** answers only a method declared `x-anfs-cache: store` under the read grant, whose
  params name stores (`store`, one or a list; `space`; `up` adds the stores above), and only when
  dsmd gives a version for every one of them.
- **The forward** sends the request as the client sent it (streaming taken out) to the socket of
  the server the method is declared served by, after anfsd checks the grant as for the tool.
  Anything but a result (an error, 69, a refused connection, no answer in 2 s) runs the tool, so
  every error a client sees is the tool's.
- **The tool** runs in one of anfsd's run slots, as every call did before dsmd.

## 4. A write's path

dsmd has no write method. A write goes through its tool, which applies Quire and calls the store
engine on disk; dsmd sees the commit and moves the store's version, and anfsd's next read misses.

```mermaid
sequenceDiagram
  participant C as a client
  participant A as anfsd
  participant W as wim
  participant S as dsm
  participant G as the document store in git
  participant D as dsmd
  C->>A: wim.item.update, id, fields, if the version read
  A->>W: wim update, the fields, --if
  W->>W: Quire's checks, the state allowed, a name held, no cycle
  W->>S: dsm record update
  S->>G: write the file, commit with its trailers
  S-->>W: done
  W-->>A: the item as saved, its event logged
  A-->>C: the result
  G-->>D: file events, gathered for 100 ms
  D->>D: the fingerprint differs from the loaded one
  D->>S: dsm index
  D->>D: the index loaded again, the version moves
  Note over A,D: the next read finds a moved version, misses, and reads the new rows
  A->>A: the reads asked in the last ten minutes run again in the background
```

## 5. The index in memory

- **Loaded on its first ask.** A store is loaded the first time a read names it: `dsm index
  --store <id> --json` brings dsm's index current and names its file, and SQLite's backup API
  copies that file into memory as one block, consistent even while dsm writes it. Every reader's
  connection opens that block read-only and shares it (at most four kept per store); nothing is
  copied per reader.
- **Swapped whole.** A refresh loads a new block and swaps it in; a reader keeps the one it
  started on until it is done, and the old block is freed after its last reader. A reader never
  sees half a refresh. A refresh that finds the same version keeps the current block and its warm
  answers.
- **The version** is dsm's own (`dsm index --json`'s, `dsm count`'s): the store's HEAD, then
  twelve hex of the blob of its dirty paths, the counted repos' refs and the types. Every answer
  is of one version, and an answer once made is kept for that block: the block never changes.
- **Safe mode.** Every connection runs under an authorizer as the sqlite3 shell's `-safe`: no
  ATTACH or DETACH, no function that reaches a file or a process. A view's statements write only
  their connection's TEMP schema, cleared after each read.
- **The driver** is modernc.org/sqlite (SQLite translated to Go, FTS5 and JSON compiled in), so
  dsmd builds with `CGO_ENABLED=0` for every platform, as runtime's release does.

### wim's views

wim's `package.yml` declares `dsm: {view: {sql: .../views.sql, rows: wim_list_json}}`; `dsm view
list` lists every installed package's declaration. `dsm record list --view wim --json` runs the SQL
over the index on disk and returns the `rows` view's objects in its order; `--where` and `--keys`
filter and project each row's JSON. dsmd reads the same declarations (`dsm view list --json`, read
again when a SQL file changes) and runs the same SQL over the index in memory, with the same
parameters (`temp.dsm_params`: the store's source, label and the ui's address), so
`dsm.record.list {view: wim}` answers equal. The rules (blocked, depth, unblocks_count, blocks,
progress from the indexed commits and trailers) are written once, in `views.sql`.

### What dsmd answers

| Method | dsmd |
|---|---|
| `dsm.record.list` | `type`, `where`, `keys` (front matter keys and `body`), or `view`; `fresh` |
| `dsm.question.list` | a store's, a record's by its id, `state` |
| `dsm.store.list` | one store's row; every store only with `dsmd.scope` host |
| `dsm.index.list` | the versions of the stores named (and those above with `up`): anfsd's, not the tools' |
| `dsm.record.show`, `dsm.record.resolve`, `dsm.store.show`, `dsm.index` | always 69: the tool's |

Everything else in a request is 69. `dsmd call <method> [json | key=value...]` is its client (69
when no dsmd answers); `dsmd call rpc.discover` lists the methods.

## 6. Keeping it true

- **File events** (fsnotify: kqueue on macOS, inotify on Linux) on the store's tree
  (every directory but `.git` and `node_modules`), on the git directory of the store and of
  each counted repo (`HEAD`, `packed-refs`, `refs/heads/`) and on the kinds register's cache
  (`$ANFS_STATE_HOME/kinds/declared`: the record types dsm keeps), gathered for 100 ms (a burst
  at most 1 s), then the reconcile's fingerprint compared with the loaded one: only a difference
  is a refresh, `dsm index`, then the index loaded again. Every writer is caught this way: the
  tools, a hand edit, a pull, a commit in a counted repo, a branch made, a package's kinds.
- **What changes no content reloads nothing.** A Chmod alone is no event: kqueue reports a
  read's access as one, so `dsm index`'s own reads (`git hash-object` of
  `.anfs/commits-map.tsv`) were a refresh each, a loop (chive, anfs-550zy). A touch, or the same
  bytes written again, leaves the fingerprint as it was. A mode change is the reconcile's.
- **A lost event** (an overflow, a watcher's error) marks the store unknown and rescans it;
  until the rescan is done the store answers 69 and the tool answers for it.
- **The reconcile**, every 30 s per loaded store, compares a fingerprint with the one the loaded
  index was built from (taken before its `dsm index`, so a change during it is seen next): the
  store's HEAD, `git status --porcelain` with every changed file's blob (never its mtime or size:
  an edit of the same size in the same tick is a change), each counted repo's HEAD and branches,
  and the kinds register's blob. A difference is a change no event told of, and refreshes.
- **`fresh: true`** on a read runs the reconcile's check first and refreshes before answering
  when it differs, for a caller that must be sure (a validate, a release gate).
- **A fault** in one store's load or refresh (a panic, a failed `dsm index`) marks that store
  unknown; the others answer.
- **The stores' list** (`dsm store list --json`) is read again when `machine.yml`, dsm's
  settings files or the paths dsm's own store cache watches change.

## 7. `dsmd.scope` in machine.yml

One dsmd runs per user per host, whatever the setting, and a read that names one store is
answered for any store of the host. `dsmd.scope` in the host's `~/.config/anfs/machine.yml` says
what a read may see across stores:

| `dsmd.scope` | Every store (`dsm.store.list` with none named) | The stores above (`up`) |
|---|---|---|
| `host` | answered | followed across organisations |
| `organisation` (the default) | the tool's | only within the named store's organisation (its space's first word, else its repository's) |
| `space` | the tool's | none: a read with `up` that reaches another store is not cached |

A read whose versions dsmd will not give is not cached and takes the forward or the tool (A read's three paths). An
install with one organisation is the same under `host` and `organisation`; a host that works for
several organisations with links across them sets `host`, as this Mac does. `dsmd serve` reads
it at start (`--scope` overrides); a change takes effect with `ppm install -r anfs/dsmd`.

## 8. anfsd's forward and version cache

anfsd names no tool and no server. Both behaviours are declarations the packages make and
`anfs __rpctable` hands it:

- **`meta.served_by`** in a package's `package.yml`: `{<server>: {socket: <file>, methods:
  [...]}}`. dsm's names dsmd, the socket `dsmd.sock` (the paths register's `socket` activity:
  `$XDG_RUNTIME_DIR/anfs/sockets/` on Linux, `~/.local/state/anfs/sockets/` on macOS) and six
  reads. A package names only its own tools' methods, and only reads (`dsm.index` writes, so it
  is not there). The table gives each method `x-anfs-served-by` and the servers their sockets.
- **`cli_cmd --cache store`** in a tool's command declaration: a read whose result depends only
  on the stores it names. Its method says `x-anfs-cache: store`. Today: dsm's `count`, `record
  list`, `record show`, `record resolve`, `question list`; wim's `graph show`, `count`,
  `item-type show`, `unit list`, `unit show`.

The versions come from `<namespace>.index.list` on the socket of a server whose methods share one
namespace (dsmd: `dsm.index.list`). The cache's key is the method, its params in sorted order,
the table's version, the tool's version (an upgrade empties it) and the grant. One run per key:
others asking meanwhile wait for it. A kept answer older than ten minutes since it was last asked
goes. When a version moves, the reads asked in the last ten minutes that named that store run
again in the background, so the page after a save finds them warm. A forward or a versions call
waits at most 2 s (`ForwardTimeout`).

## 9. The gateway, and the ui today

**The gateway** (`Anfs::Model::Gateway`, sdk `model/lib/anfs/model/gateway.rb`) is anfs-model's
one way to the toolkit API: every read and write the models built from Quire's item type make,
each one call through the SDK's client, counted (`calls`: what a page's call budget and
`strict_loading`'s tests read). A kind's rows are `dsm.record.list {view: wim, where, store}`; the
front matter its view lacks is `dsm.record.list {type: items, where, store}`; the item type is
`wim.item_type.show`; a store is `dsm.store.show` (exits 1, 64 and 69 are `StoreNotReachable`);
a write is `wim.item.update` with `if:` the version read. Whether dsmd or the tool answers is
anfsd's choice per call; the gateway never chooses and reaches no socket, file or index of its
own. `preload` is one call with the ids (`where: id=a,b,c`); a lazy read under `strict_loading`
raises.

**The ui as the code stands:**

- wim's ui plugin (kernel `packages/wim/ui`) reads through the SDK's raw results, not the
  models: `wim list`, `wim show`, `wim graph show`, the rail's `wim count` and `dsm count`, `dsm
  question list`, each kept in the client's cache (`Anfs::SDK::Cache`: 15 s, served stale up to
  600 s while read again).
- The ui's vendored ui-kit already offers `rpc.models`, the cached client the models read
  through; the ui's Gemfile does not yet carry anfs-model's dependencies (activemodel, globalid),
  and no page uses the models.
- Run on the host (`anfs ui up`, no `ANFS_RPC_URL`), the ui's SDK pipes to `anfs rpc --grant
  write`, which runs the tools itself: no forward and no version cache. In its container (pcm sets
  `ANFS_RPC_URL`) its calls reach anfsd, and the declared reads take A read's three paths.
- The items list and an item's page move onto the models, through the gateway, with a call
  budget per page; the ui's own stale cache then goes for the reads anfsd keeps by version. Every
  other page stays on the SDK's raw results until it moves.

## 10. dsmd down, and the service

The tools work as without dsmd: a refused connection fails in well under a millisecond; anfsd
runs the tool (forward refused) and keeps no answer (no versions); `dsmd call` exits 69. A store
dsmd is unsure of answers 69 while the others answer. Nothing a client sees changes but the time.
Tests hold the answers equal both ways: runtime's `forward_equal_test.go` (forwarded and tool
answers equal) and `views_test.go` (dsmd's view rows equal `dsm record list --view wim --json` on
every item of a store copy).

The service (kernel `packages/dsmd`, layer `agents`, in the `bus` stack): launchd `io.anfs.dsmd`
(KeepAlive, ThrottleInterval 10, its log `~/.local/state/anfs/tools/dsmd/dsmd.log`) or the systemd
user unit `dsmd.service` (Restart=on-failure, RestartSec=5), running `dsmd serve --socket
<the register's>`. Its binary is `ANFS_DSMD_BIN` in `~/.config/anfs/tools/dsmd/dsmd.local.env`
until a release is pinned; without one the install writes no service and says so. `anfs bus
status dsmd` shows its row. Each log line of a load names the store, why (first ask, file events
and the first path, the reconcile, `fresh: true`), the version, the records, and `dsm index`'s and
the load's time.

## 11. The budgets, and how they are measured

| Measure | Budget | Held by |
|---|---:|---|
| cold start with a current index, to the first answer | < 1 s | runtime `go/internal/dsmd/budget_test.go` |
| an outside change visible | < 1 s | runtime `budget_test.go` |
| the items list page's reads, warm | < 100 ms | the ui's `budget_test.rb`, with the two pages on the models, against a ui of its own |
| an item's page's reads | < 100 ms | the same |
| the first list after a save | < 1 s (300 ms once dsmd writes) | the same |
| a save, its commit included | within 25% of the tool path (200 ms once dsmd writes) | the same |
| dsmd's memory, every store of the host loaded and read | RSS < 100 MB, then lowered | not yet a test |

A budget is a failing test, best of three runs, never a target. The merge rule holds besides: a
live read 25% slower than the last recorded run stops the merge for the person.

- **The bench sets.** `packages/dsm/bench/run` and `packages/wim/bench/run` time the tools' reads
  on synthetic stores (`bench/scale --ms`, best of 3, 1k, 5k and for dsm 20k items) for `vrm perf`.
  With `ANFS_DSMD_BIN` each adds its dsmd set (`packages/dsm/bench/dsmd`): dsm's `load` (the first
  read after dsmd starts), `list`, `list.type`, `question.list`; wim's `view.wim` and
  `view.wim.id` (one item's row, a model's find). dsmd runs in the store's own temp HOME,
  `--scope space`, on a socket of its own; never the host's dsmd or anfsd. Each row is the wall
  clock of one `dsmd call`, its client's start included.
- **The TSV.** Every measurement is a row of [the measurements' TSV](anfs-sujq3-dsmd-the-store-engine-kept-resident.perf.tsv) in this store: `date
  host commit label benchmark size ms` (`vrm perf`'s row shape with the commit and a label), the
  benchmark `wim <read>`, `dsm <read>`, `dsmd <read>`, `live <command>` (on this store), `ui <page>
  <when>` (a GET; `after-change` the first after another agent's commit) or `spike <measure>`.
  A new run appends its rows under its own label; nothing is rewritten.
- **The live checks** go through anfsd's TCP API under the read grant, on this host's stores,
  with dsmd up and then stopped by its unit.

## 12. The numbers on this Mac

Apple M1 Pro, other agents working, best of 3 unless a range is given.

| Measure | ms |
|---|---:|
| a forwarded `dsm.record.list {view: wim}` on this store (1,096 rows), the first call | 91 |
| the same from anfsd's cache | 1.4 |
| the same after the store's version moved | 5-7 |
| the same as a tool, `dsm record list --view wim --json` | 691 |
| the same through anfsd with dsmd stopped | 378-430 |
| ids in bulk (`where: id=a,b`), first then warm | 59, then 0.5-7 |
| a refresh of this store (1,143 records): `dsm index`, the whole load | 335-370, 556-601 |
| the dsmd set, 1k items: load, list, list.type, question.list, view.wim, view.wim.id | 508, 12, 13, 7, 13, 6 |
| the dsmd set, 5k items: the same | 556, 23, 35, 7, 28, 6 |
| the ui on the host, its own reads: the items list, an item, warm | 50, 19 |
| the same, the first GET after another agent's commit | 7,500-34,300 and 3,500-11,100 |

In the quire-orm spike (sdk branch `quire-orm`), the models over dsmd on two store copies (1,068 items): the list
warm 20, the first list after a save 90, an item's page 2.5, an outside change visible 671, a
cold start 588; wim's views over the index in memory 33, the index into memory 29. Its memory
with both stores loaded and read: RSS 130 MB (footprint 124), of which the Go heap is about 6 MB;
the rest is SQLite's blocks and modernc's allocator, which keeps its high-water mark. The
binary is 12.0 MB.

## 13. What is left out, and where it goes

- **Writes through dsmd**, after the store engine takes values rather than a file's text: a write
  method on a socket of its own (refused on the read socket), writes to a store in order, `--if`
  checked against memory and the file's blob on disk, only the changed keys' lines written, one
  commit with the tool's trailers, then the index swapped before the answer. A test holds dsmd's
  bytes equal to `dsm record update`'s on twenty items. The save's budgets tighten then (300 ms
  and 200 ms).
- **The tools through `dsmd call`**: dsm's and wim's own freshness check one call to dsmd rather
  than eleven git processes.
- **Warm tool workers**: anfsd keeping a tool's process with its libraries loaded and forking one
  per request, about 75 ms off every call that still runs a tool.
- **Memory**: the RSS budget as a failing test, and its levers measured one by one (bodies and
  FTS left on disk, one block per store, SQLite's own limits, loading rows rather than the whole
  file, `GOMEMLIMIT` and whether modernc's allocator returns pages at all).
- **More methods answered equal**: `dsm.record.show`, `record.resolve`, `store.show`; dsm's
  search, validate and history stay on the index on disk.
- **The ui's other pages** on the models, page by page.
- **Another fleet node's stores**: a host's dsmd serves only its own stores; another node's are
  read through that node's toolkit API, under its token's scope.

## 14. The code to read first

- runtime `go/internal/dsmd/engine.go` (the stores, a load, the swap, the reconcile),
  `watch.go` and `git.go` (the events, the fingerprint, the version), `server.go` (the socket,
  the methods, 69), `reads.go` and `views.go` (dsm's SQL and the views), `sqlite.go` (the driver's
  calls); `go/cmd/dsmd/main.go`.
- runtime `go/internal/rpc/forward.go`, `cache.go`, `table.go`.
- kernel `packages/dsm/package.yml` (`meta.served_by`), `packages/wim/package.yml` (`meta.dsm.view`),
  wim's `views.sql`, `distro/bin/anfs` (`_rpc_served`, `__rpctable`), `distro/lib/anfs/cli.sh`
  (`--cache`), `packages/dsmd/`.
- sdk `model/lib/anfs/model/gateway.rb`.

## Decided in

- anfs-sujq3 (lifeboat): Q1 Go in runtime, the package in kernel; Q2 b wim's rules as SQL views
  over the index; Q3 `dsmd.scope`; Q4-Q11 the socket, the forward and cache, keeping it true,
  writes, the index kept, the order, the budgets and the TSV; Q12 modernc.org/sqlite.
- anfs-klmu0 (keel): Q1-Q9, one merge in four steps, one way out of the models (the gateway),
  wim's views over the index, the read-only start and its budgets, the cache for the rail's reads.
- anfs-z8pas (waltz): the memory budget and its levers.
