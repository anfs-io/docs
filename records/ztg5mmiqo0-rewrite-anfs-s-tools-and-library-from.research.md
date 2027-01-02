---
type: document
kind: research
title: "Rewriting the toolkit from bash: yes, in Go, one engine for the CLI and the service"
description: "Bash's cost is structural (150-180 ms a tool start, ~40 processes a write); port core's libraries and the kernel's tools to Go as one multi-call binary whose serve mode is dsmd and anfsd, with the bats suites as the contract, Ruby kept for the ui, sdk and cnfs"
created_at: "2027-01-02T22:53:57+08:00"
---

# Rewriting the toolkit from bash: yes, in Go, one engine for the CLI and the service

Research for pageant (ztg5mmiqo0), 2027-01-02. This work changed no code in any repo and installed nothing. It
measured on this Mac (Apple M1 Pro, load average 6-7.7 from other agent sessions during the
runs), under a temp HOME, on a clone of anfs/technical's document store with its own store id.
The clone held 1,619 record files and 4,521 commits. Timings are min/median of 5-20 runs,
wall clock, from a Python driver through `/bin/sh -c`. That shell alone is 5.7 ms: subtract it
for a process's own cost.

## 1. The estate

| What | Files | Lines | Notes |
|---|---:|---:|---|
| Kernel shell (no tests) | 312 | 127,171 | distro (core's libraries, `anfs`, `ppm`, `stm`) 49,559; dsm 23,253; pmm 11,536; agm 10,725; wsm 8,512; pcm 7,496; vrm 2,496; psm 2,390; tsm 1,384; fleet 1,157; anfsd's shell 1,125; the rest under 1,000 each |
| core's library `distro/lib/anfs` | 69 | 37,225 | cli.sh 3,441; sources.sh 2,532; onboard.sh 1,829; tool.sh 1,731; iso.sh 1,671; upgrade.sh 1,418; events.sh 1,411 |
| Extensions' shell | 164 | 25,566 | vsm 3,711; claude 3,259; obsidian 2,674; pim 2,220; ventoy 1,639 |
| bats | 427 | 107,189 | 4,875 tests: kernel 3,825, extensions 1,026, anfs/anfs 24 |
| Go (runtime) | 176 | 24,260 + 15,332 test | anfsd and dsmd. dsmd 3,250; supervise 3,080; rpc 2,882; land 2,635; space 2,012 |
| Ruby sdk | | 1,473 hand-written + ~34,000 generated | from `schema/anfs.openrpc.json`, 3.3 MB, 521 methods (anfs 132, agm 78, dsm 74, pmm 52, wsm 46, ...) |
| Ruby model / ui kit / ui / ui plugins | 63 / 114 / 98 / - | 9,991 / 11,105 / 17,038 / 16,688 | Roda + Phlex, the native service `io.anfs.ui` |

The bash also embeds awk and jq programs: the front-matter reader, the refs pass, derive.jq.
Those count as bash lines above but are a third and fourth language inside it.

How black-box the bats suites are. 8,652 `run` lines. The most common targets are the tools
by name: dsm 997, wsm 554, `"$TOOL"` 481, vsm 259, ovm 252, anfs 205 and so on. 77 of the 427
files source a library directly. Most of those are core's own library tests: `cli_run`, 458
lines; 56 of core's 98 test files. So roughly 80% of the suites already drive a command and
would run unchanged against a binary with the same grammar. The library-level 20% would be
rewritten.

What the toolkit enforces, all of it in bash today:

- cli.sh's declaration grammar, in one `cli_cmd` per command: options, args, `--grant`,
  `--changes` (the `-n` plan), `--writes-source` (commits), `--host`/`--bus` (refused in a job's
  sandbox), `--space`/`--organization`, `--table`/`--detail` (columns.yml), `--if` versions,
  exits 64/69/73/75/77.
- From that grammar come help, completion and the toolkit API. A tool answers `__schema` (dsm's
  is 317 KB of JSON), `__argv`, `__grant`, `__mask`, `__grammar`, `__spaces`, `__details` and
  `__mapping`. `__mapping` is bash's `declare -p`: anfs rpc sources it. That is the one place
  the plugin contract is bash-only.
- `anfs tool validate`'s rows, and the ratchets `tests/layering.sh`, `ownership.sh` and
  `calls.sh` (588 lines of grep).
- The sdk is generated from `rpc.discover`.
- The events writer follows a language-neutral spec (anfs-io/events).
- The install model: 82 `package.yml`, 51 `install.sh` hooks, `home/` linked by ppm.
- 41 sourced extension files in `~/.local/lib/<tool>.d/`: anfs.d 20, agm.d 11 and others. They
  are bash by construction.

The only tool in another language today is extensions' ruby `bip39`.

## 2. Where the time goes

A process's start (min ms; the driver's sh is 5.7):

