---
type: item
id: anfs-m8uj0
title: "ui lifts from Backlog.md on wim's commands: flow, peek, stats, board, search, waiting, overlap"
kind: plan
state: draft
unit: ui
after: [anfs-2nzpk]
needs: person
alias: [elk]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T11:26:06+08:00"}
---

# ui lifts from Backlog.md on wim's commands: flow, peek, stats, board, search, waiting, overlap

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q11, step (6) of Q8's order. The person finds Backlog.md's web ui
slick and well designed, wants its screens lifted into the ui-kit and wim's pages, and named its
Flow page the most helpful of all (2026-12-28).

The design write-up, with 53 screenshots (43 of Backlog.md's demo, 10 of ours), is
[the research](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research.md): Flow (its part 2), the
other screens (3), Statistics (4), the tokens, components, motion and states (5), the mapping
onto ruby_ui and the ui-kit (6), what not to lift (7), the licence (8).

## Spec

The designs of Backlog.md 2.1.1's web ui, lifted into anfs's ui as designs and small ported maths
(MIT notice kept), never as its code. Every page sits on wim's (or dsm's) commands: the command
first, tested with bats, then its page in wim's ui plugin, which only reads and writes through
RPC (the person's rule, 2026-12-22), on pasture's layers (anfs-s38n0: the ui is a consumer and
never reads the store's files). It is the work of dill's milestone (anfs-l3ntf). What the ui-kit lacks for them is built in the sdk's
`ui-kit/` and vendored.

## Plan

1. **Flow** (the lead). wim: `wim graph show --json` gains `--all` (every open item, not only those
   with an edge), `ready_next` (the open items whose only unsatisfied entry is this one) and
   `in_scope` (with `--unit`, false for the items pulled in as prerequisites), with bats. The
   ui-kit: `Anfs::FlowLayout` (a port of Backlog.md's `layoutFlow`: columns by `depth`, a band per
   chain, forks given rows, curved edges, long edges routed under the chain) and `Views::FlowMap`
   (cards as buttons over an SVG, a sticky detail bar with the reasons and Show blocker, a stacked
   list under 38rem of its own width), with Minitest on positions and edges. wim's plugin: a Flow
   tab at `/items/flow` beside List, Board and Waiting on you, its facets the list's, a Ready-only
   toggle, the selection in `?at=<id>` and lit by a `flow` Stimulus controller. The headless
   check at 1440, 900 and 390 wide, light and dark.
2. **The peek**. No command (`wim show` exists): `?item=<id>` on List, Board and Flow opens the
   item page's body in a native `<dialog>` with a Turbo frame; Esc and × close it, focus returns
   to the opener, Expand goes to the item page.
3. **The ui-kit's foundations**: the token roles (a paper level under the panels, a third ink, a
   soft line, `you`), the caption style, mono metadata, the radii and motion tokens with the
   reduced-motion block; `Views::Segmented`; `Empty` adopted in ListTable and the plugins;
   `ChartFrame` (caption, legend, Show data as a table) and Phlex SVG charts (stacked bar,
   sparkline, histogram, heatmap, trend panels) on `Anfs::Scales` (a port of `scales.ts`). Every
   chart palette validated with the dataviz skill against our surfaces.
4. **Stats**. wim: `wim stats --json [--unit u] [--since 14d|30d|90d]`: now (waiting on you,
   blocked, ready now, active), the window's created, done and dropped by week, open scope, lead
   time and work-in-progress age from git (first commit with the trailer to the close), answer
   time from the `.qa.yml` answers, the top unblockers (`unblocks`, `ready_next`); its window
   counting shared with `rsm activity show`. Then a Stats tab (Pulse, Bottlenecks; Workload after
   step 8) per store and per unit, each tile linking to the filtered list; Home's NOW tiles.
5. **The board**: the card's fixed anatomy (id and priority, title in two lines, chips, a meta row
   at the foot), the column well with its count chip, lanes by unit (by epic after crag,
   anfs-e1zqi), drag that calls `wim update <id> state=` over RPC (Active stays git's), a `?`
   count of open questions on the card.
6. **Search or jump to**: a dialog in the ui-kit's Shell over `dsm search --json` (a Turbo frame of
   results grouped by kind, arrows and Enter), landing on dsm's Search page for more.
