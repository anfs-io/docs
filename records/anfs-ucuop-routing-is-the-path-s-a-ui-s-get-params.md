---
type: item
id: anfs-ucuop
title: "Routing is the path's: a ui's GET params only filter, sort, page or search"
kind: task
state: done
unit_id: 8mw2aomzbf
name: granite
created_at: "2026-12-25T18:44:42+08:00"
closed_at: "2026-12-25T19:03:16+08:00"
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
   page"), the ui-kit's README (and the `Anfs::Facets` header).
3. Audit every GET param the uis build (anfs's ui, its plugins, fleet-ui, the ui-kit): the table
   below.
4. Fix the routing ones, with tests and a headless check.

## The audit

Every GET param the uis build (anfs's ui, its plugins dsm, agm, pcm, pmm, fleet; fleet-ui; the
ui-kit), 2026-12-25. Kinds: filter, search, sort, page, view (allowed); nav (navigation state);
routing (the path's work).

| Where | Param | Kind | Now |
|---|---|---|---|
| ui-kit `Anfs::Facets` (every list page) | a facet's key, `not` | filter | kept |
| ui-kit `Facets`, `Panel`, top bar, banners, Home's lines | `q` (`status:x`, `source:x` tokens too) | search | kept |
| ui-kit `Anfs::Sort` | `sort`, `dir` | sort | kept |
| ui-kit `Anfs::Pager`; dsm Waiting `at` | `page`, `per`, `at` | page | kept |
| ui-kit `Panel`; dsm `group`, `column`; Events `group`, `col` | `all`, `group`, `column`, `col` | view | kept |
| Events | `since`, `from`, `to`, `severity`, `domain`, `type`, `subject`, `host`, `source` (the CloudEvents source), `space`, `actor` | filter | kept |
| Spaces (Admin) | `status`, `note`, `coordinator` | filter | kept |
| Spaces (Admin) | `source` across organisations | filter | kept (the sidebar's boxes) |
| Spaces (an organisation's), its Source cell `?source=<org>` | `source` | routing | gone: no facet, column, sort or param |
| Spaces (Admin), the Source cell | `?source=<org>` | routing | `/<org>/spaces` where the ui has the organisation; else the filter |
| Skills (Admin) | `status`, `how`, `by`, `source` across organisations | filter | kept |
| Skills (Admin), the Source cell | `?source=<org>` | routing | `/<org>/skills` for a linked skill whose organisation the ui has; an npx skill's repo stays a filter |
| An organisation's catalog lists | `status`, `tag` | filter | kept |
| An organisation's Home, "All N events" | `space` (each space with events) | filter | kept |
| An event's page, "Space: x" | `/admin/spaces?q=x` | routing (search standing in for a page) | the space's page at its path (`space_path`) |
| An event's page, "Packages/Containers/Sources: x"; a resource's "in Admin ›" | `/admin/<kind>?q=x` | search | kept: Admin has no page for one of them |
| dsm Items, Board, Search | `state`, `kind`, `unit`, `priority`, `needs`, `blocked`, `assignee`, `tags`, `store` (the page's store and those above) | filter | kept |
| dsm Questions, Register, Search, Documents | `project`, `item`, `type`, `asked_by`, `poster`, `role`, `store`, `state` | filter | kept |
| agm Harnesses, Drift | `status`, `harness`, `part`, `scope` | filter | kept |
| fleet-ui Home | `q=field:value` | search | kept |
| ui-kit `Anfs::Back` (every show page) | `back=<list path?query>` | nav | kept (below) |
| ui-kit `Views::Shell`, the page updates | `/updates?show=<page>` | routing | `/updates/<show>` |
| ui-kit assets | `v=<digest>` | cache key | kept: not navigation |
| POST forms (a row's action, dsm's writes) | `back`, `refresh`, `repo`, `subject` | a write's body | out of scope: not GET |

Counts: 24 rows; 19 allowed (filter 10, search 3, sort 1, page 1, view 1, nav 1, cache 1, POST 1)
and 5 routing, all fixed (Source in an organisation's Spaces, Admin's Source cells on Spaces and
Skills, the event page's space link, the page updates' `show`).

`back=` is kept: it never says which record the page shows (the path does); it carries the list's
own view (its filters, order and page, themselves allowed params) to the show page's crumb, and
`Anfs::Back` takes only a path on this site that the page allows. It is navigation state, which the
rule's "filtering lists, pagination, etc." covers.

Admin's `?source=` filter across organisations stays a param: ticking two organisations is a
filter of one list, which no single path names. A single organisation chosen is already a path
(`/<org>/spaces`), which the Source cell now goes to.

dsm already followed the rule (anfs-r569a: `DsmUi.carry`, no `?repo=` on a link; `repo` only in a
POST's body).

## Log

### 2026-12-25

- state: ready → done (claude-code)

- 2026-12-25: merged (ff) sdk 55b2b91 (ui-kit: `Facets.except(*keys)`, the page updates at `/updates/<show>`,
  Sort and Pager no longer drop `show`, Telemetry leaves `/updates/...` untraced; the README's rule).
  kernel fdcca9c9 (ui and fleet-ui re-vendor the ui-kit at 55b2b91; an organisation's Spaces have no
  Source; Admin's Source cells on Spaces and Skills go to `/<org>/spaces`, `/<org>/skills`; the event
  page's space link is its path; the rule in the ui's README and the `anfs-ui-page` skill).
- Tests: ui-kit `bin/test` (facets_test's new `except` test, shell_test, pager_test, sw_test), 93
  runs, 5 failing as on main (rpc_servers 2, concurrent 2, rpc 1: the SDK's ruby beside it); RuboCop:
  nothing new (pager, list_page, rpc_test as on main). The ui's suite: 398 runs, the 3 failing as on
  main (app_test 565 and 744, help_contents_test 58); telemetry_test's request-log test fails for
  some seeds on main too (seeds 2 and 3 on both). spaces_test, skills_test (SkillsSourceTest),
  organizations_test, events_test all pass; RuboCop nothing new. fleet-ui: 24 runs, 0 failures,
  RuboCop clean. dsm's plugin 131 runs and agm's 10, 0 failures. kernel tests/ownership.sh,
  layering.sh, calls.sh ok.
- Headless check: a trial ui on fixtures (FakeTools: organisations anfs, cnfs, lgat; spaces of
  each and an undeclared rjayroach; skills linked and npx), port 9398, Playwright's headless shell,
  light and dark at 1440x900 and 390x844: /cnfs/spaces and /anfs/spaces have no Source facet,
  column or `source=` link; /admin/spaces and /admin/skills link cnfs, anfs and lgat to their paths,
  rjayroach and owner/repo stay filters; clicking Admin's cnfs cell lands on /cnfs/spaces with no
  query; ticking lgat in Admin's sidebar gives /admin/spaces?source=lgat, 2 rows; no console errors.
- The live ui needs a restart (`pcm down ui && pcm up ui`) for the vendored ui-kit and lib/; not
  done (the coordinator's).
