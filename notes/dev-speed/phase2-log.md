# Dev speed, phase 2: log

2026-10-24. Job `speed-2`, plan [phase2.md](phase2.md). Repos core, anfs-dev, docs, each on branch `speed-2`, core and anfs-dev rebased onto main after `bumps` merged (clean, no conflicts). Not pushed.

## Commits

- core
  - `c345a40` tests: the timing tag on the tests that measure CPU or a latency budget (item 3)
  - `6f648d9` tests/all: `--changed` runs what the change touches, `--rerun`, timing left out under anfsd, one full run at a time (items 1, 2, 3, 4)
  - `9d46032` AGENTS.md: Testing: the changed set, `--rerun`, the timing tag, the lock; the dispatch example verifies the changed set
  - `25e58ba` tests/all: a 60 s per-test timeout; a flaky file's first-run failures are printed (the person's request, mid-job)
  - `4402750` tests/all: the summary line is the same for every run; `--changed` and the timing tests left out are said above it (the person's request)
  - `4a8bef0` tests/all: a history of the runs in the state's `anfs/tests/<YYYY-MM>.jsonl`, and the 5 slowest files (the person's request)
- anfs-dev: `a9331ab` fix-core-report verifies with `tests/all --changed main --rerun`; space.bats
- docs: this log.
- Versions: the pre-commit hook did not bump anything before the rebase (anfs, pmm, wsm were already bumped since the last push); after the rebase, bumps are the pre-push hook's (job `bumps`).

## What changed

### 1. `tests/all --changed [base]`

- `packages/anfs/tests/affected [--explain] [base]` is the map; `tests/all --changed [base]` runs what it prints, `--changed --explain` prints the rule per path and runs nothing. The changed paths are `git diff --name-only $(git merge-base base HEAD) HEAD`, `git diff --name-only HEAD` and the untracked files.
- Who loads what is read at each run (about 0.8 s) from every file under `packages/` but `*.md`, comments left out: each `X.sh` word, and the words of a `for v in a b; do` whose next lines say `$v.sh` (anfsd's bins, wsm, the hook tests' loops). Libraries are followed: `sub.sh` loaded by `nar.sh` maps through `nar`'s loaders; a library loaded by one of the universal ones is universal.
- Rules, in order: `*.md` the smoke set; `tests/all` or `tests/affected` everything; a `.bats` itself; a `.bash` helper the files that `load` it (followed, any package); another file under `tests/` (fixtures, stubs, pins) the package's files and those that name `<pkg>/tests/`; a `package.yml` whose diff is only `version:` lines nothing; a universal library (`bash paths work log cli table callbacks sources repo`) everything; another library the tool tests of the packages whose files load it, the test files that source it, the test files that name a loading file (`claude/hook`); a tool's file the tool's tests; anything else, or a rule that finds no test file (node, podman, qemu...), or no merge base: everything. The smoke set is added by every rule but the version one.
- A tool's tests: `packages/<p>/tests/*.bats` (for anfs, whose directory also holds the libraries' unit suites: only those that run `anfs`), plus every test file that runs one of `packages/<p>/home/.local/bin/*` in a command position (line start, after `; & | ( { !`, `$(`, `run [opts]`, `then`, `do`, `env`, a `VAR=x `; bare or by path) or names `bin/<name>`; `anfs-<x>` also matches `anfs <x>`. A package with no bins: the files that name `packages/<p>/`.
- `affected.bats` (15 tests): one fake git repo per test with stub libraries, tools and suites, a change committed, staged or untracked, and a rule each, including every fall back to everything and the comment that does not count.
- What it picks today: ppm's bin 14 files + smoke (21 run, pmm and pcm off); anfsd's bins 4 + smoke (12); wsm's bin 16 + smoke (24); `bash.sh` everything. The narrow libraries are wide because `bin/anfs` loads most of them lazily, and anfs's suite is most of core: `events.sh` 73 of the 85 files then (pmm and pcm counted; loaded by anfs, anfsd, ppm, wsm and report.sh), `skill.sh` 41, `service.sh` and `pins.sh` 13, `claude/hook` 27.

