---
type: item
id: anfs-yn1ip
title: "anfs src new: source templates and a wizard that sets up a whole organisation (spaces, repos)"
kind: plan
state: draft
unit_id: 5lzols7sd3
blocked_by_ids: [anfs-hgiui]
name: homestead
created_at: "2026-12-20T09:00:50+08:00"
generated: {by: claude-code, at: "2026-12-20T09:00:43+08:00"}
refs: [anfs-hgiui, anfs-pvkbg, anfs-2h75h, anfs-kkeka, anfs-ici0c, anfs-zpilh, anfs-zzmqe]
---

# anfs src new: source templates and a wizard that sets up a whole organisation (spaces, repos)

The person (2026-12-20): set up a whole new organisation (a small business with CEO, CFO, CMO,
...) from one wizard: a new source (e.g. `lgat-anfs`) holding its spaces, each with its
repositories, stores and skills, hydrated onto the machine. A CLI wizard first (`anfs src new`,
and a step in `anfs onboard`), a ui wizard later. Automate as much as possible. Planned to start
2026-12-21, after anfs-hgiui.

## A template

A source with blanks:
- `template.yml`: the questions (organisation name, item prefix, GitHub owner, which departments)
  and their defaults.
- A skeleton source: `spaces/<org>/space.yml` and `spaces/<org>/<dept>/space.yml` per
  department, each with `repositories`, `stores` (a document store each; the register at the top),
  `skills`, `guard` and `reports` (the CEO's weekly roll-up at the top, dailies in the
  departments: anfs-2h75h's formats); plus the `stacks/` and `packages/` the organisation needs.

## The wizard (`anfs src new --template <name>`)

1. Ask the questions; write the new source.
2. Create the repositories (the source's, each docs repo): **automated with `gh` when it is
   installed and signed in** (the person, 2026-12-20: automate as much as possible); otherwise
   list them for the person to create, and continue when they exist.
3. `anfs src add`, then `anfs src install`, reusing what exists: wsm clones the repos into
   `~/spaces/<org>/...`; dsm gives each store its `.anfs/id` and `.anfs/store.yml`; psm links the
   skills; the stacks install; rsm sets up the reports' timers.
4. Check the tree (`wsm validate`, `dsm lint` on every store), commit and push what it wrote (with
   `gh` working), and print the ui's link.

The ui wizard later: the same questions as a form, run through rpc's detach (anfs-zpilh).

## Layering

As the report formats: core holds the mechanism (`anfs src new`, the template format, the wizard)
and one minimal `solo` template; stack holds the business templates (they use rsm's and agm's keys:
`reports:`, `guard:`); a person's own in `$XDG_DATA_HOME/anfs/templates/`, shippable from a
user-layer package.

## Starting points

`stack/chorus`'s LGAT-shaped fixture (`tests/fixtures/org-tree.bash`, anfs-kkeka), anfs-dev's
`fixtures/acme` organisation, `wsm migrate`'s knowledge of space.yml's shape. LGAT is the first
real use (the person is preparing lgat-io/docs): dogfood it.

## Questions (open)

1. Placeholders: our own (a token syntax plus yq), or evaluate copier (Python, a new
   dependency)?
2. The first templates: a small business (CEO, CFO, CMO, CTO), then a software product?
3. Co-creators (anfs-zzmqe): does the wizard also invite people at a level, or is that a later
   step?
