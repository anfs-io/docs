---
type: item
id: anfs-ucuop
title: "Routing is the path's: a ui's GET params only filter, sort, page or search"
kind: task
state: ready
unit: ui
alias: [bellows]
created: 2026-12-25
generated: {by: claude-code, at: "2026-12-25T18:44:39+08:00"}
---

# Routing is the path's: a ui's GET params only filter, sort, page or search

## Why

On `/cnfs/spaces` each row's Source cell linked to `/cnfs/spaces?source=cnfs` (kernel
`containers/ui/views/spaces.rb`, `filter_link("source", ...)`): inside an organisation every
space's source is the organisation, so the param did the path's work.

**Decided:** (the person, 2026-12-25) "routing type stuff, e.g. to the correct org, space, etc.
must be in the path and only in the path. So for the admin he can list orgs and then spaces so his
route should update to reflect when he clicks through them. Having a param do the work is a leak.
Params on GET requests should be for filtering lists, pagination, etc."

## What it means for a ui

- Where a record is (an organisation, a space, a store, one resource) is the path; a GET param only
  filters, searches, sorts, pages or sets the view of the list the path names.
- A list inside a place drops the facets and columns the place fixes (an organisation's Spaces have
  no Source); a cell whose value is a place links to that place's path (Admin's Source cell:
  `/<org>/spaces`), not to `?source=`.

## Tasks

1. File this item with the rule (done: this item).
2. Write the rule where ui builders read it: the `anfs-ui-page` skill, the ui's README ("One list
   page"), the ui-kit's README, the standard `standards/roda-apps.md`.
3. Audit every GET param the uis build (anfs's ui, its plugins, fleet-ui, the ui-kit): the table
   below.
4. Fix the routing ones, with tests and a headless check.

## The audit
