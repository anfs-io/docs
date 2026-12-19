---
type: item
id: anfs-qen3r
title: "The space page: status with its fix, repo roles, chorus, repo actions, Spaces under Work"
kind: plan
state: ready
unit: ui
after: [anfs-a4jut]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T20:24:55+08:00"}
---

# The space page: status with its fix, repo roles, chorus, repo actions, Spaces under Work

The person's review of a space's page (2026-12-19, lgat/next, screenshot): Note "coordinator
outdated", Policy "outdated", repositories as bare URLs, statuses without actions.

What those two mean today (wsm): `wsm install` records the space's coordinator policy
(`coordinator:` and `anfs:` from space.yml) beside its lease; when space.yml changes after, the
recorded copy differs and wsm ls notes "coordinator outdated". The Policy row is the same check.
The fix is `wsm install <space>`. Neither is the new `policy:` key (anfs-49apq), which makes the
row's name misleading now.

1. Status in plain words, with the fix: one row, e.g. "Coordinator settings changed since install",
   its explanation (what changed: the recorded value against space.yml's), and the action: a
   Reinstall button (`wsm install <space>`, through the toolkit API, confirm first, as the
   other row actions) and the command for the terminal. Drop the duplicate Policy row.
2. Policy as its own section: the space's `policy:` (guard, governs, approvals, notices.demand),
   each with its effective value and where it comes from (this space, a parent, the machine,
   the default), read through wsm's role and policy lookup (anfs-49apq). Clickable to the
   source line of space.yml.
3. Repositories with their roles: each entry's `role:` (docs, register, reference) as a badge;
   the roles this space resolves to from above (docs and register, and which space provides them)
   even when it declares none ("Docs store: lgat's, inherited"); what governs each code repo
   (the nearest docs store).
4. Chorus on the space: when the space has a docs store (its own or inherited): the store id and
   prefix, open items count, notices in force for it, links to Items, Register and Search
   filtered to it. Prefer a plugin hook on the space page (chorus's ui plugin contributes the
   section) so core does not know chorus; decide and record.
5. Repository status with actions: reuse the Repositories page's status and actions
   (lib/anfs/kinds.rb's clone kind: unpushed -> push, dirty, etc., views/row_action.rb with its
   confirms), extracted into a shared component both pages use; never a second implementation.
6. The rail: Spaces moves to the Work section (where the person's work happens); Toolkit keeps
   the toolkit's things.
7. The anfs-ui-page skill: specs, headless Chrome at desktop and phone, light and dark.
