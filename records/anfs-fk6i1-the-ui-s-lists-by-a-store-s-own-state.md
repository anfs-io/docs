---
type: item
id: anfs-fk6i1
title: "The ui's lists by a store's own state categories: dsmd's views learn the categories"
kind: plan
state: draft
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-ucbxp]
needs: person
tags: [customization, opening-night]
name: rocket
created_at: "2026-12-30T10:27:38+08:00"
generated: {by: claude, at: "2026-12-30T10:27:39+08:00"}
---

# The ui's lists by a store's own state categories: dsmd's views learn the categories

## Why

egret (anfs-ucbxp) Q6 c (the person, 2026-12-30): a store's own states are right in the CLI (wim reads its type) but not in the ui's lists, whose rows come from dsmd running wim's `views.sql`, which decides open, blocked, depth and a unit's counts by the state's name (`NOT IN ('done', 'dropped')`); the store engine never reads `quire.yml` (pasture Q6 a). Customization comes after the rest of the functionality is delivered, and before opening night.

## The options, from egret's Q6

a) A view's params: the view declares what it needs (`categories`), the caller passes them (`dsm record list --view wim --param categories=<json>`, `dsm.record.list {view:, params:}`), the engine passes them through as opaque text and refuses a read without one; keel's view contract and dsmd gain params.
b) The engine indexes `quire.yml`'s bytes and the view reads them (bends pasture Q6 a; copies Quire's default states into the view).

**Needs the person:** a or b, when customization starts.
