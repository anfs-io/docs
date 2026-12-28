---
type: item
id: anfs-3sl5r
title: "agm message --kind request: one space asks another for work and is answered with an item"
kind: task
state: draft
unit: agm
alias: [redwood]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T19:44:09+08:00"}
---

# agm message --kind request: one space asks another for work and is answered with an item

## Spec

The person (2026-12-28): RWS's agent (rws/technical) will drive heavy work on anfs's tools (cim,
ctm) and Roteoh later builds for RWS on the anfs stack and cnfs. One space's agent needs a way to
ask another space for work bigger than a bug: "I need a significant rewrite of X", "may I put an
item on your board". Today agm has `agm message send --kind note|report` (a report is a bug, the
coordinator's bug-fix skill) and `agm interaction create` (candidates for a contract between
layers), but no request for work.

- A third kind, `agm message send --kind request --to <space>`: what is wanted, why, and by when;
  the owning space's coordinator decides (files an item on its own board, merges it into one there,
  or declines with why) and answers with the item's id; the requester never writes another space's
  store.
- The requester follows it by id (`wim show <id>` across stores, `dsm wait` on its state), and is
  told when it lands (`message.sent` back, the item's close).
- Heavy flows (RWS on cim and ctm) may get a session of their own in the owning space (a
  non-coordinating session on those units), so the coordinator routes rather than builds.
- Across organisations on one machine first; across machines with the bus link (dresser, anfs-74cd8)
  and fleet.
