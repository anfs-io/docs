---
type: item
id: anfs-wlhl8
title: "wim's task contract: capabilities, conformance suite, Quire's native items behind it"
kind: plan
state: draft
unit: dsm
alias: [river]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T11:24:45+08:00"}
---

# wim's task contract: capabilities, conformance suite, Quire's native items behind it

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q1-Q4 and Q7, step (1) of Q8's order.

## Spec

wim's command contract becomes the seam every task backend sits behind, and today's native items
(Quire, a placeholder name: lamb Q4, settled with silver's words, anfs-t11yo) are its first backend,
moved behind it with no file changed.

## Plan

- **The contract**: `wim [item] list|show|create|update|remove`, `wim log create`, `wim graph
  show`, `wim next`, `wim count`, the unit, feature and decision nouns, `--json`; RPC `wim.item.*`;
  events `item.*` (cowbell's grammar, the SDK's typed results). Written down in the wim package.
- **The common model** (lamb's Plan): id, title, kind, state with its Q29 category, after, tags,
  priority, assignee, unit, epic, body, questions, log, refs, version, path (optional); blocked,
  depth, unblocks and progress derived by wim for every backend.
- **Capabilities** declared per backend (files, typed questions, units, epics, aliases,
  attachments, a commit per write, offline); the contract is the union: a command says what it
  needs, the ui shows a facet only where it is held.
- **The overlay** (Q3): what a backend lacks (typed questions, aliases, attachments) kept by wim in
  the space's native store keyed `{store, id}`.
- **The declaration** (Q7): a backend is a package declaring `meta.wim.backend`, its capabilities
  and the version range it wraps, at silver's amended Q8 path
  (`~/.local/lib/anfs/tools/wim/<contract>/<package>`: weasel, anfs-3bcqh; one declaration:
  roadway, anfs-1tf4r); a store names its backend in its `store.yml`, a project kept unchanged in
  the space's block.
- **Backend 1, Quire's native items**: wim's library moved behind the contract unchanged.
- **The conformance suite** every backend passes (bats, fixtures), run first on Quire.

Before venture's items round (anfs-pfjaa), which then builds on the contract.

Sizes (*unsure*, lamb): large, 1-2 weeks.
