---
type: item
id: anfs-w4lb
title: "wsm `skills.bats` 5 fails on main"
kind: bug
state: done
unit_id: vyc5p2ov6a
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# wsm `skills.bats` 5 fails on main

**Done** (core `375a7ed`, anfs 0.25.2; as guessed: Homebrew's node puts an npx in /opt/homebrew/bin, which the test's `grep -v mise|node` kept, so the real skills CLI ran and tried GitHub; the test's PATH now has no npx at all, a stale test): ~~**wsm `skills.bats` 5 fails on main**~~ (2026-12-15, found by records/anfs-1il8-lookup.md at core 41b7ff0,
the file alone under `env -i` with a temp HOME/XDG): "no npx: a warning, not a failure; a space
without skills never asks for it" (line 99, `[ "$status" -eq 0 ]`). Not looked into; perhaps the
test's PATH still finds an npx (mise's).

