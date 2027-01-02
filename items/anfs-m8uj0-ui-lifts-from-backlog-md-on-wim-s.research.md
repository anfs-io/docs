---
type: document
kind: research
created_at: "2026-12-28T17:02:05+08:00"
description: "Backlog.md 2.1.1's web ui is worth lifting as design, not code: Flow first (its maths is wim's depth and unblocks already, the page is missing), then the item peek, a Stats page on a new wim stats, and the board; the ui-kit lacks a Flow map, SVG charts, a peek, an Empty state and a paper/surface token level; ids, files, branches and its stats' lead time are not lifted."
generated: {by: claude-code, at: "2026-12-28T17:30:00+08:00"}
---

# Research: ui lifts from Backlog.md 2.1.1 for the ui-kit and wim's pages

For [elk (anfs-m8uj0)](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.md). The person finds
Backlog.md's web ui slick and well designed and wants its screens lifted into anfs's ui-kit and
wim's ui plugin, and named Flow the most helpful page of all. The page-by-page table this
started from is part 8 of [lamb's research (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.research.md).

How it was read (2026-12-28):

- The live demo, <https://mrlesk.github.io/Backlog.md/backlog/#/board>, a read-only browser
  snapshot of Backlog.md's own backlog (361 tasks), in Playwright's own headless shell
  (chromium-headless-shell 1260, from the npx cache; no `channel`), at 1440x900, 900x900 and
  390x844, light and dark. Every request but GET was refused by the script, so nothing could
  persist. 43 screens of theirs, in [the directory beside this
  document](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/) (`bl-*.png`).
- The source at v2.1.1 (MIT, "Copyright (c) 2025 Backlog.md"), `src/web` (135 tsx, Tailwind 4 in
  CSS only) and the parts of `src/core` that feed Flow and Statistics.
- Ours: the ui-kit (sdk `ui-kit/`, vendored at bf3eeb2), wim's and dsm's ui plugins, `wim graph
  show --json`, `wim list --json`, `rsm activity show`, dsm's FORMAT.md 7.1; and the live ui at
  `http://127.0.0.1:9292/anfs/technical/items`, 10 screens (`anfs-*.png`).

Not reachable on the demo, read from the source instead: loading states (the snapshot embeds its
data, so nothing loads), the Overview page (read-only snapshots redirect `/` to the board),
editing, drag, toasts and the server-disconnected bar.

## 1. In one look

| # | Lift | Why | Ours today | Command first |
|---|---|---|---|---|
| 1 | Flow (part 2) | what can start now, and what each unlocks, in one map | `wim graph show`: the same maths, no store-wide page; an item's Mermaid graph | `wim graph show --json` gains three fields |
| 2 | The peek (3.1) | read an item without losing the list, a link that reopens it | the item page only | none: `wim show` |
| 3 | Statistics (part 4) | the store's pulse and bottlenecks on one page, every chart with its table | nothing; Home's tiles | `wim stats --json` (new) |
| 4 | The board's card and column (3.2) | a card that says priority, progress, questions and age at a glance | a Board without drag or lanes | `wim update` exists |
| 5 | Search or jump to (3.4) | one dialog for items, documents and decisions | wim's ⌘K command palette; dsm's Search page | `dsm search --json` exists |
| 6 | The frame and tokens (part 5) | two surface levels, three ink levels, mono metadata, one caption style | shadcn's neutral theme, one surface | none |

Our keys already go further than theirs (3.6): their web ui binds ⌘K, E, ⌘S and Esc; no `?` list,
no copy menu, no j/k. Lamb's L6 is ours already.

## 2. Flow: the lead

Screens: [the map](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png), [a card
selected](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-02-flow-selected.png), [a search
that leaves prerequisites outside the filter](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-03-flow-outside-filter.png),
[nothing matches](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-04-flow-empty.png),
[dark](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-05-flow-dark.png),
[phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-06-flow-narrow.png),
[900px](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-07-flow-900.png).

![Flow, the whole map](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-01-flow.png)

![Flow, BACK-760.3 selected: its path drawn, the detail bar names its blockers](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-02-flow-selected.png)

### 2.1 What it shows

The open tasks as columns of distance: Now (can start), 1 step away, 2 steps away. Each chain of
dependent tasks sits in its own band of rows, its edges drawn as curves from a card's right edge
to the next card's left. Under the map: Independent tasks (no edge either way) as a grid of the
same cards, then Unresolved (a cycle, a missing or archived prerequisite). A legend at the top
right counts Ready, In progress and Waiting. A bar stuck to the bottom of the page describes the
selected card: its link, why it is where it is ("Recommended · Holds 2 downstream", "Blocked by
BACK-760.2, BACK-753", "Makes BACK-544 ready"), its assignee and open questions, and a Show
blocker button. With nothing selected, the recommended task is.

### 2.2 How it is computed (`src/core/task-flow.ts`, `buildTaskFlow`)

1. The input is the open tasks with their readiness (`src/core/task-detail.ts`,
   `toTaskListItem`): for each, `started` (its status is not the first), `blockers` (unfinished
   dependencies), `missing` (dependencies naming no task), `archived` (an unfinished dependency in
   the archive) and `ambiguous` (its id is claimed by two files). Done and archived tasks carry no
   flow data.
2. The current filters (search, Filter panel, chips, Milestone) give the visible ids. Every
   visible task's prerequisites are pulled in after them, transitively, and flagged
   `outsideScope` ("Outside filter" on the card, in the waiting-for-you amber); dependents are
   never pulled in.
3. `assignSteps` is Kahn's topological order: a task is released once its last prerequisite has a
   step, and its step is `max(blocker.step) + 1`, 0 with none: the longest chain before it. A task
   in a cycle, or with a missing, archived or ambiguous dependency, keeps `step: null` and goes
   to Unresolved.
4. `downstreamCount`: every task reachable through dependents. `immediateReadyIds`: the
   dependents whose only blocker is this task and that have not started (what finishing it makes
   ready).
5. The recommendation: of the unstarted step-0 tasks, the highest priority, then the most
   `immediateReadyIds`, then the most `downstreamCount`; none when the first two tie.

### 2.3 How it is laid out (`src/web/lib/flow-layout.ts`, `layoutFlow`)

- A fixed grid: card 194x84 px, 40 px between columns (a column is 234 px), 98 px a row, 36 px of
  header. x is `step * 234`.
- Nodes are split three ways: stalled (`step: null`), connected (any edge), independent. The
  connected ones are walked into chains (connected components over both directions), the
  recommended task's chain first, so unrelated chains never interleave.
- Within a chain, sorted by step, each card's y is centred on its parents' y. A fork reserves
  rows first: walking the tasks in reverse, a parent's `rows` is the sum of its single-parent
  children's, so its children get room to sit side by side. Each column keeps a next free row.
- A connector is a cubic Bezier from the parent's right edge to the child's left (`C bend+24,y
  end-24,dest end-3,dest`), with a 2.5 px dot where it lands. One that skips a column runs
  straight first, and when that straight run would cross a card it drops to a free row under the
  chain, runs along it and rises (`h16 V<bottom-7> H<bend> h16 V<dest>`).
- `selectedPath(id)`: the task, all its ancestors and all its descendants, walked separately so a
  sibling is never lit.

### 2.4 How it is drawn (`src/web/components/TaskFlowView.tsx`, `styles/task-flow.css`)

- One relative box sized to the layout, an SVG of the edges behind, the cards as absolutely placed
  `<button>`s on top, inside a horizontal scroller. Column headers are plain `h3`s with a count
  chip ("Now 9").
- A card: a 9 px status dot (ready: filled teal; in progress: half-filled blue; waiting: an empty
  ring), the mono id, priority bars and the acceptance-criteria ring at the right, the title
  clamped to two lines. A ready card has a 9% teal tint; hover and the selected path a 55% teal
  border; the selected card a 2 px teal ring and a 15% tint (`aria-pressed`). Edges on the path
  are 2 px teal, the rest 1.25 px at 60% of ink-3.
- Under 38rem of its own width (a container query, not the viewport), the map becomes a static
  list: columns stacked, the SVG hidden, and each card gains "Blocked by ..." in text, so no
  meaning is lost with the lines ([phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-06-flow-narrow.png)).
- In a workspace view (several projects), independent tasks become a dense list of rows.

### 2.5 Interactions

- Click or Enter on a card selects it (no navigation); the detail bar's link opens the task
  (its peek). Show blocker selects the first blocker, focuses it and scrolls it into view.
- The legend and the detail bar are `aria-live="polite"`.
- Filters are the Tasks page's (search, Filter, chips) plus a Milestone select; the counts in the
  title become "82 of 361". No zoom, no pan, no drag: the map scrolls.
- Empty: "No open tasks", or "No tasks match these filters" when a filter hid them all.

### 2.6 What makes it work (the ux-design principles)

- One question, one screen: what can start now, and what does each thing unlock. Distance is
  position (columns), not a badge to decode.
- The recommendation is computed and explained in words, never a bare star.
- Progressive disclosure: the map shows shape; one click lights a path and the bar says why.
- Colour has one job: teal means "can move"; state is a dot's shape (filled, half, ring), so it
  reads without colour.
- A filter never leaves a dangling edge: prerequisites stay, marked "Outside filter".
- It degrades to a list on a phone, with the edges as text.

### 2.7 What we have for the same job

![Ours: an item's Mermaid graph, unreadable at real size](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-07-item-graph.png)

- wim's item page draws the item's graph both ways as a Mermaid flowchart (`ui/views/items_graph.rb`)
  plus a list of layers. On a real item (anfs-xd44, unblocks 16) the boxes are 70 px wide and the
  text unreadable ([screen](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-07-item-graph.png)).
  There is no store-wide or unit-wide page.
- The maths is already ours. FORMAT.md 7.1 (anfs-rbv2c) cites Backlog.md's Flow, and `wim graph
  show --json` gives most of what Flow reads:

| Flow reads | wim today | Gap |
|---|---|---|
| `step` (longest chain before it) | `depth`: "the longest chain of open items before it" | none |
| `downstreamCount` | `unblocks` | none |
| `blockers` | `blocked_by` (unsatisfied `after:` entries) | none |
| `started` | `progress: active`, from git (a branch with the item's commits) | none; ours is honest |
| ready vs waiting | `state` (draft, ready) and `blocked` | we have one more state: draft (112 of the 149 open items with an edge) |
| cycle, missing | `cycle`; a missing or uncloned store's entry "never satisfied", counted as a step | wim refuses a cycle (`[lint: cycle]`), so Unresolved holds only missing and unreachable entries |
| archived blocker | a `dropped` entry is satisfied | none: dropped means "no longer waited on" |
| `immediateReadyIds` | not derived | add `ready_next` |
| recommendation | `wim list --unblocked`'s order: ready, not blocked, by priority, then unblocks, then oldest | the head of that list; priority is unset on most items, so unblocks decides |
| `outsideScope` | `--unit u` already adds the open items they wait on | add `in_scope` per row |
| independent tasks | `graph show` lists only items with an edge | add `--all` (every open item) |
| open questions | `.qa.yml` (dsm), `needs` | none: a `you` mark, as the Board's |
| another store's prerequisite | `store`, and Mermaid draws it as its own node | none; Backlog.md has no such case |
| live change | the ui's SSE page updates (`turbo_stream_source`) | none |

- The event log (`rsm activity show`: the window's commits by trailer, items done, dropped and
  added, what waits on the person) is not Flow's input; it feeds Stats (part 4).

What to build: three fields on `wim graph show --json` (`--all`, `ready_next`, `in_scope`, with
bats), then a Flow tab beside List, Board and Waiting on you. The layout is server-side Ruby (a
port of `layoutFlow`, the MIT notice on the file), cards and edges as Phlex HTML and SVG; one
Stimulus controller selects a card and lights its path from ids written into the cards
(ancestors and descendants precomputed), and puts `?at=<id>` in the URL. Draft cards get our
dashed state icon; a Ready-only toggle hides them. The phone falls back to the stacked list as
theirs does.

## 3. The other screens worth lifting

### 3.1 The item peek and page

![The peek: the board stays under it](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-30-peek.png)

Screens: [dark](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-31-peek-dark.png),
[phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-32-peek-narrow.png),
[expanded to the page](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-33-task-page.png),
[a bad link](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-34-bad-task-link.png).

- `?task=<id>` on any page opens a panel from the right, `clamp(32rem, 56%, 44rem)` wide (full
  width on a phone); the page beneath stays mounted and inert, behind a 4% veil (35% in dark).
  Esc, the ×, or a click on the page closes it and focus returns to the card that opened it.
  Expand turns it into the full page (`/board/<id>/<slug>`), Collapse back.
- Inside: breadcrumb, title, a two-column property grid (Status, Priority, Assignee, Type, Labels,
  Milestone, Dependencies) with icons, mono created and updated dates, then the body parts under
  one caption style (DESCRIPTION, ACCEPTANCE CRITERIA 0/4).
- A link to a task that does not exist shows a dismissible notice at the top centre ("Task
  NOPE-99999 was not found") over the page it would have opened on.
- Why it works: the list keeps its scroll and selection (working through a queue); the URL is
  shareable; one motion (240 ms in, 170 ms out, reduced motion respected).
- Ours: the item page only ([screen](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-06-item.png)), a
  full navigation away from List or Board. xhlj's option B ("Space opens a side peek") was never
  built.
- Build: `?item=<id>` on List, Board and Flow opens a native `<dialog>` holding a Turbo frame of
  the item page's body (the same component, `Views::Item`), Esc and focus return as theirs. No
  command needed.

### 3.2 The board

![The board](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-20-board.png)

Screens: [Ready only](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-21-board-ready.png),
[milestone lanes](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-22-board-lanes.png),
[the filter panel](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-23-board-filter.png),
[nothing matches](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-24-board-nomatch.png),
[dark](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-25-board-dark.png),
[phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-26-board-narrow.png).

- The card, top to bottom: priority bars and the mono id, at the right an open-questions chip
  (amber) and the acceptance-criteria ring with `n/m`; the title (two lines at most); chips
  (type outlined, labels filled, three then `+N`); a hairline, then the relative date at the left
  and the assignee in mono at the right. Every card has the same five rows, so a column scans.
- The column: a tinted well (`surface-2` at 70%) with its status mark, name and a count chip; it
  scrolls on its own. Drag between columns (a dashed teal drop zone), multi-select with Cmd or
  Shift, a quick add at the column's foot. Lanes by milestone are a toggle.
- The toolbar is one row: List / Board / Flow (a segmented control that keeps the query), Ready,
  Milestone lanes, search, Filter; under it chip filters (+ Priority, + Assignee, + Label). The
  page title carries the count and, at the right, overall progress (85%, 308 of 361).
- Ours ([board](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-02-board.png),
  [dark](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-03-board-dark.png),
  [phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-04-board-narrow.png)): five
  columns from wim's states and git (Active, Ready, Blocked, Draft, Done), cards with id, alias,
  P0/P1, `you`, blocked, title, unit, progress and "Waits on ...", the filter sidebar beside. No
  drag, no lanes; S changes a selected card's state. Our cards vary in height and order of rows;
  the title runs to six lines.
- Lift: the card's fixed anatomy (the title clamped, the meta row at the foot), the count chip,
  the column well, lanes by unit (by epic after crag, anfs-e1zqi), drag that calls `wim update
  <id> state=` over RPC (Active stays read-only: it is git's).

### 3.3 The list

![The list](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-40-list.png)

[Nothing matches](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-41-list-nomatch.png),
[phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-42-list-narrow.png).

- Grouped by status, each group a collapsible bar with its mark and count; the final group starts
  closed. A row is a fixed grid: priority, id, status mark, title, then details (labels, the
  progress ring, assignee, date) that wrap to a second line below 64rem of the list's own width.
- Ours ([list](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-01-items.png)) is a
  sortable table with facets, paging and Group by; it is stronger for 993 items. Lift only the
  row's container-query wrap and the mono metadata; keep our table.

### 3.4 Search or jump to

![Search](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-51-search-results.png)

[Opened](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-50-search-open.png),
[nothing found](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-52-search-none.png).

- The sidebar's search field is a button with `⌘K` in it; it opens a dialog near the top (12vh),
  640 px wide: a field, results grouped by kind (Tasks, Docs, Decisions) under one caption style,
  each row a status mark, the mono id in a fixed width, the title. Arrows move, Enter opens, Esc
  closes; 200 ms debounce, 15 results; operators `status:`, `label:`, `assignee:`.
- Ours: dsm's Search page ([screen](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-08-search.png))
  with facets and snippets, the top bar's search field going to it, and wim's ⌘K, which is a
  command palette over the selected row ([screen](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-10-palette.png)).
- Lift: a dialog in the ui-kit's Shell over `dsm search --json` (a Turbo frame of results),
  landing on the Search page for more. ⌘K is taken by wim's palette: Q12 settles it.

### 3.5 Documents, decisions, units, settings

[Milestones](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-60-milestones.png),
[one open](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-61-milestones-open.png),
[Docs](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-62-docs.png),
[a doc](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-63-doc.png),
[Decisions](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-64-decisions.png),
[a decision](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-65-decision.png),
[Proposed, none](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-66-decisions-empty.png),
[Settings](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-67-settings.png).

- A record page: a 720 px reading column (14.5px/1.65, 70ch lines) and a sticky 280 px aside with
  "On this page" (the headings) and the properties; the aside folds away. Decisions are filtered
  by tabs (All, Proposed, Accepted, Rejected, Superseded) with one badge style per status
  (proposed amber, rejected red, superseded dashed).
- Settings is a read-only `dl` in captioned groups: the plainest possible view of config.
- Ours: dsm's Documents and document pages have the text and relations both ways, no outline. The
  "On this page" aside is worth lifting into the ui-kit's Markdown view; a unit's page could take
  the milestones page's progress bar per epic.

### 3.6 The frame, narrow widths, keys

[Sidebar folded](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-70-sidebar-collapsed.png),
[the phone's drawer](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-71-nav-narrow.png).

- The page is a white panel with a 12 px radius floating on a blue-grey paper, 8 px from every
  edge; the sidebar (224 px, 64 folded, remembered) sits on the paper. Below 64rem the sidebar is a
  native `<dialog>` drawer from the left. The page header is fixed; only the board or list
  scrolls.
- Keys in their web ui (complete): ⌘K search; arrows, Enter, Esc in it; E to edit and ⌘S to save
  a task; Esc closes a panel or clears a selection; Enter or Space opens a card; arrows move
  through the heatmap's days. Ours ([the `?` list](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/anfs-09-keys.png)):
  j/k, Enter, `/`, `?`, Esc, S, P, ⌘K, ⌘., ⌘⇧., `[` `]`. Nothing to lift but E for the peek's
  edit, when editing comes.

## 4. Statistics

Screens: [Pulse & flow](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-10-stats-pulse.png),
[Bottlenecks & aging](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-11-stats-bottlenecks.png),
[Delivery & rigor](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-12-stats-delivery.png),
[Workload & hotspots](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-13-stats-workload.png),
[Show data](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-14-stats-show-data.png),
[14 days](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-15-stats-14d.png),
[dark](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-16-stats-dark.png),
[phone](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-17-stats-narrow.png).

![Statistics, Pulse & flow](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-10-stats-pulse.png)

![Statistics, Bottlenecks & aging](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research/bl-11-stats-bottlenecks.png)

### 4.1 The page

- Four tabs (a fifth, Portfolio, in a workspace), the Bottlenecks tab carrying a count (8); a
  window picker at the right, 14d, 30d, 90d, All, a segmented mono control. Both are in the URL
  (`?tab=`, `?days=`).
- Pulse & flow: NOW, four live tiles (Waiting on you: questions, decisions, drafts; Blocked;
  Execution risk: collisions, stale work in progress, overdue; Ready now: unassigned, active),
  each a title, a big mono number in its tone, a mono breakdown. SELECTED PERIOD: six figures in a
  row (total, completed, remaining, in progress, weekly pace with a sparkline, median lead time),
  then one stacked bar of the open work by stage with its legend. Then throughput and open scope,
  the activity rhythm (16 weeks), priority by stage, status distribution, recently created and
  updated.
- Bottlenecks & aging: highest-leverage unblockers (a ranked list, each with "1 ready next" and
  "Unblocks N" chips and a bar), waiting on human input (questions, proposed decisions, median
  answer time), completed lead time and active WIP age as histograms with median and P85 chips,
  and Project health: Blocked, Stalled (>14 days), Stale (>30 days), Overdue as toggled lists.
- Delivery & rigor: milestones and pace ("AT RISK"), task types (a donut and a ranked list beside
  it), core loop rigor (three gauge rings), documents and decisions counts.
- Workload & hotspots: open work per assignee (stacked bars by stage), top labels (remaining vs
  completed), codebase hotspots (paths, open and total tasks touching them).

### 4.2 How the charts are built (`src/web/components/charts/`, `StatisticsSections.tsx`)

All hand-written SVG and flex boxes; no chart library.

- `scales.ts`: `niceAxisTicks` (1-2-5 steps, about four ticks), `formatChartNumber` (1.2k, 15k,
  1.2M), the donut arc maths. About 100 lines, worth porting as is.
- `StackedBar`: a flex row, each segment `flex-grow: value`, `min-width: 4px`, a 2 px gap
  (`gap-0.5`) between fills, a `title` per segment, the row `role="img"` with an `aria-label`
  listing every value. Clickable segments are buttons.
- `TrendComboChart`: created and completed as paired bars in a top panel, open scope as a line
  with an area in a second panel under it, sharing the x axis: two scales, never a dual axis.
  Hover writes the period's figures into a text line above the chart ("2026-12-28 · +0 / -0 ·
  Open scope: 53") rather than a floating tooltip.
- `ActivityHeatmap`: 16 weeks by 7 days, one hue (accent) at four opacities (.28, .52, .78, 1)
  over an empty `surface-2`, a Less to More legend; the days are focusable and the arrow keys move
  between them.
- `HistogramChart`: fixed buckets (<1d, 1-3d, 4-7d, 8-14d, 15-30d, 30d+), the count above each
  bar, the long buckets in the blocked red.
- `Sparkline`, `GaugeRing`, `DonutChart`, `TreemapChart` (Portfolio), `StackedMatrixChart`.
- Every chart has Show data: a toggle (`aria-expanded`) that puts its table under it.
- The numbers are computed in the browser from the tasks' front matter (`src/core/statistics-*.ts`).
  A task's completion time is its `updatedDate` when its status is final, so the median lead
  time reads 0.4 h: any later edit moves it. Collisions and hotspots come from `modified_files`
  an agent writes into the task.

### 4.3 Read against the dataviz skill

- Good, and to keep: a form per job (tiles for single numbers, a ranked list for leverage,
  histograms for ages, a heatmap for rhythm); one axis per panel; a table view for every chart;
  a single-hue sequential heatmap; 2 px gaps in stacked bars; identity never colour alone in the
  stage bar (order plus legend plus `aria-label`); values in text inks.
- Not to keep: the donut (a ranked bar list says it better, and they show one beside it anyway);
  gauge rings for single percentages (a tile does it); the stage palette. Run through the
  skill's validator, the four stage colours (#008A93 in progress, #0E7B54 ready, #B3261E blocked,
  #0E3149 done, light, on white) fail: in progress and ready are ΔE 9.5 apart for normal vision
  (the floor is 15), ready and blocked 7.2 under deuteranopia. The dark set passes separation.
  Ours must be chosen and validated with the skill, against our surfaces.

### 4.4 What our ui would gain

- wim's Stats page (per store, per unit): the NOW tiles map to what we have and better (Waiting
  on you is `needs: person` plus open questions; Blocked is `blocked`; Ready now is `wim list
  --unblocked`; Active is `progress: active` from git). Each tile links to the filtered List.
- Honest times: started is the item's first commit with its trailer, finished its close (or its
  last merge), so lead time and work-in-progress age come from git, not an edited date. Answer
  time from the `.qa.yml` answers' times.
- Highest-leverage unblockers is `wim graph show` sorted by `unblocks` with `ready_next`: the
  same field Flow needs.
- Hotspots from git: the paths each item's commits touched (trailers), so nothing is written by
  an agent; overlapping open items warn in agm (lamb's L8).
- Home (the dashboard): the NOW tiles for every store a person sees, beside the attention list;
  `StatTile` exists.
- rsm's reports: the same facts from one place. `wim stats --json` and `rsm activity show` should
  share their counting (items done, added, dropped in a window), so a weekly report's numbers are
  the page's; a report may carry the throughput and lead-time tables (charts are the ui's).

What to build: `wim stats --json [--unit u] [--since 14d|30d|90d]` (bats with a fixture store and
its git), then a Stats tab in wim's plugin; the chart components in the ui-kit (part 6).

## 5. The patterns underneath

### 5.1 Tokens (`src/web/styles/source.css`, `@theme static`)

| Role | Theirs, light / dark | Ours (ui-kit `public/app.css`) |
|---|---|---|
| page (paper) | #F2F5F7 / #08121B | `--background` white / oklch(0.145): one level only |
| panel (surface) | #FFFFFF / #0D1A26 | `--card` white / oklch(0.178) |
| well, chips (surface-2) | #EDF1F4 / #132433 | `--muted-surface` oklch(0.97) / (0.269) |
| hover | #EAEEF2 / #182C3D | `--accent-surface` |
| line, line-soft | #D6DEE5, #E6EBEF / #22384C, #172A3B | `--border` only |
| ink, ink-2, ink-3 | #0E3149, #455E75, #54687A / #E4EDF3, #A9BBC9, #8499AA | `--foreground`, `--muted-foreground`: two levels |
| accent-strong (motion, focus) | #008A93 / #00C0C9 | `--primary` near-black: "the one accent, never a status" |
| you (waits on a person) | #8A5200 on #FDF1DA / #F2B552 on #2E2410 | `--warning`; the `you` amber dot on items |
| blocked | #B3261E on #FBE6E3 / #F28B82 on #36171A | `--destructive` |

- Their rule (in the CSS): text 4.5:1 on paper, surface, surface-2 and hover in both themes;
  marks 3:1. Hex, because Mermaid cannot read `oklch()`: the same applies to our diagrams.
- Dark mode is a token swap only: components never write `dark:`. Ours already work that way
  (`light-dark()`).
- Type: Geist and Geist Mono (OFL), self-hosted, ligatures off; 13 px the body and control size,
  11-12 px metadata, 22 px page title, 26 px record title; mono for every id, count, date and
  assignee. Ours: system-ui 14 px, mono only in code.
- One caption style, `section-caption`: mono 11 px, uppercase, 0.08em tracking, ink-3. It does more
  for the page's calm than any colour.
- Radii: panel 12, control 8, chip 5; `rounded-full` banned. Ours: one `--radius` 0.625rem and
  derived steps.
- Shadows: cards `shadow-2xs`, popovers `shadow-lg`, panels `shadow-xl`, dialogs `shadow-2xl`.
- Controls: 32 px or 26 px high, two sizes only.

### 5.2 Layout

- The floating panel on paper (3.6); a fixed page header with only the content scrolling (ours
  does this for list pages already); `panel-gutter` (8 px, 20 px from `lg`) as the one side
  padding of headers and rows.
- Container queries for rows, cards and Flow, so a pane narrows a row, not only the viewport.

### 5.3 Components (theirs, by job)

Status mark (shape: ring, pie by position, disc with a tick, dashed when unknown); priority bars
(three heights); the count chip; the segmented control with a sliding thumb; chip filters; the
filter panel; the peek; the search dialog; the Flow card; the tile; the stacked bar and the other
charts; the caption; the Empty text with its next step; the dismissible notice.

### 5.4 Motion (`styles/motion.css`)

- Three easings: out-expo `cubic-bezier(0.16,1,0.3,1)` to enter, in-quart to leave, a spring for
  the checkbox.
- Durations by kind: popover 140/100 ms, dialog 185/135, sheet 240/170, backdrop 200/170,
  collapsible 180/140, page 140; exits always shorter than entries. Presence waits for
  `animationend` before removing the node.
- `prefers-reduced-motion` turns all of it off, in CSS and in JS.
- Card travel (a card flying to its new column when another session changes its status, 850 ms,
  only when idle and visible): delightful and costly; not first.

### 5.5 Empty, loading and error states

- Empty copy says what is empty and, where it can, what to do: "No tasks match these filters"
  with Clear filters in the toolbar; an empty project offers "Copy agent prompt" and "Create first
  task". Ours says the same kind of thing in `p.muted` lines; no Empty component.
- Loading: column skeletons in the board's shape, pulse bars for rows and counts. Ours:
  `Views::Loading` (skeleton lines).
- Errors: a page-level card with Retry and a disclosure for the details; a top bar when the
  server drops ("Server disconnected", Retry). Ours: `Views::Failure` alerts with the command to
  run; the stale banner; the offline page.
- Toasts: one ink pill top right. Ours: `PluginFlash`, inline; enough.

## 6. Onto our stack

| Pattern | ruby_ui or ours | The ui-kit lacks | Build |
|---|---|---|---|
| Flow map | none (custom Phlex + SVG) | a layout and an edge drawer | `Views::FlowMap` and `Anfs::FlowLayout` (the port), a `flow` Stimulus controller |
| Detail bar | `Button(:outline)` | a sticky footer bar | part of FlowMap |
| Peek | native `<dialog>` + Turbo frame (ruby_ui's `Sheet` needs its controller, unused here) | a peek | `Views::Peek` and a `peek` controller (open on `?item=`, Esc, focus return) |
| Search dialog | native `<dialog>` + Turbo frame; `Command` needs fuse.js and client data | a global dialog in the Shell | `Views::SearchDialog` in Shell |
| Tabs, window picker | `PageTabs` (links, one URL each) | a segmented control | `Views::Segmented` (links; the thumb in CSS) |
| Tiles | `StatTile` | a tone on the number, a breakdown line | extend `StatTile` |
| Stacked bar | `Views::Bar` | gaps, legend, `aria-label` | extend `Bar` |
| Sparkline, histogram, heatmap, trend panels | none (`Chart` is Chart.js: client JS, no server render) | every one | `Views::Charts::*` in Phlex SVG, `Anfs::Scales` (the port of `scales.ts`) |
| Show data | `<details>` + `Table` | none | a `ChartFrame` wrapper: caption, legend, Show data |
| Status mark, priority bars | wim's state icons already shapes | priority as bars | keep ours; add bars for P0-P4 |
| Count chip, caption | `Badge(:outline)`; a CSS class | the caption utility | `.caption` and `.chip` in `app.tailwind.css` |
| Empty | `Empty` (`EmptyTitle`, `EmptyDescription`, `EmptyContent`), unused | one Empty used everywhere | adopt in ListTable's "nothing matches" and the plugins' |
| Two surface levels, three inks | tokens | `--paper`, `--ink-3`, `--line-soft`, `--you` | tokens in `app.css` (Q9) |
| Motion tokens | CSS | easings and durations | `--ease-*`, `--dur-*` and the reduced-motion block |

Order:

1. wim: `graph show --json --all`, `ready_next`, `in_scope` (bats). Then Flow in wim's plugin,
   with `FlowLayout` and `FlowMap` in the ui-kit (Minitest on the layout's positions and edges,
   the plugin's route test, the headless check at the four sizes and both themes).
2. The peek on List, Board and Flow (no command).
3. The ui-kit's foundations Stats needs: tokens and caption (Q9, Q10), `Segmented`, `ChartFrame`,
   the chart components, `Empty`.
4. `wim stats --json`, then the Stats tab; Home's NOW tiles.
5. The board: the card's anatomy, lanes by unit, drag over RPC.
6. The search dialog in the Shell.
7. Waiting on you: proposed ADRs and old drafts (lamb's L7).
8. Overlap in agm from trailers (lamb's L8).

## 7. What not to lift

- Task ids with a prefix and zero padding, the duplicate-id repair modal, ambiguous-id notices:
  their model's consequences (counter ids in files); our ids are random and unique per store.
- The file layout: drafts, archive and "Clean up old tasks" moving finished work off the board,
  the Completed and Archived tabs. Our states and `done` already say it; nothing moves.
- Cross-branch dashed cards, branch indexing, auto-commit: we read progress from git trailers.
- Open in editor, the file viewer and list, `modifiedFile:` search, `modified_files` hotspots:
  written by agents into the task; ours come from commits.
- The initialisation screen, the folder choice; Groma's architecture page (an iframe of their
  map); i18n and the language switcher; the version in the sidebar's foot.
- Milestones as files and milestone lanes: our units and epics (crag) fill that place.
- Definition of Done defaults and acceptance-criteria rigor rings: venture's guards (anfs-pfjaa)
  and our tasks count.
- The statistics' lead time from `updatedDate`; the donut and gauge charts; the stage palette
  (4.3).
- Their React components and WebSocket: we take designs and small maths, not code.

## 8. Licence

- Backlog.md is MIT, "Copyright (c) 2025 Backlog.md" (its `LICENSE`). Code copied or ported (the
  Flow layout, the step assignment, `scales.ts`, a chart's geometry) keeps the notice: the
  copyright line and the permission text in a header comment of each ported file, and a line in
  the ui-kit's README naming what came from where.
- A lifted design (a layout, spacing, a colour role, a page's composition) needs nothing.
- Geist and Geist Mono are the SIL Open Font License 1.1 (Copyright 2026 The Geist Project
  Authors): bundling them means shipping `OFL.txt` beside the fonts and not selling them alone.
- These screenshots are of a public MIT project's demo, kept here as research; nothing of them
  ships.
