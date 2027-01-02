# Test-suite speed audit (core, runtime, stack)

Date: 2026-10-24. Core at `baae7d3`, runtime at `b3d92bb`. Machine: 10 CPUs (8 P-cores, 2 E-cores), bats 1.14.0, no GNU parallel/rush installed. Measured in a scratch job `audit-tests` (core), via `anfs work run ... </dev/null`.

## TL;DR

- The suite is not 20 minutes of work. Foreground, at load avg ~7.5, `packages/anfs/tests/all` took **134 s wall** (848 tests, 60 files, 8 at a time; 405 s CPU; sum of per-file wall = 629 s).
- The 20 minutes is almost certainly **launchd's `ProcessType=Background`** on anfsd's service (`packages/anfs/home/.local/lib/anfs/service.sh:77`). Every child of anfsd (the harness, `verify:`, bats) inherits background QoS: on Apple Silicon that means the 2 E-cores only, plus throttled I/O. Measured: the same suite under `taskpolicy -b` (the same clamp) took **18 min 42 s** (1120 s runner time, 1371 s CPU at 122%) and failed **6** tests, against 134 s and 1 failure in the foreground. That is the reported "~20 min".
- The critical path is **`wsm/tests/listen.bats` (99–101 s alone)**, and the runner starts it **last**, because it sorts by file size in bytes. 55 s of that file is three tests made of fixed sleeps.
- Selecting tests by what changed is feasible and cheap to build. bats 1.14 supports `# bats file_tags=` / `--filter-tags`, but a path→files map generated from `source` lines is simpler and more accurate than tags (details in §2).
- Two failures seen in dispatched runs are environment leaks, not load: `anfsd/tests/agents.bats` doesn't unset `ANFS_RUN`, so under anfsd the redispatch tests (12, 13) are refused (§3).

## 1. Inventory

