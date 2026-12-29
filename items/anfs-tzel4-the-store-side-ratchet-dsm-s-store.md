---
type: item
id: anfs-tzel4
title: "The store-side ratchet: dsm's store engine naming another kind's field or place fails"
kind: task
state: ready
unit_id: dsm
blocked_by_ids: [anfs-vpwr0]
name: resin
created_at: "2026-12-28T18:21:52+08:00"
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

## Log

### 2026-12-28

- padlock (anfs-60e8g) applied: first in the chain, after hearth (Q11; was after sagebrush, landing last with none); its allow-list today's debts, each with optic or sagebrush's three, pendant's id copies included (Q3, Q11); the standard paragraph (Q12, Q16, Q17).
