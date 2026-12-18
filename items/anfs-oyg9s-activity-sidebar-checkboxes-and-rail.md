---
type: item
id: anfs-oyg9s
title: "Activity sidebar: checkboxes and rail toggle do nothing; fold arrow; shared sidebar for Work's items"
kind: bug
state: ready
unit: ui
repos: [core, stack]
after: [anfs-wcnh2]
created: 2026-12-18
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
