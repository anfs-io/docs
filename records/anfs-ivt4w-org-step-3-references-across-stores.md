---
type: item
id: anfs-ivt4w
title: "Org step 3: references across stores: {store, id}, prefix resolution, backlinks"
kind: plan
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-hw0r8]
created_at: "2026-12-19T17:13:36+08:00"
closed_at: "2026-12-19T19:01:18+08:00"
generated: {by: claude-code, at: "2026-12-19T17:13:34+08:00"}
---

# Org step 3: references across stores: {store, id}, prefix resolution, backlinks

Design: anfs-ici0c ("References across stores"). Front matter `{store: <store id>, id: <item id or
doc path>}` for references; in prose a bare item id resolves by its prefix through wsm when the
prefix is unique on the machine, qualified when not; no wiki-style links or embeds (the person).
lint checks references resolve. Backlinks computed by the index across stores. The ui: an item's
show page lists references out and backlinks in, as links, across stores.

## Built

- **stack** `83a1848` chorus 0.28.0, `f15be58` chorus 0.28.1 (FORMAT 2.2, its 2.11):
  - The shape: `{store: <store id>, id: <item id, unit or doc path>}` (the store's `.anfs/id`; its
    wsm repository id, `rws/docs`, read too). The list key is **`refs:`** (items, units,
    documents): entries the map (flow or block), `<store id>:<id>`, or an id alone.
  - `format/refs.sh`: the resolver (a bare id: this store first when it has the prefix, then every
    store on the machine with it; `ambiguous` when two have it), the scanner (front matter `refs:`,
    ids in prose outside fences and paths, `<store id>:<id>`, relative links to an item's file, into
    another store's clone too), `[lint: xref]`, show's refs and backlinks.
  - The index (schema 3): `links(path, line, via, store, target)`, `via` refs / prose / link, the
    store as written (`.` the store's own, `''` bare); read again with the files; rebuilt when the
    machine's prefixes change (meta `prefixes`: a bare id is recorded only when its prefix is a
    store's).
  - `chorus show <id>`: any store's id on the machine (the stores above first, then the others),
    `<store id>:<id>`, a warning when the id is in two stores; `refs[]` and `backlinks[]` (`id, type,
    store, store_id, repo, path, title, state, via, url`; refs add `resolved`, `ambiguous`) in the
    text and `--json`. Backlinks: every store's index refreshed and ATTACHed (up to 10), one query.
  - Front matter reader: flow lists of maps and block maps inside a list are read whole.
  - A docs store whose prefix another store already has is named `<prefix>.<space>` (it was
    skipped as a duplicate name): the case an ambiguous prefix needs.
  - ui: the item page's References section, "Names" and "Named by", each entry its kind, the link
    in its own store (`?repo=`), its store when not the page's, not found / ambiguous prefix badges.
  - Tests: `tests/refs.bats` (4): alpha and beta reference each other (flow-list maps, a block map,
    prose, links), gamma and delta share the prefix `dup` (show warns, lint warns, qualified forms);
    lint's findings; links in the index, refreshed, rebuilt equal, a new store's prefix. items_spec +2.

## Decisions

- **`refs:`** is the list key; a single reference elsewhere (anfs-zil8n's notices) takes the map.
- **Qualified prose** is `<store id>:<id>`; a Markdown link qualifies too. The wsm repository id is
  accepted wherever a store id is.
- **Resolution order** for a bare id: the reading store first when it has the prefix, then each
  store with it. Ambiguity is by prefix (several stores have it), as the design says, not by
  whether both have the id.
- **lint**: a `refs:` entry that does not resolve is an error; a store not on this machine a
  warning (it may be cloned elsewhere); a bare id in prose that resolves nowhere is not a finding
  (words like `rws-docs` look like ids); a qualified one is.
- **Backlinks are per source file** (one entry per file naming it, its ways joined: `link,prose`),
  its own file left out; an item's attachment counts as a document.
- **Cost**: `chorus show` +0.4 s (each store's index checked), `chorus lint` +0.7 s on anfs (620
  items); `chorus list` unchanged.

## For steps 4-5

- anfs-zil8n (the register): a notice's canonical document is a `{store, id}` (`_ref_entry` parses
  any written form, `_ref_resolve` finds it, `_ref_record` gives its title, state and url); a notice
  file's `refs:` makes the uptake links ("technical applied the brand guideline") backlinks for free;
  "who has not yet" is the stores with no `links` row whose target is the notice. Put `notice` in
  `_sr_store_sql` and, for the noticeboard, ATTACH as `_ref_show` does.
- anfs-kkeka (the LGAT fixture): `tests/refs.bats`'s `store()` registers a top-level store in one
  call; tenant stores can share a prefix (named `<prefix>.<space>`).

## Log

### 2026-12-19

- state: ready → done (claude-code)
- Built in `~/work/anfs-ivt4w` (stack), merged ff-only, installed (ppm: stack/chorus 0.28.1),
  `pcm down ui && pcm up ui`.
- Verified live: `chorus list` anfs 620 and rws 4 items, the JSON the same as 0.27.0's (but this
  item's progress); `chorus lint` anfs the one warning it had (anfs-l9vlw), rws clean.
  `chorus show anfs-49apq`: 5 refs, 6 backlinks (a unit's link among them); `chorus show
  anfs-y5g4`: backlinks from rws (adr/rws-002, rws-8dgm, unit app) and anfs; read from rws's docs
  too. `chorus check` blocks core, stack and rws/infra on main.
- Headless Chrome (1440x900, 390x844, light and dark): `/items/anfs-y5g4?repo=anfs-dev/docs` 200,
  References with Names 1 and Named by 8, an rws backlink opens in rws (`?repo=rws/docs`), no
  sideways scroll, no console errors.
- Tests: refs, hierarchy, index, stores, chorus, docs, write, qa, help, project, brief, features,
  migrate bats (all pass); the plugin's specs (97) and RuboCop clean; shellcheck clean on refs.sh
  and index.sh.
