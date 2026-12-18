---
type: item
id: anfs-mvlf2
title: "chorus ui: links drop the request's project (?repo=), so another project's unit opens the default's"
kind: bug
state: ready
unit: ui
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T14:56:10+08:00"}
---

# chorus ui: links drop the request's project (?repo=), so another project's unit opens the default's

Viewing an item of another project (`/items/rws-udlp?repo=rws/docs`) and clicking its unit `sites`
goes to `/units/sites` without `?repo=rws/docs`; the plugin then chooses the default project
(anfs-dev/docs) and answers "chorus did not answer: chorus: sites: no item, unit or document of
~/spaces/anfs-dev/docs has that id".

The project is chosen per request (`?repo=`, else the cookie `anfs_items_repo`, else the first
project), but the links the views build (`path(:item)`, `path(:unit)`, `path(:doc)`, `path(:items)`,
`path(:docs)`, `path(:decisions)`) do not carry it; only a few append `?repo=` by hand.

## Fix

Every link the plugin builds carries the request's project, in one place (the path declarations),
when the receiving request would not choose it anyway; the hand-built `?repo=` appends go. Covers
the unit link, Blocked by/Blocks, the breadcrumb, back links, docs and decisions, list rows,
filter links and the `/items/units/:unit` redirect (which keeps the query).

## Log
