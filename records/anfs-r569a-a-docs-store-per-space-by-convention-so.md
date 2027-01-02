---
type: item
id: anfs-r569a
title: "A docs store per space by convention, so ui links need no ?repo= (/anfs/items)"
kind: idea
state: draft
unit_id: 8mw2aomzbf
tags: [christmas-2026]
name: auburn
created_at: "2026-12-23T03:58:48+08:00"
generated: {by: claude-code, at: "2026-12-23T03:58:48+08:00"}
---

# A document store per space by convention, so ui links need no ?repo= (/anfs/items)

The person's idea (2026-12-23), from the link `/anfs/items?repo=anfs/docs&tags=christmas-2026`:

1. A standard: every space, the default space and each child space, has its own document store. E.g.
   Roteoh: the default space; finance; clients, with a child space per client: a store each. Many
   repositories and SQLite indexes (sprawl), but each fast to search and index.
2. The ui's links follow from it: `/anfs/items` is the default space's store; a child space's is its
   path. `?repo=` is not needed when the convention says which store.

Claude's reply (proposed, not decided):
- Links: `/<org>/items` is the default space's store, `/<org>/spaces/<path>/items` a child space's
  (the `/spaces/` segment stays: reserved-names keeps a space named "items" from colliding with
  the page). `?repo=` exists because a space could hold more than one store; with the convention
  (a space's store is its `docs` repo) the page knows it from the path, and `?repo=` is an
  override for the exception. The Christmas list becomes `/anfs/items?tags=christmas-2026`.
- A store per space: the strongest reason is access, not speed: a client's store can be shared
  with that client or its consultant without exposing the other clients or finance. The sprawl
  is cheap (an index is a few MB; dsm already reads up the tree: `--up`, the ui's Store facet).
  The cost is repositories to create (the person's) and clone. So: the default space's store is
  the minimum spec (anfs-5993); a child space chooses: its own store (a real team or boundary:
  marketing, finance, a client) or a unit in its parent's store; the wizard asks.
Open: the default when the wizard creates a child space; how a child space using its parent's store is
addressed in the ui; repo naming on GitHub (e.g. `<org>/<space>-docs`).
Related: anfs-5993 (minimum spec, the wizard), anfs-ky0g6 (the org-first ui), anfs-0km6l
(epics), anfs-veglg (organising spaces), anfs-3cypa (a space's context file lives in its store).

**Decided:** (the person, 2026-12-23)
1. Whether a new child space gets its own document store or uses its parent's is policy per
   organisation: configuration, in space.yml, which dsm reads; so dsm (and the ui) know when a
   space's store is the one above it, and the links stay as they are.
2. The ui's paths are `/<org>/<space>/<resource>`, with a sub-resource after it when needed: e.g.
   LGAT's technical space's containers at `/lgat/technical/containers`, anfs's technical space's
   documents at `/anfs/technical/docs` (the resource's name to be settled: docs or documents);
   the default space's at `/<org>/<resource>`.
3. anfs gets a technical space (it already has a separate marketing one): anfs-veglg.
Claude's note: `/<org>/<space>/` without the `/spaces/` segment (anfs-ky0g6 chose
`/<org>/spaces/<path>`) means a space's name must never be a resource's name, at every level
(`/anfs/items` the default space's items, `/anfs/technical` a space), and a nested path
(`/roteoh/clients/acme/items`) is read segment by segment until one is a resource. The
reserved-names file (distro/lib/anfs/reserved-names) already holds such names; space creation
would refuse them.

## Log

2026-12-23 (Claude): the decisions built on branch `r569a` of the kernel (worktree
`~/work/r569a-kernel`: 7a48a16, 13cacc4), not merged or pushed; extensions unchanged (the `chorus`
plugin has no organisation pages; its 11 tests pass against this ui).
- Routes before: `/<org>` Home, `/<org>/spaces` and `/<org>/spaces/<path>`, `/<org>/events`,
  `/<org>/<kind>[/<name>]`, `/<org>/<plugin page>` (items, units, docs, register), `?repo=` in
  every dsm link. After: `/<org>/<space path>/<resource>[/<sub-resource>]`, read segment by segment
  (a resource's name ends the space path): `/<org>` Home (the root space), `/<org>/<resource>` the
  root space's (`/anfs/items`, `/anfs/docs`, `/anfs/containers`), `/<org>/<path>` a child space's
  page (crumbs: its path; the spaces under it), `/<org>/<path>/<resource>` its resources: spaces,
  events, skills/<name>, containers (the ones its space.yml declares), the plugins' pages;
  the catalog's other kinds only at the root. No route for `/<org>/spaces/<path>` (404).
- `distro/lib/anfs/reserved-names`: `<word> top` (about, admin, commands, controllers, help, jobs,
  new, plugins, restart, updates, vendor) and `<word> resource <whose>` (core: spaces, events,
  packages, containers, images, skills, blueprints, targets; dsm: items, units, docs, register).
  `wsm new` refuses a resource's name at any level, naming the clash (exit 64), `wsm validate` an
  error on id; the ui refuses a plugin whose organisation page is not a resource line, and a test
  holds core's `RESOURCES` equal to the file's `core` lines.
- dsm's ui: in an organisation the store is the space's (`dsm store show --space`, else the nearest
  store up the path), `?repo=` an override; links name no store (another store's record at its
  space's path); `/anfs/items/<id>?repo=anfs/docs` still opens. The store select goes to the chosen
  store's space. Admin keeps its cookie and `?repo=` (every store, no space path). dsm's CLI links
  (`DSM_UI_URL`) go to the store's space's path, `?repo=` only for a store no space has alone.
- Tests: ui 414 runs, 0 failures; dsm plugin 127, `chorus` plugin 11, 0 failures; RuboCop clean;
  bats wsm (16 files, reserved.bats new), dsm (13), anfs organization and source: 360 ok.
  Playwright's chromium-headless-shell against a trial ui (port 9494, the read grant, removed
  after): 10 pages at 1440x900 and 390x844, light and dark, a facet ticked (count, Clear), a
  header sorted, the phone's sheet, the switcher; no page errors, no link with `?repo=` in an
  organisation. Screenshots in `~/work/r569a-shots/`.
- Not done: the rail stays the organisation's (its root space's) inside a child space; Admin's
  attention lines keep `/admin/items/<id>?repo=`; a space's row actions still post to
  `/admin/spaces/<id>/<verb>`.

**Decided:** (the person, 2026-12-23) no `?repo=` at all, not even as an override (only moving forward): links inside items and notes may keep it; the ui and dsm do not.

2026-12-23 (Claude): no `?repo=` built on `r569a` (189ea7a), not merged or pushed.
- Gone: `?repo=` in every link the ui and dsm build (`DsmUi.carry`, the filters, the hidden form
  fields, the store select and its `/items/project` route, Admin's cookie); dsm's printed links
  (`dsm show`'s URL, `DSM_UI_URL`) are the space's path, else `/<org>`, else `/admin`, no query.
  A request carrying `?repo=` is answered as one without it (ignored, not a 404); a write's store is
  the path's (the route gives the action its repo, over the request's).
- Admin: `/admin/items`, `/admin/docs`, `/admin/register` and search are every store's together,
  each record linked to its space's page (`/anfs/items/<id>`) when the ui has its organisation,
  else Admin's; `/admin/items/<id>` and `/admin/register/<id>` redirect there (the store by the
  id's prefix). The Home's attention lines link to the space's page in an organisation.
- The rail and top bar inside a child space: its spaces, events and plugin pages are the
  child space's (`/anfs/orig/items`), the catalog the organisation's. A space's Install and Remove:
  `POST /<org>/<space path>/install`, `DELETE /<org>/<space path>` (Admin's stay `/admin/spaces`).
- Not built: a space that declares several stores would name its store in the path.
- Tests: ui 416, dsm plugin 128, `chorus` plugin 11, 0 failures (one ui telemetry test is flaky on
  main too); RuboCop clean; bats wsm, dsm, anfs organization and source: 360 ok; the headless
  shell against a trial ui (18 pages, desk and phone, light and dark): no `repo=` in any link, form or data-href, the text of items aside;
  no page errors; screenshots in `~/work/r569a-shots2/`.
