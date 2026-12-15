# Dev speed, phase 1: log

2026-10-24. Job `speed-1`, plan [phase1.md](phase1.md). Repos core, docs, anfs-dev, each on branch `speed-1`. Not pushed.

## Commits

- core
  - `e7bfa0f` anfs: services run at normal priority: no ProcessType Background in the launchd agent (item 1)
  - `372b024` tests: no suite inherits a run's variables; bounded polls for a killed process (item 2)
  - `585ed91` tests/all: a per-test timeout, and the longest files first by their last times (items 3, 4, and the 30 s fact of item 5)
  - `7a125b6` AGENTS.md: plans are in the anfs-dev space; the log is `<sub>-log.md` beside the plan (item 5)
- docs: `82afb9b` ROADMAP: the full run is about 2 minutes, measured; the log is `<sub>-log.md` (item 5); this log.
- anfs-dev: `e7b8a0b` the space is anfs-dev, and its coordinator hooks are in the user scope (item 5)
- Versions (the pre-commit hook, once per unpushed series): nats 0.1.2, pcm 0.4.2, pmm 0.1.7, ppm 0.2.10, psm 0.1.8 bumped; anfs 0.2.19, anfsd 0.3.3, wsm 0.1.13 were already bumped since the last push.

## What changed

### 1. Normal priority

- `lib/anfs/service.sh`: the plist no longer has `<key>ProcessType</key><string>Background</string>`. It applied to both services written through it (`io.anfs.nats`, `io.anfs.anfsd`); neither needs background QoS.
- The systemd unit writer had no `Nice=`, `CPUSchedulingPolicy=` or `IOSchedulingClass=`; nothing to drop. The header comment says both run at normal priority and why.
- No test asserted the key, so none had to change; `anfsd.bats` and `nats.bats` now assert the plist has no `ProcessType`, and anfsd's unit no scheduling keys.
- AGENTS.md, the Services row of the bus section: normal priority, since anfsd's runs inherit it.

### 2. Tests that always failed inside a run

