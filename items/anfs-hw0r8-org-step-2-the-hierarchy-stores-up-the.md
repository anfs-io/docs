---
type: item
id: anfs-hw0r8
title: "Org step 2: the hierarchy: stores up the tree, inherited reads, search and orientation"
kind: plan
state: ready
unit: chorus
after: [anfs-49apq]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T17:13:33+08:00"}
---

# Org step 2: the hierarchy: stores up the tree, inherited reads, search and orientation

Design: anfs-ici0c ("Information flows vertically"). Agents in a space read their own store,
then their parent's, up to the top. chorus list/show/search take `--up` (or default) to include
ancestors' stores, marked by store; the index federates (SQLite ATTACH) rather than copying.
anfs-yntw1 (search and the orient skill) is folded in: `chorus search` across the visible tree,
the ui's search, and the orient skill starting from the space's docs, its ancestors', and (after
step 4) what is in force. The ui: lists can include ancestors' items, with a facet for the store.
