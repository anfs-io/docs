---
type: item
id: anfs-hgiui
title: "Split chorus: the records into core (items, stores, index, Q&A, register), the workflow stays chorus"
kind: plan
state: draft
unit: chorus
after: [anfs-kkeka]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T17:22:39+08:00"}
---

# Split chorus: the records into core (items, stores, index, Q&A, register), the workflow stays chorus

The person (2026-12-19), after org steps 1-5: chorus does two jobs. The records (items, stores and
their ids, the index, Q&A sidecars, references, the register and notices) are first-class and
other tools need them (the ui, anfsd, anfs report, wsm): they move to core. The workflow (gating
edits on governed repos, harness hooks, briefs, the chorus skill) is an opinionated layer someone
may not want: it stays chorus in stack, on top of core's records.

Plan when taken up: the boundary drawn by what other tools read vs what only governance does; a
core library and read API (CLI `--json` and the toolkit API's reads) for the records; chorus
calling it; the ui's chorus plugin reading core's records; FORMAT.md split the same way; a
compatibility window for `chorus list/show` (they keep working, as the workflow's views).
