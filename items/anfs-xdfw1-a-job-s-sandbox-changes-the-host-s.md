---
type: item
id: anfs-xdfw1
title: "A job's sandbox changes the host's services: anfs ui up rewrites the live ui"
kind: bug
state: draft
unit: agm
tags: [fleet]
alias: [griddle]
created: 2026-12-27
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
