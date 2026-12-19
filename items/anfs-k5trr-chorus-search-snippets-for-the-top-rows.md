---
type: item
id: anfs-k5trr
title: "chorus search: snippets for the top rows, ids and title: indexed, porter, a --grep mode (rg)"
kind: plan
state: draft
unit: chorus
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T23:19:34+08:00"}
---

# chorus search: snippets for the top rows, ids and title: indexed, porter, a --grep mode (rg)

From the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)): FTS5 stays the search; these make it faster and say more. The
numbers are in its research attachment.

- [ ] **Snippets for the top rows only.** `_sr_cmd`'s SQL makes `snippet()` for every match in
      the CTE, before the dedupe and the ORDER BY: a common word at 100x is 900 ms, where ranking
      first (bm25, LIMIT) and snipping those rows is 16 ms (items alone: 419 ms against 27 ms).
- [ ] **No fork per row.** `line="$(anfs_row ...)"` forks once a row (~0.6 ms); `printf -v`
      or one awk over sqlite3's output.
- [ ] **Filters in SQL.** --kind, --state, --unit, --type are columns: a WHERE instead of reading
      up to 2,000 rows and matching each in bash (which also caps `--limit 0` at 2,000, silently).
- [ ] **The item's id** (and aka) in `items_fts`: `chorus search h6hz7` finds what refers to
      the item, never the item.
- [ ] **Field scope**: `title:word` (and `body:`) as FTS5 column filters (`{title}: "word"`);
      it is now the phrase "title word".
- [ ] **A better parse error**: name what FTS5 rejected (a doubled or trailing operator) and
      suggest quoting it, or `--grep`; a query with no FTS5 token (`->>`, `--limit` after
      `--`) says it has none instead of finding nothing.
- [ ] **`chorus search --grep`**: rg over the files of the same stores (the same walk), the rows
      REF TYPE STORE SNIPPET as now, each file joined back to the index by path for id, type,
      title, kind, state, url; the match line as the snippet, marked « ». Regex, substrings and
      code tokens. With `CHORUS_INDEX=off` it is what search falls back to (now exit 69). rg
      optional (`anfs_require` when used). ~90 ms of chorus plus rg (20 ms on anfs-dev, ~1 s at
      100x).
- [ ] **Tokenizer** (Q1): `porter unicode61` for items, units, docs: `index` would find
      indexes, indexed (now 43 against 5 items, `index*` 47); stemming surprises, and the exact
      form is lost unless a second table keeps it. One schema bump, one rebuild (6 s on anfs-dev).
- [ ] A `prefix='2 3'` index only if short prefixes are common (x100: `orient*` 139 ms, a word
      27 ms).
- [ ] Freshness per read: the 6 code repos' for-each-ref are 46 ms of every search on anfs-dev and
      only commits need them; consider checking the repos only when commits are among the types.

Q1 (the person): porter stemming, for recall, or exact words as now? Q2: `--grep` now, or only as
the index-off fallback?
