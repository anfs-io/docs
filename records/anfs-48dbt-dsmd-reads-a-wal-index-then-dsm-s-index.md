---
type: item
id: anfs-48dbt
title: "dsmd reads a WAL index, then dsm's index in WAL (readers never delay a refresh)"
kind: task
state: done
unit_id: 6ee2b9sfi6
needs: person
name: chowder
created_at: "2026-12-31T22:11:16+08:00"
closed_at: "2027-01-02T21:57:56+08:00"
generated: {by: claude, at: "2026-12-31T22:11:16+08:00"}
---

# dsmd reads a WAL index, then dsm's index in WAL (readers never delay a refresh)

Follow-up of flannel (anfs-c340b). dsm's index in WAL mode would let a reader never delay a refresh, but dsmd (runtime go/internal/dsmd/sqlite.go, OpenFile: SQLITE_OPEN_READONLY, modernc) fails to open a WAL index ("unable to open database file", seen live 2026-12-31 22:06). To do: dsmd opens the index so it can read WAL (read-write with query_only, or the readonly_shm URI), with a test on a WAL index; then dsm's index.sh puts the index in WAL again (flannel's first cut, kernel efc082ea, has it: _idx_wal, persist_wal on every connection).

**Needs the person:** dsmd's restart once the runtime change lands (dsmd runs live). Rec: do it with the next runtime change that restarts dsmd.

## Log

### 2027-01-02

- state: draft → done (claude)
- landed
  - landed 2027-01-02: runtime 55c8d72 (dsmd loads a WAL index: the image marked rollback), 9637750 (dsmd's test sandbox without wim), kernel c3a09b1f (dsm's index in WAL, TRUNCATE checkpoint after a full build); pushed; dsmd reinstalled and restarted (launchd io.anfs.dsmd), then dsm; the live index is WAL (vl3fvukzbv.sqlite3-wal). Measured on a copy: refresh under three readers p50 1703 -> 1235 ms, dsmd load p99 377 -> 38 ms.
- Built: dsmd reads a WAL index (its snapshot's header), dsm's index in WAL; measured
  Cause: not dsmd's read-only open of the file. LoadFile's backup into memory copies the header's
  file format versions (bytes 18, 19) as 2 for a WAL index, so every connection on the serialized
  image looked for a -wal and -shm memory has none of: "unable to open database file" (the live
  error, reproduced exactly by the test before the fix, and by main's dsmd on a WAL index copy:
  every query of 36 loads). Fix: the image marked a rollback database before any connection opens
  it; the file still opened read-only (no read-write, no query_only needed).

  Built in job chowder-wal (not merged, not pushed):
  - runtime 55c8d72: dsmd's snapshot of a WAL index opens; wal_test.go (a WAL index with frames
    not checkpointed and its -wal/-shm gone loaded whole; a load never waits for a refresh's open
    transaction, nor a reader's read for its commit; dsmd cannot write). 9637750: dsmd's test
    sandbox without wim, with the schemas' catalog (it failed to build since beret stage 6: every
    store test skipped).
  - kernel 98cd8f48: dsm's index in WAL again (a rollback one put in WAL at its next refresh;
    persist_wal kept); a full build's .restore passes whole through the -wal, so a TRUNCATE
    checkpoint cuts it back (it had left 40 MB beside a 35.5 MB index). index.bats's WAL test.

  Measured on a copy of anfs/technical's store (own store id, temp HOME; 10 refreshes each, three
  readers holding 300 ms read transactions, dsmd's LoadFile every 50 ms):

  | What | rollback (main) | WAL (chowder) |
  |---|---|---|
  | index size after a rebuild and 20 refreshes | 37.7 MB | 35.5 MB + 3.5 MB -wal + 96 KB -shm |
  | full build | 26.4 s | 28.1 s |
  | refresh alone, p50 / max | 1256 / 1811 ms | 1212 / 1293 ms |
  | refresh under reads, p50 / max | 1703 / 2058 ms | 1235 / 1248 ms |
  | rebuild under reads | 28.4 s | 27.7 s |
  | dsmd's load, p50 / p99 / max | 29.6 / 377 / 879 ms | 30.1 / 38 / 60 ms |
  | a query on dsmd's snapshot, p50 / p99 | 0.74 / 0.88 ms | 0.73 / 0.92 ms |
  | failures (refreshes, reads, loads) | 0 | 0 |

  Copies of the five stores here (anfs, cnfs, rws, roteoh, rjayroach): main's rollback index put in
  WAL by the job's refresh, rebuilt, record counts and lists equal to main's dsm.

  Landing order: runtime first and dsmd restarted (the person's), then kernel: until dsmd is
  restarted, a WAL index fails every dsmd load (the ui's reads fall back to dsm). Found, not
  chowder's: dsmd's reads are out of date with beret's index (no records.front_matter: 13 of
  dsmd's store tests fail the same with or without this change).
