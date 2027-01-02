---
type: item
id: anfs-xdfw1
title: "A job's sandbox changes the host's services: anfs ui up rewrites the live ui"
kind: bug
state: done
unit_id: 65cb1y2n5d
tags: [fleet]
name: griddle
created_at: "2026-12-27T12:07:17+08:00"
closed_at: "2026-12-27T12:27:51+08:00"
generated: {by: claude-code, at: "2026-12-27T12:07:09+08:00"}
---

# A job's sandbox changes the host's services: anfs ui up rewrites the live ui

dowel's sandbox (anfs-1v8a2) points the person's shell's XDG and ANFS homes into a job's
sandbox, puts the job's tools first on PATH and sets `ANFS_SANDBOX=<job>`; HOME stays. The host's
services and host-wide resources are not the sandbox's, and the commands that change them did not
know:

- `anfs ui up|down|restart` writes and loads `io.anfs.ui` in `~/Library/LaunchAgents` (HOME's),
  a fixed label and port: in a sandbox it rewrote and reloaded the live ui with the sandbox's
  environment and the job's app. The same for every unit `lib/anfs/service.sh` writes (nats,
  anfsd, updates, and extensions' bitwarden and node-exporter) and the toolkit API's socket
  (`lib/anfs/rpc.sh`).
- pcm's changes: podman is the host's, so container names and ports collide with the live ones.
- ppm's installs: links into HOME, brew, and the hooks that load services.
- tsm's node and serve changes (tailscale is the host's), `anfs service restart`, `anfs implode`.
- pmm: agm's job variables isolate its sockets and ports; what remains host-wide is tart's store
  (`~/.tart`, VM names `pmm-<name>`), the host's networks and `pmm implode`.

## Fix

Core's `anfs_host_ok <what>` (lib/anfs/paths.sh) refuses while `ANFS_SANDBOX` is set, with one
message: the job, that the live one would change, and that a job's own instances come with
tailor (anfs-f0rz0). service.sh's and rpc.sh's writes, loads, stops, removals and signals call it,
so every package's service gets it; the host-wide tools call `anfs_host_command_ok` (a
`--changes` command, not under `-n`) before their command runs. Reads (status, show, logs, list)
and `-n` stay allowed. No override.

## Log

### 2026-12-27

- state: draft → done (claude-code)
- fixed: kernel dea77021, ff-merged, job sandbox-guard removed (claude-code, 2026-12-27)
  Tests: packages/core/tests/host.bats (11, new) and ui.bats (+1: __serve in a sandbox) pass; service, unit-home, service-path, conf, rpc, bus, tsm and ppm's suites pass but for fails also on main (ppm list.bats 20, move.bats 3,4,7, validate.bats 12,15; runner.bats 7,17 and isolation.bats 9-10 on other suites); ownership, layering and calls ok; anfs tool validate: no new rows. The full suite (paths.sh maps to everything) was not run: the person's, before a release.
  The guard holds only in the user's own HOME (a test's HOME, under a harness a sandboxed shell started, is no sandbox's), so suites run from a sandbox still pass.
  Not covered: an agent session started from a sandboxed shell inherits ANFS_SANDBOX and gets the same refusals (its homes are the sandbox's, HOME the live one: right, but worth knowing). agm's headless.sh `systemctl --user kill` of a run's unit is left alone (a run's own unit, not a service).
  A job's ui today: anfs/ui's README, "A job's ui, in the foreground". From the sandbox it works, its bundle, pidfile and styles in the sandbox, but loads no plugins and reads the sandbox's empty homes. Outside a sandbox, __serve with the live ANFS_UI_STATE_HOME rebuilds the live ui's tailwind.css (served on each request) from the job's app: the README says to give it its own state; a guard for that is tailor's (anfs-f0rz0) or an item of its own.
