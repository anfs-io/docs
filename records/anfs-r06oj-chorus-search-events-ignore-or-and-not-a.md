---
type: item
id: anfs-r06oj
title: "chorus search: events ignore OR and NOT (a NOT b returns the events with both)"
kind: bug
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T23:22:10+08:00"
closed_at: "2026-12-20T06:52:40+08:00"
generated: {by: claude-code, at: "2026-12-19T23:19:29+08:00"}
---

# chorus search: events ignore OR and NOT (a NOT b returns the events with both)

Found in the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)). The event part of `chorus search` (search.sh,
`_sr_store_sql`'s `event` case) requires every word of `SR_WORDS`, which drops OR and NOT but
keeps the words around them. So `a OR b` finds the events with both, and `a NOT b` the events
with both, the opposite of what was asked: on anfs-dev `container NOT started` returns the 5,261
events with both words, where 7,193 have container without started.

- [x] Build the events' condition from the same parse as the FTS5 query: OR as `OR`, NOT as
      `AND NOT instr(...)`; or, with anfs-k5trr, an FTS5 table over the events' type, subject
      and data.
- [x] Specs: OR and NOT over events.

Fixed in chorus 0.32.0 (stack@814fcc2, with anfs-k5trr); its spec is in `tests/search.bats`.

## Log

### 2026-12-20

- state: ready → done (claude-code)
