---
type: item
id: anfs-s8jzv
title: "Rename ANFS_BUS_LAYERS and the bus's other \"layer\" words in code and the event spec to organisation"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-udzpy]
name: penguin
created_at: "2026-12-24T02:03:42+08:00"
generated: {by: claude-code, at: "2026-12-24T02:02:37+08:00"}
---

# Rename ANFS_BUS_LAYERS and the bus's other "layer" words in code and the event spec to organisation

From anfs-udzpy (the person, 2026-12-24): on the bus an organisation is an organisation, never
a "layer". The docs and help say organisation now; the code and the spec still say layer.

## What to rename

- anfs/nats: the setting `ANFS_BUS_LAYERS` (`nats.env`, its comment's `users/<layer>` and
  `anfs.*.<layer>.>`), `bus.sh`'s message "is not a layer's namespace", `nats.bats`' five uses.
- anfsd's `tests/bus.bats`; the kernel's `lib/anfs/events.sh` comments ("another layer's
  producers"); the kernel AGENTS.md table's `ANFS_BUS_LAYERS` and `/<layer>/` patterns.
- The event spec (anfs-io/events SPEC.md): the section "The publisher user per layer", "every
  layer", `/<layer>/spaces/...` in the sources' pattern; a spec release, in lockstep.
- No product is in production (AGENT-NATIVE-OVERVIEW.md): rename, with no old name kept.
