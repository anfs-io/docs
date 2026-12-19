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
---

# chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces

The person (2026-12-20): reports belong to spaces. Today chorus has three kinds hard-coded (tech
for the person, summary for a product manager, direction for the CEO against DELIVERABLE.md), a
spec per kind in `lib/chorus/report/`, and one daily timer (tech and summary at 18:00), all per
source. Spaces are now the hierarchy, so a space says which reports it wants, in chorus's section
of its `space.yml` (`meta.chorus` or a top-level `chorus:`, anfs-hgiui), for example LGAT's top
space: a weekly report for the CEO, summarising the work of every department below it.

Each report a space defines:
- **audience and prompt**: the narrative's spec, a file in the space (the three kinds today become
  presets a report can name, as policy presets are).
- **schedule**: daily, weekly, or a cron line; the timer is made from the space's reports, not
  fixed.
- **scope**: this space only, or this space and its subspaces (to a depth); the facts read the
  stores below through dsm (a downward read, as `--up` reads upward).
- **where it is written**: the space's docs store (`reports/`), as now.

The checks and the period bookkeeping (no gap, no overlap) stay as they are, per report rather than
per kind.

Questions (the person):
1. A roll-up reads the subspaces' raw facts, or their own reports (the CEO's weekly built from the
   departments' weeklies: cheaper and in their words, but only as good as theirs), or either,
   chosen per report?
2. The three kinds as presets a space can name, or dropped once spaces define their own?
