---
type: item
id: anfs-0km6l
title: "Epics: tagged bundles of items across units, tiled in the ui; first, christmas-2026"
kind: idea
state: draft
unit_id: 1y234rcrkc
tags: [christmas-2026]
name: tapir
created_at: "2026-12-23T03:53:08+08:00"
generated: {by: claude-code, at: "2026-12-23T03:53:08+08:00"}
---

# Epics: tagged bundles of items across units, tiled in the ui; first, christmas-2026

The person (2026-12-23): the ideas written up on 2026-12-23 are "the Christmas ideas package";
there should be a way to see such a group of items (an epic, or a category), tile the epics on
the screen and click into one for its items, as Jira does.

Done now: the twelve are tagged `christmas-2026` (`dsm set <id> tags christmas-2026`):
anfs-4s9vo, anfs-3cypa, anfs-2krrh, anfs-0qri9, anfs-w6g78, anfs-trr5c, anfs-cxtv9, anfs-tbur1,
anfs-wvjlo, anfs-xt1ee, anfs-lkb23, anfs-vkjrc. What exists (corrected, Claude had it wrong at first): the
`tags:` field (93 items use it), `dsm set <id> tags`, and the ui's Tags facet on the items list
(packages/dsm/ui/lib/filters.rb), over dsm's SQLite index (anfs-adru2, done): the Christmas list
is `/anfs/items?repo=anfs/docs&tags=christmas-2026` today. What is missing: grouping by tag (the
list groups by none, state, unit or area: `area/` tags only), a filter by tag in `dsm list`, and
a page of the groups (tiles).

Claude's proposal (not decided):
- A unit is a permanent area (every item has one); an epic is a bundle across units.
- Tags carry membership. An epic is an item of its own (a plan) naming its tag (e.g.
  `collects: christmas-2026`): a title, why the bundle exists, a page, a history, Q&A; its
  progress computed from its members' states.
- CLI first: `dsm list --tag <tag>` (the ui's facet has it; the CLI does not), `dsm tags` (each tag, open and done counts), `dsm epics`
  (each epic and its progress).
- Then the ui: an Epics page of tiles (title, a progress bar, counts by state); an epic's page (its
  description and the items list filtered to its tag, the existing list page); grouping the items
  list by tag (beside state, unit, area).
Open: an epic as an item naming a tag, or tags alone with a description file; whether `dsm new
item` takes `--tag`; whether epics can span docs stores (`--up`).
Related: anfs-aa3l4 (the ui list), anfs-cxtv9 (dashboards: an epic tile is a widget).
