---
type: item
id: anfs-tfja3
title: "ui: a page reads only the selected store; the rail's counts come from one dsm call, not every list"
kind: plan
state: ready
unit: ui
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T08:43:48+08:00"}
---

# ui: a page reads only the selected store; the rail's counts come from one dsm call, not every list

## Why

A cold page in the ui takes 6–12 s (measured 2026-12-22: `/items` 11.7 s, an item's page 6.5 s; 50–120 ms
once cached). The rail's three counts on every page (Waiting on you, Questions, Notices;
`core/packages/dsm/ui/plugin.rb:40-54`) each call `DsmUi.projects` again (`dsm.store.list` plus
`wsm.repo.list`) and then read every store in full (`waiting_everywhere`, `Questions.open_everywhere`,
`Notices.owed_everywhere`), only to count. Each of those reads brings that store's index current first
(0.22 s) and returns everything: `dsm.list` over the RPC is 0.75 s and 490 KB of JSON for anfs-dev's 695
items. A cold page is about 3 × (2 + stores) reads; for a firm with 20 clients' stores, about 66, near a
minute.

## What

1. A page of the dsm plugin reads only the store selected in its dropdown (`?repo=`, the cookie).
2. The store list (`DsmUi.projects`) is read once per request, not once per count.
3. A new dsm read returns the counts for many stores in one call (what waits on the person, open
   questions, owed notices), each a `count(*)` on that store's index, not the lists.
4. Which stores the rail's counts cover is a setting: off (the selected store only) by default; on, for
   the stores named. Only those stores are counted, and only they are brought current.
5. Every read carries its store's version: the index's `src_head`, a hash of `src_dirty` (both already
   in its `meta` table, with `schema`), and `indexed_at`, the time it was brought current (new). The
   counts call returns each store's version too, so the ui reads a store's list again only when its
   version has changed, and a page can say how current it is.
6. Measure again (the same pages, cold and warm) and record the numbers here. They decide anfs-iwot6.

**Decided:** scope the reads first and measure; reading dsm's index directly (anfs-iwot6) waits on the
result (the person, 2026-12-22).

**Decided:** which stores feed the rail's counts is a setting, off by default, turned on for specific
stores (the person, 2026-12-22).

**Decided:** every read carries a version marker and the time its index was brought current, wanted
now, not only for replicas (anfs-r8v6b's question 4; the person, 2026-12-22).

**Decided:** that setting lives in the machine's `~/.config/anfs/sources.yml`, per source (the
person, 2026-12-22).

**Decided:** Home's lists cover the same sources as the rail's counts; Home itself is redesigned as a
summary of those sources (anfs-z4d1u; the person, 2026-12-22).

## Open

1. None left here. Home's lists follow the same setting, as part of a redesigned Home (anfs-z4d1u).
