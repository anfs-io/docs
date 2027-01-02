---
type: item
id: anfs-tfja3
title: "ui: a page reads only the selected store; the rail's counts come from one dsm call, not every list"
kind: plan
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-22T08:44:27+08:00"
closed_at: "2026-12-22T15:15:07+08:00"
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

## Measured

2026-12-22, branch `tfja3` of core (worktree `~/work/tfja3`, commits 2b6b154 and 183657a, not merged; steps 1, 2, 3 and 5; 4 and the `ui` flag wait for the sources refactor). Two stores (anfs-dev/docs 695 items, rws/docs), a busy machine.

**What was built.** `dsm counts --repo <id>... [--limit n]` (a `--read`, so `dsm.counts` through the RPC; the ui calls it by name, `plugin.read("dsm.counts", repo: [...], limit: "3")`, the typed SDK method needs the SDK regenerated): per store `waiting`, `questions`, `notices`, each `{count, rows}` (count(*) on the index; notices read from the register only when some store has a notice file), `version` (`src_head:` a hash of `src_dirty` and the repos' branches), `src_head`, `dirty_hash`, `indexed_at` (new in the index's `meta`, written when it is brought current). The rail's counts and Home read it (one call per 15 s, all stores); a store's `dsm list --up` is kept while its version is unchanged (not for a store with stores above it). The Waiting and Questions inbox pages still read every store (they list every store's items).

**dsm reads, `bench/profile` (median of 5, ms, one store, installed dsm vs the branch's):**

| read | total | via RPC |
|---|---|---|
| list.json | 433 | 813 |
| questions.json | 813 | 1118 |
| notice.json | 2527 | 2687 |
| the three, what the rail did per store | 3773 | 4618 |
| counts.json (all three) | 323 | n/a (two stores: 0.4 s) |

**A cold ui page (seconds, `curl -w %{time_total}`, three runs each, before then after):** a fresh container of the dev image per run (`localhost/anfs-ui:dev`, the branch's ui mounted, a second port, never the live one), its toolkit API a `socat` listener on 127.0.0.1 running `anfs rpc --grant read` with the branch's dsm, so every cache is empty.

| page | before | after |
|---|---|---|
| `/items?repo=anfs-dev/docs` | 17.6, 17.9, 18.4 | 8.2, 9.0, 10.2 |
| `/items/anfs-tfja3?repo=anfs-dev/docs` | 24.2, 27.4, 28.9 | 11.0, 11.3, 11.6 |
| `/` (Home) | 12.9, 13.0, 13.3 | 5.6, 5.6, 6.5 |

(On a quieter machine the first row was 12.5-13.2 before and 5.5-5.9 after.) The ui's reads now, for `/items`: `dsm.store.list`, `wsm.repo.list`, `dsm.counts`, `dsm.list` (was 9 dsm/wsm calls). What a cold page still waits on, none of it dsm's counts: `wsm.repo.list` (1.3 s), `dsm.show` for an item's page (6 s: it reads the files, not the index), `anfs.version` twice (0.8 s each), and `pmm.image.list`, `psm.list` and the rest of the kinds' lists that the ui's first request starts. Warm pages are 20-200 ms either way.

**Decided:** the "Waiting on you" and "Questions" inbox pages cover the same organisations as the
rail: those with `ui: true` (the person, 2026-12-22).

## Log

### 2026-12-22

- state: ready → done (claude-code)
