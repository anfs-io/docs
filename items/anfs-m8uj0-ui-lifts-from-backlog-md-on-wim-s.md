---
type: item
id: anfs-m8uj0
title: "ui lifts from Backlog.md on wim's contract: peek, stats, flow, board, search, keys, waiting, overlap"
kind: plan
state: draft
unit: ui
after: [anfs-2nzpk]
alias: [elk]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T11:26:06+08:00"}
---

# ui lifts from Backlog.md on wim's contract: peek, stats, flow, board, search, keys, waiting, overlap

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q11, step (6) of Q8's order. The lifts are research part 8's.

## Spec

The ui lifts taken from Backlog.md, built on wim's contract (RPC), so they work for every task
backend, each command first and its ui on top.

## Plan

- **L1 peek**: a side peek of the item page in a Turbo frame on Items and Board, `?item=<id>`.
- **L2 stats**: `wim stats --json` from the contract and git, then a Stats page per store and unit.
- **L3 flow**: a Flow page over `wim graph show`.
- **L4 board**: drag calls `wim update <id> state=` over RPC; lanes by unit, by epic after crag
  (anfs-e1zqi); a `?` count of open questions.
- **L5-L7**: a `/` search popover over `dsm search --json`; a `?` keys overlay and a copy menu;
  Waiting on you adds proposed ADRs and old drafts.
- **L8**: file overlap from trailers, in agm (git only): a warning when two jobs' items touch the
  same files.
- Not here: L9 is built (`wim update --if`); L10 (Definition of Done) is venture's guards
  (anfs-pfjaa).

A capability a backend lacks hides its facet (the contract's capabilities).
