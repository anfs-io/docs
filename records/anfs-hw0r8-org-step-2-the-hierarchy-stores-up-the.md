---
type: item
id: anfs-hw0r8
title: "Org step 2: the hierarchy: stores up the tree, inherited reads, search and orientation"
kind: plan
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-49apq]
created_at: "2026-12-19T17:13:36+08:00"
closed_at: "2026-12-19T18:35:20+08:00"
generated: {by: claude-code, at: "2026-12-19T17:13:33+08:00"}
---

# Org step 2: the hierarchy: stores up the tree, inherited reads, search and orientation

Design: anfs-ici0c ("Information flows vertically"). Agents in a space read their own store,
then their parent's, up to the top. chorus list/show/search take `--up` (or default) to include
ancestors' stores, marked by store; the index federates (SQLite ATTACH) rather than copying.
anfs-yntw1 (search and the orient skill) is folded in: `chorus search` across the visible tree,
the ui's search, and the orient skill starting from the space's docs, its ancestors', and (after
step 4) what is in force. The ui: lists can include ancestors' items, with a facet for the store.

## Built

- **core** `93a6283` wsm 0.21.0: `wsm role ls --json` names each space's `parent` (the walk up).
  `5e244b2` ui 0.31.0: `Anfs::Plugin#search path, label:`, the plugin's box in the top bar (from
  `sm` up). `3ffd3cf` skills/orient: brief and store show (Above), units, decisions and docs, the
  latest report, `list --up --state ready,draft`, questions, then `chorus search`; superseded and
  closed items left out; the register first once step 4 has it. Linked by stacks/chorus 0.5.0.
- **stack** `c0959ae` chorus 0.27.0, stacks/chorus 0.5.0:
  - The chain: each store's `up` (the docs its space's parent resolves to) in the cache (v4);
    `store list --json` `up`/`above`, `store show` `Above:`; the brief's "Above it, and read with it".
  - `chorus list --up`: its rows and each store above's, from each store's own index (or files),
    STORE after ID; `store` is a key of every list's `--json`. Default unchanged.
  - `chorus show <id>`: an id with an ancestor's prefix is read from that store; `--up` for any ref.
  - `chorus search <word>...` (anfs-yntw1): each visible store's index refreshed and ATTACHed, one
    query: items, units, docs, Q&A questions, commit subjects (FTS5, bm25, `snippet()`), events by
    their words; the work first, then the history; a ref in two stores is the nearer's. `--here`,
    `--since`, `--limit` (20), every key a filter before the limit (`--type --kind --store ...`).
  - ui: Items list and board read `--up`, a Store facet when there are two stores, each item linked
    and written in its own store (`?repo=`); a Search tab `/items/search?q=` (ListTable + facets:
    Type, Store, Kind, State, Unit), the top bar's box sends to it; `search` in `meta.rpc`.
  - Tests: `tests/hierarchy.bats` (5): a temp tree org (docs) / org/tech (docs, a code repo) /
    org/tech/mobile (no docs); store list/show, brief, list --up (index and files equal), show up
    the tree, search (types, phrase, prefix, --here, filters, --limit, --since, events, links,
    `[]` when empty). wsm `roles.bats` asserts the parents. ui specs: items_spec +6, plugin_spec +1.

## Decisions

- `list` and `show` are unchanged by default (only an ancestor-prefixed id falls through to that
  store); `search` defaults to the whole visible tree, `--here` narrows it. Reading up never
  changes governance: a repo is governed by its nearest store only.
- Federated, not copied: each store keeps its own index; the reader ATTACHes them.
- Commits and events rank after items, units, docs and questions (history after the work).
- The top-bar box is a core ui DSL (`search`), the first plugin to declare one owns it; the phone
  searches from the Search tab.
- Waiting and Home stay on the store's own items (what waits on the person here).

## Log

### 2026-12-19

- state: ready → done (claude-code)

- 2026-12-19: built in `~/work/anfs-hw0r8` (core, stack), merged ff-only, installed (wsm 0.21.0,
  chorus 0.27.0, ui 0.31.0, `psm install core/orient`), `pcm down ui && pcm up ui`.
- Verified live: `chorus list --repo anfs-dev/docs` 619 items, rws 4, same as before (the json adds
  `store`); neither has a store above, so `--up` equals the default; `chorus search register
  notice` on anfs: 5 results with « » snippets in 0.9 s; `chorus check` on core and stack main
  still blocks. Headless Chrome (1440x900, 390x844, light and dark): /items 50 rows, no Store
  facet with one store; the top-bar box submits to /items/search, rows with marks, a Type facet
  ticks, a result opens, the empty search shows its box, no console errors, no sideways scroll.
  The search page's phone Sort select and wrapping doc paths: anfs-2p1d5.
- anfs tool check chorus: help-levels `-h` 47/40 (was 46/40 before), settings and stack-blind as
  before; `CLI_COMMON` grew to 8 with `search`.

## For steps 3-5

- anfs-ivt4w (references): `_store_chain` (bin/chorus) and `P_UP` give the stores above; a
  `{store, id}` resolves through it; machine-wide prefix resolution is still to do (show resolves
  only along the chain).
- anfs-zil8n (the register): add `notice` to `_sr_store_sql` (index/search.sh) as a type, and an
  "in force" step at the top of skills/orient; the brief's Above line is where to name it.
- anfs-kkeka (the LGAT fixture): `tests/hierarchy.bats`'s `setup` is the shape (three levels, one
  with no docs).
