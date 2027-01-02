# Dev speed, phase 2: run only what the change touches

2026-10-24. Decision 2 of [../dev-speed.md](../roi3zadogj-dev-speed.md): verify runs the changed set; the full suite runs at merge time on main and nightly. One job, `speed-2`, repos core, anfs-dev, docs. Evidence: [tests.md](tests.md) §5 and §6, [pipeline.md](pipeline.md) finding 1. Phase 1's log: [phase1-log.md](phase1-log.md).

## 1. `tests/all --changed [base]`

- Maps `git diff --name-only <base>...HEAD` (base default `main`, plus uncommitted changes) to test files, from the scripts' own `source`/`_need_lib` lines read at run time; no hand-kept map.
- `bash.sh`, `paths.sh` and the libraries nearly every tool loads (`work`, `log`, `cli`, `table`, `callbacks`, `sources`, `repo`): everything.
- A narrower library: the tests of the tools that load it, plus the smoke set (`system`, `cd`, `stacks`, `settings`, `rpc`, `work`, `isolation`, and the convention suites `registry` and `settings`).
- A tool (`packages/<tool>/**`): its own tests, test files elsewhere that call it in a command position, and the smoke set.
- A test file: itself plus the smoke set. Docs-only (`*.md`) changes: the smoke set.
- Anything it can't map: everything. `--changed --explain` prints each changed path, the rule it hit and the files chosen, so the map can be checked.
- Tests: fixtures in a temp git repo for each rule, including the fall back to everything.

## 2. verify: uses it, and reruns a failing file once

- `tests/all` gets `--rerun` (or does it by default under `--changed`): a file that failed runs once more alone; a pass on the rerun counts as passed, and the summary says `flaky: <file>` so it stays visible.
- anfs-dev's `space.yml` dispatch rules (`fix-core-report`, `fix-stack-report`) verify with `tests/all --changed main --rerun`.
- The full suite at merge time: anfsd's land step runs the repo's full verify on main after the ff-merge, or the rule gets a separate `verify_merge:`; pick whichever needs less in the runtime, and write the choice in the log. If it needs runtime (Go) changes beyond a small one, leave a plan section instead and say so.
- Nightly: a dispatch rule or a launchd/systemd timer that runs core's full suite in the foreground and files a report when it fails. If that needs more than a small change, leave it as a written follow-up.

## 3. A `timing` tag

- bats 1.14 `# bats file_tags=timing` / `# bats test_tags=timing` on the CPU-budget and "under 100 ms" tests (tests.md §7 lists them: registry.bats tab press, iso.bats tab budget, listen.bats idle CPU and window, events.bats cpu check, and the rest found by grep).
- `tests/all` skips `timing` when `ANFS_RUN` is set (a dispatched run) or with `--no-timing`; runs them otherwise. Documented in AGENTS.md's Testing section.

## 4. One full suite at a time on the host

- `tests/all` takes a lock (`mkdir`-based, under `${XDG_RUNTIME_DIR:-$TMPDIR}` or the cache dir, with the holder's pid; stale when the pid is gone) for a full run; a second full run waits for it and says so. A `--changed` run of a few files doesn't take the lock.

## Done when

- `--changed` on a ppm-only change, an anfsd-only change and a wsm-only change runs in tens of seconds (record the times), and on a `bash.sh` change runs everything.
- The full suite passes once in the foreground. The log `phase2-log.md` beside this file has the measured times, the merge-time and nightly choice, by-hand steps for the person, and leftovers.
