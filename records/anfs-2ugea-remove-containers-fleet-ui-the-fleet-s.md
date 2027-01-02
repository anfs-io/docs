---
type: item
id: anfs-2ugea
title: "Remove containers/fleet-ui: the fleet's pages are the fleet plugin's in the one ui"
kind: task
state: draft
unit_id: 8mw2aomzbf
tags: [fleet]
name: lens
created_at: "2026-12-30T05:12:03+08:00"
generated: {by: claude, at: "2026-12-30T05:12:04+08:00"}
---

# Remove containers/fleet-ui: the fleet's pages are the fleet plugin's in the one ui

kernel `containers/fleet-ui`, the fleet's own ui, has been on hold since anfs-0ha10 moved its pages into the one ui as the fleet package's plugin (`packages/fleet/ui`: Nodes, a node's entry, Open on your phone). badger Q6 (anfs-gu7u9, the person, 2026-12-30): remove it in a kernel item of its own. village (anfs-9w6ck) closed the same day: the plugin's `containers/ui/bin/plugin-test packages/fleet/ui` passes on main (2d32fb55: 4 runs, 44 assertions, rubocop clean).

## Plan

1. Find what still names it: `rg -L fleet-ui` from the space's root (kernel's `containers/`, docs, package.yml, the formula's setup, tests, the release notes are history and stay).
2. Remove `containers/fleet-ui` (its compose.yml, its vendored SDK, its README) and every live reference, in a kernel job.
3. Tests: `bats` of what referenced it (pcm's validate of the containers, if any), `tests/ownership.sh`, `tests/layering.sh`, `tests/calls.sh`; `containers/ui/bin/plugin-test packages/fleet/ui` still passes.

A container that runs from it on a machine (`pcm list`) is test data: removed with `pcm remove` there by its person.
