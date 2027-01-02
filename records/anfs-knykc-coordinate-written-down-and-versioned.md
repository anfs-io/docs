---
type: item
id: anfs-knykc
title: "coordinate written down and versioned: what holding a space's coordinator means"
kind: task
state: draft
unit_id: 4oxn1ouk65
name: lookout
created_at: "2026-12-28T11:07:13+08:00"
generated: {by: claude-code, at: "2026-12-28T11:07:05+08:00"}
---

# coordinate written down and versioned: what holding a space's coordinator means

From [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md) Q12 and Q13 (the
person, 2026-12-28): anfs's coordinating layer is owned; the door an outside orchestrator would
use is `coordinate`, and it is written down rather than implied.

## Spec

- What holding a space's coordinator means: the lease (`agm coordinator claim|release`), listening,
  answering agm's messages, working in agm's jobs, the guard.
- Versioned, in figure (anfs-todoh) Q5's shape (a map of capability to versions; an unknown name or
  version refused, never read optimistically), so a harness declares `speaks: {coordinate: [1]}`.
- Its conformance list: `records/op6dkcqdek-orchestrators-eval.md` section 2's eight points, checked against it.
- bosun (anfs-y3c91) is the second implementation that settles it.
