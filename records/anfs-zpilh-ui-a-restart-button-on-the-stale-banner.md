---
type: item
id: anfs-zpilh
title: "ui: a Restart button on the stale banner, run on the host detached from the request"
kind: task
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-20T08:23:47+08:00"
closed_at: "2026-12-20T08:23:47+08:00"
generated: {by: claude-code, at: "2026-12-20T08:13:18+08:00"}
---

# ui: a Restart button on the stale banner, run on the host detached from the request

The person (2026-12-20, from their phone): the banner "anfs-ui 0.35.0 is on disk, 0.34.0 is
running: restart it (pcm down ui && pcm up ui) to run it" should carry a button that restarts the
container. The restart runs on the host, detached from the request (the ui stops itself); the page
says "Restarting…", polls until the ui answers again, then reloads; a failure stays on the banner
with pcm's error. Only for a viewer who may act (as Reinstall), confirmed first.

## Built

- **core/ui 0.36.0, core/anfs 0.47.0** (core@6858709). The verb: pcm has no `restart`, so it is
  `pcm down ui` then `pcm up ui` (with -y), never anything but ui.
- **anfs rpc** `{"detach":[[...],[...]],"name":"ui-restart","yes":true}`: each run checked as a
  `run` is (before any starts), a write under either grant; answered at once
  (`{"exit":0,"detached":"ui-restart"}`); the runs go on in order in `anfs __detached` (refused
  through rpc), in a process group of its own (Linux: `systemd-run --user` when it came through
  the listener's unit), stopping at the first failure. `{"detached":"ui-restart"}` answers
  running, ok or failed (exit, ended, command, its last stderr line). Kept in
  `$ANFS_STATE_HOME/rpc/detached/<name>/` (log); one of a name at a time. core AGENTS.md "Detached
  runs"; rpc.bats.
- **ui**: `Anfs::Restart` (lib/anfs/restart.rb), `Views::StaleBanner`, `POST /restart` (may act,
  same origin, CSRF, only while stale; answers a refresh), `GET /restart` (`boot`, `status`: the
  poll), the `restart` controller (polls every second; reloads when another process answers or the
  run is no longer running; after 3 minutes says to run `pcm up ui`). A failure that ended after
  the process started stays on the banner with pcm's error and Restart again. Only with the
  toolkit API (on the host the container is not the process).

## Log

### 2026-12-20

- state: ready → done (claude-code)

- 2026-12-20: rspec 357 examples, 0 failures; rubocop clean; rpc.bats and rpc-declared.bats green.
  Live: restarted 0.35.0 by hand into 0.36.0 (the old process has no button), made it stale (a
  touch of lib/anfs/restart.rb), then headless Chrome at 390x844 on http://localhost:9292: the
  banner's Restart, the confirm, "Restarting…", the reload on its own; a new process (boot
  6336b7c77fa4 -> 68ea31c45f2d), 200 locally and on the tailnet URL, no banner, no page errors.
  The run's record: `pcm down ui -y`, `pcm up ui -y`, ok; only ui restarted.
