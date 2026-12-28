---
type: item
id: anfs-tzel4
title: "The store-side ratchet: dsm's store engine naming another kind's field or place fails"
kind: task
state: ready
unit: dsm
after: [anfs-89xei]
alias: [resin]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:21:44+08:00"}
---

# The store-side ratchet: dsm's store engine naming another kind's field or place fails

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the last of its nine, in order.

## Spec

A ratchet holds the store side, as `tests/ownership.sh` does (pasture Q16).

- **What fails**: dsm's store engine naming a field or a place of a kind another tool declares
  (wim's `state`, `alias`, `items/` ...), read from the kinds' declarations, so a new break
  fails at once.
- **The allow-list**: `<path>:<kind>:<what> <item-id>`, only shrinking; empty once the debts
  refactor (sagebrush, anfs-89xei) lands, so this item lands after it with none.
- Run by `anfs tool validate dsm` and its own bats, beside ownership, layering and calls.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.
