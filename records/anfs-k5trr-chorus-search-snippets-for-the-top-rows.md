---
type: item
id: anfs-k5trr
title: "chorus search: snippets for the top rows, ids and title: indexed, a --grep mode (rg)"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T23:22:10+08:00"
closed_at: "2026-12-20T06:52:37+08:00"
generated: {by: claude-code, at: "2026-12-19T23:19:34+08:00"}
---

# chorus search: snippets for the top rows, ids and title: indexed, a --grep mode (rg)

From the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)): FTS5 stays the search; these make it faster and say more. The
numbers are in its research attachment.

- [x] **Snippets for the top rows only.** `_sr_cmd`'s SQL makes `snippet()` for every match in
      the CTE, before the dedupe and the ORDER BY: a common word at 100x is 900 ms, where ranking
      first (bm25, LIMIT) and snipping those rows is 16 ms (items alone: 419 ms against 27 ms).
- [x] **No fork per row.** `line="$(anfs_row ...)"` forks once a row (~0.6 ms); `printf -v`
      or one awk over sqlite3's output.
- [x] **Filters in SQL.** --kind, --state, --unit, --type are columns: a WHERE instead of reading
      up to 2,000 rows and matching each in bash (which also caps `--limit 0` at 2,000, silently).
- [x] **The item's id** (and aka) in `items_fts`: `chorus search h6hz7` finds what refers to
      the item, never the item.
- [x] **Field scope**: `title:word` (and `body:`) as FTS5 column filters (`{title}: "word"`);
      it is now the phrase "title word".
- [x] **A better parse error**: name what FTS5 rejected (a doubled or trailing operator) and
      suggest quoting it, or `--grep`; a query with no FTS5 token (`->>`, `--limit` after
      `--`) says it has none instead of finding nothing.
- [x] **`chorus search --grep`**: rg over the files of the same stores (the same walk), the rows
      REF TYPE STORE SNIPPET as now, each file joined back to the index by path for id, type,
      title, kind, state, url; the match line as the snippet, marked « ». Regex, substrings and
      code tokens. With `CHORUS_INDEX=off` it is what search falls back to (now exit 69). rg
      optional (`anfs_require` when used). ~90 ms of chorus plus rg (20 ms on anfs-dev, ~1 s at
      100x).
- [x] **`chorus index stats`**: per store, rows by type, the index's size and age, its last build
      time, and one sample query's time; `--json`.
- [x] **The benchmark as a builder's script**, `bin/bench-search` in stack/chorus (not a chorus
      verb): builds the 1x, 10x, 100x copies and prints the table; run by hand before and after a
      search change. From `~/.local/share/anfs-dev-spikes/h6hz7-bench`.
- [x] **One regression test** that counts work, not time: snippets made only for the rows shown,
      and the one-phrase hint linear (anfs-tbopc).
- The two conditional steps (a `prefix='2 3'` index; freshness checking the code repos only when
  commits are read) went to [anfs-eoeiy](anfs-eoeiy-chorus-search-check-the-code-repos-only.md).

**Decided:** (the person, 2026-12-20) 1. no stemming: exact words as now, `index*` for the
forms (porter's surprises and the lost exact form outweigh the recall). 2. build `--grep` now, and
it is also the index-off fallback. 3. the benchmark a builder's script
(`bin/bench-search`), not a chorus verb, plus a test that counts work; and `chorus index stats`.

**Built** (chorus 0.32.0, stack@814fcc2; anfs-tbopc, anfs-r06oj, anfs-3smkn and anfs-939eo with
it). `bin/bench-search ~/spaces/anfs-dev/docs --scales 1,10,100 --runs 3`, medians in ms, before
(0.31.1 with anfs-3smkn's fix, so a copy can be indexed) and after:

| Store | Case | 0.31.1, limit 20 | 0.32.0, limit 20 | 0.31.1, all rows | 0.32.0, all rows |
| --- | --- | ---: | ---: | ---: | ---: |
| anfs-dev | a common word (`index`) | 304 | 225 | 806 | 280 |
| anfs-dev | filter (`--kind plan --state done --unit chorus index`) | 840 | 230 | 824 | 221 |
| x10 | a common word | 347 | 227 | 30,221 | 657 |
| x10 | filter | 29,373 | 212 | 30,970 | 264 |
| x100 | a common word | 1,217 | 412 | >60,000 | 6,299 (8,254 rows) |
| x100 | filter | >60,000 | 394 | >60,000 | 1,104 |
| x100 | a rare word | 422 | 365 | 7,468 | 532 |

`--grep` (limit 20): ~125 ms on anfs-dev, ~240 at x10, ~1.1 s at x100 (rg's walk). The x100 build:
links 250,802 rows (0.31.1: 400, lost to ARG_MAX), and every item's tasks read.

## Log

### 2026-12-20

- state: draft → done (claude-code)
