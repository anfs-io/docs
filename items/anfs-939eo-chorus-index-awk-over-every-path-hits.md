---
type: item
id: anfs-939eo
title: "chorus index: awk over every path hits ARG_MAX past ~8k files (links, tasks, needs lost)"
kind: bug
state: ready
unit: chorus
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T23:19:34+08:00"}
---

# chorus index: awk over every path hits ARG_MAX past ~8k files (links, tasks, needs lost)

Found in the search benchmark ([anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md)), on copies of anfs-dev at 10x (8.7k files) and 100x (86.5k).
The index's build passes every path as arguments to one awk: index.sh:646
(`awk ... "$_FMT_AWK_ITEMBODY" "${abs[@]}"`, the items' needs_line and tasks) and refs.sh:252
(`_ref_scan`, the links). Past ARG_MAX (1 MiB on macOS; ~8k absolute paths) awk is not run:
"Argument list too long" on stderr, and the build goes on without those rows. At 10x the links
table had 40 rows (anfs-dev's own: 4,515); at 100x neither links nor item bodies were read. The
FTS5 bodies (`_idx_bodies`) are not affected.

- [ ] Feed the paths in batches (`xargs -0`, or awk reading a file list), for both, and fail the
      build rather than go on when one fails; a spec over more paths than one call takes.
