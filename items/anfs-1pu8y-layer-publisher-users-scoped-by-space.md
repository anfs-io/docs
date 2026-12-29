---
type: item
id: anfs-1pu8y
title: "Layer publisher users scoped by space: cnfs publishes into cnfs's spaces only, never anfs-dev"
kind: task
state: draft
unit_id: remote-agents
tags: [fleet, security]
name: tofu
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:21+08:00"}
---

# Layer publisher users scoped by space: cnfs publishes into cnfs's spaces only, never anfs-dev

A layer user per `ANFS_BUS_LAYERS` publishes `anfs.*.<layer>.>`: any space, anfs-dev included.
`reader` subscribes to all of `anfs.>`.

The fix: a layer user's publish permission names its own spaces (`anfs.<space id>.<layer>.>`
for each space of the layer), so cnfs publishes into cnfs's spaces only; `reader` scoped when the
ui needs no more. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 3, The bus's auth).
