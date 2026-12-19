---
type: item
id: anfs-wfuad
title: "supersedes: items and docs say what they replace, lint holds both ends, the ui links them"
kind: plan
state: ready
unit: chorus
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T12:42:50+08:00"}
---

# supersedes: items and docs say what they replace, lint holds both ends, the ui links them

An agent reading a 2027 decision and its 2029 reversal must know which stands. Today nothing
links them.

1. Item front matter `supersedes: [ids]`; `superseded_by` is derived (not hand-written) so the
   two ends never disagree. A superseded item reads as such in `chorus show` and `chorus list`
   (a marker, and filtered out by default with `--all` to show them).
2. Docs pages (core/docs, anfs-dev docs) take the same `supersedes:` in their front matter.
3. chorus lint: an unknown id, a cycle, a superseded item still `ready`.
4. The ui: the show page names both ends as links; lists have a facet for it.
5. The chorus skill says when to use it (a decision replaced, not a fix to the same item).
