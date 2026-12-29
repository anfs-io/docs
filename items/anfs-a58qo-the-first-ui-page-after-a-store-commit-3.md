---
type: item
id: anfs-a58qo
title: "The first ui page after a store commit: 3.7 s, keel's budget 1 s"
kind: task
state: draft
unit_id: ui
name: cupboard
created_at: "2026-12-30T05:40:01+08:00"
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

- Merged: wim.units (kernel 6b5c847e: wim's view of its units, read by dsmd), anfs-model reading the units through it (sdk 6f9ceca; ui d6446001), dsm.index.watch and anfsd's watch (runtime 4fc4b66): anfsd reruns the recent reads as a version moves. dsmd and anfsd rebuilt and restarted.
