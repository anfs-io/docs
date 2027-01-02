---
type: item
id: 1o6wghg85q
title: "The index holds no documents but units and reports; the rest are read from files"
kind: bug
state: draft
unit_id: 6ee2b9sfi6
name: gadget
created_at: "2027-01-02T16:00:48+08:00"
generated: {by: claude, at: "2027-01-02T16:00:49+08:00"}
---

# The index holds no documents but units and reports; the rest are read from files

## What

Found 2027-01-02 after beret stages 1 and 8 landed: the live anfs index (vl3fvukzbv, schema 20) holds only items (1236), units (47) and reports (7) in `records`. The store's other documents are not indexed: research (84), reviews (19), notes (12), findings (8), guides (5), standards (3), ADRs (2), releases (2), about 140. The index has tables generated from their schemas (`adrs`, `releases`, `documents`), but the loader never fills them: `adrs` has 0 rows, and `documents` has 54 (the units and reports only). So `dsm doc list --front-matter` walks the files and git log on every call (5.2 s on anfs, against 0.1 s for `dsm list`), and the ui's generic records pages for those kinds read through it.

## Done when

Every record of every kind the store's schemas declare is in the index (`records`, its type's table, its kind's table and child tables), loaded on rebuild and on change like items; `dsm doc list` (and `dsm document list`) reads the index; `dsm list --kind adr` answers from it; the ui's records pages for adr, research, note and the rest are as fast as items'. Tested on copies of the five stores, rows equal to the files.

## Log

### 2027-01-02

- the person's requirements: schema-driven loading, doc list from the index only
  - The person, 2027-01-02: the loader is driven by the store's schemas: a schema store.yml declares means every record of its kinds is loaded into the index, whichever tool (or none) writes them; dsm doc list reads only from the index. Sent to track B (beret-engine) with tests: a kind with no tool fully indexed, doc list with the files unreadable, dsm schema add then rebuild shows existing records.
