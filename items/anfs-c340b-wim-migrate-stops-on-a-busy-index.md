---
type: item
id: anfs-c340b
title: "wim migrate stops on a busy index, leaving moved files uncommitted"
kind: bug
state: draft
unit_id: docs-cleanup
name: flannel
created_at: "2026-12-31T20:00:32+08:00"
generated: {by: claude, at: "2026-12-31T20:00:33+08:00"}
---

# wim migrate stops on a busy index, leaving moved files uncommitted

## Report

cnfs/technical (a5dc3147, 2026-12-31): `wim migrate` (cove, anfs-cfjg3) stopped part way twice in cnfs/technical/docs (21 units): after 8, then after 11 more, with "dsm: the index of ... could not be brought current, next: dsm index --rebuild", exiting with the files written and nothing committed; the third run moved the last 2 and committed only those, leaving 19 for cnfs to commit by hand. The anfs ui and cnfs's partitia-anfs read the same index meanwhile (a lock?).

## Fix

1. A failed index update never ends a migration: the index is brought current once at the end (retried, or rebuilt), and its failure is said, not fatal to the move.
2. A rerun commits what an earlier run wrote and left uncommitted (the migrated files found by what they are, not by this run's list).
3. Find why the index could not be brought current while readers held it (the lock, its timeout, a reader holding a write lock): fix it so readers never block an update, with a test of a concurrent reader.
Before cove's Q7 (`wim migrate` on anfs/technical's store).
