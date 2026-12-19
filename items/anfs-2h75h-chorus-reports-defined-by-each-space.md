---
type: item
id: anfs-2h75h
title: "chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces"
kind: plan
state: draft
unit: chorus
after: [anfs-hgiui]
created: 2026-12-20
generated: {by: claude-code, at: "2026-12-20T05:21:37+08:00"}
refs: [anfs-dmmqr, anfs-l8leg, anfs-wfuad]
---

# chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces

The person (2026-12-20): reports belong to spaces. Today chorus has three kinds hard-coded (tech
for the person, summary for a product manager, direction for the CEO against DELIVERABLE.md), a
spec per kind in `lib/chorus/report/`, and one daily timer (tech and summary at 18:00), all per
source. Spaces are now the hierarchy, so a space says which reports it wants, in its `space.yml`'s
`reports:` key (anfs-pvkbg), for example LGAT's top
space: a weekly report for the CEO, summarising the work of every department below it.

**Decided:** (the person, 2026-12-20) Each report a space defines, in its `space.yml`'s
`reports:` (anfs-pvkbg), says only:
- **format**: the name of a report format (below).
- **frequency and schedule**: daily or weekly, and when; the timer is made from the space's
  reports, not fixed.
- **subspaces**: whether it looks into the subspaces below (read through dsm, downward), and the
  roll-up, configurable per report: the subspaces' raw facts or their own reports.
- It is written to the space's docs store (`reports/`), as now.

**Report formats are files, not code** (the person, 2026-12-20). A format is a markdown spec with
front matter: `name`, `reader` (one line), `facts` (full, or trimmed to milestones as direction's
are), `checks` (the ones that apply: no internals, no percentages, every name in the facts,
every milestone). chorus ships tech, summary and direction as its defaults
(`~/.local/lib/chorus/report/formats/`, from today's tech.md, summary.md, direction.md; common.md
stays the shared preamble); a person adds or overrides one in `$XDG_DATA_HOME/chorus/reports/`
(`CHORUS_DATA_HOME`; content, not config, and not `~/.local/lib/chorus`, which is the package's
link; same name wins), so a user-layer package can ship formats there as links. Today what is hard-coded by kind moves into the front matter: `REPORT_KINDS`, the
direction-only facts trim and DELIVERABLE.md, the per-kind checks (report.sh 15-17, 25, 332,
397, 575-582). `chorus report formats` lists them, with where each comes from.

**Digests are a report format** (merged from anfs-dmmqr, 2026-12-20): a format whose reader is an
agent, the starting point a new agent reads instead of the history: what was done, decided (with
links to items, session summaries anfs-l8leg, Q&A), dropped, superseded (anfs-wfuad) and open.
Monthly, for the space or one unit (a report's scope may name a unit), written to the store's
`digests/<yyyy-mm>[-<unit>].md`; the ui shows them on the resource hub and a unit's page.

Deferred: a prompt or format file in the space (a `reports.md` saying how every report is written
for its reader, e.g. the CEO's); later.

The checks and the period bookkeeping (no gap, no overlap) stay as they are, per report rather than
per kind.
