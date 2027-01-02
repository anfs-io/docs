---
type: item
id: anfs-tzel4
title: "The store-side ratchet: dsm's store engine naming another kind's field or place fails"
kind: task
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-vpwr0]
name: resin
created_at: "2026-12-28T18:21:52+08:00"
closed_at: "2026-12-30T09:45:40+08:00"
generated: {by: claude-code, at: "2026-12-28T18:21:44+08:00"}
---

# The store-side ratchet: dsm's store engine naming another kind's field or place fails

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), first
in the Quire chain, right after hearth (padlock Q11), so a guard holds pasture Q10 (debts never
copied) through every step after it.

**The Quire chain** (padlock, anfs-60e8g, Q8, Q11, Q13), set in its items' `after:`: pigeon, pug
and weasel (anfs-0zvi6, anfs-5q0ek, anfs-3bcqh); hearth (anfs-vpwr0); resin (anfs-tzel4); walnut
(anfs-wzp7s) and turnip (anfs-s8q3a); egret (anfs-ucbxp, bluebell folded in); zinc (anfs-o3ny7);
optic (anfs-akuyt); sagebrush's three: bangle (anfs-1vgw0), island (anfs-l2a6f), sagebrush
(anfs-89xei).

## Spec

A ratchet holds the store side, as `tests/ownership.sh` does (pasture Q16).

- **What fails**: dsm's store engine naming a field or a place of a kind another tool declares
  (wim's `state`, `alias`, `items/` ...), read from the kinds' declarations, so a new break
  fails at once.
- **The allow-list** (padlock Q11): `<path>:<kind>:<what> <item-id>`, only shrinking, as
  `tests/ownership.sh`'s known debts are. It lands with today's debts, each with the item that
  removes it: optic (anfs-akuyt) or one of sagebrush's three, bangle (anfs-1vgw0), island
  (anfs-l2a6f) and sagebrush (anfs-89xei). The id grammar's copies pendant listed (anfs-9dfza,
  dropped by padlock Q3) are on it too, each with optic or sagebrush: the grammar's one definition
  stays the store engine's, given out by `dsm store show --json` (padlock Q3; optic's spec, sagebrush's).
  Empty once sagebrush, the last of the three, lands.
- Run by `anfs tool validate dsm` and its own bats, beside ownership, layering and calls.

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

Written 2026-12-30 (job resin-build, on kernel main e3b8b0ab, the store at 54f33e9), with the scan
prototyped in the job to find today's hits, before any commit (padlock Q12).

1. **The rules, from the declarations** (`distro/lib/anfs/ownership.sh`, beside the ownership
   rules): `anfs_ownership_store_rules` reads every package.yml's `meta.kinds`; for a record kind
   declared with `store: <tool>` by another package (wim's items and units, rsm's reports, store
   dsm) the store tool's rules: the kind's place, each `files:` glob's and `place:`'s first directory
   (`items/`, `units/`, `reports/`), and its fields (`fields:`, `alias:`'s fields, `unless:` keys and
   `latest:`, `links:`), but a field the store tool declares for a kind of its own (dsm's docs gain
   `fields: [item_ids, decision_ids, superseded_ids]`, FORMAT 2.9, since a report's `item_ids` is
   the same word); and one rule for every package, the id grammar's shape (`[a-z][a-z0-9]{0,11}-[0-9a-z]{4,8}`
   and the looser copies' `[a-z][a-z0-9]*-[a-z0-9]{4,}`, `[a-z][a-z0-9]*-[0-9a-z]+`).
