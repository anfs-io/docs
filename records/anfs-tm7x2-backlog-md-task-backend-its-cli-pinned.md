---
type: item
id: anfs-tm7x2
title: "Backlog.md task backend (its CLI pinned to 2.1.x) and wim export|import"
kind: plan
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-akuyt, anfs-3bcqh]
name: spectrum
created_at: "2026-12-28T11:25:43+08:00"
closed_at: "2026-12-28T16:38:45+08:00"
generated: {by: claude-code, at: "2026-12-28T11:25:35+08:00"}
---

# Backlog.md task backend (its CLI pinned to 2.1.x) and wim export|import

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q5, step (4) of Q8's order.

## Spec

Backlog.md's `backlog/` runs through anfs as a task backend, unchanged, and `wim export|import`
converts a store between backends (absorbing gulf, anfs-941c's `dsm export|import <tool>`).

## Plan

- **The package**, in extensions: Backlog.md's CLI pinned to 2.1.x as a declared dependency, the
  backend at silver's amended adapter path (`~/.local/lib/anfs/tools/wim/<contract>/<package>`),
  calling `backlog ... --json` (schema 3); its churn stays in this package.
- **The mapping** (research 9.3): its counter ids are the items' ids; `Dsm-Item: TASK-12`,
  qualified `<store>:TASK-12` when two stores share a prefix; status by position to Q29's
  categories, `drafts/` to draft, `archive/` to dropped, `dependencies` to after, `milestone` to
  epic; its file moves, `workflow_history` and prose Q&A its own; its `--revision` against our
  `--if`.
- **`wim export --backend backlog-md <dir>`** and **`wim import <dir>`** (core's standard actions),
  both through the contract, each id kept in the other's `aka`.
- **Tests**: fixtures recorded from the pinned version, a fake `backlog` on PATH, the contract's
  conformance suite.

After dsm's readers and venture's items round (anfs-pfjaa, no item of its own: the person's round
on venture), and weasel (anfs-3bcqh), whose path the package uses.

Size (*unsure*, lamb): about a week.

## Log

### 2026-12-28

- state: draft → dropped (claude-code): dropped (the person, 2026-12-28): task backends for Backlog.md and Jira closed after trowel's (anfs-l6q2n) critical eval; the Quire idea goes on in an item of its own
