---
type: item
id: anfs-6vcb
title: "anfs-ui Items: no default grouping, a sortable table, breadcrumbs"
kind: plan
state: done
unit_id: toolkit-api
created_at: "2026-12-16T09:20:30+08:00"
closed_at: "2026-12-16T09:47:44+08:00"
generated: {by: claude-code, at: "2026-12-16T09:20:18+08:00"}
---

# anfs-ui Items: no default grouping, a sortable table, breadcrumbs

**Asked:** (the person, 2026-12-16) on Work › Items (stack/chorus's ui plugin, core/containers/ui):

1. **No automatic grouping**: grouping by state or unit/area by default is "lame now that we have filtering".
2. **A real table**: column headers, clickable to sort, sorting the whole filtered result on the server.
3. **Breadcrumbs**: on an item page the only way back is "List".

## Spec

- **Group is a choice** in the filter bar, Linear-style: `Group: none | state | unit | area`, kept in the URL (`?group=`) beside the filters; the default is **none**, one flat list. A group keeps its header counting the whole group, as anfs-i1rk paged them.
- **A sortable table**: columns id, title, state, kind, priority, unit, assignee/needs, updated (age). Each header a link (`?sort=<col>&dir=asc|desc`, toggling), with `aria-sort` and an arrow on the sorted one. The whole filtered result is sorted on the server, then paged by pagy (with a group, the group order first, the sort within). Default: priority (set first, P0 up), then updated, newest first. ruby_ui 1.6's `DataTable` is checked first; `RubyUI::Table*` with header links if it does not fit server-side sort + pagy 43.
- **The phone** (390 px): the table collapses to the two-line rows, with a "Sort" select (and direction) in the bar; keyboard and screen reader reachable.
- **The kind pages** (Packages etc.): the same header sort, server-side before paging, replacing their per-page client sort, where it is the same component; said here if left.
- **Breadcrumbs**: `RubyUI::Breadcrumb` on an item page, Work › Items › <id>; "Items" returns to the list with the same filters, sort, group and page (a `back` param, validated as a same-origin path under the list). The same on core's detail pages (a package, a container, a machine, an event). On the phone the middle crumbs truncate, the last stays.
- **Tests**: request specs for each sort column and direction, with filters and paging; group none, state, unit; breadcrumbs and the back link keeping the state. ui rspec, RuboCop, node tests, `bin/plugin-spec`. Screenshots 1440 and 390, light and dark, critiqued with the ux-design checklist.
- core/ui and stack/chorus get a minor bump; live with `ppm upgrade stack/chorus`, `pcm build ui && pcm up ui`.

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code), one slice per repo, merged:
  - core fe70902, core/ui 0.12.0: `Anfs::Sort` (lib/anfs/sort.rb: declared columns, `?sort=&dir=`, types number, version, time, text natural and caseless, blanks last either way, ties in the list's order, a time's first click the newest), `Views::SortHead` (ruby_ui's `TableHead` with a link: `aria-sort` and an arrow on the sorted column, a faint ⇅ on the others), `Views::SortSelect` (the phone's two selects, the `sort-form` controller, a Sort button without JS), `Views::Crumbs` (ruby_ui's `Breadcrumb`, one line, the middle truncated) and `Anfs::Back` (a `?back=` path of this site only). A kind's page, Events and Commands sort on the server before paging, replacing their per-page client sort; a grouped kind within its groups; the order rides with the pager, the filter's fetch, the event stream and an action's back. A command's page: Activity › Commands › the command. System's small tables keep the browser's sort.
  - stack d8833af, chorus 0.18.0: the List is a `RubyUI::Table` (ID, Title, State, Kind, Priority, Unit, Waiting on, Updated), each header sorting the whole filtered list before pagy pages it; default Priority (most urgent first), ties the latest changed, then id. Group is the bar's choice (none, the default, state, unit, area), in the URL; with a group the sort is within each. On a phone two-line rows and a Sort select. Every item link carries `?back=` (list, board, Waiting on you, a unit's catalog, as they were); an item and a catalog have Work › Items › … crumbs, Esc goes back there too.
  - **ruby_ui's DataTable**: 1.6 has one (`DataTable`, `DataTableSortHead`, a pagy adapter); not used: the sort head cycles asc, desc, none, sets no `aria-sort`, puts no attributes on its link (the Items frame's `data-turbo-frame`) and replaces the class it is given; its pagy adapter calls `pagy.items` (gone); the DataTable itself is a turbo-frame and a div the pages already have. `Views::SortHead` is modelled on its sort head.
  - **Updated** is `closed`, else `created`: chorus list has no date of the last change (anfs-01el). core has no detail page for a package, a container, a machine or an event, so their breadcrumbs wait for the pages (anfs-xfws); a command's page has them.
  - Tests: ui rspec 201 examples, 0 failures (8 pending: nats-server, node, AGENTS.md absent in the image; new: server_sort_spec.rb, crumbs_spec.rb), RuboCop clean, node 24 passing; the plugin (`bin/plugin-spec`) 52 examples, 0 failures (each column either way, the default, filters with paging, group none/state/unit, the phone's select, breadcrumbs and the back link from list, board, waiting and catalog, a foreign back refused), RuboCop clean, node 3 passing.
  - Screenshots (not committed, generated): `/private/tmp/claude-501/s/890545998482/scratchpad/ui-table/shots/` (items, items-group-state, items-unit-title-desc, items-updated-asc-p2, item, item-from-board, catalog, packages-version-desc, events-type, activity; desktop 1440 and phone 390, light and dark, `-full` too), `shoot.js` beside them. No page wider than the screen at 390.
  - Live: `ppm upgrade stack/chorus` (0.17.0 → 0.18.0), `pcm build ui && pcm up ui` (core/ui 0.12.0). The image was unchanged (no Gemfile change), so `pcm up` left the running container, whose lib/ predates Anfs::Back: the Items pages answered 500 ("uninitialized constant Anfs::Back", the failure page said the restart) until `pcm down ui && pcm up ui`; then every page answered 200 on :9292 (Home, System, Packages sorted, Containers, Machines, Items sorted and grouped, Board, Waiting, an item with back, a catalog, Events sorted, Activity sorted).