- `isolation.bats`: the rule "a suite that sets HOME unsets ANFS_WORK" now requires `ANFS_WORK`, `ANFS_RUN`, `ANFS_AS`, `ANFS_ACTOR`, `ANFS_SPACE`, `ANFS_EVENTS_SPOOL` and every `CLAUDE*` (written `unset ... "${!CLAUDE@}"`), in the file or a helper it loads (any `load <path>`, continued lines joined). A new test covers the reader itself.
- It flagged 41 files. 38 had the standard `unset ANFS_WORK ANFS_WORK_SAID` line and got a second line under it; `conf.bats` and `work.bats` got theirs by hand; wsm's helper replaced its `compgen -e` loop (which missed `CLAUDECODE` unless listed) with `"${!CLAUDE@}"`. `agents.bats` is covered by its top-of-file line, which runs before `setup`.
- Checked: the old `agents.bats` with `ANFS_RUN` set fails 12 and 13 (and test 12 then left its stub's `trap HUP` loop running, which kept bats waiting until I killed that pid); the new one passes, and so does the whole suite with `ANFS_RUN`, `ANFS_AS`, `ANFS_ACTOR`, `ANFS_SPACE`, `ANFS_EVENTS_SPOOL`, `CLAUDECODE` and `CLAUDE_CODE_ENTRYPOINT` set (855 passed, 0 failed).
- `agents.bats` (both stop tests) and `rpc.bats` (the timeout test): `gone <pid>` polls `ps -o stat=` for up to 5 s and takes a process that is gone, or a zombie not reaped yet, as gone. It replaces `sleep 0.2` and `! kill -0`. Each file has its own copy, like their other helpers.

### 3. A per-test timeout

- `tests/all` exports `BATS_TEST_TIMEOUT` (120 s unless set in the environment) and warns when bats is older than 1.7. bats here is 1.14.0. A timed-out test shows as `not ok N <name> # timeout after 120s` in the failures section, and the run goes on.
- The first full run with it took 632 s, with 6 timeouts: bats' watchdog is a background job of the test's shell, so a bare `wait` in a test waited for it, the whole 120 s. `report.bats` 24 and 28-31 and `events.bats` 15 had one. They wait for their own pids now.
- A second bats 1.14 trap: when a test fails, bats leaves its watchdog running (it is only ended when `BATS_TEST_TIMEOUT` is set and, it seems, only on the passing path), and the watchdog holds the file's output open. So a file with a failing test ends up to 120 s after that test. The same happens to a test that unsets `BATS_TEST_TIMEOUT` itself. Measured with a two-test file and a 10 s timeout: 10.3 s instead of 0.1 s.
- `runner.bats` has a guard: no suite has a bare `wait` or unsets `BATS_TEST_TIMEOUT`.
- AGENTS.md (Testing) documents the timeout and both traps.

### 4. Ordered by last time

- `tests/all` writes `<seconds> <repo-relative file>` for each file it ran to `${XDG_CACHE_HOME:-$HOME/.cache}/anfs/test-times`. It merges with the old entries (a file not run keeps its time, a deleted file is dropped, bad lines are skipped) and writes to `test-times.<pid>` then moves it.
- The next run starts files by their last time, longest first. Files with no time go before them, largest first, because a new file may be a long one. With no times file at all, the order is the old one (by size).
- `runner.bats` (6 tests) runs a copy of the runner in a fake repo, with a temp HOME and `XDG_CACHE_HOME`, one file at a time, with a stub `BATS` that logs the order. It covers: the order with no times and with times, the merge, the timeout's default and override, the warning for an old bats, and a hanging test failing by name under the real bats.

### 5. Stale facts

- The full run "about 30 s": core AGENTS.md (Testing) now says about 2 minutes, measured, and what slows it (listen.bats' sleeps, then report.bats' and the move suites' git fixtures; about 19 min under background QoS). ROADMAP.md's "Done" entry says it was 30 s then; the "For an agent" bullet says about 2 minutes, with the ordering and the 120 s per test.
- "Write `log.md` beside the plan": core AGENTS.md (Development) and ROADMAP.md (For an agent) now say `<sub>-log.md` beside the plan.
- anfs-dev `spaces/space.yml:30`: the hooks are in the user scope `~/.claude/settings.json`, the same for every space (written by core/wsm's install, 06b2); `wsm install` records the space's policy.
- The space named `anfs`: core AGENTS.md:2534 ("cloned in the `anfs` wsm space") now says the `anfs-dev` space, `~/spaces/anfs-dev/docs`. anfs-dev AGENTS.md:18 called `spaces/space.yml` "the docs space"; it now says it is the `anfs-dev` space, which clones `anfs-io/docs` into `docs/`.
- Grepped and left alone: core AGENTS.md's `anfs space` (the `anfs <name>` seam for wsm, a command) and the `anfs` bus layer (`ANFS_BUS_LAYERS`); these are not the space. No `~/spaces/anfs` path anywhere in the three repos.

## Tests

Every run was `anfs work run speed-1 core -- <iso> <cmd> </dev/null`. `<iso>` is a script in the job's TMPDIR. It runs the command under `env -i`, with a fresh HOME and every `XDG_*` (including `XDG_RUNTIME_DIR` and `XDG_CACHE_HOME`) and TMPDIR under a new directory in the job's TMPDIR. So every `ANFS_*_HOME`, `WSM_*_HOME`, `WSM_SPACES_HOME` and `ANFSD_STATE_HOME` is derived from them. PATH was a directory of links (bats, yq, bash, git, jq, nats-server, nats, zsh, python3) plus `/usr/bin:/bin:/usr/sbin:/sbin`. `ANFS_WORK` was never set. No claude, harness, podman or service was run, and nothing was installed.

Full-suite times, foreground, `packages/anfs/tests/all` (pmm and pcm off), 8 at a time, on a fresh `XDG_CACHE_HOME`:

| Run | Tree | Times file | Result | Runner's time |
| --- | --- | --- | --- | --- |
| before | after item 1 only (the old runner) | none (size order) | 848 passed, 0 failed, 60 files | 132 s |
| first, with the timeout | items 1-4, bare `wait`s still in | none | 848 passed, 6 failed (timeouts) | 632 s |
| after, run 1 | final | none (written) | 855 passed, 0 failed, 61 files | 134 s |
| after, run 2 | final | run 1's | 855 passed, 0 failed, 61 files | **98 s** |
| after, a run's variables set | final | run 2's | 855 passed, 0 failed, 61 files | 99 s |

- In run 2, listen.bats (98 s) started first and finished last. It is now the whole run's floor: the 60 other files total about 520 s, which is about 65 s spread over 8 slots. Below 98 s needs the listen.bats work in tests.md (#4: split it, or shrink `cpu_10s` and the backoff's sleeps).
- No failure seen apart from the timeouts, which are explained above and fixed. The "before" run had no failure either: events.bats 27 and rpc's flake did not show.

## By hand, for the person, after the merge

1. `ppm install core/anfs -y`: the new `service.sh`.
2. Check that no run is in progress (`anfs agents ls`); a restart of anfsd is a bootout and a bootstrap on macOS.
3. `anfs bus restart`: it writes both plists again (nats and anfsd) and loads them. A run started before this keeps background QoS until it ends.
4. Check: `grep -c ProcessType ~/Library/LaunchAgents/io.anfs.anfsd.plist ~/Library/LaunchAgents/io.anfs.nats.plist` gives 0 for both, and `anfs bus status` is all ok.
5. The other packages whose versions the hook bumped (pcm, pmm, ppm, psm, nats) changed only tests. Reinstalling them changes nothing at runtime.

On Linux, nothing changes: the units had no priority keys.

## Left over, and to decide

- **Decide: the cost of the timeout when a test fails.** Because of the bats 1.14 trap above, a full run with a failing test now takes up to 120 s longer, while a hang is bounded at 120 s instead of forever. Options: keep 120; lower the default (the longest single test today is about 18.5 s in the foreground, so 60 would leave room); or report it upstream to bats-core (the watchdog's pid is `declare -r` inside `bats_perform_test`, so it looks out of scope in the failure path's EXIT trap; I did not confirm this).
- Not done (phase 2, or tests.md items not in this plan): listen.bats' sleeps, `setup_file` git templates, the changed-set runner, the `timing` tag, the host lock.
- `anfs-dev/packages/dev/tests/space.bats` was not run: it needs an `anfsd` binary, which my PATH did not have. The change to `space.yml` is a comment, and `yq` still parses the file.
- The docs ROADMAP entries that say "the docs space" (lines 21, 210, 225) are history (the move of the docs space on 2026-10-17). I did not change them.
- `report.bats`' background helpers are now waited for by pid, which returns their exit status (a bare `wait` always returned 0). They all pass today. A failing helper would now fail its test, which is probably what we want.
