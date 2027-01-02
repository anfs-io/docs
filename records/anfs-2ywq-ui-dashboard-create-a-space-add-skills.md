---
type: item
id: anfs-2ywq
title: "ui dashboard: create a space, add skills, see the agents working"
kind: plan
state: draft
unit_id: cwhv6gnfe2
name: hobby
created_at: "2026-12-17T10:27:08+08:00"
generated: {by: claude-code, at: "2026-12-17T10:26:13+08:00"}
---

# ui dashboard: create a space, add skills, see the agents working

The person, 2026-12-17, two lines of one dump: "UI Dashboard has create space, add skills wizard"
and "dashboard should also show agents working, etc".

One plan rather than three ideas: the three are the same dashboard's next pages, create-space and
add-skills share one mechanism (a command rendered as a form, setup's plan 05, which onboarding's
wizard [anfs-5993](anfs-5993-onboarding-as-a-wizard-in-the-ui-anfs.md) needs too), and agents
working belongs on the Spaces and Home pages those forms land on. Split a task out to its own item
if it grows.

## Spec

What the ui (core `containers/ui`) does today: Spaces lists spaces, installs and removes them, and
syncs skills; its Coordinator column shows each space's lease holder (`wsm lease list`, `lease.*`
events). It cannot create a space or add a skill (no forms), and shows no agent at work beyond the
coordinator's lease.

- When the person chooses New space, the ui shall ask for what `wsm new` needs (the source, the
  name) as a form made from the command's declarations, and run it as a job.
- When the person adds skills, the ui shall offer the skills there are (a source's `skills/`,
  npx's, psm's record) to pick from, for the user (`psm install`) or a space (`wsm skill`,
  `space.yml`'s `skills:`), and run the commands as jobs.
- The ui shall show the agents working: per space, the session holding its lease, its harness,
  what it is on (the item, from the branch or the lease), since when, and what waits on the person
  (the inbox); Home says how many are at work.

## Tasks

- [ ] T001 Forms: `<tool> __describe <command> --json` and the ui's form from it (setup plan 05; shared with [anfs-5993](anfs-5993-onboarding-as-a-wizard-in-the-ui-anfs.md))
- [ ] T002 New space on Spaces: `wsm new` as a form
- [ ] T003 [P] Add skills: a picker over the skills there are, user or space scope (its search over skills.sh's registry: [anfs-rrmp](anfs-rrmp-skills-search-in-the-ui-skills-sh-s.md))
- [ ] T004 [P] Agents working: a view over leases, sessions and the inbox, on Spaces and Home
- [ ] T005 Edit a space as a space: `space.yml` as fields, not raw text ([anfs-18cb](anfs-18cb-forms-for-the-person-s-config-files.md), its own plan; this page renders it)

## Depends on

- the coordinator and its leases: [anfs-604g](anfs-604g-coordinator.md); the inbox: [anfs-yaem](anfs-yaem-inbox.md)
- skills: [anfs-w4gw](anfs-w4gw-skills-and-links.md), [anfs-6jk9](anfs-6jk9-skills.md) (done)
- agents on other hosts: [anfs-n9lr](anfs-n9lr-tailnet-ui.md) (herdr's sessions, [anfs-koe9](anfs-koe9-herdr-laptop.md))
- the ui's next operational views: [anfs-zj4i](anfs-zj4i-reports-and-hosts-in-the-ui-the-first.md)

## Open questions

1. "Agents working, etc": the coordinator's lease only, or every session (herdr's, a job's
   subagents), and across hosts now or after anfs-n9lr?
2. Is the skills wizard psm's (the user's) or wsm's (a space's), or both with a scope choice?

## Log

### 2026-12-17

**Decided:** one source, two renderings (the person: "the wizard mirrors the onboarding and gets its text from package.yml and all that. A wizard in the UI is the same experience, text-wise and field-wise, as on the terminal."). The terminal's prompts (`-i`) and the ui's forms render the same declared fields, their labels, help, defaults, choices and validation, from the package's or tool's declaration (`package.yml`, the command's `cli_*` declarations through `__describe`); the ui has no text of its own for a field, and a wording fixed once is fixed in both. records/4s0uotm6r0-setup.md's "the dashboard's forms are a command's declarations" made a rule for every form, onboarding's included.

T005 added for the person's "We should be able to edit, e.g., a space.yml as a space: fields instead of raw text": a plan of its own, [anfs-18cb](anfs-18cb-forms-for-the-person-s-config-files.md) (its schema and the comment-keeping writer are wsm's work, not the ui's; this plan renders the form). T003's search is [anfs-rrmp](anfs-rrmp-skills-search-in-the-ui-skills-sh-s.md).
