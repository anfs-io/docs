---
type: item
id: anfs-z8pas
title: "dsmd's memory: a budget as a failing test, and modernc's footprint tuned under it"
kind: task
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-sujq3]
name: waltz
created_at: "2026-12-30T01:43:59+08:00"
generated: {by: claude, at: "2026-12-30T01:43:59+08:00"}
---

# dsmd's memory: a budget as a failing test, and modernc's footprint tuned under it

## Goal

The person (2026-12-30): keep an eye on memory bloat. dsmd gets a memory budget, held by a failing test, and is tuned until it passes. Measured by the Q12 probe (anfs-sujq3, sdk a7ce88f): both stores loaded and read, RSS 72 MB with cgo, 130 MB with modernc.org/sqlite; the Go heap ~6 MB in both; the rest SQLite's in-memory images and modernc's allocator keeping its peak.

## The budget

dsmd's RSS with every store on this Mac loaded and a list, a show and a search run on each: under 100 MB (a starting line; lowered once the levers below are measured), and the growth per store reported (MB per 1,000 records). In the slice's budget test and the bench's TSV (Q11), a row per run: RSS, Go heap, SQLite's own count (sqlite3_memory_used and its high-water mark).

## The levers, each measured alone

1. What is held in memory: rows, links and the views' inputs only; bodies and the FTS tables stay in the file on disk, attached read-only for search and show (the anfs store's index is 36 MB on disk, its front matter ~300 KB; lifeboat's estimate: rows 1.4 MB, with bodies 7.3 MB).
2. One image per store shared by every reader, never one per connection (check the probe's sharing).
3. SQLite's own limits: cache_size per connection, sqlite3_soft_heap_limit64, sqlite3_db_release_memory after a load.
4. The load's peak: load a store by rows into an empty in-memory schema rather than the whole file by the backup API, so the peak stays near the result.
5. Go's side: GOMEMLIMIT / debug.SetMemoryLimit, debug.FreeOSMemory after a load; and whether modernc's libc allocator returns pages to the OS at all (its version, its settings).

Done when: the budget test passes with modernc, the numbers in the TSV, each lever's effect in the log.