Wall times are from the full parallel run (8 at a time, load ~7.5). "solo" = the file run alone through `anfs work run`. "Spawns" = git/yq/jq/perl/ps/sed/awk/grep/date processes counted with PATH shims for one run of the file (a lower bound: suites that reset PATH aren't counted).

| file | tests | wall (par) | solo | where the time goes |
|---|---:|---:|---:|---|
| wsm/tests/listen.bats | 16 | 101 s | 99 s | Fixed sleeps. 3 tests are 18.5 s each: two `cpu_10s` (runs the listener 4 s + 14 s, l.315-336), one backoff test (11 × `sleep 1.6`, l.236-262). The rest are 4–6 s each (`sleep 2`, windows, `until_` polls) |
| anfs/tests/report.bats | 38 | 55 s | 48 s | 1592 git spawns (10 git per test in `setup()` alone: two repos init+commit ×2, remotes). Test 31 takes 8 s (wait, merge-base); 28/29/30/34 take ~3.7 s each (`sleep 1-2` + `--timeout 3-5`) |
| wsm/tests/manage.bats | 35 | 39 s | 29 s | 345 git + 124 yq; ~0.85 s/test: `wsm_setup` + `mkbare` (init, commit, bare clone) per test |
| anfs/tests/claude-hook.bats | 17 | 38 s | 35 s | Test 6 takes 13 s (listener round trips); test 8 is 5.7 s (`sleep 5` CPU probe); test 7 is 4 s (`listen --max 2`) |
| anfs/tests/events.bats | 32 | 27 s | 25 s | ~10 s of fixed `sleep 1.2/1.5/2` in the follow tests (l.471-716) |
| anfs/tests/move.bats | 17 | 25 s | – | 1087 git spawns (~64 per test: builds source repos per test) |
| wsm/tests/install.bats | 29 | 22 s | – | 305 yq + 69 git; l.467 creates 5000 files |
| anfs/tests/stacks.bats | 26 | 21 s | – | 558 yq spawns (~21/test) |
| anfs/tests/iso.bats | 22 | 19 s | – | 553 yq spawns (~25/test) |
| ppm/tests/manifest.bats | 17 | 18 s | – | – |
| wsm/tests/move.bats | 9 | 18 s | – | ~2 s/test (git fixtures) |
| anfsd/tests/bus.bats | 16 | 15 s | – | `sleep 30 &` holders, killed |
| wsm/tests/claude-settings.bats | 13 | 14 s | – | l.230 `sleep 1.5`, listen `--max 20s` |
| wsm/tests/skills.bats | 17 | 13 s | – | – |
| wsm/tests/links.bats | 16 | 12 s | – | – |
| anfs/tests/rpc.bats | 23 | 10 s | – | – |
| wsm/tests/lease.bats | 16 | 10 s | – | – |
| anfs/tests/onboard.bats | 15 | 10 s | – | – |
| anfs/tests/registry.bats | 43 | 9 s | – | – |
| ppm/tests/move.bats | 7 | 9 s | – | – |
| anfs/tests/link.bats | 35 | 8 s | – | – |
| anfs/tests/push.bats, wsm/tests/ids.bats | 8+8 | 8 s each | – | ids: `sleep 1.5` (l.150) |
| 38 other files | 333 | 0–7 s each | – | sum ≈ 120 s |
| **total** | **848** | **134 s** | **629 s serial** | 847 passed, 1 failed (events.bats 27: CPU probe under load, §3) |

Under `taskpolicy -b` (how anfsd's children run): manage.bats 741 s (19× slower), report.bats 713 s (13×), move.bats 474 s (19×), install.bats 390 s, iso.bats 344 s, ppm/manifest 323 s, stacks 311 s, claude-hook 308 s, listen.bats 295 s (only 3×), events 282 s. So in a dispatched verify the critical path is the **spawn-heavy** files (git/yq fixtures), not the sleep-heavy ones. The two kinds of fix in §4 matter for different environments: removing sleeps fixes the foreground; removing spawns fixes the dispatched run.

Baseline costs (idle machine): tool startup `anfs` 44 ms, `ppm` 46 ms, `psm` 37 ms, `wsm` 35 ms; one `yq` 9 ms, `bash -c :` 9 ms, `git` 8 ms. None of the suites use `setup_file`, so every fixture is rebuilt per test.

Not in `tests/all`: pmm (14 files, 146 tests) and pcm (13 files, 158 tests) are off unless `ANFS_TESTS_PMM_PCM=1`. `containers/ui/spec` (rspec, ~1.6k lines, 11 spec files + 2 JS tests) is run by hand with `bundle exec rspec`; it is small and stubs the toolkit (`fake_api.rb`), so it's not a factor. `go/test/e2e.bats` (runtime) is separate too.

Where the time goes overall:
- Fixed sleeps: ≥ 100 s summed (listen 55+, events ~10, report ~10, claude-hook ~10, ids/claude-settings ~3). These can't be parallelized inside a file because bats runs a file's tests serially here.
- Per-test fixtures: git repos built in `setup()` (report, move, manage, wsm/move) and many `yq` calls (stacks, iso, install). This is ~1–3 s/test under load.
- Tool startup (~40 ms × invocations) is minor.

## 2. Dependency graph and test selection

### What each tool loads (lib/anfs)

Every entry script loads `bash.sh` and `paths.sh`. `paths.sh` sources `work.sh`, and `sources.sh` sources `repo.sh`.

| tool | libs |
|---|---|
| anfs | paths(work), log, callbacks, table, sources(repo), resolve, cli, config; lazily: events, stacks, repo, iso, onboard, report, listener |
| wsm | bash, paths, log, platform, link, manifest, files, skill, events, lease, callbacks, sources, resolve, cli, table, config, repo, move |
| ppm | paths, log, callbacks, table, events, platform, link, manifest, files, cli, repo, move, config + lib/ppm/* (sources→sources.sh, resolve.sh) |
| psm | bash, paths, log, callbacks, sources, resolve, skill, cli, table |
| pcm | bash, paths, log, callbacks, sources, catalog, cli, table, config + lib/pcm/* |
| pmm | bash, paths, log, callbacks, sources, catalog, iso, cli, table, config + lib/pmm/* |
| anfs-bus | bash, paths, log, cli, table, service, bus |
| anfs-agents, anfs-inbox | bash, paths, log, cli, table, service, bus, events |
| claude/hook | bash + its own list (log, files, lease, events, paths) |

Lib→lib: `paths→work`, `sources→repo`, `events→files, bus` (lazily), `bus→service`, `report→work`, `files→(lease, manifest, report use it)`.

### Reverse map: a lib change → affected tools

- **Universal (run everything):** bash, paths, work, log, cli, table. callbacks, sources and repo are close to universal (every tool except the anfsd bins).
- **Narrow:** config (anfs, wsm, ppm, pcm, pmm); resolve (anfs, wsm, psm, ppm); events (anfs, wsm, ppm, anfs-agents, anfs-inbox, hook); files (wsm, ppm, hook, anfs-bus via events); bus/service (anfsd bins, nats, anfsd install); platform/link/manifest (ppm, wsm); move (ppm, wsm); skill (wsm, psm); lease (wsm, hook); catalog (pcm, pmm); iso (anfs, pmm); stacks/onboard/report/listener (anfs only); pins (anfsd and nats install.sh only).

### Which test files exercise what (from the files' own source/tool references)

- Lib unit files (source one lib directly): bash, callbacks, catalog, conf, config, files, iso, link, log, manifest, move, onboard, push/repo, registry(=cli), resolve, skill, sources, stacks, table, report, events, listener, xdg → each maps to its lib, plus the libs that lib pulls in.
- Tool files: `wsm/tests/*` (wsm + every lib wsm loads); `ppm/tests/*`; `psm/tests/sources.bats`; `anfsd/tests/*` (anfs-agents/bus/inbox); `nats/tests/nats.bats` (bus, service, pins via install.sh).
- Cross-cutting files that call several tools: `anfs/tests/system.bats`, `cd.bats`, `stacks.bats`, `settings.bats`, `callbacks.bats`, `rpc.bats`, `work.bats`, `isolation.bats`. These make a good **smoke set** (~25 s of wall in total).
- `claude-hook.bats` loads `wsm/tests/helper` and drives wsm + the hook. `pcm-local-env.bats` loads `pcm/tests/helper`.
- Stack: its suites source the *installed* `~/.local/lib/anfs/{work,config,log,cli,paths,link,manifest}.sh`, so a core lib change can break stack. Today stack's `verify:` already runs only the reported package's suite.

### Proposed selection mechanism (concrete)

A small script `packages/anfs/tests/affected [base]` (default base `main`), used by the runner as `tests/all --changed [base]`:

1. `git diff --name-only base...HEAD` (plus the working tree).
2. Map each path:
   - `packages/anfs/home/.local/lib/anfs/<L>.sh`: if `L` ∈ {bash, paths, work, log, cli, table, callbacks, sources, repo} → **all files**. Otherwise → the transitive dependents of `L` (tools and libs, computed from `source`/`for _lib in` lines + the `_need_lib` calls in `bin/anfs`) → every test file of those tools + every test file that names `L.sh` + the smoke set.
   - `packages/<tool>/home/**` (bin or lib/<tool>/*) → `packages/<tool>/tests/*.bats` + test files outside the package that call `<tool>` (grep of the tool's name in a command position; e.g. ppm → `anfs/tests/system.bats`, `stacks.bats`, `rpc.bats`) + the smoke set.
   - `packages/<tool>/tests/<f>.bats` or its helper → that file (a helper → every file that `load`s it).
   - `packages/anfs/tests/all`, `isolation.bats`, the runner, or anything unmapped → **all** (fail safe).
   - Docs/README/`*.md` only → the smoke set (or nothing).
3. Generate the lib→dependents table at run time (a grep over `source "$ANFS_LIB_DIR/…"`, `for _lib in …`, `_need_lib … X.sh`; ~50 ms). Nothing to maintain by hand, so it can't drift. Keep a checked-in override list for the indirect cases grep can't see (`anfs.env` loading events/skill, `lib/pmm/provisioners/anfs`, `pcm/lib/pcm/edges/*` → bash.sh).
4. Add a guard test (a meta-test next to `isolation.bats`): every `.bats` file is reachable from at least one path rule, and every lib has at least one dependent test.

Tags (`# bats file_tags=lib:events,tool:wsm`, `--filter-tags`) are supported by the installed bats 1.14.0 (`--filter-tags` exists since 1.8). But tags filter *tests within the files you pass*, and the runner already runs one bats process per file. So a path→file map is the right granularity. Tags are worth adding only for a `slow` / `timing` class, e.g. `--filter-tags '!timing'` for the CPU-probe and sleep-heavy tests during iteration and in dispatched runs, with the full set before merge.

Expected effect (from measured wall times):
- One tool's change (e.g. `wsm` bin): wsm/tests (11 files, ~180 s serial) + claude-hook + smoke → ~**105 s wall** today, because listen.bats is in it. With §4's listen fix, ~**35–45 s**. ppm-only: ppm/tests (11 files, ~55 s serial) + smoke → ~**20 s**. anfsd-only: 4 files → ~**15 s**.
- A narrow lib change (stacks, report, onboard, iso, listener) → its unit file + anfs tool's files + smoke → ~**60 s** (report.bats sets the floor).
- A universal lib → the whole suite (134 s today, ~70–80 s after §4).

## 3. Flaky / load-sensitive tests

Seen today: events.bats 27 failed in my foreground run at load ~7.5 (`[[ "$cpu" =~ ^0:00\.[0-1] ]]`, l.623). Under `taskpolicy -b` 6 failed: registry.bats 32 ("a tab press under 100 ms", l.395-405: best of three was 334 ms), iso.bats 22 (the same 100 ms tab budget, l.552: 556 ms), listen.bats 4 (the `--window 3s` batch did not gather all 60 events, l.118-130), listen.bats 14 and 15 (the idle-CPU budget; 15 also raced: `kill: No such process`), and bus.bats 16 (`notify fail` line mismatch at l.438; cause not pinned down: the fixture is static, so probably ordering/date-related under the slow run).

Absolute latency budgets: `anfs/tests/registry.bats:395-405` and `anfs/tests/iso.bats:~540-552` (tab completion < 100 ms, best of three). They fail on E-cores.

Absolute CPU budgets (they fail when the machine is busy or on E-cores; `ps` itself costs CPU):
- `anfs/tests/events.bats:617-623` — follow is idle: `ps -o time=` must read under 0.2 s after `sleep 2`. **Failed today.**
- `wsm/tests/listen.bats:324-336` — idle CPU < 200 ms over 10 s (two tests, `times` of 4 s vs 14 s runs).
- `anfs/tests/claude-hook.bats:293-312` — hook + listener < 20 cs CPU in `sleep 5`.
- runtime `cmd/anfsd/main_test.go:134` (`TestRunIdleAndStop`, sleep 10 s), `cmd/anfsd/dispatch_test.go:411-416` (`TestRedispatchAndHeldIdle`, < 200 ms in 10 s).

Wall-clock deadlines and races against `sleep`:
- `wsm/tests/listen.bats:118-130` — `--window 3s` must gather 60 events emitted by a loop of `anfs_emit` (each a bash+lib load); on E-cores the emitter takes longer than the window. **Failed under -b.**
- `wsm/tests/listen.bats:244` — backoff: fake clock + `sleep 1.6`, then the attempt count is asserted. If the listener's poll loop doesn't notice within 1.6 s, the count is off by one.
- `wsm/tests/listen.bats:265-273` — "exit 1 within 2 s": `until_ 3 ended`. Bounded by iterations, so it stretches under load (OK), but spec'd as 3 s.
- `anfs/tests/events.bats:554-558` (`SECONDS - t0 <= 4`), `565-568` (`<= 2`) — a hard wall budget.
- `anfs/tests/events.bats:471, 549-552, 575, 618, 714` — `sleep 1.5/1.2/2` assumed to be "long enough for the follower to be ready".
- `anfs/tests/report.bats:607-613` (`< 10 s`), `631-632` (`sleep 1` merge vs `--timeout 3`), `652-653` (`sleep 1` emit vs `--timeout 4`), `658-659` (`--timeout 3`). The background writer has to land before the timeout.
- `anfs/tests/files.bats:128-132` — `EPOCHSECONDS - s < 2`.
- `anfs/tests/rpc.bats:166-171` — `ANFS_RPC_TIMEOUT=1`, then `sleep 0.2`, then `! kill -0 <grandchild>`. Under load the KILLed `sleep 30` grandchild may not be reaped within 0.2 s (`kill -0` succeeds on an unreaped zombie), and the 1 s budget includes rpc + the stub ppm starting. This is the likely rpc flake.
- `anfs/tests/claude-hook.bats:222, 237, 249, 276-299, 328` — `for i<100; sleep 0.1` polls (iteration-bounded, so tolerant), but `hook_wait` (l.104-109) blocks on a FIFO with no timeout, and l.309 `sleep 5`. Test 6 (13 s) is a chain of six waits on `listen --max 60`: one missed wake costs 60 s and fails it.
- `wsm/tests/claude-settings.bats:225-230` — `sleep 1.5` before asserting the listener's state.
- `wsm/tests/ids.bats:148-153` — `sleep 1.5` before emitting.
- `anfsd/tests/agents.bats:144-150` (`group`: 5 s for the child to write its pid), `171-184` (`ANFS_AGENTS_GRACE=1`, then `wait` + `sleep 0.2` and `! alive CHILD`: a zombie/reaping race like rpc's).

Environment leaks (these fail in dispatched runs regardless of load):
- **`anfsd/tests/agents.bats` setup (l.12-44) never unsets `ANFS_RUN`** (nor `ANFS_AS`, `ANFS_SPACE`, `CLAUDE*`). Under anfsd every run has `ANFS_RUN` set. `anfs-agents redispatch` refuses with it (`anfs-agents:396`), so tests **12 and 13 fail in a dispatched sandbox, deterministically**. Test 5 (`stop`, SIGKILL path) is most likely the grace/zombie race above, made worse by Background QoS (`ANFS_AGENTS_GRACE=1` then `sleep 0.2`). The `isolation.bats:90` rule ("a suite that sets HOME unsets ANFS_WORK") should be extended to `ANFS_RUN ANFS_ACTOR ANFS_AS ANFS_EVENTS_SPOOL`, as `wsm/tests/helper.bash` already does.
- `pcm-local-env.bats` 10 (from the 04a log, open question 1): it reads the host's installed `lib/anfs/bash.sh`. It passed in my job, but it's the same class of leak.

## 4. Other speedups

- **The runner's ordering** (`tests/all` l.44-47) sorts by bytes, so `listen.bats` (346 lines, 101 s) started at ~33 s and ended the run at 134 s. Ordering by last measured duration (cache `<file> <secs>` from the previous run in `$XDG_CACHE_HOME/anfs/test-times`, falling back to size) gives wall ≈ max(longest file, serial/jobs) = max(101, 629/8 ≈ 79) → **~101 s (−25%)**.
- **Split or fix listen.bats**: the two `cpu_10s` tests and the backoff test are 55 s of `sleep`. Options: (a) move them to `listen-idle.bats` so they run in parallel with the rest (wall floor → report.bats 55 s); (b) shrink `cpu_10s` to 2 s + 7 s (the budget scales); (c) make the backoff test use a fake clock that the listener reads without the 1.6 s sleeps (a `ANFS_LEASE_NOW`-style hook already exists). Together with the ordering, the full suite goes to **~60–70 s**.
- **Parallelism**: `jobs = CPUs − 2` = 8 here. CPU use was 300% (405 s CPU / 134 s), so the suite is sleep-bound, not CPU-bound. More jobs (12–16) would help wall time until load-sensitive tests start to fail. Better is to remove the sleeps. Bats' own `--jobs` (in-file parallelism) needs GNU parallel, which isn't installed. It's not worth adding: the files share `$T` layouts and many use fixed ports/pids.
- **Shared fixtures**: no file uses `setup_file`. Build the git repos once per file (`setup_file` → `$BATS_FILE_TMPDIR/tpl`) and `cp -Rp` per test: report.bats (10 git/test in setup), move.bats (~64 git/test), manage.bats/wsm/move.bats (`mkbare`). Estimated **−20–40%** on those four files (≈ −30 s serial). Under Background QoS, where each spawn is several times slower, the saving is larger.
- **yq spawns**: stacks.bats (558), iso.bats (553), install.bats (305), ppm/tests. Mostly the tools themselves calling yq per field. A one-pass `yq -o=shell`/`eval` per file in the libs would cut both test and real-world time. That's a code change, not a test change; ~10 ms per spawn idle, ~50 ms on E-cores.
- **Isolation/registry meta-tests are cheap**: isolation.bats 3 s, registry.bats (cli) 9 s, work.bats 5 s. Keep them in the smoke set.
- **Go (runtime)**: test caching is **not disabled** (GOCACHE is the default, no `-count=1`, no GOFLAGS). But the documented command is `go test -race ./...` (README l.185, CI). `-race` rebuilds every package in race mode, and any test that reads `HOME`/env gets a cache miss under a fresh job HOME. Fixed sleeps: `cmd/anfsd` has two 10 s idle-CPU probes (`main_test.go:134`, `dispatch_test.go:413`) plus ~3 s of other sleeps, so that package is ≥ 25 s. 142 tests in 22 files; only 2 use `t.Parallel`. Suggest `go test ./...` while iterating (cached) and `-race` once before merge; put the two idle probes behind `testing.Short()` or an env var.
- **ui rspec**: small, stubbed (`fake_api.rb`), not part of any verify. Its cost is `bundle exec` boot (~1 s). Not a target.
- **Stack**: 20 bats files, 288 tests. Its `verify:` already runs only `packages/<pkg>/tests`, which is the model core should copy.

## 5. Quick wins vs. bigger changes

| # | change | effort | estimated saving |
|---|---|---|---|
| 1 | Drop `ProcessType=Background` for anfsd (or use `taskpolicy -B`/`Adaptive`), or have `verify:` run outside anfsd's QoS (`taskpolicy -c utility`, or nice only) | 1 line in `service.sh:77` + reload by hand | Dispatched verify **18.7 min → ~2.3 min** (measured both ways) and most load flakes gone |
| 2 | `agents.bats` setup: `unset ANFS_RUN ANFS_AS ANFS_SPACE ANFS_EVENTS_SPOOL`, and extend `isolation.bats:90` to require it | 2 lines | 2 deterministic dispatched failures gone |
| 3 | Runner: order by last measured duration (cache file), not bytes | ~15 lines in `tests/all` | 134 → ~101 s (−25%) |
| 4 | Split `listen.bats`'s 3 sleep-bound tests into their own file / shrink `cpu_10s` to 2+7 s / drop the 1.6 s sleeps from backoff | small | with #3: → ~60–70 s full suite |
| 5 | `tests/all --changed [base]` with the generated path→files map (§2), used by `verify:` (`… -- packages/anfs/tests/all --changed main`) | ~80–120 lines + a meta-test | typical tool-only change: **15–45 s** instead of the full suite; universal-lib changes unchanged |
| 6 | Tag `timing` tests (`# bats test_tags=timing`), and run `--filter-tags '!timing'` in dispatched verify and while iterating; full set before merge | ~15 tags | −~70 s serial, and the CPU/wall-budget flakes stop gating agent runs |
| 7 | Replace CPU probes' absolute budgets with relative ones (e.g. `ps` of an idle `sleep` as baseline, or skip when `loadavg > ncpu`) | small | flake removal |
| 8 | `setup_file` git templates in report/move/manage/wsm-move | medium | −30 s serial foreground. Under Background QoS these files are the critical path (741/713/474 s), so likely −3–5 min of the dispatched 18.7 min if #1 is not done |
| 9 | Fewer `yq` spawns in the libs (one pass per file) | larger, product code | test and runtime speed, ~500+ spawns per heavy file |
| 10 | Go: `go test ./...` (cached) while iterating, `-race` before merge; idle probes behind `-short` | docs + 2 `if testing.Short()` | runtime cycle from ~30 s+ (uncached race) to a few s for untouched packages |

Order of operations: #1 and #2 first (they explain both the 20 minutes and the dispatched failures), then #3/#4 (cheap, −50%), then #5/#6 (the segmentation that was asked for).
