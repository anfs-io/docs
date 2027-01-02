# Dev speed, phase 1: stop paying for nothing

2026-10-24. The person said yes to phase 1 of [../dev-speed.md](../roi3zadogj-dev-speed.md) (decision 1). One job, `speed-1`, repos core, docs, anfs-dev. Evidence for each item is in [tests.md](tests.md) and [code.md](code.md).

## 1. anfsd and what it starts run at normal priority

- Drop `<key>ProcessType</key><string>Background</string>` from the launchd plist in `core/packages/anfs/home/.local/lib/anfs/service.sh:77`, for every service it writes (no service needs background QoS). Check the systemd unit writer for a `Nice=`, `CPUSchedulingPolicy=` or `IOSchedulingClass=` of the same kind and drop it too.
- Update the service tests that assert the plist's contents.
- The person reloads anfsd by hand after the install (`ppm install core/anfs -y`, then `anfs bus restart anfsd`, or whatever rewrites the plist): say the exact steps in the log.

## 2. Tests that always fail inside a run

- `packages/anfsd/tests/agents.bats` setup: unset `ANFS_RUN`, `ANFS_AS`, `ANFS_ACTOR`, `ANFS_SPACE`, `ANFS_EVENTS_SPOOL` and the `CLAUDE*` variables, as `packages/wsm/tests/helper.bash` does.
- Extend `packages/anfs/tests/isolation.bats:90` ("a suite that sets HOME unsets ANFS_WORK") to require those run variables too; fix every helper it then flags.
- `agents.bats` test 5 (`stop`, the SIGKILL path, `ANFS_AGENTS_GRACE=1` then `sleep 0.2`) and `packages/anfs/tests/rpc.bats:166-171` (`sleep 0.2` then `! kill -0`): poll with a bounded wait (the suites' `until_`-style helpers) instead of a fixed sleep. Note that `kill -0` succeeds on an unreaped zombie: check the process is gone or a zombie (`ps -o stat=`), or reap it.

## 3. A per-test timeout

- `packages/anfs/tests/all` sets `BATS_TEST_TIMEOUT` (default 120 s, overridable from the environment) so a hanging test fails in its own time, not the run's. Check bats' version supports it (1.7+) and that a timeout shows as a failed test with its name in the summary.

## 4. The runner orders files by their last measured time

- `tests/all` records `<seconds> <repo-relative file>` for each file it ran in `${XDG_CACHE_HOME:-$HOME/.cache}/anfs/test-times` (merged with the old entries, written atomically), and orders the next run longest first by those times, falling back to the file size for files it has no time for. Today `wsm/tests/listen.bats` (~100 s) starts last and sets the end of the run.
- A test for the ordering (a temp HOME and `XDG_CACHE_HOME`, stub bats files).

## 5. Stale facts agents trip on

- "The full run is about 30 s" (core `AGENTS.md:2707`, docs `ROADMAP.md:202` and `:268`): now about 2 minutes (say it is measured, and what slows it).
- "Write `log.md` beside the plan" (core `AGENTS.md:2539`, docs `ROADMAP.md:262`): the convention is `<sub>-log.md` beside the plan.
- anfs-dev `space.yml:30`: wsm writes the coordinator hooks into the user scope (`~/.claude/settings.json`), not the space's `.claude/settings.json` (06b2).
- The docs space named `anfs` where it is `anfs-dev` (find the places in code.md and fix them).

## Not in this job

Phase 2 (the changed-set runner, the `timing` tag, the host lock) is its own job after this one merges.

## Done when

- Core's full `packages/anfs/tests/all` passes once in a normal run (pmm and pcm off), and the times file is written and used on a second run.
- The log, `phase1-log.md` beside this file, has the measured full-suite times before and after (foreground), the by-hand steps for the person, and anything left over.
