---
type: item
id: anfs-1vgw0
title: "The feature catalog parsed once, by wim; the store engine's copy goes (sagebrush's first)"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-akuyt, anfs-s8q3a, anfs-7hf2x, anfs-54g1f]
name: bangle
created_at: "2026-12-28T19:13:50+08:00"
closed_at: "2026-12-30T14:32:34+08:00"
generated: {by: claude-code, at: "2026-12-28T19:13:42+08:00"}
---

# The feature catalog parsed once, by wim; the store engine's copy goes (sagebrush's first)

The first of sagebrush's three (padlock, anfs-60e8g, Q12: sagebrush, anfs-89xei, split in three,
each its own job), a follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md):
after optic, and after [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s
phase 1 lands, before its phase 2 starts (pasture Q15).

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

**Waiting on:** dill's phase 1 merged. Its items are in `after:` (turnip, nectar, peacock); elk's
phase-1 steps (anfs-m8uj0: Q2, Q3, Q8 and the plain `/items/graph` and `/items/stats` pages) are
part of elk, which `after:` cannot name, so check dill's log before starting.

## Spec

A unit's feature catalog (`units/<unit>.features.md`) is parsed once, by wim, the tool that reads
it (`wim feature list`; wim's `items.sh:161`): the store engine's second parse
(`format/format.sh:539-572`) goes (pasture section 3, Q15). Whatever in dsm uses that parse asks
wim, by optic's route (padlock Q1 b: dsm reaches a kind's tool by its declaration). Its line leaves
resin's allow-list in the same commit.

**Plan, undo and timings** (padlock, anfs-60e8g, Q12, Q16, Q17). Before any code, its agent
writes this item's Plan (the steps, the bats files by name, done-when) and logs it. Its undo: a
`git revert` of its merge on kernel main, and a revert of any document-store commit it made; after
its merge, before the next job starts, a smoke on a scratch clone of the document store (`wim
create`, `wim update`, `wim log create`, `wim validate`, `dsm validate`, the front matter of twenty
items diffed before and after). Its timings: the bench sets (`packages/wim/bench/run`,
`packages/dsm/bench/run`, best of 3) and the live set on a pinned docs commit (`wim validate`, `dsm
validate`, `wim graph show --json`, `wim show`, `dsm show`, `wim list`, `dsm search`, `dsm store
show --json`, agm's prompt hook; the writes `wim create`, `wim update`, `wim log create`; the
pre-commit `wim item validate --staged`), on main first and then the branch's under `ANFS_JOB`,
and the ui's item pages cold and warm; the before and after in its log and its merge. A regression
over 25% on a live read stops that merge for the person.

## Plan

**The steps** (written 2026-12-30, job bangle-build, on kernel main 59f7354f: optic merged), before
any code (padlock Q12). What dsm does with its copy of the catalog: it resolves a catalog row's
`<unit>#<slug>` to the item its Item cell names, for `dsm git history list`'s ITEMS and its ITEM
filter, `dsm git history show`'s records, `dsm list <ref>` and `dsm show`'s `_fmt_find`; nothing
else (the index keeps a row's trailer as written; wim counts its progress with its own parse).

1. **The route** (optic's, padlock Q1 b): a record kind declares `rows:`, the command of its tool
   that gives a store's catalog rows of it; the kinds register carries it (`ANFS_KIND_ROWS`, a
   `rows=` field). wim's units declare `rows: [feature, list, --json]` (each row's `slug`,
   `<unit>#<slug>`, and `item`).
2. **dsm asks**: `_fmt_rows_load` and `_FMT_AWK_CATALOG` (the second parse, `format.sh`) go; dsm
   runs the declared command once per store version, cached beside the index as optic's meaning
   is (one helper for both), and only when a ref is a row (`#`): a row names its item, else counts
   under its own slug; a slug no row has is none. No tool answering: a row ref counts under itself.
   `_DSM_ROWS` (tests) names a JSON file in its place.
3. **The allow-list**: resin's line for the second parse leaves `.store-side-allow`; FORMAT.md 2.7
   and dsm's README say dsm asks wim.

**Bats files**: dsm `meaning.bats` (new tests: a row's item through a stub wim, once per store
version; no tool, the row under itself), `index.bats`, `store-records.bats`, `commands.bats`, and
the rest of dsm's; wim `features.bats`, `commands.bats`, `quire.bats`; core `kinds-cache.bats`;
tests/ownership.sh, store-side.sh, layering.sh, calls.sh; `anfs tool validate` wim, dsm.

**Done when**: dsm has no catalog parse (`rg _FMT_AWK_CATALOG` finds none), its row refs resolve
through wim, the suites pass or fail only as main does, the live set within 25% of main's, the
smoke on a scratch clone passes, the item closed.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 2d8f7bf4
- Merged ff-only to kernel main 2d8f7bf4 (rebased on 70f3be93). Built: the kinds register's rows: (ANFS_KIND_ROWS), wim's units declare feature list --json; dsm's catalog parse (_fmt_rows_load, its awk) gone, a row's ref (dsm git history's items and filter, dsm list) asked of wim once per store version and only when a ref is a row's, through one helper with optic's meaning (_fmt_ask); no tool: a row's slug counts as itself. FORMAT.md 2.7, README; .store-side-allow's catalog wording gone (the loader's units/ stays sagebrush's). Tests: dsm rows.bats new (2), wim features.bats (dsm's history through the real wim), dsm, wim, rsm, quire suites 292 ok; core kinds-cache.bats 9-11 fail on main too; ownership, store-side, layering, calls ok; tool validate wim, dsm as main. Live (no catalog in this store, so no ask): main/branch wim validate 1843/1840 ms, dsm validate 6131/6451, graph 510/570, wim show 1728/1963, dsm show 1233/1438, wim list 471/593 (alternated five times: 494-513/530-539, the job's own overhead), dsm search 390/457, store show 128/153, agm hook 8963/8331; load average 9-14. Writes after: create 2348, update 4920, log 2859, validate --staged 303; smoke ok. Bench 5k after (vs the chain's base e3b8b0ab, island's suites running alongside): wim validate 2960/3594, show 849/741, list 474/506; dsm validate 9912/10096, search 2589/2579. No restart (no service's code changed).
- Steps written (job bangle-build, kernel 59f7354f): the units kind's rows: (wim feature list --json) in the kinds register; dsm's catalog parse goes, its row refs asked of wim once per store version; resin's allow-list line leaves

### 2026-12-28

- Filed from padlock (anfs-60e8g) Q12: sagebrush (anfs-89xei) split in three; this is the first, the feature catalog parsed once. After optic and dill's phase 1 items; the standard paragraph (Q12, Q16, Q17).
