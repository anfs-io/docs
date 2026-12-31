---
type: item
id: anfs-c340b
title: "wim migrate stops on a busy index, leaving moved files uncommitted"
kind: bug
state: done
unit_id: docs-cleanup
name: flannel
created_at: "2026-12-31T20:00:32+08:00"
closed_at: "2026-12-31T22:07:11+08:00"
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

## Log

### 2026-12-31

- Correction: WAL reverted (dsmd's read-only open cannot read a WAL index); the lock stays
  The WAL part is gone (kernel 5d8e8d11, merged, not pushed): live, dsmd's read-only (modernc) open could not read a WAL index ("unable to open database file", anfs/technical's store 22:06-22:10), so the index stays in rollback journal mode and one left in WAL is put back at its next refresh (anfs/technical's and cnfs/technical's were, dsmd loads again). A reader's read now delays a refresh's commit under the 10 s busy wait, never fails it (index.bats 9, rewritten). The report's cause, refreshers racing, is fixed by the lock. WAL waits on dsmd reading one: the item made for it.
- state: draft → done (claude)
- Fixed in kernel efc082ea (merged, not pushed): migrate a batch, a rerun commits what was left, the index in WAL with one refresher at a time
  Cause: not a reader's lock. Each `dsm record update` of the migration brought the index current
  first, and dsmd ran `dsm index` on every file event at the same time; the refreshers raced the
  optimistic guard, which retried once, so two lost races in a row failed the read ("could not be
  brought current"), and wim's `_wim_dsm` ended the run there with the files written. The log of
  2026-12-31 19:58 shows migrate's dsm and dsmd's `dsm index` failing in the same second. Readers
  still blocked writers in the index's DELETE journal mode (a read held a SHARED lock through a
  commit). Reproduced in a temp HOME (21 units, two `dsm index` loops, a reader loop): stopped after
  3 to 10 units.

  Fix (kernel efc082ea, merged, not pushed):
  1. `wim migrate` is a batch: each unit written `dsm record update --no-refresh` (the index as it
     is; brought current only when the record is not in it), a unit that fails said and the rest
     moved; the index brought current once, after the commit (`dsm index`, again, then
     `--rebuild`); its failure a warning, the move kept (exit 0).
  2. A rerun commits the units an earlier run moved and left uncommitted (written `type: document,
     kind: unit`, `type: unit` at HEAD), with this run's.
  3. dsm's index in WAL mode (a reader never blocks a refresh, nor a refresh a reader; persist_wal on
     every dsm connection keeps -wal and -shm for dsmd's read-only open); one refresher at a time
     under `<store id>.sqlite3.lock` (anfs_lock; `ANFS_DSM_INDEX_WAIT`, 120 s), its state read again
     once taken; a full build copied in with SQLite's backup API (`.restore`), never moved over a
     file a reader holds. `dsm record update|commit --no-refresh`. dsmd unchanged (its connections
     are read-only with a 10 s busy timeout).

  Tests, each failing before: dsm index.bats 8 (refreshers at once while the store changes) and 9 (a
  reader holding a read through a refresh and a rebuild); wim write.bats 17-19 (an index that cannot
  be written in place: rebuilt once after; one held past the wait: said, the move kept; a rerun
  after --no-commit commits them). dsm's, wim's and quire's bats: every file passes. Ratchets
  (ownership, layering, calls, store-side) pass. Kernel fix suite (--changed main, 61 files, load
  60-130): 7 files flaky by timeout passed alone; 6 fail as on main by name (registry 40-42, 51, 75,
  77, 78; isolation 9-10; wsm list 18-20; rpc-declared 13; system 6; settings 1, names
  ANFS_QUIRE_*), none in dsm or wim.
