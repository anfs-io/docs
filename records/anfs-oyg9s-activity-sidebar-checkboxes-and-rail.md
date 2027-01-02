---
type: item
id: anfs-oyg9s
title: "Activity sidebar: checkboxes and rail toggle do nothing; fold arrow; shared sidebar for Work's items"
kind: bug
state: done
unit_id: 8mw2aomzbf
repo_names: [kernel, extensions]
blocked_by_ids: [anfs-wcnh2]
created_at: "2026-12-18T15:26:48+08:00"
generated: {by: claude-code, at: "2026-12-18T15:26:33+08:00"}
---

# Activity sidebar: checkboxes and rail toggle do nothing; fold arrow; shared sidebar for Work's items

The person (2026-12-18), after trying anfs-wcnh2 (core/ui 0.18.0) in a desktop browser:

1. **Bug:** a checkbox under Domains or Events in Activity's sidebar does not update the list; the
   severity buttons do. Every sidebar control updates the list the same way.
2. **Bug:** the top bar's rail button (beside the theme switch) toggles nothing. It shows and hides
   the icon rail, remembered per browser; `?rail=on|off` keeps working.
3. **New:** a small left-pointing arrow at the table's top-left corner, beside the first column
   header, folds the sidebar (the « state); folded, it points right and brings it back. The
   Filters button stays for phones.
4. **New:** Work's items list (chorus's `/items`) gets the same layout: the filter sidebar (search;
   facets with counts as checkboxes: state, kind, unit, priority, assignee, tags/area; the fold
   arrow, its state remembered; a phone sheet) instead of its filter bar, filters in the URL, links
   keeping `?repo=` (anfs-mvlf2). The sidebar is one reusable component in core's ui (Phlex + its
   JS) that chorus uses through the plugin interface; chorus's README names the core ui it needs.

**Done when:** in a browser, a domain or event-type checkbox changes the list, the rail button
shows and hides the rail, the arrow folds the sidebar, and /items has the same sidebar.

## Log

### 2026-12-18

- (claude-code) Done: core/ui 0.19.0 (core 162d3d3), chorus 0.21.0 (stack a7a60e6).
  **Why the boxes and the rail did nothing:** not their wiring (both work in a fresh browser) but a
  stale module. The ui served `public/` with no `cache-control`, so Chrome kept 0.17's
  `local_time.js` as fresh for hours (heuristic freshness from an old Last-Modified); 0.18's
  `local_time_controller.js` imports `dayStyle` from it, the import failed, and the whole module
  graph (Turbo, Stimulus, every controller) with it. The severity toggles are plain links, so they
  still worked; the checkboxes and the rail button need the script. Reproduced in Chrome by serving
  0.17's file (`does not provide an export named 'dayStyle'`). Fixed for good: an import map
  (`Anfs::Assets`) sends every module, the ui's and the plugins', to `<path>?v=<digest>`; the script
  and link tags are versioned the same way; the static files are `no-cache`. Found on the way: Back
  showed a box as ticked on the way out (Turbo's snapshot is taken as the form is sent); the form
  now resets to its markup as it connects.
  **Fold arrow:** `Views::FilterFold` left of the header row (in the gap beside the sidebar), turned
  to point right while folded; the fold is one per-browser choice for every page with a sidebar
  (`anfs.filters`; 0.18's key taken over). The Filters button is the phone's only.
  **Shared sidebar:** `Views::FilterSidebar` (+ `FilterLayout`, `FilterOpen`, `FilterFold`; script
  `facets` + `filter-sidebar`) in core's ui; Activity's `EventSidebar` and chorus's
  `Views::Items::Sidebar` subclass it (sections from `search`, `checklist`, `segmented`, `hidden`).
  Items: search, state, kind, unit, priority, needs, assignee, tags as checkboxes with counts (long
  lists searchable), Leave them out / Show only them (`not=`), Group, count and Clear above; List
  and Board both (they share the filters); `?repo=` in the form and every link. chorus's own bar and
  filters controller are gone. **Verified in a real browser:** headless Google Chrome (Playwright
  1.60 from an npx cache already on the machine), against a trial ui from the worktrees and then the
  live ui at the tailnet address: a domain and an event-type box filter the list, Back keeps the
  boxes, the rail button shows and hides the rail (kept on reload; `?rail=on|off`), the arrow folds
  and restores the sidebar (kept on reload; shared with /items), /items' unit and kind boxes filter
  it with `?repo=` kept, the phone sheet opens, no page errors; and with 0.17's `local_time.js`
  planted under its plain URL the page still works. Tests: ui rspec 265 (0 failures, 8 pending as
  before), node --test spec/js 36, chorus plugin-spec 74, RuboCop clean in both.
