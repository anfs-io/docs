---
type: item
id: anfs-kygen
title: "Filter pages: sidebar and list scroll independently in a fixed page"
kind: task
state: done
unit_id: 8mw2aomzbf
repo_names: [kernel]
blocked_by_ids: [anfs-oyg9s]
created_at: "2026-12-18T16:01:26+08:00"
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

Added the same day (the person, through the coordinator), same pass:

- Activity's Events/Commands tabs go: Events and Commands are two places, each in the top bar and
  on the rail; no "Activity". Events at `/events`, Commands at their own path, old URLs redirected.
- The "Bus connected since …" line leaves every page: it is the tooltip of the top bar's bus dot
  (hover; a tap on a phone).

**Done when:** in a real browser at a desktop size, scrolling the sidebar does not move the list
and the reverse, the top bar and page header stay, the column header stays visible, pagination
is reachable, on /events, /items and /items?repo=rws/docs; at a phone size nothing broke.

## Log

### 2026-12-18

- (claude-code) Done: core/ui 0.20.0 (core bde19c6); stack untouched (chorus 0.21.0 works as is:
  plugin-spec 74, 0 failures).
  **Panes:** CSS only (`assets/app.tailwind.css`, unlayered, at `md`): `body:has(.filter-layout)` is
  the viewport's height, every element from `main` down to `.filter-layout` a column with
  `flex: 1 1 0; min-height: 0`, its siblings (heading, tabs, toolbar) `flex: none`; the sidebar and
  `.filter-main` are `overflow-y: auto` (`overscroll-contain`). In the list's pane the boxes around a
  table (`overflow-hidden`, ruby_ui's Table wrapper `overflow-auto`) become `overflow: clip`, so the
  pane is the header's scroller, and `thead th` is sticky, opaque, above the cells' links (z 15).
  `FilterFold` renders its arrow in a zero-height sticky line, so it stays beside the header; the
  list's pane has the gap as its padding (the arrow is not clipped) and takes it back into the page's
  margin when folded. Generic in core: chorus needed no change.
  **Scroll on Turbo:** a frame reload (filter, sort, page) starts the list at its top; the sidebar
  keeps its scroll (`filter_sidebar_controller.js` takes it at `turbo:before-frame-render` and gives it
  to the new sidebar; clamped when the new one is shorter); the stream's refresh (a morph) keeps both.
  **Chosen:** the pager at the list pane's bottom (scrolls with the rows); the count, Clear and the
  last day's summary scroll with the rows above the table (the rows get the height; the header
  sticks once they are past). **Phone** (< 768 px): unchanged, the page scrolls, the sidebar is a
  sheet. **Places:** Home, Work, System, Events (`/events`), Commands (`/commands`, `/commands/<id>`)
  in the top bar, the phone's tab bar (five tabs) and the rail; `/jobs` and `/jobs/<id>` answer 301
  to `/commands`, the query kept; crumbs Commands › the command, Events › the type; `commands`
  reserved for plugins. **Bus:** the dot is a button: its title is the state, since when (UTC) and
  what it means; a click or tap opens a popover with the same line in the viewer's time and a link to
  the events; no page has the line.
  **Verified in a real browser** (headless Google Chrome, Playwright from the npx cache), on a trial
  ui from the worktree and then the live ui: at 1440x900 on /events, /items and
  /items?repo=rws/docs, the wheel over the list moves only the list and over the sidebar only the
  sidebar, the window never scrolls, top bar and page head do not move, the header row and the arrow
  stay at the pane's top, the pager is at the pane's bottom (840-876 of 900); a box ticked keeps the
  sidebar's scroll, the list back at its top; a refresh morph keeps both; folded with the rail on, the
  arrow is beside the rail; /items/board scrolls in its pane; /, /system, /packages, /items/waiting
  scroll as pages as before. At 390x844: pages scroll, the sheet opens, the five tabs, the bus dot's
  tap opens its popover in view. No page errors. Tests: ui rspec 268 (0 failures, 8 pending as
  before), node --test spec/js 36, chorus plugin-spec 74, RuboCop clean.
  Found: anfs-hcn1g (an edit to views/events.rb breaks a development ui until a restart).
- (claude-code) Follow-up (the person): the count, Clear and the last day's summary leave the list's
  pane for the page's header, with the title, fixed above both panes. core/ui 0.21.0 (core 6aa2fa0),
  chorus 0.21.1 (stack 50ea2e2; its README: needs core/ui 0.21). `Views::FilterLayout` takes `head:`
  (a component or a proc), rendered inside the layout (the phone's Filters button reaches the
  controller) and above a new `.filter-panes` row (sidebar and list); inside the page's frame, so a
  filter's reload brings the new count. Events: title, Filters, count, Clear, summary, state line.
  Work (List and Board): the tabs, count, Clear, project, then the flash and selection bar; Waiting
  as before. The list's pane starts with the sticky header row, the fold arrow beside it.
  **Verified** in headless Google Chrome (Playwright from the npx cache), on a trial ui from the
  worktrees and then the restarted live ui: at 1440x900 on /events, /items, /items?repo=rws/docs the
  count and summary stay put while the list scrolls 600 px, the sidebar and list scroll each on its
  own, the window never scrolls; a ticked box updates the header's count and Clear, keeps the
  sidebar's scroll and puts the list at its top (/items/board too). At 390x844: the header wraps
  (title, Filters, count; the summary under), the page scrolls, the Filters sheet opens. No page
  errors. Tests: ui rspec 269 (0 failures, 8 pending as before), node --test spec/js 36, chorus
  plugin-spec 75, RuboCop clean.