2. **The scan** (`anfs_ownership_store_scan`): in the store tool's `home/` (its ui plugin is a
   client, its URLs' words the kinds' names) a place written as a path (`"$src"/items/`, `"items/`,
   `^items/`, `items/*`, `${rel#items/}`, `-- items`) and a field read as front matter (the reader's
   `${US}state`, the index's `front_matter`'s `$.state`, the text `^state:`, an awk map's
   `M["state"]`); in any package's code a regular expression of the grammar's shape, but the store
   tool's own top-level definition (`FMT_ID_RE=`, `FMT_ID_PAT=`). Never a hit: what ownership skips
   (comments, messages, docs, tests, fixtures, vendored code) and `<placeholders>`. Beyond it: a
   field through jq or yq (a notice's state and an item's are one word: `format/notice.sh:91`,
   sagebrush's spec names it), a place in a variable.
3. **The ratchet** `tests/store-side.sh [--cached] [--print] [<repo> [<path>...]]`, ownership.sh's
   shape, and `.store-side-allow`: today's 35 hits, each `<path>:<kind>:<what> <item-id> # why`,
   with optic (dsm's readers: the loader, the index, Q&A, refs, search, completion, dsm's id copies),
   island (docs.sh's units' decisions) or sagebrush (the store found by `items/`, the walks pruning
   `reports/` by name, the format-3 migration's history read, the other tools' id copies, the
   loader's units with bangle's catalog before it). A stale entry is said, an entry with no item
   fails.
4. **`anfs tool validate`'s `store-side` row** (`tool.sh`'s `_tc_store_side`, beside keeps): the
   package's hits its checkout's `.store-side-allow` lacks fail.
5. **AGENTS.md**, "The document layers": the Checked line says the ratchet; the id scheme's
   "`store.yml` setting" (padlock Q3 reversed it) and the dropped pendant's id copies corrected.

Tests: `tests/store-side.bats` (new: a fake repo, a kind kept by a store tool: its place and
fields fail, each said; an id copy fails anywhere, the store tool's definition does not; the not
hits; the allow-list, a stale line, a line with no item; `--cached` and paths; this checkout
passes); `tests/ownership.bats` and `tests/ownership.sh` (dsm's docs' new `fields:`),
`tests/layering.sh`, `tests/calls.sh`; `anfs tool validate` of dsm, wim and rsm under
`ANFS_JOB` (the row ok, the debts counted) and with a planted hit (fails);
`packages/tool/tests/tool.bats`.

Undo: `git revert` of its commits on kernel main; no store data changes but this Plan and the log.

Timings: it changes no tool's run (a test, a library function `anfs tool validate` alone loads, a
declaration no command reads but ownership's); the live set and the bench sets on main before and
after the merge, and `anfs tool validate dsm` (the new row's cost).

Done when: merged ff-only; `tests/store-side.sh` passes on main with today's debts; the tests
above pass but main's own fails; the smoke; the timings logged; this item done.

## Log

### 2026-12-30

- state: ready → done (claude): merged in kernel 22c886cf
- Merged ff-only to kernel main 22c886cf (tests/store-side.sh, its allow list of 35 debts each on optic, island or sagebrush, the store-side row of anfs tool validate, dsm's docs kind's fields). Tests: store-side.bats 8/8; ownership.bats 2, 6, 8, 11 fail on main too; tool.bats 29/29; ownership, layering, calls ok; tool validate dsm, wim, rsm, agm ok. Timings: no tool's runtime code changed, so the live and bench sets are main's of e3b8b0ab (wim validate 2086 ms, dsm validate 7209, wim show 2821, ui /items warm 1561, wim create 2595, update 5555, log 3362, item validate --staged 330); the ratchet itself 1.1 s (ownership.sh 3.1 s). Smoke after the merge on a scratch clone: create, update, log, both validates 0 fails, the twenty's front matter unchanged. No restart (no service's code changed).
- Plan written (job resin-build, kernel e3b8b0ab): the store-side rules from the kinds' declarations in lib/anfs/ownership.sh, tests/store-side.sh and .store-side-allow with today's 35 hits (optic, island, sagebrush), anfs tool validate's store-side row, AGENTS.md's Checked line; tests, undo, timings and done-when in the Plan

### 2026-12-28

- padlock (anfs-60e8g) applied: first in the chain, after hearth (Q11; was after sagebrush, landing last with none); its allow-list today's debts, each with optic or sagebrush's three, pendant's id copies included (Q3, Q11); the standard paragraph (Q12, Q16, Q17).
