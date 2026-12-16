---
type: item
id: anfs-6vcb
title: "anfs-ui Items: no default grouping, a sortable table, breadcrumbs"
kind: plan
state: ready
unit: toolkit-api
created: 2026-12-16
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
