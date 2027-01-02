---
type: item
id: anfs-sujq3
title: "dsmd: the store engine kept resident, reads in milliseconds, with wim's rules, grants and events"
kind: plan
state: done
unit_id: 1y234rcrkc
needs: person
name: lifeboat
created_at: "2026-12-29T19:48:14+08:00"
closed_at: "2026-12-30T07:56:20+08:00"
generated: {by: claude, at: "2026-12-29T19:48:15+08:00"}
---

# dsmd: the store engine kept resident, reads in milliseconds, with wim's rules, grants and events

## Goal

The person (2026-12-29): a page that takes 20 seconds is impossible, even for 10 or 20 rows. The store engine is kept resident: dsmd, a service that holds each document store's index in memory and answers the tools' reads and writes in milliseconds, keeping wim's rules, the toolkit API's grants and the bus's events. The quire-orm spike measured the gap: through the tools a warm find is 153 ms, a where over every item 167 ms, a save 1.6 s (about 6 s after another write, wim's re-index), the ui's /items 14-16 s cold; the files adapter's cache design opens a store in 12 ms and answers in under 1 ms (spike README, "The numbers").

## Spec

Written 2026-12-29 against kernel main (dsm's index schema 18, FORMAT 3.1), runtime f5c2a82,
the quire-orm spike (sdk branch quire-orm, 91b35b5, read only) and the document store as it was
that day. Prior art: quill (anfs-g4rko: dsmd may cache the registry), d9ylx (dsm a tool or a
service, pros and cons open), zinc (anfs-o3ny7: one write boundary a service can take over),
pasture (anfs-s38n0: the four layers, dsmd left open, Q12), seaside (anfs-2ie2u: models over the
tools, the files adapter never loaded by anfs, Q12; a store on another host answers through a
tool there), hearth (anfs-vpwr0: wim's computed rules stay wim's code), padlock (anfs-60e8g: the
undo, smoke and timings paragraphs). Every number below is this Mac's (Apple M1 Pro), wall clock,
best of 3, reads only, unless it says it is the spike's.

### 1. Where a page's time goes today

**Calls per page**, from the code (`packages/wim/ui/plugin.rb`, `lib/lists.rb`,
`lib/counts.rb`, `lib/wim_ui.rb`; dsm's plugin's rail counts), each one tool process through
anfsd's fast path (at most 16 at once, `ANFS_ANFSD_RPC_MAX`), each kept by the ui 15 s and
served stale up to 600 s while read again (sdk `cache.rb`, `TTL`, `STALE_TTL`):

| Page | Calls (ms each, measured 2026-12-29) | Calls |
|---|---|---:|
| `/anfs/technical/items` | the stores at once: `dsm store list` 99, `wsm repo list` 355, `wsm space list` 477; the store's version, `dsm count` 295; the list, `wim list --up` 767 (skipped when the version is the one kept); the rail: `wim count` over the 3 stores 842, `dsm count` over them 659 | 7 |
| an item's page | the stores (3, as above); at once `wim show` 966, `dsm question list` 274, `wim graph show` 858; the rail's 2 | 8 |

So a page whose reads are all cold costs about the slowest call of each group, summed: ~2 s for
the list, ~2.5 s for an item. The 9-16 s (and 24 s for rws's, 33 s for cnfs's item pages, the
coordinator's measures) is wim's cache: it holds the whole store under the store's version, so
**any commit to the store** (an agent's `wim log create`, every few minutes on a busy day)
invalidates it whole, and the next `wim list`, `wim count`, `wim show` and `wim graph show`
each rebuild it (~5 s each, the spike's), racing one another. The ui's stale cache hides some of it
and shows a page older than the save that preceded it.

**One call's ~300 ms**, `dsm list --json` (312 ms), traced (`bash -x` with timestamps) and its
parts timed alone:

| Part | ms |
|---|---:|
| bash's start, core's libraries, the kinds register (`dsm --version` 85; `bash -c true` 9) | ~85 |
| the freshness check: 11 git processes (rev-parse 8, hash-object 7, status 14, a `for-each-ref` per counted repo: 8 of them at ~8), the event cursor's stat | ~100 |
| the query, its JSON made by SQLite itself (`json_object` over `front_matter`: 1 sqlite3, 9) | ~9 |
| jq, twice (the name rule's SQL, not the output; ~4 each) | ~8 |
| bash between them: the argv, building the SQL, printf | ~110 |

A wim call adds its own start and a **whole dsm process** for the store's version: `wim list`
(503) is wim's start (73), `dsm index --json` (303, its own start and freshness), then `source` of
its cached script of the store's arrays and the rows shaped again in bash. `wim show` (966) runs
`dsm store path` and `dsm record show` (two dsm processes, each with its freshness check), then
three `git hash-object`. The serialising is not the cost (section 6): the processes and the
checks around them are.

**What dsmd removes**: the nested dsm processes (a call on a socket, under 1 ms), the
freshness check (dsmd knows the version: section 4), wim's whole-store rebuild (section 2: ~30 ms
on dsmd's rows), and, for a read answered from the cache (section 3), the tool's process
altogether. **What is left**: on a cache miss, the tool's start (~75 ms) and its shaping;
anfsd's relay (~1 ms); the ui's own render (17 ms for an item, 57 ms for the list, warm: hearth's
baseline); and on a write, `git commit` (26 ms, the spike's).

### 2. What dsmd owns, and what stays dsm's and wim's

dsmd is the store engine kept running: it holds, per document store, what dsm's index holds,
in memory, and answers the store engine's reads and writes. It never learns what a field means
(the document layers: the engine "never knowing what a field means"); a tool's meaning stays in
the tool.

| | dsmd (the store engine, running) | dsm's commands (tools) | wim (tool) |
|---|---|---|---|
| Holds | each store's records (path, type, id, name, front matter, blob), `record_links` both ways, the commits and trailers naming each record, the branches naming one, the version; bodies read from disk when asked | the SQLite index on disk (section 6); search, validate, history, questions, notices, docs | Quire's meaning for items: the derived fields, the checks, the unit's list |
| Answers | `dsm record list` (filters by field with globs, ids in bulk, pages), `record show`, resolve (id or name to record), links and backlinks, the version (`dsm index --json`'s), and writes (section 5) | as today, reading through dsmd when it is up (their freshness check becomes one call) | as today; its load reads dsmd's rows |
| Never | a kind's states, blocked, progress, a name's rule beyond the store engine's (the field that holds a word) | a file another tool keeps | a file |

**wim's rules, warm.** They stay wim's code, one implementation, in wim's process. What changes
is wim's load: today it turns dsm's JSON into a bash script of arrays (jq), sources it, and
computes blocked, blocks, depth and progress in bash loops over the whole store; that is the ~5 s
after every change. Instead, one jq program in wim's package (`derive.jq`) computes the derived
fields (FORMAT 7, 7.1) over the store's rows and commit facts, as JSON, and wim's load uses it
always, dsmd up or down. Measured: a sketch of it over this store's 1,118 records (blocked,
blocks, depth) takes 29 ms with jq's start, and agrees with `wim list --json` on every one of
the 1,071 items (109 blocked). wim keeps its result under the store's version as today, so a
change costs ~30 ms, not ~5 s. The other ways, weighed (Q2): a second implementation of the
rules inside dsmd (puts meaning in the store engine); a resident wim in another language (a
second implementation); cached results alone (the 5 s stays, moved onto the save's path).

### 3. How the tools and the ui reach it

- **Its own sockets**, two, as anfs rpc's on Linux: read and write, mode 0600, at the place
  the paths register gives (a new entry; Linux under `$XDG_RUNTIME_DIR/anfs/`, macOS under
  `$ANFS_STATE_HOME`), speaking the toolkit API's wire (JSON-RPC 2.0, a request per line, its
  errors, `version`/`--if` and 75). Never TCP, never the network: a container or another host
  reaches it only through anfsd.
- **The ui changes nothing on the wire**: it keeps its one connection to anfsd. anfsd's fast
  path forwards the methods a package declares as served by a resident server (dsm's
  package.yml names its engine methods and `dsmd`; core names no package) to that server's
  socket, under the grant anfsd already checks from its table; a refused connection falls back to
  running the tool, as now.
- **A read's result cached by store version** (Q4), in anfsd's fast path: a read declared
  cacheable (`cli_cmd ... --cache store`: wim's list, show, count, graph; dsm's count, question
  list) is answered from the cache when every store it names (its `--store`s, the stores above
  for `--up`) is at the version it was read at; dsmd gives the versions (one call, ~0.1 ms).
  Never stale: a moved version is a miss; one read runs at a time per key, others wait for it;
  after a version moves, the reads asked in the last ten minutes are run again in the
  background, so the page after a save finds them. The tools' own versions are part of the key
  (an upgrade empties it, as anfsd's table goes stale on ppm's tracker). The ui's 15 s/600 s
  stale cache then goes for these reads (it is what shows a page older than its save).
- **The tools** (bash) reach dsmd through its binary as a client (`dsmd call <method> <json>`, a
  Go start of ~3 ms), when its socket answers; otherwise their own path (section 8).
- **The grants** stay the toolkit API's, read and write, checked by anfsd as now. dsmd trusts its
  socket's peer (the account that owns it, by the file's mode) and refuses a write on the read socket.
- **Language and home** (Q1): Go, its own binary (`go/cmd/dsmd` in anfs-io/runtime, beside
  anfsd), its package `anfs/dsmd` in kernel. Why: a resident service on every host, Debian
  servers and fleet included, where no package installs Ruby (the ui's Ruby is in its container);
  one pinned binary as anfsd and nats are; ~20-30 MB (section 10); the wire, the listeners and
  fsnotify already in runtime's Go (`internal/rpc`, the shipper). Against: the spike's cache
  design and surgical writer are Ruby, so they are ported (~1,500 lines), and a YAML writer
  that keeps every byte but the changed keys is written again in Go. Not inside anfsd: anfsd has
  "no logic of its own" (the CLI's table), its install is the person's by hand because it
  restarts the bus, and a store engine's fault would stop dispatch. Not Ruby: a runtime on every
  host for one service, and the open gem's files adapter loaded by anfs (seaside Q12). wim's rules
  stay bash and jq (section 2), whatever dsmd's language.
- **Scope** (Q3): one dsmd per user per host (as anfsd), for every store of every organisation
  dsm lists there. Each store is its own snapshot, loaded on first ask and kept; a fault in one
  store's handling is recovered and marks that store unknown (it reloads; the others answer).
  One process per store would mean a unit per store, a watcher and ~13 MB each, and a store added
  needing an install; one per organisation buys nothing today, since one host's API reads every
  organisation's stores (seaside Q7) and at fleet the token's scope is checked at the API's door,
  not in dsmd.

### 4. The index in memory, and how it stays true

- **Git is the source.** dsmd holds only what dsm's index holds; deleting its state loses
  nothing.
- **Its own writes** are applied to its snapshot when their commit succeeds, before it answers:
  a read after a write it made never sees the old value.
- **Other writers** (a tool run while dsmd was down, a hand edit, a pull, an agent's commit in a
  code repo counted for progress, a branch made): file events (FSEvents on macOS, inotify on
  Linux, through fsnotify) on the store's tree and on each counted repo's `.git` (HEAD, refs,
  packed-refs), debounced 100 ms; then dsm's own incremental refresh (`dsm index`, the one code
  that builds the index: section 6) and the changed rows read back from SQLite by blob. Visible within ~0.5 s
  (`dsm index` when little changed: 303 ms). A lost event (FSEvents' must-scan, inotify's
  overflow) rescans that store; a reconcile every 30 s (the shipper's period) compares HEAD, the
  status and the refs with what the snapshot was built from.
- **A file's identity is its blob**, not its mtime and size (the spike's caveat: an edit in the
  same tick of the same size is missed by an mtime check).
- **A reader mid-write** sees the snapshot of its moment: each store's snapshot is immutable and
  swapped whole after a write's commit (or after a refresh); never half a write.
- **Every answer carries the version** it was read at; `fresh: true` makes dsmd run the
  reconcile's check first (~20 ms) for a caller that must be sure (a validate, a release gate).

### 5. Writes

1. A client writes through the tool, as now: the models call `wim.item.update` (the
   tool applies Quire: the enum, a cycle refused, a name unique, `--if`), never dsmd directly.
2. The tool hands the store engine values, not text (zinc), and with dsmd up the engine is
   dsmd: `dsm.record.update` (or a batch: the record and its unit's list in one commit).
3. dsmd: writes to a store in order, one at a time; `--if` checked against the
   snapshot and the file's blob on disk (a hand edit since the read is refused, 75); the bytes
   written (only the changed keys' lines, a new key where the schema's order puts it, every other
   byte kept, re-read and compared before the commit: the spike's writer); `git commit --only --
   <paths>` with the trailers the tool passes (`Dsm-Item:`, the agent's); the snapshot swapped;
   the new version answered. git's `index.lock` held by another process: retried up to 2 s, then
   busy.
4. The tool logs its event (`item.updated`, events.sh, as today: tools hold no bus client, anfsd
   ships it).
5. With dsmd down, step 2 is `dsm record update` as now. The two writers are held equal by a
   test: the same values on twenty items give the same bytes (zinc's smoke).

The ~6 s after a write goes: wim's next load is ~30 ms (section 2). A save's estimate: wim's
start 75, its checks on the cached derived fields ~20, dsmd's write 13 and commit 26, the event
~5: ~140 ms (Q9's warm workers would take ~70 off it).

### 6. dsm's SQLite index and wim's cache, with dsmd; JSON in SQLite

- **The SQLite index stays** (Q7): it is dsmd's warm start (rows loaded from it in ~10 ms,
  not every file parsed), the tools' whole path when dsmd is down, search (FTS5: records, docs,
  commits, questions, notices), validate, history, and ad-hoc reads. dsmd keeps it current by
  running `dsm index` behind changes (section 4), so the tools' freshness checks find it current
  and dsm keeps one code that builds the index and one front-matter parser. It is not replaced.
- **wim's cache** becomes small: the derived fields as JSON under the store's version (section 2),
  not a script of bash arrays and a copy of the store's tree. Today: 250 MB in
  `~/.cache/anfs/tools/wim`.
- **JSON in SQLite is half done.** `records.front_matter` is already the whole front matter as
  JSON, `record_links` is normalised, and `dsm list --json` already has SQLite emit its JSON
  (`json_object`, `format/records.sh:807`); its two jq runs build SQL, not output. Measured on a
  copy of the index: SQLite's JSON of every item's front matter 9 ms with its process, a filtered
  one with `->>` 8 ms; the same through jq 17 ms; the spike builds every item's record from JSON
  in 1.5-3.3 ms. The person's "serialise and deserialise for nothing" is real as a chain (files,
  SQLite, JSON, wim's bash arrays, JSON again, the SDK's objects), but its serialising steps cost
  ~10 ms together; what costs is a process per step and a freshness check per process.
- **The minimal chain.** With dsmd: memory, JSON on a socket, anfsd's relay, the SDK's parse,
  records: no process. Without: one tool process whose SQLite emits the JSON, no nested dsm, no
  bash arrays: ~150 ms.
- **What is left to do on SQLite**: wim's load on JSON (`derive.jq`, section 2), the step that
  pays; generated columns or JSON indexes for the fields filtered on (state, unit_id, kind,
  priority, needs) only when a bench shows the scan (at 1,118 rows a `json_extract` scan is
  under 5 ms; at 20k, `dsm bench` list is 4.1 s, mostly not SQL); JSONB not now (smaller, faster to
  extract, but `front_matter` is read as text by every reader).
- **attr_json** is ActiveRecord's (typed attributes over a JSON column, jsonb first). The models
  are ActiveModel over the tools, and no client opens the SQLite file (the document layers;
  seaside Q12), so it fits only a Ruby service using ActiveRecord on that file, which this design
  is not. Rec: not used (Q8).
- **Stale indexes**: `~/.cache/anfs/tools/dsm` holds 190 MB, ~115 MB of it for sources gone or
  moved: `anfs.sqlite3` (schema 17, this store before its id), `docs-b83935a3` (16, the store at
  `~/.local/share/anfs/spaces/anfs/technical/docs`, before the organisations' paths),
  `docs-0a247db3` (16, `work/wim/docs`), `docs-dd4b62b9` (16, `jobs/wim-cnfs/docs`),
  `docs-1c4645c9` (16, a workflow-spike sandbox), `docs-clone-8b972588` (17, hearth's scratch
  clone). The live three: vl3fvukzbv 38 MB, ivdxrlls6k (cnfs) 11 MB, j5ftceiysh (rws) 1 MB.
  Their cleanup is chalet (anfs-ose59).

### 7. Lifecycle and the package

- **`anfs/dsmd`**, layer `agents`, depends on `dsm` and `linger`; in the `bus` stack beside
  anfsd (which forwards to it). Its binary pinned (`pins.yml`) as anfsd's, or `ANFS_DSMD_BIN` (a
  build from source) until runtime releases it.
- **Its unit**, written by `post_install` as anfsd's (lib/anfs/service.sh): launchd
  `io.anfs.dsmd` (`KeepAlive`, `ThrottleInterval` 10), systemd user `dsmd.service`
  (`Restart=on-failure`, `RestartSec=5`), linger for a host with no login. Started at login, not by
  its socket: its value is being warm.
- **Start**: `dsm store list`; each store loaded on first ask (`dsm index`, then its rows from
  SQLite), the stores asked last time loaded at once (a list in its state). **Stop**: the writes in
  flight finish, the sockets closed; the tools fall back.
- **Shown and undone**: `ppm install -n anfs/dsmd` shows the binary, the unit and its load;
  `post_remove` unloads and deletes them; `anfs implode` does it too; its state and cache are
  rebuildable and deleted. An upgrade is a restart, nothing migrated. `anfs bus status` gains a
  `dsmd` row (its stores, their versions, the last rescan).

### 8. dsmd down or not installed

The tools work as today, slower, never wrong: the client's connect fails in under 1 ms and the
tool takes its own path (its index and its freshness check); anfsd's forward is refused and it
runs the tool; the cache's misses run the tool. dsmd answers only for a store whose snapshot it
has checked: a store it is unsure of (a lost event, a failed refresh, a fault) answers "not
loaded", and the caller takes the tool's path until it is rescanned. The bench's down set holds
the answers equal both ways.

### 9. Fleet

A host's dsmd serves only that host's stores and never listens on the network. A store on
another host answers through that host's toolkit API (over the tailnet, a token), whose fast
path forwards to its dsmd: seaside's `Store` model maps the store's id to its host (badger's fleet
entry, anfs-gu7u9), the model holds a client per host (`Model.client_for(store_id)`). Reads only
across hosts; a write goes to the store's own host's tools under a write token. dsmd's versions let
the client keep another host's answers until that host's version moves (one cheap call). What an
organisation may read of another host is the token's scope at that host's API, never dsmd's.

### 10. Memory

Measured on this store's rows (1,118 records; copied from the index, loaded as parsed JSON):

| Held | Go (heap) | Ruby (RSS) |
|---|---:|---:|
| rows only (path, type, id, name, blob, front matter: 335 KB of JSON) | 1.4 MB | 1.9 MB |
| with bodies (5.7 MB of text) | 7.3 MB | 13.5 MB |
| the process before any row | ~13 MB (anfsd: 24 MB RSS) | 40 MB (activemodel, activesupport) |

The commits (6,115), their items (5,715) and the links (11,041) add an estimated 2-3 MB. This
host's three stores (1,366 records): **~25 MB in Go, rows only** (bodies read from disk when
asked); ~55 MB in Ruby. Ten stores of this size: ~45 MB in Go.

### 11. The budget, how it is measured, and the order

| Measure | Today | Budget |
|---|---:|---:|
| the list page's reads, warm (the calls of section 1) | ~2 s, 9-16 s after a change | < 100 ms |
| the first list after a save | ~5 s (wim's rebuild) | < 300 ms |
| an item page's reads | ~2.5 s | < 100 ms |
| a save, its commit included | 1.6 s, ~6 s after another write | < 200 ms |
| an outside change visible | at the next read | < 1 s |
| dsmd's cold start, one store with a current index | - | < 1 s (`dsm index` 303 + rows ~10) |
| a store's first index ever | 13 s (the spike's fresh sandbox) | unchanged: the install warms it |

- **How**: the bench sets (`packages/wim/bench/run`, `packages/dsm/bench/run`, best of 3, 1k
  and 5k), each gaining a `dsmd` set; the live set on a pinned docs commit (padlock Q17); the
  ui's two pages cold and warm, read by a GET (today's ui) and through the slice's pages; each page's
  calls counted (`Store.calls`, the spike's).
- **Recorded over time** (Q11): vrm perf's row shape (a row per benchmark and size), one row per
  run with its commit and a label (`before`, the step's name, `after`), appended to a TSV beside
  this item in the store; the baseline taken on main before any change; vrm's release rows at
  the next release as now.
- **The regression rule**: a budget is a failing test in the slice's bench, not a target; and
  padlock's rule holds (a live read 25% slower than the last recorded run stops the merge for
  the person).
- **The order** (the person leans to it, Q10): agreed, as two steps. First the baseline, then
  "JSON first" on kernel: wim's load on `derive.jq`, wim asking dsm once rather than through nested
  processes, measured; it is small, needs no new service, and is dsmd's down path and wim's load
  whatever comes next (pages from ~2 s and 9-16 s to about 1 s). Then dsmd, in the spike, for
  under 100 ms. The cache (section 3) and the warm workers (Q9) after.

### 12. The slice in the spike

The person (2026-12-29): the spike is the slice: dsmd, the models over it, and the ui's items list
and item page on the models, measured; dill's other pages land on main after. It mirrors section
2-5 with stand-ins where the change is another repo's:

- **dsmd** in Go, in the spike (`spikes/quire-orm/dsmd/`, its own module), on the files
  adapter's cache design: rows by blob, an inverted index per reference field, loaded from dsm's
  SQLite, the watcher and reconcile, the snapshots, the writer ported from `front_matter.rb`, the
  two sockets on the toolkit API's wire.
- **wim's load on JSON**, as a stand-in: `bin/wim-derive` (dsmd's rows, `derive.jq`, wim list's
  JSON shape) and `bin/wim-update` (wim's checks over the derived rows, then dsmd's write). The
  kernel's wim gets it in step one (section 11), not from the spike.
- **The cache**, as a stand-in in the models' new `dsmd` adapter (wim's answers kept by the
  versions dsmd gives), where anfsd's fast path keeps it later.
- **The pages**: a Roda and Phlex app in the spike (`app/ui/`), the items list (the filter
  sidebar's facets as wim's plugin has them) and an item's page (its blocked_by and blocks
  preloaded, its graph both ways from the derived fields, its questions), on the models, under
  strict_loading, run on the host.
- **Reused from the spike**: the Registry, the models and their associations, the adapter seam
  and its conformance tests, `Store.calls`, the sandbox's copies, `bin/bench`; the cache design
  (rows by file, an inverted index per reference field) and the surgical writer, ported to Go.

### 13. Risks, and what is left out

- **Two writers** (Go when dsmd is up, dsm's bash when it is down) drifting: the bytes test of
  section 5, and zinc first, so both write from values.
- **A missed change**: blobs not mtimes, rescans on a lost event, the 30 s reconcile, `fresh:
  true`; a store in doubt answers "not loaded", never stale.
- **The cache's key** missing an input (a store above, `quire.yml`, a tool's version): every
  input a read names is in the key, and a read that names one the key lacks is not declared
  cacheable.
- **Memory with bodies** grows with the stores' text: bodies stay on disk.
- **Left out**: dsm's other readers (search, validate, history) stay on SQLite; wim's
  `validate` and the unit's list render on dsmd come after; a write across stores; the warm tool
  workers (Q9); the registry of ids across stores (quill) stays an idea, though dsmd is where it
  would live; the stale caches' cleanup is chalet (anfs-ose59).

Q1-Q11 below (a batch), answered: the **Decided:** line after them.

1. **dsmd's language and home.** a) Go, its own binary in anfs-io/runtime, package `anfs/dsmd`
   in kernel; b) inside anfsd; c) Ruby, the spike's cache design as is; d) a bash service.
   Rec: a (no Ruby on servers, one pinned binary, ~25 MB, runtime's wire and fsnotify reused; anfsd
   keeps no logic of its own).
2. **wim's rules, warm.** a) one jq program in wim (`derive.jq`) for the derived fields, used by
   wim's load always, over dsmd's rows when it is up (one implementation; ~30 ms, not ~5 s); b) a
   second implementation in dsmd; c) a resident wim in another language; d) cached results only.
   Rec: a.
3. **Scope.** One dsmd per user per host for every store of every organisation, each store its own
   snapshot, a fault marking only that store unknown; not one per store or per organisation (grants
   stay at the API's door). Rec: yes.
4. **How it is reached.** Two unix sockets of its own (read, write) on the toolkit API's wire;
   anfsd forwards the engine methods a package declares, and keeps a read's result by store
   version (never stale, run again in the background after a change); the tools call it through
   `dsmd call`; the ui's stale cache goes for these reads. Rec: yes.
5. **Keeping it true.** File events on the store and its counted repos' `.git`, a rescan on a
   lost event, a 30 s reconcile, blobs not mtimes, `fresh: true` for a caller that must be sure;
   rather than the spike's stat of every file on each request. Rec: yes.
6. **Writes.** Through the tool always; dsmd is the engine's boundary when it is up (writes to a
   store in order, `--if` against memory and disk, the spike's surgical writer, one commit with the
   tool's trailers); the event stays the tool's; zinc lands first, and a test holds the bash and
   Go writers' bytes equal. Rec: yes.
7. **dsm's SQLite index stays**: dsmd's warm start, the tools' path when it is down, search,
   validate, history; kept current by `dsm index` behind dsmd's changes (one index code, one
   parser). Rec: yes.
8. **JSON in SQLite.** Already the front matter's form and dsm list's output; the work left is
   wim's load on JSON (Q2); generated columns only when a bench shows the scan; JSONB not now;
   attr_json not used (ActiveRecord's, and no client opens the index). Rec: yes.
9. **Warm tool workers**, its own item, after the slice: anfsd keeps a tool's process with its
   libraries loaded and forks one per request (bash's subshell), taking ~75 ms off every call that
   still runs a tool. Rec: yes, filed after the slice's numbers.
10. **The order.** The baseline now; then "JSON first" on kernel (wim's load on `derive.jq`, no
    nested dsm calls), measured; then the spike's slice; then anfsd's forward and cache, and the
    package. Rec: yes.
11. **Timings over time.** vrm perf's row shape, a row per benchmark and run (commit, label),
    appended to a TSV beside this item; the budgets as failing tests in the slice's bench; padlock's
    25% rule for merges. Rec: yes.

**Decided:** (the person, 2026-12-29) Q1 a: Go, its own binary in anfs-io/runtime, package `anfs/dsmd` in kernel. Q2 b (not derive.jq): wim's rules (blocked, progress from the indexed commit_items and commit_trailers, counts) are SQL views that wim ships over dsm's index, run by SQLite wherever the index is (on disk for the tools, in memory in dsmd), emitting JSON itself: no jq, no bash arrays, no git for progress; proven first by timing the SQL against the derive.jq sketch on a copy of the index. Q8 and Q10 read "wim's load on the SQL views" where they say derive.jq. Q3: dsmd's scope is a setting in the host's `machine.yml`, one of `host`, `organisation` or `space` (a space has one store: per store), default `organisation` (an install usually has one organisation, where host and organisation are the same; a consulting host's clients stay apart); this Mac (Roteoh's, several organisations, links across them) sets `host`. Q4-Q11 yes, as written (Q7: dsmd's memory is the same SQLite index loaded in memory, with Q2's views; Q8 and Q10 with Q2's views for derive.jq).


**Decided:** (the person, 2026-12-30) Q12 a: modernc.org/sqlite; the probe passed (sdk a7ce88f). Q12 below (found building the spike's dsmd, 2026-12-29).

12. **dsmd's SQLite driver in runtime.** dsmd holds each store's index as an SQLite image in
    memory: it needs `sqlite3_serialize`/`sqlite3_deserialize` (read-only on a shared buffer), an
    authorizer (safe mode) and FTS5. The spike binds the system's libsqlite3 through cgo (macOS
    3.54; no Go driver was in the module cache, nothing installed). runtime's release builds with
    `CGO_ENABLED=0` for every os and arch (`.github/workflows/release.yml`), so cgo does not fit:
    a) modernc.org/sqlite, pure Go (a C-to-Go translation of SQLite; CGO_ENABLED=0 kept; slower than
    C, about 1.5-2x on queries); b) ncruces/go-sqlite3, SQLite in WebAssembly on wazero (pure Go,
    its serdes extension); c) cgo (mattn/go-sqlite3, SQLite bundled) and native release builds per
    platform, a change to runtime's release. Each is a new dependency in runtime's go.mod. Rec: a,
    once a probe confirms its serialize, deserialize and authorizer reach Go and the budgets still
    pass with it (the spike's views run in ~30 ms native; twice that is within section 11's);
    else b.
## Plan

For the spike's slice, once the questions are answered. Job `quire-orm` (the spike's), sdk
worktree `agm job path quire-orm sdk`, `spikes/quire-orm/`; its scratch for the timings; the
sandbox's copies only, never a real store.

0. **The baseline**, before any change: the bench sets (best of 3, 1k and 5k), the live set on a
   pinned docs commit, the ui's `/anfs/technical/items` and an item's page by GET (warm, and
   after a store change), each page's calls; the first rows of the TSV (Q11).
1. **The SQL views first** (kernel, its own task, Q10, Q2 b): wim's rules as SQL views over dsm's
   index (`views.sql` in wim, run by `dsm record list --sql`: read-only, SQLite's safe mode),
   emitting wim's rows and JSON; wim's list, show, graph show and count on them, the nested dsm
   calls and wim's whole-store rebuild gone from those reads; wim's bats files and dsm's index
   tests, the bench; measured against step 0.
2. **dsmd in the spike**: `dsmd/` (Go): the snapshots loaded from the sandbox's SQLite, the read
   methods, the two sockets, the watcher and reconcile, the writer. Go tests:
   `store_test.go` (load, filters, ids in bulk, pages), `watch_test.go` (an edit, a commit in a
   counted repo, a pull, a lost event's rescan; visible under 1 s), `snapshot_test.go` (a reader
   mid-write sees the old snapshot), `write_test.go` (the bytes equal to `dsm record update`'s on
   twenty items; `--if` stale 75; two writers in order; a hand edit since the read refused),
   `wire_test.go` (the token line, the grants, the errors).
3. **The stand-ins**: `bin/wim-derive` (wim's `views.sql` over dsmd's index in memory: the same
   SQL), `bin/wim-update`; `test/derive_conformance_test.rb`
   (equal to the sandbox's `wim list --json` on blocked, blocks, depth, unblocks_count and progress,
   every item of both copies).
4. **The models' `dsmd` adapter**, with the versions' cache: `test/dsmd_adapter_test.rb` (the
   seam's conformance tests the files and cli adapters pass), `test/dsmd_down_test.rb` (dsmd
   stopped: the cli adapter's answers, equal).
5. **The two pages** in `app/ui/`: `test/pages_test.rb` (strict_loading, each page's call
   budget), `test/budget_test.rb` (section 11's budgets as failures, best of 3).
6. **Measured**: `bin/bench` gains the `dsmd` column; the pages over the cli adapter and over
   dsmd against step 0's; the rows appended to the TSV; the README's numbers.

**Done when:** section 11's budgets pass in `test/budget_test.rb`; the derive conformance equal on
every item; the down test equal; the Go and Ruby tests green; no write outside the sandbox; the
numbers in the README, the TSV and this log. Then the production items (dsmd in runtime, anfsd's
forward and cache, `anfs/dsmd`) are filed from it. Undo: the spike is a branch not merged; step 1
is a `git revert` of its merge on kernel main.

**Needs the person:** lifeboat closes with keel (Q8), and every budget passes (keel's log,
2026-12-30), but `wim set state=done` refuses it: 6 of its commits (and 1 of robin's, anfs-8a2g5)
are on sdk's spike branch `quire-orm` (13 commits, `spikes/quire-orm`), which this plan keeps
unmerged by design (Done when: "the spike is a branch not merged"); it is checked out in the job
`quire-orm`, dirty only in `spikes/quire-orm/Gemfile.lock`. a) tag its tip (`spike-quire-orm` at
a7ce88f), drop the lock's change and remove the job and the branch: the commits stay reachable by
the tag, the branch is made again from it (`git branch quire-orm spike-quire-orm`); b) keep the branch and
leave lifeboat and robin open; c) merge it into sdk main. Rec: a.

## Log

### 2026-12-30

- state: draft → done (claude): the spike tagged; keel landed its results
- the spike branch quire-orm tagged spike-quire-orm (sdk a7ce88f) and removed with its job (the person, 2026-12-30); its results landed on main in keel.
- Closed with keel (anfs-klmu0, its Q8): dsmd landed on the models and its budgets pass as keel's Q4 set them for a read-only start (the numbers in keel's log, 2026-12-30): list warm 40-62 ms, item 17-41, the first list after a save 41-97 ms, an outside change visible 609-888, a save within 25% of the tool's (1.14-1.21x). Section 11's 300 ms and 200 ms for a save come with dsmd's writes after zinc.
- How dsmd works is now the developers' page records/shjd31brgi-dsmd-for-developers.md (docs a277ef6), checked against the code on main; the kernel bench's dsmd set (bench/dsmd, best of 3, dsmd from runtime 300529b) appended to perf.tsv as dsmd-bench: 1k load 508, list 12, list.type 13, question.list 7, view.wim 13, view.wim.id 6 ms; 5k 556, 23, 35, 7, 28, 6.
- The production work this item's Done-when names (dsmd in runtime on modernc.org/sqlite, anfsd's forward and cache, anfs/dsmd) and its open ends (the kernel bench sets' dsmd set, the live set on a pinned docs commit) are planned as one merge in keel (anfs-klmu0), read-only until zinc; its Q8 proposes this item done when keel lands.
- Q12 a done (sdk quire-orm a7ce88f): dsmd on modernc.org/sqlite 1.64.0 (SQLite 3.54.1), CGO_ENABLED=0. The probe (dsmd/probe): the backup into memory, serialize, a read-only image shared by readers, the safe-mode authorizer as a Go callback, FTS5; wim's views.sql (kernel main) over a copy of the sandbox's index byte-equal to sqlite3's, 1,068 rows. CGO_ENABLED=0 go test ./... green (33 s; with TMPDIR off /var/folders, whose /private link fails 3 tests on the cgo build too); builds for linux and darwin, amd64 and arm64. One fix: --keys's fields wrapped in json() (modernc's build keeps no JSON subtype through a scalar subquery). Back to back with the cgo build (perf.tsv, dsmd-cgo / dsmd-modernc, best of 3): budgets all pass, list warm 21/20 ms, first list after a save 75/90, item page 3.0/2.5, save 138/136, outside change visible 641/671, cold start 586/588; wim's views in memory 22/33 ms (1.5x), the index into memory 19/29. Binary 6.6/12.0 MB (-s -w 4.3/7.9; linux amd64 8.3; the cgo one links the system's libsqlite3, modernc's carries SQLite). RSS with both stores loaded and read: 72/130 MB (footprint 60/124): the Go heap equal (~6 MB), the rest modernc's libc heap, kept at its high-water mark, not returned to the OS.
- Q12 a (the person, 2026-12-30): dsmd's SQLite driver is modernc.org/sqlite (pure Go, CGO_ENABLED=0 as runtime's release builds), once a probe confirms serialize, deserialize and the authorizer reach Go.

### 2026-12-29

- Step 6, measured (docs f1ac2e8, label dsmd, commit the sdk's): the pages, in process, against step 0's ui GETs: items warm 49 (the ui's cache) / 572 over the tools / 19 over dsmd; items after a commit 8,640-16,148 / 913 / 80; an item warm 17 / 1,186 / 3; an item after a commit 2,712-9,957 / 1,526 / 37; calls warm 10 / 2 / 1, after a change 20-24 / 2 / 3. bin/bench's dsmd column against cli: cold load 22 vs 403, warm find 0.07 vs 153, preload of 20 1.6 vs 295, one save 165 vs 1,588. README updated. Not done: the bench sets of kernel's bench/run gaining a dsmd set (the spike's bin/bench is), and the live set on a pinned docs commit.
- Step 5, the pages (sdk quire-orm b8e3253, ff10ba9): app/ui (Roda, Phlex, the sdk's ui-kit Facets, FilterSidebar, ListTable, ListPage, Crumbs; a Gemfile of its own): wim's Items list (state, kind, unit, priority, needs, blocked, tags) and an item's page (blocked_by, blocks, unit preloaded, its graph both ways, its questions), under strict_loading. pages_test: calls per page 2 (list) and 6 (item), a lazy read raises, the same HTML over dsmd and the tools. budget_test, section 11 as failures, best of 3, 1,068 items, all pass: list warm 22 ms (<100), first list after a save 73 (<300), item page 2 (<100), save 145 (<200; git add and commit ~85, the provisional snapshot ~40), an outside change visible 442 (<1,000), cold start until the list is served 487 (<1,000). Headless check (chromium headless shell, 1440x900 and 390x844, light and dark): counts, a state filter, a sort, an item's page, no console errors.
- Step 4, the dsmd adapter (sdk quire-orm c2d4d6d): QuireOrm::DsmdStore, the tools adapter's methods on dsmd's sockets with the versions' cache (a warm request: one call, dsm.index.list; a new version reads again), the tools behind it when dsmd is down (no socket or 69). test/dsmd_adapter_test.rb: the seam's QueryTests and WriteTests pass on it but four not the tools': create and batch (no adapter of the tools has them), a new key where dsm puts it (Q6: the tool's bytes, not the files adapter's schema order), and epics (no type dsm keeps, so neither the tools nor dsmd read them). test/dsmd_down_test.rb: dsmd stopped, every answer equal (the list, preloads, units, an external entry, wim's rows), a write through wim, then dsmd back sees it; QueryTests pass with dsmd down throughout. Found on the way: dsm gives every scalar as text (priority "1"), which failed the models' type check over the real tools; RemoteReader now reads it back by the schema's type. Spike suite 193 runs green.
- Step 3, the stand-ins (sdk quire-orm c2d4d6d): bin/wim-derive dropped, not needed: wim's rows are wim's own views.sql run over dsmd's snapshot (QuireOrm::WimViews, ~30 ms on 1,068 items, then kept per snapshot), and test/derive_conformance_test.rb finds them equal to the sandbox's wim list --json, the whole row (blocked, blocks, depth, unblocks_count, progress and the rest), on all 1,121 items of both copies (2,248 assertions; the copies count no repo, so progress is empty there: the counted-repo case is dsmd's watch_test and the provisional snapshot's test). bin/wim-update: wim's checks (state, kind, needs, priority, a name held, a cycle in blocked_by_ids, closed_at with the state) then dsmd's writer, ~350 ms as a process (dsmd's write 125-175 of it).
- Step 2, dsmd in the spike (sdk quire-orm d416bad, spikes/quire-orm/dsmd, Go): each store's snapshot is dsm's SQLite index in memory (Q7), loaded by SQLite's backup API (27.6 MB image, 41 ms) and opened read-only by every reader's connection, views.sql run on it as on the file (Q2 b: its output byte-equal to dsm record list --sql, 22 ms, then kept per snapshot). cgo on the system's libsqlite3: no Go SQLite driver is in the module cache, nothing installed (Q12 asks the production driver). Cold start, both copies, dsm index first: 357 ms (budget 1 s). Go tests green (32 s, a sandbox of the spike's own on a clone of the rws copy plus a counted code repo): a hand edit visible in 555 ms, a commit in a counted repo 478 ms, a pull 580 ms (budget 1 s), a lost event rescans (69 meanwhile), the reconcile catches what no event said, fresh: true; the writer's bytes equal dsm record update's on 20 items; --if stale 75; 6 writers in order, 6 commits; a hand edit since the read refused; a reader mid-write keeps its snapshot; the provisional snapshot after a write equals dsm index's on wim's views and the rows, its version too; the wire (token line skipped, a write on the read socket -32001, -32700/-32600/-32601/-32602, 1, 69, 75, ten requests in flight).
- Step 1, wim's SQL views (Q2 b), merged ff into kernel main 4c9eaba3..76502aa8: views.sql (TEMP views over dsm's index) run by the new dsm record list --sql (read-only, safe mode, its output kept while the index is unchanged); wim list, show, graph show and count on them, no jq, no git, no whole-store load; wim's load stays for validate, units, catalogs' row commits and --at. Proof on a copy of the index: the lean SQL 20 ms against export + derive.jq 31 ms, equal to wim list --json on all 1,073 items. Bench best of 3, main then views back to back (1k/5k): show 576/633 -> 558/583, list 285/403 -> 257/374, list.page 269/307 -> 231/283, validate unchanged (858/2966 -> 870/2969, the load). After a change (1k): list 5.6 s -> 0.42, show 5.8 -> 0.94, graph 6.2 -> 0.96. Live (1,074 items): list --json 557 -> 427, --up 785 -> 424, graph show <id> 1013 -> 546, all 1377 -> 887, show 1221 -> 1205 (dsm record show's), count 870 -> 884. The ui: /items 9.1 s and an item 5.5 s the first GET after a change (before 8.6-16.1 and 2.7-10.0), 20 and 12 calls: its time is in its other calls now. wim list --json equal before and after on every item (but this item's own progress, merged by the merge); 60 shows equal; wim and dsm validate clean.
- Step 0, the baseline (perf.tsv, before; kernel 79f480f7, best of 3): wim show 548/648 ms (1k/5k), list 281/401, list.page 264/312, validate 853/2543; dsm show 365/400, list 377/1276, list.page 347/1183, search 427/2597, validate 1799/10054. The ui on anfs/technical (1,074 items): /items 8.6-16.1 s the first GET after another agent's commit, 49 ms warm; an item's page 2.7-10.0 s, 17 ms; calls 24 and 15 after a change, 10 and 9 warm. dsm's bench/run fails at search.common (items_fts, gone in schema 18): bench/scale run without it.
- Spec written (sections 1-13), Q1-Q11 asked (needs: person), the spike slice's Plan. Measured here (best of 3, reads only): a call ~300 ms = start 85, freshness 11 gits ~100, SQLite's JSON 9, bash ~110; wim list 503 (a nested dsm index 303), wim show 966, graph 858; /items 7 calls, an item page 8; derive.jq sketch 29 ms, equal to wim list on 1,071 items; rows 1.4 MB Go / 1.9 MB Ruby (7.3 / 13.5 with bodies). Filed chalet (anfs-ose59), the stale caches.
