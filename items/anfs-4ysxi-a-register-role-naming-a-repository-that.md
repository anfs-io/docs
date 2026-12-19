---
type: item
id: anfs-4ysxi
title: "A register role naming a repository that is not a chorus docs store"
kind: idea
state: draft
unit: chorus
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T19:36:29+08:00"}
---

# A register role naming a repository that is not a chorus docs store
anfs-49apq lets a space.yml give a repository `role: register`; chorus 0.29.0 (anfs-zil8n) reads a
register only when that repository is also a chorus docs store (in `chorus store list`: a
`chorus.yml` with a prefix, an `.anfs/id`), and refuses otherwise ("not a docs store chorus
reads"). A register that is only a register (no items, no units) would need chorus to take a
repository with `chorus.yml` and `notices/` alone as a store, or wsm to say a register is a docs
store by role. Decide which, when a space wants a register apart from its docs.
