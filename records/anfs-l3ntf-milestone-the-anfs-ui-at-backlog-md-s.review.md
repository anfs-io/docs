---
type: document
kind: review
description: "Phase 2a is built on the branch dill-phase-2a (sdk 7 commits, kernel 6), not merged: the item graph's map (Anfs::GraphLayout, Backlog.md's layoutFlow ported; Views::GraphMap), the peek, the DTCG tokens, Segmented and Empty; every suite as on main, the headless check all ok at both sizes and themes, the pages within 25% of main; colour added after (an accent of its own, A the logo's indigo set, B teal and C blue shown; the states' roles, AA in both themes); the review, the merge and the accent's choice wait on the person. Phase 2b so far (job dill-phase-2b, port 9303, not merged): the faces, the board's card and lanes, the peek's state buttons, Search or jump to (⌘K), the Stats tab drawn; the first load's fix merged on main."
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

## Colour (the preview "read like an old newspaper")

Added on the branch after the first review (sdk 048047f, kernel d8895fb8): the primary was the
theme's near-black, so links, the selected tab, focus and "can move" were grey.

- **An accent of its own**: the tokens' resolver has an accent modifier
  (`design/tokens/accent/{indigo,teal,blue}.tokens.json`); the themes' `primary`, `ring` and
  `sidebar-primary` name it. Each is 4.5:1 on paper, background and card in both themes, and a
  primary button's text 4.5:1 on it (tokens_test).
- **The states' roles** (`--state-ready` green toward teal, `-active` amber, `-blocked` red,
  `-waiting` slate, `-done` muted): the map's cards (a 3px left edge, ready tinted), its marks and
  legend, and the list's state marks. Each 4.5:1 on paper, background, card and muted, light and
  dark. Ready, active and blocked pass the dataviz validator's CVD (deutan, protan, tritan) and
  normal-vision checks on both surfaces (the light ΔE 8.1, the dark 10.4 at worst). The shape still
  says the state (ring, half, bar, dashed, filled), so colour is never alone.
- **Blocked is its own state on the map** (it was "waiting"): wim graph's own row says it.

The three accents, 1440 wide (the same tokens, only the accent differs):

- **A, indigo** (the logo's `#4338ca`; indigo-400 in the dark), set: [graph, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-A-indigo-graph-light.png), [graph, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-A-indigo-graph-dark.png), [list, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-A-indigo-list-light.png), [list, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-A-indigo-list-dark.png).
- **B, teal** (teal-700; teal-400 in the dark): [graph, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-B-teal-graph-light.png), [graph, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-B-teal-graph-dark.png), [list, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-B-teal-list-light.png), [list, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-B-teal-list-dark.png). Close to ready's green:
  the selected card and a ready one read alike.
- **C, blue** (blue-600; blue-400 in the dark), Backlog.md's family: [graph, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-C-blue-graph-light.png), [graph, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-C-blue-graph-dark.png), [list, light](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-C-blue-list-light.png), [list, dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2a-colour-C-blue-list-dark.png).

**To switch**: in the sdk worktree, `ui-kit/bin/tokens --accent teal` (or `blue`), then
`containers/ui/bin/vendor-ui-kit <sdk worktree> --worktree` in the kernel's and restart the job's
ui; to make one the default, the resolver's `"default"` in `design/tokens/anfs.resolver.json`.

## What is left, and what waits on the person

- **The review and the merge** (`agm job merge dill-phase-2a`: this space's approvals say the
  person's), then `anfs ui restart`.
- **The accent: A, B or C** (Colour, above). A, the logo's indigo, is set and live on 9293.
- **Seen, not changed**: the peek waits on the item page's reads (about 4 s through the pipe here,
  a "Loading…" meanwhile; the live ui's anfsd cache is faster); a dependency that skips steps is a
  long horizontal line (Backlog.md's routing); the unfiltered map of this store is 149 cards.
- Fonts and the charts are phase 2b.

## Phase 2b, as built (job dill-phase-2b, merged)

Built in the coordinator's order for the person's showing (2026-12-30): the first load, the board,
Search or jump to, Stats; each working before the next. On the job's branches (sdk 6 commits past
main, kernel 4), **not merged**: the person reviews it on the job's own ui, port 9303 (its header
says "Preview: not on the live bus").

- **The first load** (merged on main, its own small job `dill-warm`: kernel b1e9e7f6, sdk
  a80f09a; not pushed): the list's 10-12 s was each tool read in turn, after a restart and again
  after ten quiet minutes, when the cache let its reads go. `Anfs::Warmup` draws the Home and each
  organisation's home once after start; the ui-kit's `Anfs::ReadCache` serves a read up to a day
  old while it reads it again (writes, a command's end and the bus's events still clear it). The
  live ui takes it at its next `anfs ui restart`.
- **The faces**: Geist and Geist Mono, self-hosted with their OFL; mono for ids, counts and dates.
- **The board** (elk Q14): Backlog.md's card (the id, its name and priority, its tasks; the title in
  two lines; the marks and tags as chips; a foot with its unit, `?n` open questions and progress),
  each column's count a chip, **Lanes by unit** as a view (`?lanes=unit`); no drag: the peek has
  the item's other states as buttons (a PATCH of `state=`, wim update over RPC; pressing one
  changes the store).
