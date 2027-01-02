---
type: document
kind: deliverable
title: "ANFS 1.0: the deliverable"
---

# ANFS 1.0: the deliverable

**Status: agreed with the person (2026-12-15).** What "done" means for ANFS, in
milestones with checkable criteria, so a direction report (the workflow package's report, `records/anfs-8xxb-report.md`) can say
how far along we are. Drawn from README.md, ROADMAP.md, AGENT-NATIVE*.md and the decisions of
2026-12-15. Status as of 2026-12-15.

## What ANFS 1.0 delivers

**A person, or an organization, makes any Mac or Linux machine theirs from git repositories they
control, in one command; and the AI agents working on it have the same footing as the people: one
consistent toolkit to use, an identity, a record of what they did, and a way of working they
follow, across every harness and every machine.**

The organizations and products built on it (Roteoh, RWS, LGAT, cnfs) consume it as sources and
spaces of their own.

## Milestones

| # | Milestone | Done when (checkable) | Status |
|---|---|---|---|
| M1 | **One toolkit contract** | every core and stack tool passes `anfs tool validate`; one CLI grammar, `--json` for lists, details and actions, the same exit codes and help; a new tool generated to the standard | **Nearly done.** cli/03-09 built; core's tests green; stragglers in BACKLOG (cnfs and other sources outside the survey) |
| M2 | **A machine from your repos** | packages, dotfiles, stacks and sources with layering; `install.sh` on a fresh Mac and Linux machine ends `complete`, with `--repo` and `--sources` | **Built; clean in a container, not yet on VMs.** setup/07 done; the base (`core/system`) no longer starts the dashboard (the person, 2026-12-15), so the "partial" fresh install's cause is gone: a fresh Debian install ends `complete`, core/system `installed` (2026-12-15, a throwaway container); the VM round trips not yet run |
| M3 | **A newcomer's onboarding** | someone with no repos and one password manager (1Password or Bitwarden) answers a guided flow and gets a working machine, tested on a clean VM | **Prototype.** The flow and both backends built; apply step, wording and the VM test open (setup/06) |
| M4 | **Containers and machines, locally** | pcm and pmm: project files (`compose.yml`, `pmm.yml`) anywhere, build, run, bind services, push images to a registry; cloud-init; `ppm vm` retired | **Mostly built.** machines/06-08 done; 09 (cloud-init) and 10 (retire `ppm vm`) need the VM phase; push (05) decided, not built |
| M5 | **Secrets** | vsm over fnox with two backends, unlock-once sessions, no secret on disk in plain text; slimmed by the wheel audit | **Built.** vsm/05 done; the person's live test and the audit (secrets/04) open |
| M6 | **Agents' foundation** | every tool's events on a durable log and the bus; a published event spec; identity per space | **Done** (agents/01-06, events v1.2.0) |
| M7 | **The agent layer (agm)** | the `bus` stack scales a machine up (the bus, anfsd, agm; the `ui` stack the dashboard) and the base runs without it; every session in every harness visible on the bus; a scope's workflow enforced by the gate; dispatch, inbox and approvals opt-in through anfsd and agm; jobs (agm work), status that cannot drift (dsm), reports (rsm) | **Built in part**: agm's guard, skips and lifecycle hooks (anfs-1msga, anfs-1cmao), dsm's records (anfs-hgiui), rsm's reports; the base and the `bus` stack split built 2026-12-15 |
| M8 | **Several machines and remote** | machines on one tailnet; agents seen and driven from a phone (herdr); one bus across machines; pushing without prompts; the rule against diverged checkouts | **Started.** Tailscale proven by hand (the demo); tsm, herdr mobile and push credentials open |

**ANFS 1.1** (the person, 2026-12-15): cim and ctm, the cloud and its tenants (RWS builds on
them); `records/kwby7lxkjb-cim-eval.md`, ROADMAP step 8.

**Later, not planned**: deploy, metal, orchestrators (Firstmate, beads), other work sources
(GitHub issues, Jira).

## How the direction report uses this

Per milestone: its status in words (done / built, not proven / prototype / designed / not
started), what moved it since the last report, and what blocks it. No percentages: a milestone is
measured by its criteria. Direction changes (a milestone added, dropped or reordered) are called
out. The report reads its facts from the units and plans each milestone names, and this file is
updated when the person changes the deliverable.

## Agreed (the person, 2026-12-15)

1. The one-sentence deliverable: yes.
2. The milestones M1-M8 as they are, M8 in 1.0.
3. cim and ctm: ANFS 1.1.
