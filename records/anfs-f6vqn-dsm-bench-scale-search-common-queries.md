---
type: item
id: anfs-f6vqn
title: "dsm bench/scale: search.common queries items_fts, renamed records_fts by mambo; the bench fails"
kind: bug
state: done
unit_id: 1y234rcrkc
name: chipmunk
created_at: "2026-12-29T07:15:43+08:00"
closed_at: "2027-01-02T21:26:17+08:00"
generated: {by: claude, at: "2026-12-29T07:15:35+08:00"}
---

# dsm bench/scale: search.common queries items_fts, renamed records_fts by mambo; the bench fails

## Spec

`packages/dsm/bench/run` fails on kernel main (40061af3) at its first store: "scale: 1000 items:
no common word for search.common", exit 1, so the dsm set (and `vrm perf`'s dsm rows) give
nothing past 1k's first reads. `bench/scale:145` asks the index for the most common body word with
`fts5vocab(main, items_fts, col)`, and the index has no `items_fts` since mambo (anfs-rp3dk,
42f138e9): the table is `records_fts`. The query's error is swallowed (`2>/dev/null || COMMON=""`).

When the bench runs, search.common shall time `dsm search --limit 20 <word>` as before: the query
names `records_fts` (or asks the index's own command for the word), and a failing query says why.

Found by hearth (anfs-vpwr0) taking its baseline; its dsm set was run without search.common.

## Log

### 2027-01-02

- state: ready → done (claude)
- fixed in kernel b0dea606 (bench/scale's search.common asks records_fts; the error said when no word matches); bench-scale.bats 2/2
  - fixed in kernel b0dea606 (bench/scale's search.common asks records_fts; the error said when no word matches); bench-scale.bats 2/2
