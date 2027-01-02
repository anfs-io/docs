---
type: item
id: anfs-cjpp8
title: "quire.yml: a document store's overrides of Quire's defaults, read by wim, never by the store engine"
kind: plan
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-vpwr0]
name: bluebell
created_at: "2026-12-28T18:19:58+08:00"
closed_at: "2026-12-28T19:19:36+08:00"
generated: {by: claude-code, at: "2026-12-28T18:19:49+08:00"}
---

# quire.yml: a document store's overrides of Quire's defaults, read by wim, never by the store engine

Folded into [egret (anfs-ucbxp)](anfs-ucbxp-tools-bind-to-a-workflow-state-s.md) and dropped
(padlock, anfs-60e8g, Q8: bluebell and egret one job): its spec is egret's now, without "perhaps an
item kind of its own" (padlock Q13). The text below is kept as it was filed.

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the second of its nine, in order.

## Spec

An organisation overrides some of Quire's defaults per document store (pasture Q5), in a file of
its own.

- **The file** (Q6 a): `quire.yml` in each document store, read by Quire's readers (wim, for
  items), never by the store engine; `store.yml` stays the engine's (its prefix, its layout, the
  id scheme of Q13). The engine's plain enum check is given the values by the tool.
- **What it overrides** (Q5, Q7): the document store's own state names, each mapped to one of
  Quire's categories, their order and allowed moves; its tag vocabulary (a misspelt tag caught);
  perhaps an item kind of its own; the aliases' word list (Q13's note).
- **Checked** (pasture section 6, the checks): `quire.yml` against Quire's schema (every state in
  a category, moves naming real states), every item against the result, by `wim validate`,
  composed by `dsm validate`.
- **What it reverses** (Q6 a): venture Q35's wording, in the consumers' glossary under document
  type ("declared in its `store.yml`"), rewritten in this item's commit to say `quire.yml`;
  venture Q28 and Q32 (a document store's valid values in its `store.yml`); and concert
  (anfs-860hm) Q9 (a child document store's `store.yml` holding its values).

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.

## Log

### 2026-12-28

- state: ready → dropped (claude-code): padlock (anfs-60e8g) Q8: bluebell and egret one job; folded into egret (anfs-ucbxp)