| | ms | | ms |
|---|---:|---|---:|
| `/usr/bin/true` | 5.7 | `ruby --disable-gems -e 0` (4.1) | 13.5 |
| Rust hello (-O) | 6.5 | `ruby -e 0` (rubygems) | 28.9 |
| Go hello | 8.1 | ruby + json, yaml, sqlite3 | 57.8 |
| dsmd -h (Go, 12 MB: sqlite, yaml, jsonschema) | 8.2 | ruby + anfs-sdk | 55.9 |
| anfsd --version (Go, 9 MB) | 11.2 | node 26 `-e 0` | 36.1 |
| bash 5.3 `-c true` | 10.5 | `git status --porcelain` (kernel) | 28.5 |
| sqlite3, jq, git rev-parse | 7-10 | `dsm --version` | 172 |
| | | `agm --version` / `anfs --version` | 183 / 148 |

Bash itself starts in 5 ms. A tool costs 150-180 ms before it does anything, because core's
libraries have to be sourced and the kinds register and settings read. Lifeboat measured that
same start at 85 ms on 2026-12-29. Part of today's doubling is the machine's load and part is
the library's growth: 37k lines in core's library now, against the 62k of all bash vetch
counted on 2026-12-19. Each library we add is paid on every call.

Hot paths on the store copy (1,295 records):

| Path | ms |
|---|---:|
| `dsm record list --type items --json` | 416-449 |
| the same query in a Go binary: open the index, query, JSON, pure-Go SQLite | 13.6 |
| the same in the sqlite3 CLI | 12.2 |
| the same in Ruby, cold: sqlite3 gem + json | 53.7 |
| the same from a resident Ruby process behind a thin client (`nc -U`) | 11.2 |
| dsmd's items view, warm (lagoon, 0vboz2fc0k) | 1.8 |
| `dsm record show` one / `dsm item show` / `dsm item list` | 620 / 710 / 649 |
| `dsm search dsmd` | 404 |
| `dsm item update <id> title=...`, with its commit | 1,523-1,566 |
| the first `record list` after that update, which refreshes one record | 1,077-1,091 (warm 463-473) |
| `dsm index`, a whole rebuild, cold (1,785 files, 4,521 commits) | 26,600 |
| `agm routine dispatch -a`, every 5 minutes (live log, 22:34-22:44) | 4,000-6,000 each |

Why bash costs this much.

- Lifeboat traced a `dsm list` at 312 ms: 85 ms start, ~100 ms freshness check (11 git
  processes), 9 ms for the query, 8 ms jq and ~110 ms of bash between them.
- `record list` runs 27 external processes: git 6, yq 3, sqlite3 3, jq 3, the rest coreutils.
  That count comes from wrappers on PATH, which miss forks for `$(...)`.
- bundle (tspkdu43yn, 2027-01-02) found dsm's one-record refresh at ~690 ms after its fix, ~380
  ms of it "structural: about 40 processes (git, sqlite3, awk, jq, perl, rm) each 5-25 ms, none
  dominant".
- Tools call tools: wim ran dsm, agm runs dsm and wsm. The live log shows 465 top-level tool
  starts in about 35 minutes. 189 of them are `dsm index --store`.

