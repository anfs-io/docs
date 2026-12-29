---
type: item
id: anfs-qn379
title: "anfsd runs scheduled commands: cxm gather --due, and rsm's schedules"
kind: plan
state: done
created_at: "2026-12-23T07:48:31+08:00"
generated: {by: claude-code, at: "2026-12-23T07:48:21+08:00"}
---

# anfsd runs scheduled commands: cxm gather --due, and rsm's schedules

From anfs-rcld0 (the person, 2026-12-23: "anfsd runs the schedule", already a launchd service on
macOS and the one process on Linux). cxm is built (kernel, packages/cxm) with its entry point for
a scheduler: `cxm gather --due -a --commit`, which reads each space's `context.schedule` (none,
`every <n>m|h|d`, `daily HH:MM`, `weekly <day> HH:MM`) and its last run on this machine and
gathers only what is due, so the caller can be frequent and plain. Nothing calls it yet; rsm's
`schedule:` setting waits for the same thing (rsm README: "schedules come with anfsd's rules").

Proposed (Claude; the person, 2026-12-23: build it as proposed):
1. anfsd gains a tick for commands (not agents): every N minutes (a setting, default 15) it runs
   each installed package's declared scheduled command, e.g. `meta: {schedule: {every: 15m,
   run: [cxm, gather, --due, -a, --commit]}}` in package.yml, cached by ppm as `meta: {rpc}` is.
   The command decides what is due (cxm already does); anfsd only runs it, with a timeout, the
   run's environment (ANFS_AS anfsd), its output to anfsd's log, a failure an event.
2. rsm gets `rsm run --due -a` on the same model (each entry's `schedule:`), declared the same way.
3. Not dispatch's rules: those start agents on events; this runs a tool's command on a clock.
Tests: anfsd's go tests with a fake command; cxm's own `--due` is tested in packages/cxm.

## Build

Built (2026-12-23): runtime c4612ee, kernel 966c5ff (e4e4a65 and it), extensions f6f6459,
events 16dcfa0. Not pushed; no space enabled; no agent started.

- A package declares a job in package.yml: `meta: {schedule: {name: context, every: 15m, run:
  [cxm, gather, --due, -a, --commit], timeout: 10m}}` (a list of them too; `name` default
  `default`, `every` at least 1m, `run[0]` a bare tool name found on the run's PATH, `timeout`
  default 10m, at most 2h). cxm declares `context`, rsm `reports` (`rsm run --due -a --commit`).
- anfsd (internal/schedule) reads `ppm list --meta schedule --json` at its start, every 5
  minutes and on SIGHUP; checks once a minute; runs a job when `every` has passed since its last
  start (status.json, so a restart does not rerun it), one at a time per job, in its own process
  group with supervise's environment and `ANFS_ACTOR=anfsd`, from HOME; past its timeout SIGTERM,
  then SIGKILL. State: `~/.local/state/anfsd/schedule/<org>/<package>/<name>/` (status.json,
  out.log, capped 256KiB). A failure is `schedule.failed` (machine scope; events REGISTRY).
  `ANFSD_SCHEDULE=off` runs none.
- The schedule grammar moved to core: `lib/anfs/schedule.sh` (`anfs_schedule_valid`,
  `anfs_schedule_due`), cxm's and rsm's both; `rsm run --due [-a] [entry...]` runs the entries
  whose `schedule:` is due (last run per machine, else the last report's window end).
- The agent half (anfs-rcld0): extensions `agents/context-keeper` (run event, headless, wake
  context.gathered, writes only through `cxm summary set`; a space adds it with a rule on
  `{type: context.gathered, data: {changed: "true"}}`, `wake: context`, as its comment shows), and
  the kernel skill `cxm`.
- Tests: `go test ./...` (internal/schedule: the declaration's checks, due once and not again
  after a restart, a failure's event, a timeout killing the group, off and reload); bats:
  packages/anfs/tests/schedule.bats, cxm.bats 13 (the declared job run as anfsd would),
  rsm run.bats 9 (`--due`), extensions agents.bats 4.
