---
type: item
id: anfs-qn379
title: "anfsd runs scheduled commands: cxm gather --due, and rsm's schedules"
kind: plan
state: draft
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T07:48:21+08:00"}
---

# anfsd runs scheduled commands: cxm gather --due, and rsm's schedules

From anfs-rcld0 (the person, 2026-12-23: "anfsd runs the schedule", already a launchd service on
macOS and the one process on Linux). cxm is built (kernel, packages/cxm) with its entry point for
a scheduler: `cxm gather --due -a --commit`, which reads each space's `context.schedule` (none,
`every <n>m|h|d`, `daily HH:MM`, `weekly <day> HH:MM`) and its last run on this machine and
gathers only what is due, so the caller can be frequent and plain. Nothing calls it yet; rsm's
`schedule:` setting waits for the same thing (rsm README: "schedules come with anfsd's rules").

Proposed (Claude, not decided):
1. anfsd gains a tick for commands (not agents): every N minutes (a setting, default 15) it runs
   each installed package's declared scheduled command, e.g. `meta: {schedule: {every: 15m,
   run: [cxm, gather, --due, -a, --commit]}}` in package.yml, cached by ppm as `meta: {rpc}` is.
   The command decides what is due (cxm already does); anfsd only runs it, with a timeout, the
   run's environment (ANFS_AS anfsd), its output to anfsd's log, a failure an event.
2. rsm gets `rsm run --due -a` on the same model (each entry's `schedule:`), declared the same way.
3. Not dispatch's rules: those start agents on events; this runs a tool's command on a clock.
Tests: anfsd's go tests with a fake command; cxm's own `--due` is tested in packages/cxm.
