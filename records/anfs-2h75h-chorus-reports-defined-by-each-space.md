---
type: item
id: anfs-2h75h
title: "chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces"
kind: plan
state: dropped
unit_id: mwuwe6que9
blocked_by_ids: [anfs-hgiui]
created_at: "2026-12-20T05:22:02+08:00"
closed_at: "2026-12-24T02:43:10+08:00"
generated: {by: claude-code, at: "2026-12-20T05:21:37+08:00"}
refs: [anfs-dmmqr, anfs-l8leg, anfs-wfuad]
---

# chorus reports defined by each space: audience, schedule, prompt, and reach into its subspaces

**Folded into anfs-esvxe** (rsm, 2026-12-21): the plan for reports now; what is decided here stands.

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

## One process under every report: claim, evidence, reconcile

Added (the person, 2026-12-20). A release's notes and a department's weekly report to the CEO are
the same job: "what changed since the last one", for an audience, from a space whose work is in
its repos. So every report runs the one process, from the last report's time (or a release tag)
to now:

1. **Claim.** What the docs store says happened: the items done, decisions made, items dropped or
   deferred in the window.
2. **Evidence.** What the repos say happened: the commits in the window, grouped by their
   `Dsm-Item:` trailer. For anfs that is code; for a marketing space it is its campaign files,
   published pages and so on. What shipped is the truth.
3. **Reconcile.** Check each claim against its evidence: done and shown, nothing more and nothing
   less. Then check the docs against the evidence. Every difference is a finding with one fix:
   - shipped but undocumented, or documented wrongly: update the docs;
   - claimed done with no evidence: reopen the item, or correct the claim;
   - evidence with no item (a commit with no trailer): attach it or file the item;
   - documented but not built (the docs hold an intent): file an item to build it, or cut it from
     the docs. This is where the trip goes back to the code. The process files the item; it
     never edits the code itself.
4. **Write.** The report itself, written for its audience from the reconciled facts: release notes
   for users, a weekly summary for the CEO. A parent space's rollup reads its subspaces' reconciled
   reports rather than repeating the process.

The format files (above) differ only in step 4, and in which repos and docs step 2 and step 3
read. The release format is anfs-lje1i's step 7.

Open, not decided:

**Decided:** (the person, 2026-12-20)

- Whether a report waits until every finding is fixed or goes out listing them is a setting of its
  format or its space, not code (core AGENTS.md, "Policy is configuration, not code").
- A report's window starts where the last one ended. The last report records its end (the time,
  and each repo's commit it read up to), and the next report starts from there.

- Step 3 finds the docs pages for a change by itself (searching the docs for the command, flag or
  path); there is no map yet. This is a trial: the person's intuition is that it should be
  structured. Each report records the pages it checked, and a docs gap found later that an
  earlier report missed is counted as a miss. If misses keep happening, add a structured map
  (anfs-xhvlj suggests pages naming the paths they cover).
- A report is Markdown with YAML front matter: the front matter is for agents, the body for
  people. A parent's rollup, the next report and any agent read the front matter, not the prose.
  The front matter also records where the window ended, for the next report to start from.

A sketch of the front matter (the fields are proposed, not decided):

```yaml
type: report
format: release            # or weekly-ceo, ...
space: anfs-dev
audience: users
window:
  from: {at: "2026-12-20T09:00:00+08:00", commits: {core: 41965bb, runtime: dd45a96}}
  to:   {at: "2026-12-27T09:00:00+08:00", commits: {core: ..., runtime: ...}}
items: {planned: [...], shipped: [...], slipped: [...], dropped: [...]}
findings: {open: 2, fixed: 5}     # step 3's differences
docs_checked: [...]               # the pages step 3 read
subspaces: [marketing, finance]   # the reports a rollup read
```
Still open: the front matter's fields (the sketch above).

## Scores: counted, then judged

Added (the person, 2026-12-20). Each report scores the accuracy of what was written in its window
against what happened, and the scores tracked over time show where attention is needed (by space
and by unit).

**Counted, in the front matter, computed, never estimated by the agent:**

1. Claim accuracy: items done whose commits back them, over items done.
2. Docs accuracy: pages the window's changes touched that were already correct, over those pages.
3. Coverage: commits carrying `Dsm-Item:`, over all commits.
4. Misses: gaps a later report found that this one should have caught (the checking agent's own
   score, and the measure of the docs-map trial above).

They are read together, never one alone (each can be gamed alone: fewer claims, loose trailers),
and a finding is weighted by severity, blocking or minor.

**Judged, by a judge model.** What counting cannot measure is scored by a separate model with a
fixed rubric: is the report clear for its audience, does it say what matters, are the findings
right, is a doc correct where no command can test it. The judge never wrote what it scores. Its
scores sit beside the counts in the front matter, tagged with the judge and rubric version, so a
change of judge does not read as a trend. How to judge well (rubrics, calibration against the
person's own grades, one judge or several) is anfs-xhvlj's sibling evaluation, filed for it.

Open, not decided:

1. The judge's scale and rubric per report format.
2. Which model judges, and whether the judge is a core contract with a stack adapter per model
   provider (per the layering rule, core names no model or harness).

## Log

### 2026-12-24

- state: draft → dropped (claude-code): obsolete: folded into anfs-esvxe (rsm's reports, unit report), where its decisions stand (anfs-ov2uo)
