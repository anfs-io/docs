---
type: review
description: "Phase 2a is built on the branch dill-phase-2a (sdk 6 commits, kernel 4), not merged: the item graph's map (Anfs::GraphLayout, Backlog.md's layoutFlow ported; Views::GraphMap), the peek, the DTCG tokens, Segmented and Empty; every suite as on main, the headless check all ok at both sizes and themes, the pages within 25% of main; the review, the merge and the accent's hue wait on the person."
created_at: "2026-12-30T10:08:13+08:00"
---

# Review: dill's phase 2a, as built

For [dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md), its Phase 2a plan;
elk's (anfs-m8uj0) Q4-Q7 and Q9. On the job `dill-phase-2a`'s branches, **not merged**: the person
reviews it first, on the job's own ui (`agm job cd dill-phase-2a kernel`; it runs on port 9293).

## What it is

- **The graph** (`/<org>/<space>/items/graph`, a tab beside Board): the store's open items as
  columns of distance (Now, 1 step away, ...), each chain in a band, the cards over the edges in one
  SVG (`Views::GraphMap` on `Anfs::GraphLayout`, Backlog.md 2.1.1's `layoutFlow` ported, its MIT
  notice kept). The list's sidebar filters it (`?unit=` is its Unit facet); each shown item's open
  prerequisites are pulled in and marked "Outside the filter", so a chain is never cut. Ready is the
  `state=ready` filter. A click or Enter selects a card, lights its path and edges, writes `?at=`
  (no round trip); the bar at the foot says why it is where it is and offers Show blocker. The
  independent items are a dense list under the map, the unresolved (a cycle) after them. Under 38rem
  of its own width the map is a stacked list, each card saying what blocks it.
- **The peek**: a click on an item's title (List, Board, the graph's bar and rows) opens it in a
  panel from the right (a native `<dialog>`, full width on a phone), `?item=<id>` in the address,
  Esc, x or the veil to close, the focus back on the link, Expand to its page. A modifier click is
  still a new tab. The item route answers the frame's request with the item alone.
- **The ui-kit's foundations**: the design tokens as DTCG 2025.10 data (`design/tokens/`, built
  into `tokens.css` by `bin/tokens`: paper, ink-2/3, line-soft, you, accent-strong, the radii, the
  motion), the caption and chip, `Views::Segmented` (the Items tabs), `Views::Empty` (the list's
  "nothing matches", Waiting's and Stats' empty states, the graph's).

## How it was proven

- **Tests**: the ui-kit 126 runs (main's 5 failures and 1 error, the same; RuboCop: main's 8
  offenses, none new); wim's plugin 139 runs (1 failure, main's dimple Q1); agm, core, dsm, fleet,
  pcm, pmm's plugins as on main; the ui's own suite 423 runs, main's 4 plus a telemetry test that
  passes alone (its exporters are shared). `node --test` for the graph's pure functions.
- **Headless** (Playwright's own headless shell, `scratch/headless/check.mjs`): 1440x900 and 390x844,
  light and dark; List, Board, the graph (all, `?unit=ui`, Ready), Waiting, Stats: no console error,
  no overflow; a card selected (`?at=`, its edges lit), Show blocker, Enter; the peek from the graph's
  bar (x closes) and from a row (Esc closes, the focus back), `?item=` on a load, Expand. 114 checks,
  all ok.
- **Timings** (the job's ui, warm, best of 3, ms; the API through the `anfs rpc` pipe, no anfsd
  cache; the machine's load about 10):

  | Page | main e3b8b0ab | branch | |
  |---|---|---|---|
  | /items | 1267 | 1477 | +17% |
  | /items/board | 75 | 77 | |
  | /items/graph | 11 (phase 1: one cached read) | 1461 | the list's read now: within 25% of /items |
  | /items/graph?unit=ui | 5 | 1392 | |
  | /items/anfs-m8uj0 | 3667 | 3975 | +8% |
  | /items?item=anfs-m8uj0 | 1293 | 1394 | +8% |
  | the peek's frame | | 3988 | the item page's reads |

## The screens

[The directory](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/):
[the list](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-01-items-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-02-items-390-dark.png),
[the board](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-03-items_board-1440-dark.png),
[the map](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-04-items_graph-1440-light.png),
[dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-05-items_graph-1440-dark.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-06-items_graph-390-light.png),
[a unit's, outside the filter](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-07-items_graph_unit_ui-1440-dark.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-08-items_graph_unit_ui-390-dark.png),
[Ready](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-09-items_graph_state_ready-1440-light.png),
[a card selected](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-10-graph-selected-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-11-graph-selected-390-light.png),
[the peek](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-12-peek-list-1440-light.png),
[dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-13-peek-list-1440-dark.png),
[from the graph](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-14-peek-graph-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-15-peek-list-390-dark.png),
[from the graph, on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-16-peek-graph-390-light.png).

## What is left, and what waits on the person

- **The review and the merge** (`agm job merge dill-phase-2a`: this space's approvals say the
  person's), then `anfs ui restart`.
- **The accent's hue**: "can move" (a ready card's tint, the lit path, the selection) is
  `--accent-strong`, an alias of `--primary`, which is the theme's near-black (white in dark): the
  map reads in greys. A hue of its own (Backlog.md's is a blue) is one token in
  `design/tokens/light.tokens.json` and `dark.tokens.json`.
- **Seen, not changed**: the peek waits on the item page's reads (about 4 s through the pipe here,
  a "Loading…" meanwhile; the live ui's anfsd cache is faster); a dependency that skips steps is a
  long horizontal line (Backlog.md's routing); the unfiltered map of this store is 149 cards.
- Fonts and the charts are phase 2b.
