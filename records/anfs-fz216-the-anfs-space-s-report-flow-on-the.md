---
type: item
id: anfs-fz216
title: "The anfs space's report flow on the coordinator: fix rules, maintainer, prompts/, post_merge removed"
kind: task
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-0y7yr]
name: zipper
created_at: "2026-12-24T02:38:12+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:35+08:00"}
---

# The anfs space's report flow on the coordinator: fix rules, maintainer, prompts/, post_merge removed

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 9 (§3 "What happens in space.yml") and the migration,
following the person's Decided of 2026-12-24 (step 11.1 done: the fix rules and `post_merge`
off, anfs/anfs 425cb94, 9d771a8).

What: the anfs space's space.yml after event runs, written by `wsm migrate` (the person's
command): the `maintainer` role, `fix-core-report` and `fix-stack-report`, `spaces/prompts/`
and `post_merge:` removed; `coordinator:` becomes an `agents:` entry
(`coordinator: {agent: anfs/coordinator}`). `post_merge:` returns only as the developer package's
handler's key (anfs-d3bd6), if the space wants the suite after a merge.

Why: the keys' reader is gone once anfsd has no event runs (anfs-0y7yr).
