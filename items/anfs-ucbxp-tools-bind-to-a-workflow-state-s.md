---
type: item
id: anfs-ucbxp
title: "Tools bind to a workflow state's category, never its name (the venture-workflow spike)"
kind: plan
state: ready
unit: dsm
after: [anfs-cjpp8]
alias: [egret]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:20:06+08:00"}
---

# Tools bind to a workflow state's category, never its name (the venture-workflow spike)

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the third of its nine, in order.

## Spec

Tools bind to a workflow state's **category**, never its name (pasture Q7, venture Q29; the words
workflow and category, Q8).

- Every state a document store declares (Quire's defaults, or its `quire.yml`'s) is in one of a
  closed set Quire defines: `open`, `active`, `done`, `dropped`.
- What the tools do keys off the category: what can start, what is blocked, a unit's derived
  progress, `closed:`, the alias rule (aliases never reused, so closing no longer releases one).
- The document store names, orders and adds its own states and the moves allowed between them.
- **Builds on the spike**: job venture-workflow, kernel 0e57b93e (never merged; two demo stores,
  three states and five), rebased onto main with quire's states in place of wim's.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.
