---
type: item
id: anfs-q196
title: "dsm list: page server-side (--limit/--offset) with git's progress read only for the rows returned"
kind: idea
state: draft
unit_id: toolkit-api
name: beetle
created_at: "2026-12-16T09:05:17+08:00"
generated: {by: claude-code, at: "2026-12-16T09:04:51+08:00"}
---

# dsm list: page server-side (--limit/--offset) with git's progress read only for the rows returned

Found by anfs-i1rk (anfs-ui pages its lists with pagy). `dsm list` has no limit or offset, so
the Items plugin reads the whole list and pages it itself. Adding `--limit/--offset` alone would
save nothing: `chorus list --repo anfs-dev/docs --json` takes 2.25 s for 325 items and 1.95 s with
`--state=ready` (the filter costs nothing; reading every item and git's log is the cost), and the
ui's filter bar needs every item's state, unit, tags and needs for its choices and counts, and the
groups need every item's derived progress (Active).

What would make the first, uncached read of Items faster (cold `/items` 3-5 s, an item page 2 s):

- a cheap list (front matter only, no git) for the bar and the counts, and `progress` read from
  git only for the rows a page shows (`--limit/--offset` after `--sort`, progress for those);
- or progress from one `git log` over all repos per call (if it is per item today), measured
  first: where the 2 s goes (`dsm list --trace`).

The ui side is ready for it: `Anfs::Pager` takes an array; a source that pages itself would need
a count beside its page (Pagy::Offset takes `count:`).
