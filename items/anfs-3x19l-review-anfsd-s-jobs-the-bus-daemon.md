---
type: item
id: anfs-3x19l
title: "Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet"
kind: task
state: draft
unit: agents
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T01:12:36+08:00"}
---

# Review anfsd's jobs: the bus daemon against the work it took on before agm, dsm, rsm and fleet

The person, 2026-12-24: anfsd is the service daemon, not a tool. It reads a prompt file from a
space (`prompts/report-created.md`, a dispatch rule's `prompt_file:`) to start an agent that fixes
a bug report, then lands the fix (merge, install). That a bus daemon, a traffic cop, deals with a
bug fix looks like it came from anfsd's first build (agents/02b); since then much was delegated
(chorus's jobs to dsm, agm, rsm; fleet; nodes). Review it: what anfsd does today, what of it is a
daemon's job, what belongs to a tool now, and what content it reads from spaces.
