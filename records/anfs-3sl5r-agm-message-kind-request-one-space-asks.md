---
type: item
id: anfs-3sl5r
title: "agm message --kind request: one space asks another for work and is answered with an item"
kind: task
state: draft
unit_id: 65cb1y2n5d
name: redwood
created_at: "2026-12-28T19:44:18+08:00"
generated: {by: claude-code, at: "2026-12-28T19:44:09+08:00"}
---

# agm message --kind request: one space asks another for work and is answered with an item

## Spec

**Decided:** (the person, 2026-12-28) the item covers three layers, the command first, then its ui (the space's rule):

1. **Drafts**: an item written in one space, addressed to another space's board, kept as a draft in the sender's space until sent (a Roteoh consultant writes them for RWS; the first two are anfs/technical's for rws/technical: node2 and node3 reinstalled by PXE, and cim's first run, held in the coordinator's scratch until this lands).
2. **The request commands**: send a draft as a request; the owner accepts it onto its board, folds it into an item there, or declines with why; the sender sees the answer and the item's id. Neither side writes the other's store.
3. **The ui**, calling only those commands: outgoing (my drafts and sent requests, each with its state: waiting, accepted as its id, declined and why) and incoming (requests to my space, with accept, fold in and decline).

The text below is the first version's, kept for its detail.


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
