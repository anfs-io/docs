---
type: item
id: anfs-tbopc
title: "chorus search: the one-phrase hint is quadratic in the output (25 s at 768 rows, 2.5 s at 200)"
kind: bug
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T23:22:10+08:00"
closed_at: "2026-12-20T06:52:39+08:00"
generated: {by: claude-code, at: "2026-12-19T23:19:33+08:00"}
---

# chorus search: the one-phrase hint is quadratic in the output (25 s at 768 rows, 2.5 s at 200)

Found in the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)). `_sr_cmd` (search.sh, from anfs-rbv2c, stack@27edadb) tests
whether nothing was found with `[[ -z "${out//[[:space:]]/}" && ...`: bash's pattern substitution
over the whole result is quadratic in its length (UTF-8 locale). Timed alone on real output: 42 ms
at 7.8 KB (20 rows), 3.7 s at 78 KB (200), 12.2 s at 146 KB (768).

It is most of every search that finds much: `chorus search --here --limit 0 index` on anfs-dev is
705 ms (86 rows) against 228 ms for a rare word; 25.9 s on a 10x store; the ui's `--limit 200` is
2.4-3.6 s at 100x; a filter, which reads up to 2,000 rows, 30 s at 10x.

- [x] Test the words' count first, and emptiness without a substitution:
      `[[ ${#words[@]} -eq 1 && "${words[0]}" == *[[:space:]]* && "$out" != *[![:space:]]* ]]`
      (0.7 ms at 146 KB); a spec with a few hundred rows that bounds the time.

Fixed in chorus 0.32.0 (stack@814fcc2, with anfs-k5trr); its spec is in `tests/search.bats`.

## Log

### 2026-12-20

- state: ready → done (claude-code)
