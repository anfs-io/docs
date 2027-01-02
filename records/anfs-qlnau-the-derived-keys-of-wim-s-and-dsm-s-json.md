---
type: item
id: anfs-qlnau
title: "The derived keys of wim's and dsm's --json under the naming standard (blocks, merged, unmerged)"
kind: task
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-gzh5w]
name: khaki
created_at: "2026-12-29T13:26:55+08:00"
generated: {by: claude, at: "2026-12-29T13:26:46+08:00"}
---

# The derived keys of wim's and dsm's --json under the naming standard (blocks, merged, unmerged)

## Spec

acorn (anfs-gzh5w) Merge A renamed the stored keys and the commands' JSON keys that hold a field
(Q13), but left the derived keys of wim's and dsm's `--json` as they were: wim list's `blocks`
(the reverse of `after_ids`), `merged` and `unmerged` (counts of commits), `branches`, `commits`;
dsm show's `updated`, `justifies`, `frozen`. Under the standard a reference list is
`<singular>_ids` (`blocks` → `blocked_ids`?), a count `<noun>_count` (`merged_commits_count`?).
Decide each name with the person, then rename the key, its ui reader and its tests together, in
one merge with the sdk's regeneration (Merge B's pattern). No compatibility keys.
