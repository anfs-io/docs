---
type: item
id: anfs-zv09d
title: "The updater service: ~/anfs-updater made a service, run by anfs upgrade and its timer"
kind: task
state: done
unit_id: 88snwjneq8
name: magma
created_at: "2026-12-28T22:31:10+08:00"
closed_at: "2026-12-28T23:31:24+08:00"
generated: {by: claude-code, at: "2026-12-28T22:31:01+08:00"}
---

# The updater service: ~/anfs-updater made a service, run by anfs upgrade and its timer

## Spec

The person (2026-12-28): the upgrade's runner lives outside anfs, so no move or merge of anfs ever
changes it while it runs. Its first version is `~/anfs-updater`, a self-contained script in the
person's home (not a service), running a plan: `anfs service stop --all --save`, the plan's record,
apply, verify and rollback, then always `anfs service start --saved`.

This item makes it the updater service: installed and kept outside anfs's own paths (a binary or a
copy made before it runs), run by the anfs/updates timer for `anfs upgrade --tonight` and by
`anfs upgrade --now`, with the plan written by `anfs upgrade` itself (the sources' pulls, ppm
upgrade, a local job's merge, migrate); its log and lock where the paths register says, its
state surviving a reboot mid-upgrade. Built from `~/anfs-updater` as it stands then.

## Plan

The person (2026-12-28, through the coordinator): make the updater a service now, while the
renames wait. `~/anfs-updater` stays the runner, outside anfs, never moved.

1. **The runner owns its service** (`~/anfs-updater service install|remove|status|run`): a launchd
   agent `io.anfs-updater` (RunAtLoad, WatchPaths on its queue) or systemd user units
   `anfs-updater.service` (oneshot, at login) and `anfs-updater.path` (the queue not empty),
   written by the runner itself, so they are never among `anfs service list`'s units and
   `anfs service down --all` never stops the runner that called it.
2. **A queue**: `~/anfs-updater submit <plan>` puts the plan in its queue and starts the service;
   `follow <id>` prints that run's log to its end, its exit. `service run` (the unit's program)
   first puts back a run a crash or a reboot stopped (below), then runs each queued plan.
3. **Surviving a reboot mid-run**: each run's phase is in `current`, what [record] kept in
   `runs/<id>.vars`. At the next start: stopped before apply: `anfs service up --saved`; in apply,
   up, verify or rollback: services down, [rollback], `anfs service up --saved`; after: `up
   --saved`. Its log says so; its exit is `runs/<id>.exit`.
4. **The package anfs/updater** (kernel `packages/updater`, layer core): its install copies the
   runner it ships to `~/anfs-updater` (a copy, never a link: a move of the source never moves it;
   a different file there is kept aside and put back by its remove) and runs `service install`;
   its remove `service remove`. Not installed on this machine by an agent.
5. **`anfs upgrade --now` and `--tonight` hand their plan to it** when its service is there
   (`~/anfs-updater service status`; `ANFS_UPDATER` names the runner): the plan's steps are
   `anfs __upgrade_step brew|sources|packages|health|done|rollback|failed <run>`, each the step
   it ran itself before, the run's state between them in `$ANFS_STATE_HOME/upgrade/run.env`;
   `--now` then follows the run (`exec ~/anfs-updater follow`), the timer's tick submits and ends.
   Without the service the upgrade runs as before. The before and after callbacks are not run
   under the updater: `anfs service down --save` and `up --saved` run the packages' save hooks
   (agm's pauses dispatch and stops the sessions), the work agm's `__upgrade` hooks did.
6. **Tests**: the runner's self-test (fake anfs, git, launchctl, systemctl; a crash mid-apply
   resumed); `packages/updater/tests/updater.bats` (install and remove with fakes); core's
   upgrade tests for the handover.

## Log

### 2026-12-28

- state: ready → done (claude-code)
- Built and merged ff-only to kernel main (60ed7508): anfs/updater (packages/updater: the runner copied to ~/anfs-updater, its own launchd agent io.anfs-updater or systemd .service/.path), the runner's submit/follow/resume/service and [after], upgrade.sh's hand-over (anfs __upgrade_step). Tests: upgrade.bats 18, updater.bats 6, updates.bats 4, agm upgrade.bats, bash-floor/bash, self-test 31 on bash 3.2 and 5. Not installed here: the person's ppm install anfs/updater.
- state: draft → ready (claude-code)