- **Search or jump to** (elk Q12): ⌘K on any page opens a dialog over dsm search (its page answers
  the `jump` frame: the results by kind, five each, then All results); arrows and Enter; with a
  list row selected, wim's commands are its first group; `/` stays the page's filter.
- **Stats** (elk Q8, Q11, Q15): Pulse (four tiles, each the list filtered; the window's figures with
  the weekly pace's sparkline and the open items' bar by state; the weeks' throughput and open
  scope) and Bottlenecks (what unblocks most with a bar each, what waits on human input, lead
  time's and work in progress's histograms, the times); every chart with its table (Show data), on
  `Anfs::Scales` and the Phlex SVG charts in `ChartFrame`.

**Proven**: the ui-kit's suite and RuboCop (main's 5 failures and 1 error, main's offenses only),
`node --test test/js` 83 pass, the ui's suite in its dev image (428 runs, main's 4 failures and 1
error), `bin/plugin-test` for wim (145 runs, main's dimple_Q1 failure only) and dsm (44 runs, main's
inbox failure only); the headless check on 9303 at 1440x900 and 390x844, light and dark (the list,
board, lanes, graph, waiting, both Stats views, the peek's buttons, ⌘K: open, results, Enter,
commands, Esc) all ok, no console error, no overflow. **Timings** (warm, best of 3, ms; main
5bb159af then 2b): Home 2941/2913, list 1289/1332, board 73/78, stats 5/5, search 7/8, waiting
28/30; none over 25%.

**Screens**:
[the board](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-01-items-board-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-02-items-board-390-dark.png),
[lanes by unit](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-03-items-board-lanes-unit-1440-light.png),
[the peek's state buttons](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-04-board-peek-1440-dark.png),
[⌘K](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-05-jump-board-1440-light.png),
[⌘K with a row selected](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-06-jump-commands-1440-dark.png),
[⌘K on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-07-jump-board-390-light.png),
[Stats, Pulse](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-08-items-stats-1440-light.png),
[dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-09-items-stats-1440-dark.png),
[Bottlenecks](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-10-items-stats-view-bottlenecks-1440-light.png),
[dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-11-items-stats-view-bottlenecks-1440-dark.png),
[Stats on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-12-items-stats-390-dark.png),
[the list in Geist](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2b-13-items-1440-light.png).

**Built next** (phase 2b's rest): job dill-phase-2c, below.

## Phase 2c, as built (job dill-phase-2c, merged, live)

2b's rest, each piece merged and the ui restarted as it passed:

- **The organisation's Home** in tens of milliseconds warm (was 3-7 s each load). Timed part by part,
  the cost was its root space's sections: wim's Work and dsm's Docs store each asked `dsm store
  show --space <org>`, which for a root with no docs store fails in about 3.5 s, and a failure was
  never kept. Both plugins keep it now (the ui-kit's `Plugin#cached`, public); the client's cache
  under anfsd's socket (KeptByVersion) is the ui-kit's ReadCache, served while the ui runs. Cold,
  just after a boot, it is about 21 s: the tools' serial calls behind it (anfs-6deiy).
- **Home's Items tiles**: a plugin declares `figures label, path { |org| [Figure] }` (ui-kit); wim's
  Items are `wim stats show`'s now for the store at the organisation's place: waiting on you,
  blocked, ready now, active, each a link to the list filtered (needs=person, blocked=yes,
  state=ready) or Stats.
- **`agm job overlap`**: the files two or more jobs change (each job's branch since it left main, and
  its worktree's uncommitted and new files), with the jobs and their items; a read (`overlap` an own
  verb in lib/anfs/verbs, JOBS a word of columns.yml). The Jobs page lists them by the jobs that
  share them, the most first.
- **Waiting on you** adds the decisions proposed (dsm's ADRs and the units', wim decision list), the
  drafts made more than a week ago, and a warning when jobs overlap; its four reads at once.
- Not built: Stats' Bottlenecks hotspots from the overlap (the warning on Waiting and the Jobs page
  carry it for now). The overlap is read by name until the SDK is generated again (its generator
  stops at `agm.session.wait`: two params named timeout, since the per-call time limit landed).

**Proven**: the ui's suite in its dev image (main's known failures only), `bin/plugin-test` for wim,
dsm and agm, the ui-kit's Minitest, agm's job.bats (49) and agm.bats, `anfs tool validate agm`
(columns, grammar and command-help pass but for the events' existing grammar row); the headless
check on the live ui at 1440x900 and 390x844, light and dark (Home, Waiting, Jobs): no console
errors, no overflow. **Timings**, live after a restart, warm: /anfs 0.04-0.08 s, items 0.05, graph
0.07, board 0.10-0.23, stats 0.01, waiting 0.04-0.06, jobs 0.01.

**Screens**:
[Home's Items tiles](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-01-org-home-figures-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-02-org-home-figures-390-dark.png),
[Waiting on you, whole](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-03-waiting-full-1440-light.png),
[on a phone](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-04-waiting-390-dark.png),
[the Jobs page's overlap](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-05-jobs-overlap-1440-light.png),
[dark](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review/2c-06-jobs-1440-dark.png).
