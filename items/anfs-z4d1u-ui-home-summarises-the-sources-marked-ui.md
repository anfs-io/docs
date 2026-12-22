---
type: item
id: anfs-z4d1u
title: "ui: Home summarises the sources marked ui: true in sources.yml; a store's pages keep the dropdown"
kind: idea
state: draft
unit: ui
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T09:20:22+08:00"}
---

# ui: Home summarises the sources marked ui: true in sources.yml; a store's pages keep the dropdown

The person, 2026-12-22: Home needed a redesign anyway; now that each org has its `.anfs` and the
machine has `sources.yml`, Home should be a summary of the sources the ui shows, designed around what
is happening in them.

## The ui today (core/containers/ui, core/packages/dsm/ui)

- The store dropdown is in the header of the Items pages (`packages/dsm/ui/views/items.rb:109`), shown
  only when there is more than one store. The choice is kept in a cookie (`anfs_items_repo`) and
  shared by every page of the dsm plugin: Items, Board, Search, Documents, Decisions, a unit's page,
  Register. Those are the only pages tied to one store.
- Every other page (System, containers, packages, machines, events, Help) is about the host, not a store.
- Home (`views/overview.rb`) shows the Home notice, three attention cards across every store (Waiting
  on you, Questions, Notices: the dsm plugin's `attention`), the host's Broken and Behind lines, counts
  and the phone hint.

## The idea

1. A source in the machine's `~/.config/anfs/sources.yml` carries a ui flag (for example `ui: true`):
   whether the ui shows it. It says nothing about whether the source is being worked on.
2. That one flag is anfs-tfja3's setting: the rail's counts and Home cover the sources with it on.
   Off by default.
3. Home is a summary of those sources, one section each: what waits on the person, open questions,
   owed notices, recent activity (items moved, commits), from the counts call (anfs-tfja3) with the
   first few rows of each.
4. The host's own health (Broken, Behind) stays on Home, beside the sources.
5. The dropdown stays only on a store's pages, where it is now, not in the top bar.

## Open

1. The flag's name and shape: `ui: true`, or a `ui:` map that can grow (`ui: {home: true}`).
2. Does the dropdown list every store, or the flagged ones first (or only)?
3. What "what is happening" means on Home beyond the three attention lists: items that changed state,
   commits per item, agents' sessions (chorus, later the bus), each source's version and how current
   it is (anfs-tfja3 step 5).
4. Home with no source flagged: the selected store only, or a prompt to flag some.
