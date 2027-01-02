---
type: item
id: b1unbhm5jr
title: "One index per organisation: stores.sqlite3, a table per schema, records keyed by store and id"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: pewter
created_at: "2027-01-02T18:47:41+08:00"
generated: {by: claude, at: "2027-01-02T18:47:42+08:00"}
---

# One index per organisation: stores.sqlite3, a table per schema, records keyed by store and id

## What

The person, 2027-01-02, after feeds (rhino nz6w7f3k91): instead of one SQLite index per document store (~/.cache/anfs/tools/dsm/<store-id>.sqlite3), one per organisation: ~/.cache/anfs/organizations/<org>/stores.sqlite3 (the paths register's organization cache), holding every store of the organisation's spaces. Each schema is a table with a `store_id` column; records are keyed (store_id, id) and reference each other with composite keys, so an organisation's spaces can depend on each other in SQL (marketing waiting on technical's epic). Not one database for all organisations: intermingling them is wrong even in a cache, and the organisation is the right boundary. Across organisations, references stay as today (unresolved when the other store is not here).

## Consequences

- A schema's version is consistent within an organisation (its stores move together), never required across organisations.
- Rebuilding one store: delete its rows (`WHERE store_id = ?`, indexed) in every table and reload, in one transaction; the file stays a cache, rebuilt from git.
- One writer per organisation (SQLite, WAL: readers never blocked); dsmd the writer. Measure contention against today's per-store files before switching.
- The sdk and the ui: one connection per organisation, classes built once per organisation; switching space within it is `where(store_id:)`, no rebuild.
- Feeds (rhino) stay machine-wide (~/.cache/anfs/feeds.sqlite3) for now: models are not an organisation's data; an organisation's own feeds (almond's news) may move under it later.

## When

Spec now; build after beret track B (beret-engine: gadget 1o6wghg85q, bobbin 0ny367akjt) lands, since it rewrites the loader.

## Log

### 2027-01-02

- the cache's paths show the scope
  - The person, 2027-01-02: the cache's paths show each database's scope, as config/, share/ and state/ do: the root of ~/.cache/anfs is the machine (feeds.sqlite3, beside images/ and isos/), organizations/<org>/ an organisation (stores.sqlite3), tools/<tool>/ a tool's own. One name at every scope: an organisation's own feeds later are organizations/<org>/feeds.sqlite3. Both go in the paths register.