### 2. verify

- `--rerun`: after the parallel run, each failing file runs again alone; a pass counts. Its first run's failures are printed under `== <file> (flaky: its first run)`, then `flaky: <file> (failed, then passed alone)`.
- anfs-dev `fix-core-report`: `verify: [anfs, work, run, "{{job}}", core, --, packages/anfs/tests/all, --changed, main, --rerun]`. `fix-stack-report` is unchanged: stack has no `tests/all`, and its verify already runs only the reported package's suite (no rerun there; see leftovers).
- core AGENTS.md's dispatch example says the same.

#### Merge-time full suite: a plan section, not done

Both options need Go changes beyond a small one, so neither is done:
- `land.perform` holds `l.mu` (one step at a time per host) and runs steps synchronously; a 2-minute full suite after the merge would hold every other approval. After the merge there is also nothing to roll back: a failure needs a new outcome (an event, an inbox item or a report), not a failed step.
- A plan for the runtime, as `verify_merge:`:
  1. `space`: `verify_merge` on the rule, an argv like `verify:`, templates allowed, only with `land:` containing merge; the same checks as `checkLand` (program on anfsd's PATH, not a template). Unknown-key refusal already covers older anfsd.
  2. `supervise.Record` and `land.Approval` carry it (from `fromRun`).
  3. `land.merge` success: hand the run's job dir and argv to a goroutine outside `l.mu`; since the merge is `--ff-only`, the job's tree is main's head, so running the argv in the job tests main (e.g. `[anfs, work, run, "{{job}}", core, --, packages/anfs/tests/all]`; `tests/all`'s lock serializes it with other full runs). Output to `verify-merge.log` in the approval's directory, the step timeout.
  4. Failure: `run.verify_merge` event (`failed`, the last line) and an inbox item, or `anfs report` filed against the package; the install step should wait for it (`next` after it passes), or run regardless: a decision.
  5. Tests: a fake verify argv that fails and passes, `land_test.go`; the job dir removed meanwhile.
