---
type: item
id: anfs-k3ehi
title: "The coordinator fixes bug reports: its tools, its instructions, the bug-fix skill's brief"
kind: task
state: draft
unit: agents
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:36:24+08:00"}
---

# The coordinator fixes bug reports: its tools, its instructions, the bug-fix skill's brief

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s
recommendations 3 and 4 (§3 "What the coordinator needs to do the report flow itself"), and the
migration's step 11.2, following the person's Decided of 2026-12-24 (recommendation 4 revised).

What: the coordinator does the report flow itself. Woken by anfsd with `report.created`, it
dispatches a subagent with the `bug-fix` skill's brief, records the work with dsm, and lands it
with the tools. `anfs/coordinator`'s definition gets §3's tools and the instructions for a report;
its wake is unchanged.

- The skill is `bug-fix`, portable, named for what it does (no "anfs"): reproduce minimally in a
  temp HOME, fix with a test, run the suite, commit on the job's branch, the four verdicts. It
  ships in the extensions catalog (anfs-io/stack, layer agents-extensions) beside the other
  workflow skills (the audits), installed into a space by `space.yml`'s `skills:`. An
  organisation's specifics (its suites, its docs) stay in its own AGENTS.md, which the skill
  points to. Its text is taken from `prompts/report-created.md`.
- When it lands, the research's prompt file (`spaces/prompts/report-created.md`, `prompt_file:`)
  and anfsd's footer (`supervise.Footer`) go.
- The person's proof: one real report end to end in their session at the space's root, with
  today's tools (`agm work`, `anfs inbox ask merge --job`, `anfs bug close`).

Why: anfsd is the bus (the first Decided): the bug-fix flow is legacy from its first build, and
the work belongs to the coordinator and the tools.
