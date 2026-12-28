---
type: item
id: anfs-vpwr0
title: "The quire package: Quire's specification, JSON Schema and standard document types"
kind: plan
state: ready
unit: dsm
after: [anfs-0zvi6, anfs-3bcqh, anfs-5q0ek]
alias: [hearth]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:19:27+08:00"}
---

# The quire package: Quire's specification, JSON Schema and standard document types

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the first of its nine, in order.

## Spec

The quire package: Quire written down, the brand of anfs's standard document types (pasture Q1,
Q20), apart from the tool that serves it and the store engine that keeps it.

- **The package** (Q3): `quire`, its own, with no dependencies. wim depends on it (and on dsm);
  dsm never does; the stack ships both quire and wim.
- **What it holds** (Q3, Q5): the specification, the JSON Schema (the one source: FORMAT.md
  2.3-2.5 and 2.10 become its encoding, trowel Q4) and the standard document types: the item's
  fields (their names, types, which are required, their valid values), its item kinds, its
  workflow states each with its category (Q7), and the default tag vocabulary. Its starting text is
  river's definition (pasture section 1), but an id's grammar, which is the store engine's (Q13):
  Quire says only that an id is unique in its document store, stable and never reused.
- **Its scope** (Q2): every family's document types, items first; the other families' (reports,
  releases, decisions and the rest) come with their tools, one round at a time.
- **Rules are data** (Q4 a): quire holds data and its specification, no library; the computed
  rules (a cycle in `after:`, blocked, depth, progress) stay in wim, the code that reads quire
  for items; a quire library only when a second Quire tool needs it. The sdk and the ui read the
  same JSON Schema.
- **Where today's meaning moves from** (pasture section 1): wim's `WM_KINDS` and `WM_STATES`
  (`wim.sh`), the kinds' declarations in wim's `package.yml`, and the sdk's schema
  (`sdk/schema/anfs.openrpc.json`'s `wim.item.show`) read quire's instead of holding their own.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.

## Plan

1. The package and its manifest (layer `agents`), `ppm validate` clean; wim's `depends:` gains
   it.
2. The specification and the JSON Schema from river's definition, field by field; FORMAT.md's
   sections pointing at it as their source.
3. The standard document types as data: kinds, states with categories, the tag vocabulary.
4. wim reading them (its kinds, states and lint), its tests unchanged in what they assert.