- A zero-runtime alternative exists, not used: a dispatch rule `on: {type: source.updated, subject: core, space: host}` (a rule with `on.space` gets the host scope's events; `SpecMatches` takes `host`) with a cheap role (`model: haiku`, `budget_usd: 1`) and `job: {repos: [core]}`, whose prompt runs the full suite and files a report on failure. It costs a model run per main update, also fires on the person's own pulls, and files reports that start `fix-core-report`. Decision for the person.

#### Nightly: a written follow-up

- `lib/anfs/service.sh` writes long-running services only (KeepAlive plists, `Restart=` units); a timer needs `StartCalendarInterval` in the plist and a `.timer` unit, a script that runs core's full suite in a clean HOME and files `anfs report` on failure, and a package whose install loads it. More than a small change, and it needs an install against the host. Follow-up: `core/anfs-nightly` (or a `timer` kind in service.sh), running `anfs work new nightly-<date> core` then `tests/all` in it, so it tests main in a job with the job's TMPDIR.

### 3. The `timing` tag

- `# bats test_tags=timing` on: registry.bats "a tab press costs little: under 100 ms", iso.bats "iso pull <TAB>", pmm image-sources.bats "completion: image names in under 100 ms", listen.bats "the window gathers" and both idle CPU tests, events.bats "follow: a new month's file ... does not spin" and "follow from now ... idle", claude-hook.bats "a waiting listen hook is idle".
- `tests/all` passes `--filter-tags '!timing'` when `ANFS_RUN` is set or with `--no-timing`, and says `timing tests left out (ANFS_RUN is set)` above the summary.
- `runner.bats` checks that every test using `ps -o time=`, `cpu_10s`, `EPOCHREALTIME` or `/proc/<pid>/stat` is tagged.
- Left untagged (functional checks with a wall bound, tests.md §3): events.bats' `SECONDS - t0 <= 4` and `<= 2`, report.bats' `< 10 s`, files.bats' `< 2`, listen.bats' backoff and "within 2 s".

### 4. One full run at a time

- A run of every file (no tools, or a `--changed` that maps to everything) takes `${XDG_CACHE_HOME:-~/.cache}/anfs/tests.lock` with `anfs_lock` (lib/anfs/files.sh: mkdir, the pid inside, a dead holder's broken under a guard, EPERM is alive). The cache dir, not `$TMPDIR`: a job's TMPDIR is per job, which would give each job its own lock; and not `XDG_RUNTIME_DIR`, which macOS does not set. A second full run says `all: waiting for another full run (held by pid N, <lock>)` once, then `the other full run ended; starting`. If the directory cannot be written it warns and runs without it.
- runner.bats: waits for a live holder, starts when it is killed, frees the lock after; a dead holder's lock is broken at once; a run of some files ignores a held lock.

### The person's requests during the job

- `BATS_TEST_TIMEOUT` default 60 (was 120): the comment, AGENTS.md, runner.bats. The longest single test is about 20 s alone.
- The summary line is the same for every run (`N passed, N failed, N files[ (pmm and pcm off)], J at a time, Ns`); a `--changed` run prints `--changed <base>: N of M files` above it (M: every file, pmm and pcm left out unless on).
- The history: bats runs with `--timing`; each run appends to `${XDG_STATE_HOME:-~/.local/state}/anfs/tests/<YYYY-MM>.jsonl` (UTC month) `test` lines, `file` lines and one `run` line, the shapes in core AGENTS.md (Testing; the STATE row of the paths table names it). One `printf` per line to an fd opened `>>`; JSON escaped by the runner (no jq in it: `\`, `"`, tab, newline, CR escaped, other C0 dropped, strings cut at 500 characters); flaky lists at most 20. Checked: the final full run's file was 941 lines (878 test, 62 file, 1 run), every line parsed by jq, none over 4000 bytes.
- No `tests.ran` event: `anfs_emit` needs paths.sh, log.sh and events.sh in the runner (and through paths.sh, a job's ANFS_WORK handling), and a run inside a test would reach the host's spool or bus; the plan said to skip it in that case.
- After the summary line: `slowest files:` and the 5 longest, `%5ds  <file>`.

## Tests

Every run was `anfs work run speed-2 core -- <iso> <cmd> </dev/null`, `<iso>` a script in the job's TMPDIR: `env -i`, a fresh HOME and every `XDG_*` (CONFIG, DATA, STATE, CACHE, RUNTIME) and TMPDIR under a new directory there, so every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` derive from them; PATH a directory of links (bats, yq, bash, git, jq, nats-server, nats, zsh, python3) plus `/usr/bin:/bin:/usr/sbin:/sbin`; USER and LOGNAME set. `XDG_CACHE_HOME` was one temp directory kept across runs, so the times file ordered them. `ANFS_WORK` never set. The `--changed` runs were in a temp clone of core's `speed-2` in the job's TMPDIR, `main` at its head, one commit appending a comment to the file. The runtime was only built (to a temp file, a temp GOCACHE) for space.bats' `ANFSD`. No claude, harness, podman or service run; nothing installed.

Single files: affected.bats 15/15, runner.bats 14/14, anfs-dev space.bats 4/4 (with the temp `ANFSD`).

`--changed main --rerun` on the final tree, 8 at a time, the runner's own lines verbatim (wall from the outside is 1 s more):

| Change | Mode | Lines |
| --- | --- | --- |
| ppm's bin | foreground | `--changed main: 21 of 62 files` / `266 passed, 0 failed, 21 files (pmm and pcm off), 8 at a time, 27s` |
| ppm's bin | `ANFS_RUN` set | `--changed main: 21 of 62 files` / `timing tests left out (ANFS_RUN is set)` / `263 passed, 0 failed, 21 files (pmm and pcm off), 8 at a time, 21s` |
| anfsd's `anfs-agents` | foreground | `--changed main: 12 of 62 files` / `179 passed, 0 failed, 12 files, 8 at a time, 19s` |
| anfsd's `anfs-agents` | `ANFS_RUN` set | `--changed main: 12 of 62 files` / `timing tests left out (ANFS_RUN is set)` / `178 passed, 0 failed, 12 files, 8 at a time, 20s` |
| wsm's bin | foreground | `--changed main: 24 of 62 files` / `414 passed, 0 failed, 24 files, 8 at a time, 99s` |
| wsm's bin | `ANFS_RUN` set | `flaky: packages/anfs/tests/claude-hook.bats (failed, then passed alone)` / `--changed main: 24 of 62 files` / `timing tests left out (ANFS_RUN is set)` / `407 passed, 0 failed, 24 files, 8 at a time, 107s` |
| `lib/anfs/bash.sh` | foreground | `--changed main: 62 of 62 files` / `878 passed, 0 failed, 62 files (pmm and pcm off), 8 at a time, 100s` |

- ppm and anfsd are in tens of seconds. wsm is not: `wsm/tests/listen.bats` alone is about 100 s of fixed sleeps, so a wsm change costs as much as the full suite. The fix is tests.md §4 (split listen.bats or shrink its sleeps), not in this plan.
- The final full run, foreground, worktree at `4a8bef0`: `878 passed, 0 failed, 62 files (pmm and pcm off), 8 at a time, 101s`; slowest: listen.bats 100 s, report.bats 55 s, claude-hook.bats 39 s, wsm manage.bats 37 s, events.bats 28 s.
- Earlier full run (before the rebase, 120 s timeout, USER unset in my wrapper): `875 passed, 1 failed, 62 files (pmm and pcm off), 8 at a time, 135s`. The failure was bus.bats 7 (`loginctl enable-linger $USER` with USER empty): the test needs USER; it passes with it. Its file then took 126 s: the bats 1.14 watchdog trap from phase 1.

Flaky seen in the parallel phase, each passed alone on the rerun:
- `claude-hook.bats` 7 "listen: a non-holder exits 0 at once; --max wakes ...": twice, both in the wsm `ANFS_RUN` run (`[ "$(lease_field state)" = working ]`, line 281). It runs beside listen.bats and wsm's suites; probably load (its `for i<100; sleep 0.1` polls), not ANFS_RUN, which the file unsets.
- `rpc.bats` 9 "yes adds -y, before a --": once, in an anfsd foreground run (the stub ppm's output was not `installed`); and once timed out (120 s, before the change to 60) in a ppm `ANFS_RUN` run.

## By hand, for the person, after the merge

1. `ppm install core/anfs -y` is not needed for the tests (they run from the checkout), and nothing in the installed tools changed. Nothing to restart.
2. anfsd reads the new `verify:` of `fix-core-report` on the `source.updated` of the anfs-dev merge (or `anfs bus reload`); check with `anfs agents rules`.
3. `~/.local/state/anfs/tests/` starts filling with the first `tests/all` run; nothing prunes it (about 200 KB per full run).

## Left over, and to decide

- **Decide: the merge-time full suite.** The runtime plan above (`verify_merge:`, run outside `l.mu`), or the zero-runtime dispatch rule on host `source.updated` with a cheap role, or the person's full run before a merge as today.
- **Decide: the nightly run.** A timer kind in service.sh plus a package (follow-up above), or nothing until the merge-time run exists.
- listen.bats is the floor of a wsm change and of the full suite (tests.md §4).
- The two flaky tests above (claude-hook 7, rpc 9) under parallel load; the rerun hides them from verify, and the history now records them (`flaky` in the run line), so their rate can be read later.
- stack's rule has no rerun: it runs bats on one package's suite; a rerun there needs a runner in stack.
- Narrow libraries loaded by `bin/anfs` map to most of anfs's suite; to narrow that, the map would need to know which anfs commands use the library (its `cmd_*` and `_need_lib` lines) and which tests run those commands. Not done.
- bus.bats 7 needs USER set; a dispatched run has it, `env -i` does not.
- No `tests.ran` event (above).
