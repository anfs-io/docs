---
type: document
id: anfs-qwydf
title: Summary
created_at: "2026-12-15T15:04:52+08:00"
kind: report
---

# Summary

**Period: 15 Dec 2026, 13:05 → 15 Dec 2026, 15:02 (+08)**

## Highlights

- **A fresh install is now lighter and no longer ends half-finished.** The basic install is just the toolkit and runs nothing in the background. The messaging service, the dashboard and the agent coordination layer became an optional add-on for people who want to scale up, for example to more than one machine or to agents working for them. This removes the cause of the incomplete fresh installs seen earlier: the dashboard needed a file that only the messaging service creates.
- **Starting the dashboard now installs what it needs.** If the messaging service the dashboard relies on is missing, it is installed first. If that service is broken, the dashboard says so plainly and shows how to fix it, instead of failing in confusing ways.
- **Installs and test runs can use code already on the machine.** The installer can take local copies of the project's code instead of downloading them, and it leaves those copies untouched afterwards. The automated install tests now work this way, which prepares the planned testing on clean machines.
- **It is easier to see which copies of the project's code are out of date.** A new overview shows, for each copy, whether it is behind, ahead or has unsaved changes, and when it was last checked. A detailed view covers a single copy. This came from an AI agent that had to write its own commands to get this answer. Agents are now told to use the toolkit's own tools first and to log any gap.
- **The goal for version 1.0 is agreed.** It has a one-sentence description and eight milestones, each with criteria that can be checked. Two tools were moved to the release after 1.0.
- **The AI assistant in the code editor works again on macOS.** Its downloaded parts only worked on Macs set up in one particular way; they are now built on each machine.
- **Automatic progress reports have a plan.** Sample reports were written by hand to define what the reports should look like, and a plan to produce them automatically was drafted. A known failing test was also fixed.

## Decisions

- **The install has two parts:** a basic install that runs nothing in the background, and an optional add-on for scaling up.
- **The dashboard requires the messaging service and brings it along.** Earlier the same day, the dashboard was allowed to run without the messaging service. The owner reversed that, because a missing piece that goes unnoticed hides a broken setup.
- **Automatic reports belong to the team's workflow, not the agent layer.** They need no background service and work from the project's documents and history.
- **The scope of version 1.0 is fixed** as agreed with the owner.

## Risks and blockers

- **The two-part install still has loose ends:**
  - Agent dispatch, the inbox and approvals still ship with the messaging service. Moving them to the agent layer is planned work.
  - On Linux, the dashboard cannot reach the messaging service, and notifications do not work.
  - Some ways of starting the dashboard on its own do not yet install what it needs.
  - One test of the background service was already failing before this work.
- **Waiting on the owner:**
  - A decision on a workspace-related change found today.
  - Whether to fix 254 problems found across 257 project documents, or relax the rules that flag them.
  - Building an up-to-date macOS test machine by hand.
  - Seven open questions on remote access, for when that work resumes.
  - A few items marked out of scope.
- **One of the project's code sources was not found on this machine**, so any work on it is not in this report.

## Next

Close the remaining gaps in the two-part install, then build the automatic reports from today's draft plan.
