---
type: item
id: anfs-s8q3a
title: "The ui holds no part of Quire: its states, priorities and file pattern from wim's commands"
kind: task
state: ready
unit: ui
after: [anfs-wzp7s]
alias: [turnip]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:21:12+08:00"}
---

# The ui holds no part of Quire: its states, priorities and file pattern from wim's commands

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the seventh of its nine, in order. It belongs in
[dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s phase 1, the plumbing.

## Spec

A client holds no part of Quire (pasture Q14): the ui's states, priorities and the item file
pattern come from wim's commands, so a document store's own workflow (Q7) reaches the ui unchanged.

- **What goes** (pasture section 3): the states and priorities as constants (`wim/ui/lib/wim_ui.rb:12-13`,
  `filters.rb:21`, `views/items.rb:262`, `:292`, `plugin.rb:193`) and the store engine's encoding
  held by a client (`wim_ui.rb:19`, `ITEM_FILE`); the id pattern (`wim_ui.rb:15`) the store
  engine's, given out by its command (pendant, anfs-9dfza).
- **The command first** (the space's rule): what the ui needs that wim's commands do not give is a
  command (or a `--json` key) of wim's, tested, before the ui uses it.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.