The work itself is 8-14 ms of SQLite in any compiled process. The remaining 400 ms and more is
process starts and checks. No bash tuning removes them. Prairie's fix went from 7.6 s to 1.8 s,
and everything left after it is of this kind.

What dsmd already fixed, and what it did not. With a current dsmd, the ui's items page is
62-104 ms warm (bundle's log). The ui's reads are solved by the resident engine. What is left:

- every CLI call an agent or a routine makes;
- every write and its refresh;
- the ui's fallback when dsmd is down or stale;
- two implementations of the same store engine, bash dsm and Go dsmd, kept equal by a test
  (zinc's bytes-equal writer).

The 1.3 s page was that drift in the field: a stale dsmd build, and a silent fall back to the
dsm command at 550-1500 ms a read.

## 3. Where anfs is going: what it asks of the language

From the store (badger anfs-gu7u9's order: pasture, dill, fleet, then marsh):

- Fleet (badger). Mixed hosts: Macs, Debian 13 amd64, a Pi 500 (BP1, arm64), Proxmox.
  - Federated over NATS.
  - "dsmd never listens on the network; a store on another host answers through that host's
    toolkit API" (lifeboat Q3, 2026-12-29).
  - A breaking release upgrades the whole fleet at once (2026-12-23). This needs one pinned
    artifact per OS and arch, upgraded atomically.
- The Pi and distribution.
  - Homebrew on Linux too; .deb deferred (cork bj4pp, 2026-12-21).
  - install.sh already refuses a 32-bit userland because Homebrew's Ruby can't run there.
  - The Go builds are `CGO_ENABLED=0` for every OS and arch (lifeboat Q12).
  - Targets: darwin-arm64, linux-amd64, linux-arm64.
- marsh, the phone. The ui as a PWA over the tailnet, with Web Push (VAPID). iOS Shortcuts
  reach `anfs rpc` over SSH (pocket, 2026-12-27). So an HTTP server and a fast CLI over SSH; no
  mobile SDK.
- Several people per host (samba anfs-pnvwt, open). One OS user and one install each
  (anfsd, nats, dsmd, ui), so the per-user memory of resident processes matters.
- sand (anfs-ca45b): "a small trusted core (ring 0) … enforced by process boundaries", with
  extensions as sandboxed userland calling RPC. That leaves no room for a library sourced into
  each tool's process.
- hrm's invite and join. OAuth browser or device sign-in, the GitHub and GitLab APIs,
  per-leaf NATS nkeys, an email sender.
- Extensions by organisations. Each organisation has its own `<owner>/anfs-extensions`
  repository (oboe, 2026-12-30); rws owns cim and ctm, Roteoh owns gam. They need a contract a
  stranger can implement in their language, not our bash.
- rhino's feeds. HTTP with ETag and paging, JSON to rows, SQLite. The slow part of the bash
  version is jq per row: 60 s, cut to 4.3 s for 11k rows, and 35 s for 36k.
- pewter. One SQLite WAL index per organisation; dsm processes write, dsmd becomes the
  writer after zinc.
- The ui stays a Ruby native service (dream anfs-0ha10, 2026-12-23), reading through the
  sdk over JSON-RPC and dsmd. cnfs (Rails) and Partitia consume the sdk.
- Who writes the code. Agents write almost all of it, at the kernel's current rate: 602
  commits and +202k/-96k lines in the week to 2027-01-02. The person reviews. They are a Ruby
  developer of 30 years and review mostly by behaviour, docs and decisions, not line by line.

## 4. The candidates against that future

Scores: ++ strong, + good, 0 neutral, - weak, -- disqualifying.

| Criterion | Go | Rust | Ruby | Crystal | TS (Bun/Deno) | Zig | bash + resident engine |
|---|---|---|---|---|---|---|---|
| CLI start, measured here | ++ 2-3 ms over exec | ++ 1 ms | - 8 bare, 23 with rubygems, 50+ with libraries | + (not installed: compiled, expected like Go) | 0 (node 30; Bun, Deno not installed) | ++ | -- 150-180 ms a tool |
| Work per call in process (items JSON) | ++ 14 ms total | ++ | - 54 cold; + 11 resident | + | + | ++ | -- 420-450 |
| One static binary per OS/arch, the Pi | ++ CGO off, cross-built from one Mac, already done for dsmd and anfsd | + needs a C toolchain per target for bundled SQLite (zigbuild) | -- needs a runtime per host; tebako packs 3.1-4.0 (we run 4.1), native gems unclear | 0 fewer targets, slower to build | 0 `compile` gives 50-100 MB binaries | + | - bash 5, jq, yq, git from Homebrew |
| SQLite / git / YAML / JSON Schema / NATS | ++ modernc (in use), yaml (in use), santhosh-tekuri jsonschema (in use), nats.go and an embeddable nats-server (anfsd links it), go-git | + rusqlite, serde; async-nats; no embedded nats-server | + all; git by process | - thin | + bun:sqlite; npm for the rest | -- | as today |
| Service and concurrency | ++ goroutines; anfsd's 24k lines are the proof | ++ but async is heavy | 0 GVL, fibers and Ractors; fine for I/O | 0 | + event loop | 0 | n/a |
| One engine as CLI and service | ++ the same package behind `dsm` and `dsm serve` | ++ | + only with a resident process and a thin client | + | + | + | -- two implementations, by design |
| Agents write and review it | ++ a small language, one formatter, one way | + correct but slow to compile; the borrow checker costs iterations | ++ | - small corpus | ++ the largest corpus | -- pre-1.0, moving | 0 agents write bash well; its traps (quoting, subshells, macOS 3.2 vs 5) are the review load |
| The person's fluency and review | 0 readable, not theirs | - hard to review | ++ theirs | + Ruby-like, yet not Ruby | 0 | - | + |
| Extension by organisations | + binary or any executable behind a JSON contract; a Go kit to import | + | + | 0 | + | 0 | 0 the sourced .d points force bash |
| Testing, bats as the contract | ++ a black-box swap by PATH | ++ | ++ | ++ | ++ | ++ | ++ |
| One language end to end with the ui and sdk | - two languages (Go below the API, Ruby above) | - | ++ | 0 | - | - | - |
| Security and supply chain | + small dependency graph, the checksum database, govulncheck, a memory-safe runtime | ++ memory safety without a GC; cargo-audit; larger graphs | 0 gems, a runtime on every host | 0 | -- npm's recent worms and install scripts | 0 | 0 every tool sources every library: no boundary |
| Long-term maintenance | ++ Go 1 compatibility since 2012 | + editions | + | - bus factor | 0 runtime churn | -- | - grows a cost on every call |

Reading the table for the future, not today:

- Fleet, the Pi and atomic upgrades across hosts want one static artifact per OS and arch with
  no runtime to match. That rules out Ruby and TypeScript as the toolkit's base and weakens
  Crystal.
- sand's ring 0 and several people per host want separate processes with their own identity,
  talking over RPC, plus small resident services. Go and Rust fit; a Ruby resident process per
  person costs its memory each time.
- The bus is NATS, and Go is NATS's own language: the server embeds in-process, as anfsd's tests
  already do.
- Organisations' extensions want a language-neutral contract. Any language can serve that. What
  matters is that the kit we give them (grammar, help, the toolkit API) is one import and one
  binary, not 37k lines to source.
- Agents writing most of the code want a language with one way to do things, fast compiles
  (they iterate by running tests) and strong static checks. Go compiles fastest of the compiled
  candidates and is the easiest to review for a reader who does not write it. Rust buys safety
  Go's GC already gives for this kind of tool, at the cost of compile time and review difficulty.

Ruby, fairly. It is the person's language, the ui's and the sdk's. A resident Ruby engine
behind a thin client answers in 11 ms, as fast as Go cold.

- It still needs a CLI that starts in milliseconds when the engine is down, or before it is
  installed. That client is a second language anyway: nc, a Go stub or bash.
- Its cold path is 50-60 ms before any of our code loads.
- It needs Ruby on every host, the Pi included, at the version we pin. tebako's packer lags at
  Ruby 4.0 and does not document native gems.
- lifeboat already chose Go for dsmd for these reasons: "no Ruby on servers, one pinned binary"
  (Q1, 2026-12-29).

Ruby's place is the layer above the toolkit's API: the ui, the sdk, the models and cnfs. There
the person reviews most, and there it is already used.

Staying on bash, moving hot paths into a resident engine. This is what lifeboat and dsmd did.
It fixed the ui's reads (62-104 ms). It cannot fix:

- the CLI path agents live on: 150-180 ms a start, 27-40 processes a command;
- writes and their refresh;
- routine dispatch: 4-6 s every 5 minutes;
- the drift between two engines, which is the person's own objection ("what if the only access
  is via go code").

Lifeboat's other idea, warm bash workers forked from anfsd, saves ~75 ms a call. It leaves every
sub-process inside the call and adds a third execution path.

## 5. Recommendation

Rewrite: core's libraries and the kernel's tools, in Go, as one engine.

- One multi-call binary (`anfs`, with `dsm`, `agm`, `wsm`, ... as links, chosen by argv[0]).
  - Its serve mode is what dsmd and anfsd are now: `dsm serve` is dsmd.
  - The CLI reads SQLite in process when no service is up, and asks the service when one is.
    One code path, so nothing can drift.
  - Tools call each other through the method table in process, not by starting processes.
  - Concert's rule holds ("commands only: no tool loads another tool's library"), enforced by
    Go's `internal/` packages and a dependency ratchet in place of `calls.sh`.
- Go for the reasons in section 4:
  - a static binary for every target, from one Mac, with CGO off;
  - an 8 ms start;
  - NATS, SQLite, YAML and JSON Schema libraries already proven in runtime;
  - goroutines for the services;
  - the best compile-and-test loop for agents among the compiled languages;
  - a compatibility promise that fits a toolkit meant to run unattended on other people's hosts.
  It wins on where anfs is going, not on the fact that runtime is already Go. Had runtime been
  Rust, the answer would still be Go for the toolkit, for compile speed and review.
- Ruby stays for the ui, the sdk, the models and cnfs: everything above the toolkit's API,
  unchanged.
- Bash stays for the bootstrap (`install.sh`, which runs before anything is installed), the
  shell init (the `cd` functions, generated from `__schema`), and as one supported language for
  organisations' tools.

The case against, at its strongest:

- The person cannot review Go line by line as they can Ruby, so the toolkit's correctness rests
  more on agents and tests.
- It keeps two languages across the API boundary, where Ruby would make one.
- A port of ~150k lines is two months in which the roadmap (dill, fleet) slows.
- The wins for the ui are already in hand through dsmd. What is left is agents' and routines'
  time, which the person does not watch.

The answers:

- Review already happens at the level of behaviour: the bats suites, `anfs tool validate`, the
  docs and the decisions. Those stay the contract and stay in the languages the person reads.
- The API boundary is where a second language costs least: the sdk is generated, and nothing
  above it changes.
- Fleet is new code. Writing it in bash and porting it later costs more than writing it once.
- An agent pays 0.4-1.5 s on every store command and 4-6 s on every routine dispatch, on every
  host, for every person. With fleet and several people per host, that cost multiplies.

## 6. The migration's shape

Strangler by tool, with the bats suites as the contract. A tool's Go binary replaces its bash
only when its own suite passes unchanged against the binary, found first on PATH. Its `anfs tool
validate` row must also match, and its `__schema` must equal the bash tool's byte for byte once
sorted. The sdk regenerates with no diff.

0. A gate spike (about a week, in a job). Port cli.sh's grammar to Go, `__schema` and the
   other `__` commands included, as a Go package organisations can import. Then port dsm's
   reads and `dsm item update`. Pass their bats files and measure on copies of every real store
   on this host. Targets: item update under 150 ms with its commit, record list under 30 ms.
   Stop here if those targets are missed.
1. Foundation (1 week). The paths register, settings, columns.yml, table, log, events (the
   spec), commit and `--writes-source`, the `-n` plan, the sandbox guards, grants, the
   toolkit-API mapping with `__mapping` as JSON in place of `declare -p`.
2. dsm with dsmd folded in (2 weeks). 23k lines of bash, 3.2k of Go, 347 tests. The index
   becomes the engine's own, and a refresh takes one process. The ui reads the same engine.
3. agm and anfs/core (2 weeks). agm covers routines, jobs and hooks: a hook runs on every
   harness tool call, where start time matters most. anfs/core covers sources, tool, skill,
   upgrade and onboard. anfsd folds into the same binary and runs a Go tool's method in
   process, anything else by exec.
4. wsm, psm, ppm, stm (1.5 weeks). The install model keeps `package.yml`, `home/` linking
   and the plan. install.sh hooks may stay shell, run as executables.
5. pcm, pmm, vrm, tsm, fleet, hrm, dvm and the rest (2 weeks, in parallel). launchd,
   systemd, podman, tart and qemu are all driven by processes they already start.
6. Extensions (1-2 weeks). In priority order; some may stay bash by choice, as proof of the
   any-language contract.

Pace. 8-10 weeks of calendar time at 3-4 jobs at once, one tool family per job, disjoint
packages. The estimate is uncertain. At the kernel's current rate of output, the port is not
limited by typing. It is limited by the contract's holes: the behaviour no test pins, such as
error text, ordering and macOS vs Linux. A side-by-side harness catches those by running bash
and Go on copies of every real store and diffing their JSON. Calendar days are 2027-01-05 to
about 2027-03-13 if started on Monday.

What is frozen meanwhile.

- No new features in a tool's bash once its port has started; fixes only, each with its bats
  test, which the port then inherits.
- New tools and new subsystems are written in Go from the decision: fleet's node commands,
  pewter's index, hrm's invite.
- The sourced `.d` extension points become executables taking JSON, one contract. cli.sh is
  kept, frozen, as the bash kit for organisations' tools.

In-flight stages.

- beret: stages 1-6 and 8 are landed. Stage 7 (format 6), 9 (the old name) and 10 (the
  shared head, tags, the resolver, `depends:`) change dsm's format and resolver. Doing them in
  bash and then porting them does the work twice, and puts the port's contract on a moving
  format. Recommendation: pause beret after 8, port dsm at today's behaviour, then do 7, 9 and
  10 in Go. Stage 11 (docs and glossaries) can go on.
- basin: stages 1-3 are built in jobs, and basin-roles is in progress. They are small agm
  changes, so land 1-4 in bash now; their bats tests join agm's contract. Stages 5+ wait on
  beret 10 anyway and are done in Go after agm's port.
- bundle (tspkdu43yn): finish as is. It is operational: rebuild dsmd from main.
- pewter: already waits for pageant. Build it in Go inside the dsm port (stage 2), as its
  shape already assumes dsmd becomes the writer.

## 7. Risks

- Behaviour the suites don't pin. Mitigation: the side-by-side diff on copies of every real
  store; a tool's cutover time-boxed to one job; bash kept in the tree until the next release,
  then deleted, with no shim, since nothing is in production.
- Two implementations during the port. That is the drift we are removing. Keep each tool's
  overlap to its own job, never longer.
- The person's review of Go. Review by contract: each job reports its suite, its schema diff
  and its side-by-side diff. A Go `golangci-lint` and formatter config in runtime's style,
  enforced in the job.
- modernc.org/sqlite, a transpiled SQLite, has a small team. Fallbacks: ncruces/go-sqlite3
  (wasm, CGO-free) or cgo mattn with zig cross-compilation.
- The roadmap slows for ~2 months. Fleet, pewter and hrm's invite are built in Go during the
  port, not after, so new work does not wait. dill's ui work, in Ruby, is untouched.
- Distribution.
  - The tap ships prebuilt binaries per target, and core drops Homebrew bash, jq and yq as
    dependencies.
  - Releasing is pushing: the person's.
  - The Pi's path becomes a binary, not Homebrew's Ruby.
  - cork's open target question (darwin-amd64 dropped) is decided with this.
- Memory and several people per host. A Go service is 20-40 MB resident. Each person's
  install runs one.

## 8. The person's decisions

1. Rewrite: port core's libraries and the kernel's tools out of bash, over about two months,
   tool by tool. Rec: yes.
2. Go as the language of the toolkit and its services, not Rust, Ruby, Crystal, TypeScript
   or Zig. Rec: yes.
3. One engine: one multi-call Go binary whose tools are links (`dsm`, `agm`, ...), dsmd and
   anfsd becoming its serve modes, so the CLI and the service run the same code. Rec: yes.
4. Ruby stays above the API: the ui, the sdk, the models and cnfs stay Ruby, unchanged. Rec:
   yes.
5. The bats suites are the contract: a Go tool replaces its bash only when its own suite
   passes unchanged, its `__schema` is equal and `anfs tool validate` passes. The 77 white-box
   files are rewritten as black-box or Go tests. Rec: yes.
6. A gate spike first: one week for the Go grammar plus dsm's reads and item update, measured
   against targets (item update under 150 ms with its commit, record list under 30 ms); the full
   port only if met. Rec: yes.
7. The order: grammar and foundation, dsm with dsmd folded in, agm and anfs/core (anfsd
   folded in), wsm/psm/ppm/stm, the other kernel tools, extensions last. Rec: yes.
8. The freeze: from the go, no new features in a tool's bash once its port starts; new tools
   and subsystems (fleet's node commands, pewter, hrm's invite) are Go. Rec: yes.
9. beret: pause after stage 8; dsm is ported at today's behaviour, then stages 7, 9 and 10 are
   done in Go. Rec: yes.
10. basin: stages 1-4 land in bash now; stage 5 on after agm's port, in Go. Rec: yes.
11. Extensions' contract: a tool stays any executable. The `__` commands become a documented,
    versioned JSON contract (`__mapping` as JSON, not bash). cli.sh is kept, frozen, as the
    bash kit for organisations' tools, and a Go kit is published beside it. Rec: yes.
12. Sourced extension points go: the `~/.local/lib/<tool>.d/` files (41 today) become
    executables taking JSON. Rec: yes.
13. Bash's remaining place: install.sh's bootstrap and the shell init's `cd` functions stay
    shell; nothing else in the kernel does. Rec: yes.
14. Distribution: the tap ships prebuilt static binaries for darwin-arm64, linux-amd64 and
    linux-arm64 (CGO off), and core stops depending on Homebrew's bash, jq and yq. Rec: yes.
15. Pace: 3-4 jobs at once, one tool family each, with a side-by-side diff of bash and Go on
    copies of every real store before each cutover. Rec: yes.

## Evidence

- Measurements: this research's runs, 2027-01-02 22:37-22:50, scratch `pageant/`, the store
  clone `c10ae075` (store id changed), kernel ff15ca00, runtime afb9e70.
- Earlier numbers: lifeboat anfs-sujq3 (its `.perf.tsv`, section 1's trace), prairie
  0wcwoh1r1s, bundle tspkdu43yn's log of 2027-01-02.
- The future's demands: badger anfs-gu7u9, pocket anfs-mhofg, samba anfs-pnvwt, sand
  anfs-ca45b, cork anfs-bj4pp, oboe anfs-mh1cm, rhino nz6w7f3k91, pewter b1unbhm5jr, dream
  anfs-0ha10, beret 1z8u88k7lm, basin 99da0b2c6m.
- Earlier views: vetch anfs-g491y (2026-12-19: "no big-bang rewrite … data-heavy tools to Ruby
  … Rust only where a static binary is needed"), dev-speed roi3zadogj (2026-10-24: "not worth it
  yet"), silver anfs-t11yo's language floor ("bash 5.2, Ruby for apps, Go for anfsd"). This
  research reverses vetch's Ruby lean for the toolkit. The reasons since: fleet, the Pi, sand,
  and the measured 150-180 ms a start.
- tebako: github.com/tamatebako/tebako (public README): 8 triplets, Ruby 3.1-4.0.
