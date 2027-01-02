---
type: item
id: anfs-a58qo
title: "The first ui page after a store commit: 3.7 s, keel's budget 1 s"
kind: task
state: done
unit_id: 8mw2aomzbf
name: cupboard
created_at: "2026-12-30T05:40:01+08:00"
closed_at: "2026-12-30T07:34:43+08:00"
generated: {by: claude, at: "2026-12-30T05:40:02+08:00"}
---

# The first ui page after a store commit: 3.7 s, keel's budget 1 s

## Goal

keel (anfs-klmu0) put the ui's items list and item page on the models. On the live ui those pages are 39-88 ms and 25-37 ms warm. The first GET right after another agent's commit to the store is still 3.7-3.9 s (list) and 1.6-1.8 s (item), against keel's budget of 1 s for the first list after a save (Q4). This was measured 2026-12-30, after `anfs ui restart`, on kernel f1e23af3 and runtime 300529b, with dsmd after chive's fix. One run of three took 0.24 s.

## What it is, as far as the ui branch's agent measured

- `wim.unit.list` runs as a tool on a cache miss and takes 3.2 s for 42 units. dsmd does not serve it, and every store commit moves the version.
- `dsm.record.show` takes 1.7 s on the item page, and `dsm.store.show` takes 1 s; dsm.store.show is not cached by store version.
- anfsd learns that a version moved only at the next read, so that read pays the miss. Its background re-run of the last ten minutes' reads starts after it.

## Ways to look at

dsmd could serve the units through a wim view (one `dsm.record.list` with view wim for units). dsmd could tell anfsd when a version moves (a blocking watch method, not a poll), so that the background re-runs come before the next page. `dsm.store.show` could be declared `--cache store`.

## Log

### 2026-12-30

- state: draft → done (claude)
- Holds, closed. The live ui's first GET after another agent's docs commit (2026-12-30 07:03-07:30, load 8-15): /anfs/technical/items 0.04-0.52 s (one 4.2 s at load 90, before the reruns ran four at a time), /anfs/items 0.05-0.13 s; the job's traced ui on the live bus after real commits 0.04-0.66 s, its slow part anfs.organization.list (the ui's own cache, no store's), never the units (dsm.record.list {view: wim.units} 1-54 ms, forwarded, 47 units equal to dsm record list --view wim.units). Warm: list 40-62 ms, /anfs/items 73-162, an item 17-41. Left: an item's page asked within ~2 s of a move waits for dsm record show as a tool (1.7-2 s): russet (anfs-x0dqo).
- keel's write budgets on a sandbox of this store (its own dsmd, anfsd on 9312, ui on 9313; budget_test fixed, kernel cfee6dec: the session's cookie, a save timed to its commit), 6 runs: list warm 35-43 ms, item 20-24, outside change visible 609-888, first list after a save 41-97 (one run 1,052), a save 5.2-5.5 s against wim update's 4.4-4.7 s on the same store (1.14-1.21x, within 25%). anfsd's reruns after a move now 4 at a time, the latest first (runtime 3bc3584).
- Merged: wim.units (kernel 6b5c847e: wim's view of its units, read by dsmd), anfs-model reading the units through it (sdk 6f9ceca; ui d6446001), dsm.index.watch and anfsd's watch (runtime 4fc4b66): anfsd reruns the recent reads as a version moves. dsmd and anfsd rebuilt and restarted.
