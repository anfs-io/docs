---
type: item
id: anfs-mku3m
title: "Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door"
kind: plan
state: ready
unit: setup
after: [anfs-k61py]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T21:43:40+08:00"}
---

# Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door

**Decided:** (the person, 2026-12-23: "I agree 100% with your assessment and all the
suggestions"): anfs is the umbrella (the brand, the organisation, the `anfs` command); the agent
layer gets its own name, the formulas `anfs-agents` and `anfs-fleet` beside `anfs-core`, the agent
door's package `anfs/agents`; the core-alone door is made official (`install.sh --core` and a docs
page); ppm keeps its name. Implemented after the 0.51.0 release.

**Needs the person:**

1. Core's package `anfs/anfs`: renamed `anfs/core` (Claude's recommendation: then no package is
   named after the umbrella, and `depends: [core]` says what it means), or kept, with only the
   formulas renamed? The conversation implied the rename; it was not asked outright.

## Log

### 2026-12-23

- state: draft → ready (claude-code)
