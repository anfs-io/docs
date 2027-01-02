---
type: item
id: anfs-z4d1u
title: "ui: Home summarises the sources marked ui: true in sources.yml; a store's pages keep the dropdown"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: cement
created_at: "2026-12-22T09:20:31+08:00"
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

**Decided:** the flag is a map that can grow, `ui:` under a source in `sources.yml` (its first key,
for example `home: true`); the person, 2026-12-22.

**Decided:** the dropdown can filter and order stores by values in that `ui:` map; the person,
2026-12-22.

**Decided:** Home's "what is happening" is sketched as in point 3 and its open question: what we have
data for now (the attention lists, state changes, commits per item, each source's version and how
current it is) is built; what we do not yet (agents' sessions) is a placeholder section in the first
redesign; the person, 2026-12-22.

**Decided:** with no source flagged, Home shows the store selected in the dropdown (else the first),
with one line saying how to flag sources in `sources.yml`; the person left this to Claude's judgment,
2026-12-22.

**Decided:** how the ui gets the flags: on the host, anfs merges the layers, and `anfs src list`
returns each source's `ui:` map in the row it already returns; the ui reads it through the SDK, never
by mounting `~/.config/anfs`. Changing a flag from the ui, if it ever does, is an SDK method that
anfs carries out on the host. The ui pulls (its cached reads, refreshed); a push on `source.changed`
(anfs-29jki) can come later (the person, 2026-12-22).

**Decided:** superseded: the flag is a boolean, `ui: true` on an organisation in
`~/.config/anfs/organizations.yml` (anfs-25m4x's final shape); a map only if more is ever needed
(the person, 2026-12-22). The dropdown orders and filters by it and by the organisations' priority.

Superseded in part (2026-12-22) by anfs-ky0g6: the organisation switcher at the app's level replaces the
store dropdown, and Home becomes an organisation's Home or All.
