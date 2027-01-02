---
type: item
id: anfs-r161v
title: "anfs service down --all --save and up --saved: services and agents' sessions round an upgrade"
kind: task
state: done
unit_id: 88snwjneq8
name: alpha
created_at: "2026-12-28T22:36:36+08:00"
closed_at: "2026-12-28T22:57:02+08:00"
generated: {by: claude-code, at: "2026-12-28T22:36:28+08:00"}
---

# anfs service down --all --save and up --saved: services and agents' sessions round an upgrade

## Objective

Stop everything anfs runs for an upgrade and bring back exactly what ran, the agents' sessions
too: `anfs service down --all --save`, then `anfs service up --saved`. An outside runner
(`~/anfs-updater`) calls them around an upgrade's steps.

The words are the verbs register's (anfs-gptfs): `down` and `up` (bring a running thing down,
up), not stop and start, which are no verbs of `lib/anfs/verbs`.

## Plan

1. **Core, `anfs service down [service...] [--all] [--save] [-n]`** (`distro/bin/anfs`,
   `lib/anfs/service.sh`): the services named, or every one running (a timer waiting too), in
   their order (4); `--save` writes what was running and each package's own state to the saved
   file (5) and refuses (73) while an earlier one is not brought back. Plan rows; `-n` the plan.
2. **Core, `anfs service up [service...] [--saved] [-n]`**: the services named, or the saved
   file's, in reverse order; then the packages' restore, then `anfs bus status` when the bus is
   among them is not core's: the health check is each service's state (running), a row each.
   The file goes once everything came back; a failure keeps it (a second `up --saved` again).
3. **The packages' hook, declared** (core names no package): `package.yml meta: {save: {order:
   N, run: [argv]}}`, read through `ppm list --meta save --json`, as `anfs migrate`'s steps
   (`lib/anfs/migrate.sh`) and the git hooks' checkers (`lib/anfs/git.sh`) are. Called `<argv>
   save|restore --json -n|-y` (core's `anfs_changes_from`: its rows nested under the package),
   `ANFS_SERVICE_STATE` a file: save writes the package's state there (JSON), restore reads it.
   Save runs before any service goes down (in order), restore after every one is up (reverse).
   Exit 0, 75 refused (nothing changed: the down stops before any service), 1 failed.
4. **The order**: a service goes down before the services of the packages its package depends
   on (`ppm show --json`'s dependencies, followed through), and before those its package names
   in `meta: {service: {after: [<service>]}}` (ordering only, as systemd's After=: only when
   that service is here). anfs/ui declares `after: [anfsd]` (its pages ask the toolkit API and
   the bus anfsd serves). So: ui, anfsd, then agm-watch and nats.
5. **The saved file**: the paths register's tool state for anfs
   (`~/.local/state/anfs/tools/anfs/services/saved.json`): `{saved_at, services: [{service,
   package, kind}], packages: {<package>: <its state>}}`.
6. **agm's hook, `agm __save save|restore`** (`lib/agm/save.sh`, `meta.save` order 20):
   - save: refused (75) while a job is mid-merge (a worktree or its clone with MERGE_HEAD, a
     rebase or a cherry-pick under way); records `agm dispatch show` and every session
     (`agm session list`: name, space, harness, model, and the space's directory), and the
     interactive sessions outside the session host (the coordinators' leases held by a
     harness's session: its space, harness, directory); then pauses dispatch, waits for each
     host session (`agm session wait --timeout AGM_SAVE_WAIT`), and removes it (`agm session
     remove`); one still working: dispatch put back, nothing removed, 75.
   - restore: each saved session again (`agm session create <harness> --dir <dir> [--model m]
     --continue`, the harness's `start.continue`: its directory's last conversation); dispatch
     exactly as saved (`agm dispatch resume` only when it was running); the interactive
     sessions outside the host listed, each with its line (`cd <dir> && <command> <continue>`).
7. **Tests**: core `tests/service-save.bats` (fake launchctl, systemctl, ppm and a fake agm
   hook, temp HOME); agm `tests/save.bats` (fake session host, dispatch on a fake bus). `anfs
   tool validate anfs agm`, ownership, layering, calls.

## Done when

`anfs service down --all --save -n` and `anfs service up --saved -n` print their plans; the
tests pass; merged ff-only. Never run against the live machine by an agent.

## Log

### 2026-12-28

- state: ready → done (claude-code)
- Built and merged: anfs service down --save / up --saved, agm's hook
  Merged to kernel main ff-only (32d456b8, 8bd3aa63), not pushed.

  - The commands are `anfs service down [service...] [--all] [--save] [-n]` and `anfs service up [service...] [--saved] [-n]`: down and up are the verbs register's (start and stop are no verbs of lib/anfs/verbs, anfs-gptfs).
  - Order: the packages' dependencies (ppm show, followed through) plus meta.service.after (anfs/ui: after anfsd). On this machine: bitwarden node-exporter ui anfsd agm-watch nats.
  - Hook: meta.save {order, run}; agm's is `agm __save` (lib/agm/save.sh). Saved file: ~/.local/state/anfs/tools/anfs/services/saved.json (anfs path show tool anfs --state).
  - agm session create --continue: the harness's meta.harness.start.continue words.
  - Resume of a host session is in its space's directory (the host gives no session's cwd); a harness's resume by its own conversation id would need a declaration (start.resume) no harness has yet.
  - Tests: core service-save.bats 14/14, service.bats, host.bats, verbs.bats pass; agm save.bats 15/15, agm.bats 27/27; settings.bats 1 fails as on main (names not of this change). anfs tool validate: agm's grammar row fails as on main (session.input, message.delivered); ui, core ok. ownership, layering, calls pass.
  - Not run against the live machine (its -n neither).
