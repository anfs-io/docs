---
type: item
id: anfs-qen3r
title: "The space page: status with its fix, repo roles, chorus, repo actions, Spaces under Work"
kind: plan
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-a4jut]
created_at: "2026-12-19T20:25:05+08:00"
closed_at: "2026-12-19T20:55:48+08:00"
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

## Built

- **core/wsm 0.22.0** (core@218a2f2): `wsm show` adds `policy` (each key of `policy:` as it
  resolves: `value`, `from` own / the ancestor / default, the `space` and `line` it is written at,
  a `note` for a value not read or read from the moved top-level `approvals:`) and `recorded` (the
  coordinator policy `wsm install` recorded beside what space.yml asks now: what "coordinator
  outdated" compares). roles.bats covers both; core AGENTS.md's keys table and the README.
- **core/ui 0.33.0, 0.33.1** (core@218a2f2, core@5240a92): the space page (now
  `views/space_page.rb`):
  1. **Status** (`Views::SpaceStatus`): a row per part of the note in plain words ("Coordinator
     settings changed since install", "2 link(s) or copies missing"), its meaning, what changed
     (recorded at install against space.yml now), the command for a terminal, and **Reinstall** on
     the first row `wsm install` puts right: the spaces kind's new `fix` (`wsm install -y <space>`
     as a job, confirmed; `App#offered?` runs a row's action or its fix, nothing else). The
     duplicate Policy row is gone.
  2. **Policy** (`Views::SpacePolicy`): each key, its value, and where it is from, linked to its
     line of space.yml as written (each line an anchor) or the ancestor's page at the line.
  3. **Repositories**: the docs store and register the space resolves to ("inherited from lgat",
     "none, here or above"), each repository's role as a badge, what governs it, its URL a link to
     its web page.
  5. Each repository's status and action are the Repositories page's: `Views::RowAction.for`, the
     one place a row's action is decided (the panels, Skills, Spaces, the show pages, here); an
     action here answers with a refresh of the page, which follows `spaces` and `repos`.
  6. **Spaces is first in the rail's Work** (and a space's page is Work's on a phone).
  - The plugin hook: `space_section(label) { |space| component }` (`Anfs::PluginSections`);
    `plugin_app`'s FakeAPI answers the ui's own reads too, so a plugin's spec renders it.
- **stack/chorus 0.30.0** (stack@9890c78), point 4: the plugin's section on a space's page: the
  docs store (prefix, id, this space's or inherited), the guard in effect (the store's space's
  `policy.guard` or this machine's `CHORUS_LEVEL`), open items and how many wait on you, the notices
  in force for the space, links to Items, Register and Search on the store; none without a docs store.

## Decisions

- **Chorus through a plugin hook** (point 4): `space_section` in core, the section in chorus's ui
  plugin. Core knows only that a plugin may add a section to a space's page.
- **Guard's "from"** is the space whose docs store governs this one (chorus reads that space's
  `policy.guard`), not the nearest ancestor that sets one; a guard a space writes that is not read
  says so. The machine's `CHORUS_LEVEL` is chorus's, so the chorus section shows the guard in effect
  and where it comes from; wsm's Policy shows the space.yml side.
- **No Push on a space's repository.** Point 5 names "unpushed -> push", but the Repositories kind
  deliberately offers no push (kinds.rb: "the ui pushes a source, not a space's repository"; its
  help says `wsm repo push` in a terminal). The space page reuses that kind, so it has none either.
  Adding it is one line in kinds.rb if wanted (question 1).
- **Reinstall is the kind's `fix`**, a second offered command beside the row's action, not a change
  to the action: an installed partial space keeps Remove in the list and the header.
- **A policy line's link is the browser's** (`data-turbo="false"`): a Turbo visit neither marks the
  line `:target` nor opens the space.yml it is in.

Questions for the person:

1. Should a space's repository that is unpushed offer Push (`wsm repo push -y <repo>`, confirmed),
   on the Repositories page and the space page, as Sources does?
2. lgat/next has no docs store here or above (its `docs` repository is `role: code`), so it has no
   chorus section and its guard is not shown. Is lgat's docs store meant to be lgat-io/docs?

## Log

### 2026-12-19

- state: ready → done (claude-code)
Built and merged as above; installed (ppm: core/wsm 0.22.0, stack/chorus 0.30.0), `pcm down ui &&
pcm up ui` (ui 0.33.1). Tests: core/ui rspec 345 (0 failures) and rubocop clean; the chorus plugin's
specs 110 (bin/plugin-spec, rubocop clean); wsm's roles, coordinator, install, ids, validate and
manage bats in a temp HOME. Reinstall was not run against the real spaces: the specs post it and
check the job's argv (`wsm install -y lgat/next`). Headless Chrome (live ui, 1440x900 and 390x844,
light and dark, every non-GET request aborted): /spaces/lgat/next (Status with Reinstall; clicking
it shows the confirm "Reinstall lgat/next?", dismissed; lgat/next still partial after),
/spaces/anfs-dev (the chorus section; a policy link opens space.yml at line 48, marked), /repos
(18 rows), /spaces (Work: Spaces, Items, ...); 200, no console errors, no horizontal overflow. Found:
anfs-hwzjc (wsm show anfs-dev takes 3 s), anfs-z2xsg (host paths not shown as ~ in the container).

The person (2026-12-19): 1. yes, filed as anfs-8o1zw. 2. lgat-io/docs will be LGAT's docs store; he will prepare it first (part of the LGAT import).
