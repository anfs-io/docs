---
type: item
id: anfs-h6hz7
title: "Benchmark chorus search: the SQLite FTS5 index against ripgrep, for speed and query flexibility"
kind: idea
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T20:30:36+08:00"
closed_at: "2026-12-19T23:22:10+08:00"
generated: {by: claude-code, at: "2026-12-19T20:30:34+08:00"}
---

# Benchmark chorus search: the SQLite FTS5 index against ripgrep, for speed and query flexibility

The person (2026-12-19): compare chorus search's SQLite FTS5 index (anfs-adru2, anfs-hw0r8) with
ripgrep over the stores' files, for speed and for what each can express (phrases, regex, any-word
vs all-words, prefixes, ranking, snippets, filters by kind/state/unit, across stores). Held until
the report on `chorus search "spec kit backlog.md beads"` returning nothing (in the chorus
re-evaluation, 2026-12-19) is back.

## Result (2026-12-19)

The tables, the method and the flexibility comparison are the research attachment,
[anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.research.md](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.research.md).
Measured on anfs-dev, rws, and synthetic copies of anfs-dev at 10x (8.7k files) and 100x (86.5k),
in a scratch cache; medians.

- **The query is fast; chorus around it is not.** On anfs-dev the FTS5 SQL chorus builds runs in
  10-30 ms, rg -l in ~20 ms, and `chorus search` in 220-250 ms: ~70 ms to start, ~100 ms bringing
  the index current (git status, for-each-ref of 6 code repos), 15-20 ms of query, the rest rows.
  A common word costs 705 ms (86 rows), 25.9 s at x10 (768 rows): the anfs-rbv2c one-phrase hint,
  `${out//[[:space:]]/}` over the whole output, is quadratic (anfs-tbopc). The ui pays 600 ms more
  for `--repo` (anfs-4gg9e): 0.9-1.4 s a search.
- **At size FTS5 wins.** x100: a rare word 45 ms (rg 916), a phrase 27 ms (rg 932), three words
  43 ms (rg 999), a filter by kind/state/unit 59 ms (rg 1,959). A very common word is 900 ms in
  chorus's SQL because it makes a snippet for every match before sorting; ranking first and
  snipping the top 20 is 16 ms (anfs-k5trr).
- **Cold**: the index from nothing is 5.8 s (anfs-dev), 29 s (x10), 439 s (x100); rg needs none.
  **Refresh** after one edit: ~120 ms over the check, ~170 ms after a commit, at every size.
  **Across stores**: ATTACH adds ~10 ms a store, chorus ~100 ms (each store's check).
- **Flexibility**: FTS5 has all-words, OR, NOT, phrases across line wraps, prefixes, case and
  diacritic folding, bm25, snippets, structured filters, commits and several stores at once; rg has
  regex, substrings, punctuation and code tokens, exact case. Neither stems as chorus has it (no
  porter) or is fuzzy. Chorus does not expose field scope (`title:`), does not index an item's own
  id, and its events part ignores OR and NOT (anfs-r06oj).
- **Recommendation**: keep FTS5; fix what is around it (anfs-tbopc, anfs-k5trr, anfs-r06oj, and
  the two index bugs found on the way: anfs-939eo, anfs-3smkn); add `chorus search --grep` (rg over
  the stores' files, rows joined back to the index for id, type and url; the fallback when the
  index is off) and the index changes (id, `title:`, porter) as anfs-k5trr. No hybrid by default.

Open questions (in anfs-k5trr): whether to adopt porter stemming
(recall against exact forms), and whether `--grep` is worth building now or only as the
index-off fallback.
