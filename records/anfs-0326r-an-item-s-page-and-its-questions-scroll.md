---
type: item
id: anfs-0326r
title: "An item's page and its questions scroll together: each pane should scroll on its own"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: wayside
created_at: "2026-12-28T18:15:42+08:00"
closed_at: "2026-12-28T18:42:22+08:00"
generated: {by: claude-code, at: "2026-12-28T18:15:30+08:00"}
---

# An item's page and its questions scroll together: each pane should scroll on its own

## Spec

The person (2026-12-28): an item's page with its questions on the right scrolls as one page, so the
questions move away with the item's body. The page shall be a fixed-height layout (an app shell)
whose panes are each their own scroll container: the item's content in the middle scrolls on its
own, the questions' side panel on its own, the rail and the header staying put. A headless browser
check that scrolling one pane leaves the other where it was. Before dill's (anfs-l3ntf) work,
committed on its own.

## Log

### 2026-12-28

- state: draft → done (claude-code)
- The ui-kit's .pane-layout (sdk 2043f7e): from 64rem an app shell, each child of the layout its own scroll container, top bar, rail, tabs and crumbs fixed; the filter pages' flex: none scoped to pages with a filter layout. wim's item page and dsm's notice page use it (kernel 26ba5924); under 64rem the page scrolls as one, unchanged. Checked headless at 1440 and 1100, light and dark: wheel over the item scrolls it 1500px, the questions stay at 0, then the questions scroll and the item stays; the window never moves; 390 and 900 scroll as one page. Items list, Events, a document, a unit, Home, a space and Skills lay out as before; no page errors. New wim test (questions_test: the two panes); wim's plugin suite: only main's own failure; dsm's suite errors on main too (its questions page not a kind in the test image), so the notice page is unchecked in a browser (no store here has notices). Takes effect at the next anfs ui restart.
