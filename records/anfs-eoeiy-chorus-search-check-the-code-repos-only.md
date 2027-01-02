---
type: item
id: anfs-eoeiy
title: "dsm search: check the code repos only when commits are read; a prefix index if needed"
kind: task
state: draft
unit_id: 1y234rcrkc
name: scarecrow
created_at: "2026-12-20T06:52:36+08:00"
generated: {by: claude-code, at: "2026-12-20T06:52:01+08:00"}
---

# dsm search: check the code repos only when commits are read; a prefix index if needed

The two conditional steps of [anfs-k5trr](anfs-k5trr-chorus-search-snippets-for-the-top-rows.md),
left when it was built (`chorus` 0.32.0, stack@814fcc2). After it, a search on anfs-dev is ~220 ms
whatever it finds (the query 10-30 ms of it), so what is left is dsm around the query: ~70 ms to
start and ~100 ms of freshness per store (`bin/bench-search` in `stack/packages/chorus` measured it; dsm's is `bench/`).

- [ ] **Freshness per read**: the 6 code repos' `git for-each-ref` are ~46 ms of every search on
      anfs-dev and only commits need them. Check the repos only when `commit` is among the types
      read (`--type item,doc`, the ui's filters), without the index then reading as current what a
      repo moved (meta's repos_key and each repo's refs are one check today: `_idx_current`).
- [ ] **A `prefix='2 3'` index** only if short prefixes turn out common: at 100x `orient*` was
      139 ms of SQL against 27 for a word; after anfs-k5trr the whole search at 100x is ~365 ms at
      the default limit, a prefix no slower than a word. Measure with `bin/bench-search --scales
      100` before deciding; likely not needed.
