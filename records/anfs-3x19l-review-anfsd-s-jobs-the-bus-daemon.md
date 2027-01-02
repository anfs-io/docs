---
type: item
id: anfs-3x19l
title: "Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet"
kind: task
state: draft
unit_id: 4oxn1ouk65
name: starfish
created_at: "2026-12-24T01:12:36+08:00"
generated: {by: claude-code, at: "2026-12-24T01:12:36+08:00"}
---

# Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet

The person, 2026-12-24: anfsd is the service daemon, not a tool. It reads a prompt file from a
space (`prompts/report-created.md`, a dispatch rule's `prompt_file:`) to start an agent that fixes
a bug report, then lands the fix (merge, install). That a bus daemon, a traffic cop, deals with a
bug fix looks like it came from anfsd's first build (agents/02b); since then much was delegated
(`chorus`'s jobs to dsm, agm, rsm; fleet; nodes). Review it: what anfsd does today, what of it is a
daemon's job, what belongs to a tool now, and what content it reads from spaces.

**Decided:** (the person, 2026-12-24) anfsd is the bus, like the IP layer of a network stack: its
job is moving things around and coordinating delivery (the stream, the subscriptions, waking who
an event is for), never the work itself. The bug-fix flow (a prompt, a run, a verdict, landing) is
legacy from the first kitchen-sink build. Who fixes a bug report: the coordinator agent, woken by
anfsd with the event; from its context (its AGENTS.md, its skills, the tools at its disposal) it
dispatches a subagent to fix it, records the work with dsm (the store), and rsm reports on it
later: the way the coordinator works on tasks in a session today, with the tools themselves.

The review, with its recommendations: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md).

**Decided:** (the person, 2026-12-24) yes to the research's recommendations 1-12 and both
questions' defaults (wakes stay on `wsm wait` now, the bus later with anfs-xfuc; the coordinator's
subagent works with the coordinator's permissions, fenced headless work through agm filed as an
idea), the migration in its order (step 11.1 done: the fix rules and `post_merge` off, anfs/anfs
425cb94, 9d771a8), and messages as the direction for reports: addressed messages between spaces'
coordinators, routed by package to its organisation, a bug one type; a diagnostics command stays;
`agm interaction` folds in; designed in its own item after this one's steps.

**Decided:** (the person, 2026-12-24) recommendation 4 revised: the skill is `bug-fix`, portable,
named for what it does (no "anfs"): reproduce minimally in a temp HOME, fix with a test, the suite,
commit on the job's branch, the four verdicts; an organisation's specifics (its suites, its docs)
stay in its own AGENTS.md, which the skill points to. It ships in the extensions catalog (layer
agents-extensions) beside the other workflow skills (the audits), installed into a space by
`space.yml`'s `skills:`. Skills cascade down as a setting (a child space inherits its parent's, up to
the root space); how skills are best placed in child spaces is a review of its own (e.g. `bug-fix`
belongs in LGAT's technical child space, not its root space).

## Log

- Follow-ups filed in the migration's order (claude-code, 2026-12-24): anfs-k3ehi (the coordinator and bug-fix, the person's proof), anfs-591ku, anfs-cmkek, anfs-iwpr3, anfs-zf3vi, anfs-6o1zb (the tools), anfs-9h15d (the handler contract), anfs-d3bd6 (the post-merge suite), anfs-tu6kr (messages between spaces), anfs-0y7yr (anfsd without event runs), anfs-fz216 (the anfs space's space.yml), anfs-rbutu (fenced work, idea); skills: anfs-49rxo (the cascade), anfs-0ty9d (where skills belong); recommendation 12's lines on anfs-ip65w and anfs-x11ls
