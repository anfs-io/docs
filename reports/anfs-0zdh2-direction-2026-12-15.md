---
type: document
id: anfs-0zdh2
title: Direction
created_at: "2026-12-15T16:34:12+08:00"
kind: report
---

# Direction

**Period: 8 Dec 2026, 00:00 → 15 Dec 2026, 16:32 (+08)**

## Where we are

ANFS 1.0 lets a person or organization make any Mac or Linux machine theirs from repositories they control, in one command, with AI agents on the same footing as people. The deliverable and its eight milestones were written down and agreed with the person on 2026-12-15. One milestone is done. Most of the rest are built or nearly built, and are waiting on tests on fresh virtual machines. The agent layer and multi-machine work are still early.

## Milestones

- **M1 One toolkit contract**: nearly done. This period finished help and colour, a generator for new tools built to the standard, detail views, and machine-readable output for actions with the tool kit brought up to date. The person confirmed the last of these on 2026-12-14. Steady work went in all week. What remains is stragglers in tools outside the survey.
- **M2 A machine from your repos**: built, not proven. Installing from a person's own sources is done. The base no longer starts the dashboard, which removes the cause of the earlier "partial" install. A fresh Linux install in a throwaway container now ends complete (2026-12-15). A small amount of work went in. Blocked on the round trips on fresh Mac and Linux virtual machines, which have not been run.
- **M3 A newcomer's onboarding**: prototype. The guided flow was redesigned and its prototype built on 2026-12-14, with both password managers supported. A moderate amount of work went in. Still open: the step that applies the answers, the wording, and the test on a clean virtual machine.
- **M4 Containers and machines, locally**: mostly built. Three parts were finished this period: finding project files anywhere, the machine file, and the machine commands. The person decided the remaining parts on 2026-12-15. Image push is decided but not built. Cloud-init and retiring the old virtual-machine command are decided but not started, because they need the virtual-machine phase. Some earlier machine-file work is still on a branch that has not been merged. This milestone took a large share of the week's work.
- **M5 Secrets**: built, not proven. Support for the second password manager was finished on 2026-12-15. The earlier secrets pieces (built 2026-12-12) are merged. This milestone took the most work of any this week. Still open:
  - The person's live test of login and unlock. It has already shown that the second password manager needs a newer version of the underlying secrets tool.
  - The simplification audit, which is to be considered only after the second password manager, private networking and phone access are built and in use.
- **M6 Agents' foundation**: done. No change.
- **M7 The agent layer**: designed. The first two parts were already built. On 2026-12-15 the person revised the design and the split was built: a plain base, with the agent layer as an opt-in way to scale a machine up. The workflow is now a separate package, and its first piece, the progress reports, was built on 2026-12-15. A good deal of design and build work went in. The rest is placed at the end of the roadmap and is to be built on the virtual machines.
- **M8 Several machines and remote**: started. Private networking has been proven by hand. Its rewrite was drafted, reviewed and deferred until after the second password manager, phone access, the command-line work and onboarding. Some work on reaching agents from a phone happened outside this milestone's named units. Phone access, one shared message bus across machines and prompt-free pushing are all still open.

## Direction changes

- The deliverable itself was written and agreed this period (2026-12-15): the one-sentence goal, milestones M1 to M8 as listed, and M8 kept inside ANFS 1.0.
- The cloud and its tenants moved to ANFS 1.1. RWS builds on them.
- Placed "later, not planned": deploy, bare metal, orchestrators, and other sources of work such as issue trackers.
- The base no longer includes the agent layer. Scaling a machine up to the agent layer is opt-in, and the workflow is its own package.
- The rest of the agent layer moved to the end of the roadmap.

## Needs a decision

- The name of the one command that brings a machine up to its sources, and whether updating sources runs it automatically.
- Installing the daily report timer, and upgrading the agent layer on the live machine. Agents do not do either on the live machine.
- Giving the person's own and RWS's workspaces their identities, by hand.
- Preparing the macOS 27 base image by hand. This must happen before the cloud-init work can start.
- Running the live login and unlock test with the second password manager, which needs the newer version of the secrets tool.
- Whether to fix the project documents' many metadata findings or loosen the rules that flag them.
- Passing the workspace identity through to the skills installer.
- The out-of-scope items waiting on the person: the tenant layer and the output contracts for different kinds of work, among others.
- A naming clash between the container format's "profiles" and the machine tool's "profile".
- Whether packages should carry their own skills, and how install records should be kept.
- Removing the layers left installed after the secrets work.
- The open questions on phone access over the private network, for when that work resumes.
