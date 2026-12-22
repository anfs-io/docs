---
type: item
id: anfs-r569a
title: "A docs store per space by convention, so ui links need no ?repo= (/anfs/items)"
kind: idea
state: draft
unit: ui
tags: [christmas-2026]
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T03:58:48+08:00"}
---

# A docs store per space by convention, so ui links need no ?repo= (/anfs/items)

The person's idea (2026-12-23), from the link `/anfs/items?repo=anfs/docs&tags=christmas-2026`:

1. A standard: every space, the default space and each sub-space, has its own docs store. E.g.
   Roteoh: the default space; finance; clients, with a sub-space per client: a store each. Many
   repositories and SQLite indexes (sprawl), but each fast to search and index.
2. The ui's links follow from it: `/anfs/items` is the default space's store; a sub-space's is its
   path. `?repo=` is not needed when the convention says which store.

Claude's reply (proposed, not decided):
- Links: `/<org>/items` is the default space's store, `/<org>/spaces/<path>/items` a sub-space's
  (the `/spaces/` segment stays: reserved-names keeps a space named "items" from colliding with
  the page). `?repo=` exists because a space could hold more than one store; with the convention
  (a space's store is its `docs` repo) the page knows it from the path, and `?repo=` is an
  override for the exception. The Christmas list becomes `/anfs/items?tags=christmas-2026`.
- A store per space: the strongest reason is access, not speed: a client's store can be shared
  with that client or its consultant without exposing the other clients or finance. The sprawl
  is cheap (an index is a few MB; dsm already reads up the tree: `--up`, the ui's Store facet).
  The cost is repositories to create (the person's) and clone. So: the default space's store is
  the minimum spec (anfs-5993); a sub-space chooses: its own store (a real team or boundary:
  marketing, finance, a client) or a unit in its parent's store; the wizard asks.
Open: the default when the wizard creates a sub-space; how a sub-space using its parent's store is
addressed in the ui; repo naming on GitHub (e.g. `<org>/<space>-docs`).
Related: anfs-5993 (minimum spec, the wizard), anfs-ky0g6 (the org-first ui), anfs-0km6l
(epics), anfs-veglg (organising spaces), anfs-3cypa (a space's context file lives in its store).
