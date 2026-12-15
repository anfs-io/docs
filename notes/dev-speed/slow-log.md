# The slow tag, a quicker listen.bats, 12 months of history: log

2026-10-24. Job `slow-tag`, plan [slow.md](slow.md). Repos core and docs, branch `slow-tag`. Not pushed; no versions bumped (the pre-commit hook bumped nothing).

## Commits

- core
  - `33679e7` events.sh: for tests, the follow's tick length (`ANFS_EVENTS_TICK`) and a count of its rounds (`ANFS_EVENTS_TICKS`)
  - `a56f6f1` wsm tests: listen.bats waits for the listener's rounds and follows the fake clock; `--window 0s` where a test has one event; a 0.05 s tick; `not`; the idle CPU tests in listen-idle.bats, 2 s and 7 s
  - `6587513` tests/all: the slow tag, `--slow`, slow-when, `tests/affected --slow`; the tags; `"slow"` in the run line
  - `63cffd7` tests/all: the history keeps the last `ANFS_TESTS_KEEP_MONTHS` months
  - `6f1bcfc` tests/all: a file whose every test a tag leaves out passes (`--allow-empty-suite`)
  - `1693441` AGENTS.md: Testing (and the lease section's two lines on listen.bats)
  - `e641f15` wsm tests: listen.bats's tests of several events follow the fake clock for the window
- docs: this log.

## What changed

### The slow tag

- `# bats test_tags=slow` (with `timing` where it was: `slow,timing`) on: wsm `listen-idle.bats`'s two idle-CPU tests, and claude-hook.bats "the SessionStart pair in parallel yields one claim ..." (13.2 s in the parallel run, the only other test over ~10 s; next: report.bats "wait: git merge-base once per event" 8.3 s, isolation.bats 6–13 s under load, not tagged).
- listen.bats's backoff test is not tagged: it now takes about 2 s (the plan named it; see decisions).
- `tests/all` passes `--filter-tags '!slow'` (with `!timing`: `!timing,!slow`) to the files that have slow tests, and says `slow tests left out (--slow runs them)` above the summary; `--slow` runs them. A file whose every test is filtered out passed as a failure before ("Found no tests", bats 1.14), so a filter now goes with `--allow-empty-suite` where bats has it.
- `--changed`: how the map knows. A file with slow tests has a `# slow-when: <path or glob>...` line in its header (repo-relative). `tests/affected --slow` prints `<file> slow` for a file whose slow tests the change touches: a changed path is the file itself or matches a slow-when entry (read with `read -a`, never globbed against the tree); the file is added to the set if no rule chose it, and marked in "everything" too. `tests/all --changed` runs those files without `!slow` and says `slow tests run where the change touches them: <files>` (or `left out ..., but those of what the change touches: <files>`). `--explain` prints `slow tests in <file> (<path>)`.
- listen-idle.bats: slow-when wsm's bin, lease.sh, events.sh, `wsm/tests/listen.bash`. wsm's listen code is inside `bin/wsm`, so any wsm change runs them (the map is per path, not per function). claude-hook.bats: claude/hook, lease.sh, events.sh, wsm's bin.
- runner.bats: every file with slow tests has a slow-when line and each entry matches a path (checked by breaking one entry: it failed naming it). The run line has `"slow":bool`.

### listen.bats

- Split: the shared setup, holders, listeners and waits in `wsm/tests/listen.bash`; the idle CPU in `listen-idle.bats`, so the two run side by side.
- A test-only tick: with `ANFS_TEST=1`, events.sh's `_anfs_ev_tick` takes `ANFS_EVENTS_TICK` (0.01–0.99 s; the no-spin guard scales) and writes its count to `ANFS_EVENTS_TICKS`. `a_round` waits until a round that started after now is done (its lines read, the tick fn run), or the listener ended. This is the plan's "test-only setting", and the one change outside tests: the counter is the only way a test can know a tick read the clock without sleeping. settings.bats lists both as test hooks.
- The fake clock (`ANFS_LEASE_NOW`, now written whole with `mv`: at 20 ticks a second a reader could catch the file empty and fall back to the real time) drives: the backoff (each step: the clock, then a round: 11 × 1.6 s of sleep gone), the window test (r-1 read, +2 s: still gathering, checked; then +3 s: ends; no longer load-sensitive, so its `timing` tag is dropped and it runs under anfsd too), the two tests of several events (a 1 s window on whole seconds can end before the last emit: it failed once in a `--slow` run with the real clock), `--max` (+1: still waiting, checked; +2: exit 3), and the renewals (a background writer moves the clock a second every 0.05 s: a renewal a round; the reader polls until it has seen 10 renewals, against 4 before).
- `--window 0s` where a test has one waking event (the round that reads it ends it). The `--type` test's `sleep 2` is a round after the emits, with a 0 s window, so a wrong wake would have ended it.
- The holder test keeps the real 1 s tick (`unset ANFS_EVENTS_TICK`): its "within 2 s" is the real tick's.
- Found: a bare `! command` in the middle of a bats test never fails it (bash's errexit ignores a negated command; only a test's last line counts). listen.bats had 12 of them (`! ended 1`, `! grep -q ...`); they are `not <command>` now (listen.bash). The rest of the suites: an awk count finds 124 lines starting `!` inside tests in 41 files (some are last lines, which work); not touched here (see left over).
- Idle CPU: `_cpu_run 2` and `_cpu_run 7`, the difference 5 s of waiting, the budget 100 ms (was 200 ms in 10 s). The renewals-included test keeps its density (ttl 15 s: one renewal in the 5 s, two in the old 10 s). The failing-renewal test makes the directory read-only at 0.6 s (was 1.5 s), so the first renewal (1 s) fails in both runs and the difference is pure backoff wait; a listener not started by then cannot listen and the kill fails the test, loudly. Measured: renewals included 65–73 ms (budget 100; the old test 93 ms of 200), failing 24 ms (old 27 ms).

#### Each faster test still fails on its bug

Checked by breaking the code in place, running the test alone with `bats --filter`, and restoring the file (`break.sh` in the job's TMPDIR):

| Break | Test | Result |
| --- | --- | --- |
| `_WL_BACKOFF=(30 60 60 300)` | backoff | fails at `at 239; attempts -eq 3` |
| renewal due a second early (`now + 1 >= _WL_NEXT`) | backoff | fails at `at 29; attempts -eq 0` |
| the holder's own events kept | `--type` | fails (`grep 019a-theirs`; it ended on its own event) |
| window a second short | the window | fails (59, not 60 events) |
| `--max` a second short | `--max` | passed with the old `! ended 1`, which never fails mid-test; fails with `not ended 1` |
| the lease written in two parts (`printf > f; printf >> f`) | renewals atomic | fails ("missing or empty"), as the old test does |
| the lease written by one `printf >` (not atomic) | renewals atomic | passes, as the old test did (3 runs each): the truncation window is too narrow for a bash reader |
| the tick at 0.02 s with no guard | both idle CPU | fail: 463 ms and 1595 ms |

### History pruning

- `history()` removes `<YYYY-MM>.jsonl` files before the last `ANFS_TESTS_KEEP_MONTHS` months (default 12: this UTC month and the 11 before); other files stay; a value that is not 1 or more warns and keeps 12. runner.bats: 1, 11, 12 and 30 months back with the default, then 1, then 0.

## Tests

Every run was `anfs work run slow-tag core -- <iso> <cmd> </dev/null`, `<iso>` my own script in the job's TMPDIR (`/tmp/anfs-work-501-1/st/iso`, written in this job, checked unchanged after the coordinator's warning about a shared one): `env -i`, a new directory per run with HOME and every `XDG_*` (CONFIG, DATA, STATE, RUNTIME) and TMPDIR under it, so every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME`, `ANFSD_STATE_HOME` derive from them; `XDG_CACHE_HOME` one temp directory kept across runs (the times file); PATH a directory of links (bats, yq, bash, git, jq, nats-server, nats, zsh, python3, perl) plus the system's. USER and LOGNAME set. `ANFS_WORK` never set. No claude, harness, podman or service; nothing installed. The `--changed` run was in a temp clone of `slow-tag` in the job's TMPDIR, `main` at its head, one commit appending a comment to wsm's bin. Job `post-merge` ran beside this one: load averages 10–25 during the runs, so the times are noisy.

Single files on the final tree: listen.bats 15/15 (and 6 copies at once, 15/15 each), listen-idle.bats 2/2, runner.bats 19/19, affected.bats 16/16, settings.bats 8/8.

Full runs, the runner's summary lines verbatim:

| Run | Tree | Line |
| --- | --- | --- |
| before, no times file | `552e14b` | `885 passed, 0 failed, 62 files (pmm and pcm off), 8 at a time, 131s` |
| before | `552e14b` | `885 passed, 0 failed, 62 files (pmm and pcm off), 8 at a time, 103s` |
| after, default | `1693441` | `888 passed, 0 failed, 63 files (pmm and pcm off), 8 at a time, 80s` (above it: `slow tests left out (--slow runs them)`) |
| after, `--slow` | `1693441` | `890 passed, 1 failed, 63 files (pmm and pcm off), 8 at a time, 103s` (listen.bats 2, below) |
| after, `--slow` | `e641f15` | `891 passed, 0 failed, 63 files (pmm and pcm off), 8 at a time, 83s` |
| after, default | `e641f15` | `888 passed, 0 failed, 63 files (pmm and pcm off), 8 at a time, 82s` (above it: `slow tests left out (--slow runs them)`) |
| after, `--changed main`, wsm's bin | `e641f15` + 1 | `--changed main: 25 of 63 files` / `slow tests run where the change touches them: packages/anfs/tests/claude-hook.bats, packages/wsm/tests/listen-idle.bats` / `418 passed, 0 failed, 25 files, 8 at a time, 58s` |

- Earlier runs on the way: the first default run after the split, `887 passed, 1 failed, 63 files (pmm and pcm off), 8 at a time, 108s` (listen-idle.bats: "Found no tests", fixed by `6f1bcfc`); the first `--slow` run's failure was listen.bats 2 (the real 1 s window on whole seconds, fixed by `e641f15`; its file took 61 s: the bats watchdog trap after a failure).
- listen.bats alone (tests/all runs packages, not one file, so `bats` and its wall time): before, 17 tests, `real 1m40.462s`; after, 15 tests, `real 0m14.472s`. Its line in the full runs: before `ok     17 ok   0 failed  102s  packages/wsm/tests/listen.bats`; after `ok     15 ok   0 failed   17s  packages/wsm/tests/listen.bats` (`--slow`), with `ok      2 ok   0 failed   19s  packages/wsm/tests/listen-idle.bats`.
- Slowest files, before: listen.bats 102 s, report.bats 57 s, wsm manage.bats 40 s, claude-hook.bats 38 s, move.bats 31 s. After (`--slow`): report.bats 59 s, manage.bats 41 s, claude-hook.bats 38 s, move.bats 32 s, events.bats 28 s. The floor is report.bats now (tests.md §4: shared fixtures).
- A wsm change: phase 2 measured 99 s (listen.bats); now 58 s with the slow tests the change touches.

## By hand, for the person, after the merge

1. Nothing to install or restart: the tests run from the checkout. The post-merge job's configured run passes `--slow`.
2. `~/.local/state/anfs/tests/` loses months older than the last 12 at the next `tests/all` run.

## Left over, and to decide

- **Decide: the backoff test untagged.** The plan said to tag it slow; it is about 2 s now, so a tag would only hide it from the default run and from anfsd. Tag it if you want the plan's letter.
- **Decide: the one change outside tests.** `events.sh` gained the two test hooks (`ANFS_TEST=1` only), and AGENTS.md's lease section two lines on listen.bats (stale otherwise); the job's scope was tests, the runner, the map and the Testing section. Job `post-merge` is told nothing touches the same lines.
- **Decide: the bare `!` in other suites.** 124 lines in 41 files start with `!` inside a test; those that are not a test's last line check nothing. A sweep to `run !` or a `not` helper per helper file, and a runner.bats check that flags a mid-test `!`, is a follow-up job. Done: job `bang`, [bang-log.md](bang-log.md).
- claude-hook.bats's slow test still takes 13 s (real listeners with a window): the same fast tick and fake-clock window would shrink it; then its tag can go.
- slow-when is per path: any wsm change runs listen-idle.bats (the listen code is in `bin/wsm`).
- The non-atomic single-`printf` renewal is not caught by the atomicity test, before or after.
