---
type: item
id: anfs-8fdma
title: "ui: one list-page component (filters model, table, pager), a SQLite index, a page skill"
kind: idea
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-19T06:19:02+08:00"
generated: {by: claude-code, at: "2026-12-19T06:18:57+08:00"}
---

# ui: one list-page component (filters model, table, pager), a SQLite index, a page skill

The person (2026-12-19): how are the list and filter sections built, and can they be DRY'd up?
Should a SQLite index serve filtering and ordering, with the item or event read from its source
on click (the idea behind the person's okf gem: SQLite for speed, content on disk)? Should a skill
say how to build a ui page?

What is shared now: the views (Views::FilterSidebar, FilterLayout, FilterFold, Pager, Anfs::Sort).
What is written twice: the filter model (core's Anfs::EventFilters, ~300 lines, and chorus's
ChorusUi::Filters, ~200: parse, select, negate, counts, href, clear) and each page's assembly
(header, layout, sortable table, pager: events.rb is 679 lines, chorus's items_list.rb 446).

Proposal, to settle:
1. A core Anfs::Facets base (declared facets, parse, match, counts, links) both models subclass.
2. A Views::ListPage that composes header, sidebar, sortable table and pager from declared
   columns and a row; events and items become declarations.
3. (Deferred by the person 2026-12-19: not a performance problem; split out.) The index belongs to the data's owner, not the ui: chorus keeps a rebuildable SQLite index of
   its items (chorus list gains it too), the event log keeps events in SQLite; facet counts are
   GROUP BYs, search FTS5. Measure first: 12k events and 552 items are filtered in Ruby today.
4. After 1-2 land, a short skill (anfs-ui-page) pointing at records/026wmf03oc-roda-apps.md and the
   components; the standard keeps the rules.

The person (2026-12-19): build 1 and 2 next, after anfs-pl69r; 3 is deferred (its own item);
4 is its own item; the okf gem is not a reference.

## Log

### 2026-12-19

- (claude-code) Done, points 1 and 2 (3 is anfs-adru2, 4 anfs-1fouv): core/ui 0.23.0 (core 0fac0db),
  chorus 0.22.0 (stack a9351ed; its README: needs core/ui 0.23).
  **Anfs::Facets** (`lib/anfs/facets.rb`), the model both subclass: `facet "status", "Status"` (a
  row's value or list; `value:`, `fixed:` first, `order: :name|:count`, `open: true` for any value),
  `sorts COLUMNS, default:`; `parse(query_string, rows)`; `apply`, `shown`, `choices(facet, max:)`
  ([[value, count]], the others held, one pass), `in_use`, `any?`; links `href`, `only`, `without`,
  `toggled`, `sorted`, `cleared`; hooks `admitted?`, `text`, `link_order` + `<part>_pairs`.
  `Anfs::EventFilters` adds time, severity levels, folds; `ChorusUi::Filters` the project, group,
  closed-state hiding. **Views::ListPage** (`views/list_page.rb`): `ListPage.new(filters:, sidebar:,
  title:|heading:, noun:, name:, summary:, below:, shown:, note:) { list }`: header with
  `ListToolbar` (Filters, count, Clear), `FilterLayout`, the block. **Views::ListTable**: `Column`s
  (sortable: `SortHead`), subclass `row`; hooks `records`, `body`, `shell`, `before`, `after`,
  `nothing`; phone Sort select, fold arrow, pager. `FilterSidebar` gains `facet_list`, `not_fields`,
  `order_fields`. A kind page (anfs-ewljy, anfs-iaonu) is a Facets subclass over its rows, a
  sidebar of `facet_list`s, a ListTable with its columns and `row` (spec/list_page_spec.rb is one).
  **Lines** (before → after): the models 497 (EventFilters 308, ChorusUi::Filters 189) → 535
  (Facets 282 with its docs, EventFilters 180, Filters 73); the pages 1430 (events.rb 679,
  items_list.rb 446, items.rb 305) → 1290 (620, 356, 314), plus list_page.rb 212 and
  filter_sidebar.rb 233 → 263. The per-list code is 1927 → 1543; the shared parts are new.
  **Verified** in headless Google Chrome (Playwright from the npx cache), a trial ui from the
  worktrees beside the live one, then the restarted live ui: /events, /items, /items/board,
  /items?repo=rws/docs and filtered, sorted, paged and grouped variants at 1440x900 and 390x844:
  the frames' HTML is the same as before but for data that changed between reads, the phone Sort
  select's hidden fields (from the filters now: `severity=error&severity=warn` for `warn+`, the
  same view) and Events' toolbar class (`events-filter-toolbar`); screenshots the same. Ticking a
  box updates the count and Clear, keeps the sidebar's scroll, puts the list at its top; header
  sort, Clear, Next, the fold, the phone's Filters sheet; the panes scroll each on its own; no page
  errors. Tests: ui rspec 274 (0 failures, 8 pending as before; new facets_spec, list_page_spec),
  node --test spec/js 38, chorus plugin-spec 75, RuboCop clean.
