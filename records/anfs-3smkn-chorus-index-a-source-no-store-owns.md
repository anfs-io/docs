---
type: item
id: anfs-3smkn
title: "chorus index: a source no store owns fails (index.sh:77 ${#FMT_SRC##*/}: bad substitution)"
kind: bug
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T23:22:10+08:00"
closed_at: "2026-12-20T06:52:42+08:00"
generated: {by: claude-code, at: "2026-12-19T23:19:29+08:00"}
---

# chorus index: a source no store owns fails (index.sh:77 ${#FMT_SRC##*/}: bad substitution)

Found in the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)). `_idx_usable` (index.sh:77) names the index of a source that
is not a store's own clone (a worktree of one, a `--source` directory chorus has no project for)
with `name="${name:0:$(( ${#FMT_SRC##*/} + 9 ))}"`; `${#FMT_SRC##*/}` is not valid bash
("bad substitution"), so `chorus index DIR`, `chorus list` and `chorus search --source DIR`
fail there before any index is made.

- [x] Take the base name first (`local base="${FMT_SRC##*/}"`, then `${#base}`); a spec with a
      source no store has.

Fixed in chorus 0.32.0 (stack@814fcc2, with anfs-k5trr); its spec is in `tests/search.bats`.

## Log

### 2026-12-20

- state: ready → done (claude-code)