7. **Waiting on you** adds proposed ADRs (`dsm decision list`) and drafts older than a week.
8. **Overlap**, in agm from git only: the paths each item's commits touched; a warning when two
   jobs' open items touch the same files; Stats' hotspots read it.

Not here: lamb's L6 (keys: ours already go further than Backlog.md's web ui, research 3.6),
L9 (built: `wim update --if`), L10 (the workflow's guards: pasture Q7, anfs-s38n0, venture's Q29 moved there). A capability a backend lacks
hides its facet.

## Questions

Answer in the ui (the questions beside this item) or here: `elk Q<n>`.

1. Flow's home is a tab of Items (`/items/flow`, beside List, Board and Waiting on you), with a
   unit's page linking to it filtered. Rec: yes.
2. Flow's extra data comes from the command: `wim graph show --json` gains `--all`, `ready_next`
   and `in_scope`; the page computes only the layout. Rec: yes.
3. Flow's recommended item is the head of `wim list --unblocked` (ready, not blocked, by priority,
   then unblocks, then oldest), shown with its reason in words. Rec: yes.
4. Drafts show in Flow (112 of the 149 open items with an edge are drafts), with our dashed state
   icon and a Ready-only toggle. Rec: yes.
5. Selecting a card lights its path in the browser (a Stimulus controller over ancestor and
   descendant ids written into the cards) and keeps `?at=<id>` in the URL; no round trip.
   Rec: yes.
6. Flow's layout and the chart scales are ported from Backlog.md's TypeScript to Ruby with its MIT
   notice, not written afresh. Rec: yes.
7. The peek is a native `<dialog>` holding a Turbo frame of the item page's body, opened by
   `?item=<id>`; not ruby_ui's Sheet. Rec: yes.
8. Stats sits on a new `wim stats --json`, its times from git and the `.qa.yml` answers, its window
   counting shared with `rsm activity show`, so a report's numbers are the page's. Rec: yes.
9. The ui-kit takes Backlog.md's token roles (paper under the panels, three inks, a soft line,
   `you`, the caption, the radii, motion), mapped onto our shadcn names; the hue (their teal and
   blue-grey against our neutral) is decided later from variants side by side. Rec: yes.
10. Fonts: Geist and Geist Mono, self-hosted in the ui-kit with their OFL licence, and mono for
    every id, count and date; not system-ui. Rec: yes.
11. Charts are Phlex SVG components in the ui-kit, rendered on the server with a table view each;
    not ruby_ui's Chart (Chart.js); no donut or gauge charts. Rec: yes.
12. ⌘K becomes the ui's "Search or jump to" dialog everywhere, with wim's commands as its first
    group when a row is selected; `/` stays the page's filter. Rec: yes.
13. Lamb's L6 (keys) leaves this plan: our `?` list, j/k, S, P, ⌘K and ⌘. already go further than
    Backlog.md's web ui. Rec: yes.
14. The board's drag (state by `wim update` over RPC) and lanes by unit come after Flow, the peek
    and Stats (step 5), not first. Rec: yes.

**Needs the person:** the answers to Q1-Q14 above (a batch; `y all` takes every Rec). Then step 1
starts with wim's three fields.

## Log

### 2026-12-28

- Design write-up of Backlog.md 2.1.1's web ui attached (research): Flow first (computed and drawn, against wim graph show: depth and unblocks are the same maths; missing ready_next, in_scope, --all), the other screens, Statistics (charts read against the dataviz skill; their stage palette fails the validator), tokens, motion, states, the mapping onto ruby_ui and the ui-kit, what not to lift, the licence. 43 screens of the live demo (headless shell, GETs only) and 10 of ours. Plan rewritten on wim's commands, Flow first; Q1-Q14 asked beside the item.
