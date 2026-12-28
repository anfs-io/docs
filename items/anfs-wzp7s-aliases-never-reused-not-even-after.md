---
type: item
id: anfs-wzp7s
title: "Aliases never reused, not even after their item closes (FORMAT 2.4 reversed)"
kind: task
state: ready
unit: dsm
after: [anfs-9dfza]
alias: [walnut]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:20:56+08:00"}
---

# Aliases never reused, not even after their item closes (FORMAT 2.4 reversed)

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the sixth of its nine, in order.

## Spec

An alias is never reused, not even after its item closes (pasture Q13's note: the person, "a bad
idea" to reuse one).

- **Reverses FORMAT 2.4**: its "reused once its item is closed" and the lookup that follows from it
  (an alias no active item has naming the most recently closed one): an alias names one item, ever,
  and `wim create` gives a word no item of the document store has had. A closed item made active
  again keeps its word.
- **The words are Quire's** (Q13): their list overridable in the document store's `quire.yml`
  (bluebell, anfs-cjpp8).
- **The lint** (`[lint: alias]`): an alias two items have, open or closed, is an error.
- **The consumers' glossary**: alias's "it passes to another item once this one is closed" goes, in
  this item's commit.
- **The store now** (fixed when this item was filed, a data change only): the three duplicates
  found, each closed item's alias renamed, both items logged (this item's log names them).

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.

## Log

### 2026-12-28

- A fourth duplicate appeared while filing (wim create still reuses a closed item's word): hammer (anfs-olgam, open, new today; anfs-4ekph, done, now jigsaw). Until this item lands, a new item's word can repeat a closed one's: a check before it lands, the same fix.
- The store's duplicates fixed at filing (a data change only): funnel (anfs-31njv, open; anfs-usj6z, done, now cobra), sardine (anfs-ftkl4, open; anfs-qqh1n, done, now buzzard), tailor (anfs-f0rz0, open; anfs-71xty, dropped, now myrtle). The closed item renamed, not the later one: each open item's word is in other items' prose, its jobs' names and the person's use, the closed ones' nowhere. No two items now share an alias, open or closed.
