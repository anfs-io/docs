---
type: item
id: anfs-kygen
title: "Filter pages: sidebar and list scroll independently in a fixed page"
kind: task
state: ready
unit: ui
repos: [core]
after: [anfs-oyg9s]
created: 2026-12-18
generated: {by: claude-code, at: "2026-12-18T16:01:13+08:00"}
---

# Filter pages: sidebar and list scroll independently in a fixed page

The person (2026-12-18): on the pages with the filter sidebar (`Views::FilterSidebar`: Activity's
`/events`, chorus's `/items`), the sidebar and the list each scroll on their own. The page stays
fixed: top bar, page header, breadcrumbs and the table's column header row stay put; only the
content inside each pane scrolls, independent of the page and of each other.

- Desktop first. On a phone the current behaviour stays (the sidebar is a sheet).
- Kept: sticky column headers inside the list pane, the fold arrow, the rail, pagination
  (reachable at the pane's bottom or in a fixed footer), the summary above the events table.
- CSS layout (a full-height flex/grid, overflow on the panes, `min-h-0`), no JS scroll handling.
- Turbo navigations keep or reset each pane's scroll sensibly: a filter change may take the list
  to its top; the sidebar keeps its scroll.

**Done when:** in a real browser at a desktop size, scrolling the sidebar does not move the list
and the reverse, the top bar and page header stay, the column header stays visible, pagination
is reachable, on /events, /items and /items?repo=rws/docs; at a phone size nothing broke.
