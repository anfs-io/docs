---
type: item
id: anfs-30d7
title: "anfs-ui: a new lib/ file needs a restart; pcm up after build doesn't give one"
kind: bug
state: done
unit_id: toolkit-api
created_at: "2026-12-16T09:48:25+08:00"
closed_at: "2026-12-16T18:07:51+08:00"
generated: {by: claude-code, at: "2026-12-16T09:48:25+08:00"}
---

# anfs-ui: a new lib/ file needs a restart; pcm up after build doesn't give one

## Spec

Seen 2026-12-16 (anfs-6vcb deploy): after core/ui 0.12.0 added `Anfs::Back`, `pcm build ui && pcm up ui` left the running process (the image had not changed: the dev target mounts the source), and /items was 500 `uninitialized constant Anfs::Back` until `pcm down ui && pcm up ui`. The dev reloader covers views and plugins' lib (anfs-xhlj), not core's own `lib/`. Fix: reload core's lib/ too (rack-unreloader over it), or have the ui notice its source version (core/ui's container.yml version) differs from what it booted with and say so, with the restart command, on every page.

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code): core f91b193, core/ui 0.13.1. Not a reload of lib/ (it holds the store,
  hub and poller threads): `Anfs::Stale` fingerprints container.yml, app.rb, config.ru,
  event_stream.rb, plugin_routes.rb and lib/**/*.rb at start and, at most every 2 s, compares;
  while they differ every page shows "anfs-ui <new> is on disk, <old> is running: restart it (pcm
  down ui && pcm up ui) to run it". Specs pass in the dev image; the running ui was not restarted,
  so it shows only after the next restart.
