---
type: item
id: anfs-m8uj0
title: "ui lifts from Backlog.md on wim's commands: graph, peek, stats, board, search, waiting, overlap"
kind: plan
state: ready
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-2nzpk]
name: elk
created_at: "2026-12-28T11:26:14+08:00"
generated: {by: claude-code, at: "2026-12-28T11:26:06+08:00"}
---

# ui lifts from Backlog.md on wim's commands: graph, peek, stats, board, search, waiting, overlap

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q11, step (6) of Q8's order. The person finds Backlog.md's web ui
slick and well designed, wants its screens lifted into the ui-kit and wim's pages, and named its
Flow page the most helpful of all (2026-12-28); ours is the item graph (Q1).

The design write-up, with 53 screenshots (43 of Backlog.md's demo, 10 of ours), is
[the research](anfs-m8uj0-ui-lifts-from-backlog-md-on-wim-s.research.md): Flow (its part 2), the
other screens (3), Statistics (4), the tokens, components, motion and states (5), the mapping
onto ruby_ui and the ui-kit (6), what not to lift (7), the licence (8). The screenshots stay in the
store until peacock (anfs-7hf2x) has its own fixture and phase 2a is reviewed (padlock Q19); 2a's
brief reads them from `~/elk`.

## Spec

The designs of Backlog.md 2.1.1's web ui, lifted into anfs's ui as designs and small ported maths
(MIT notice kept), never as its code. Every page sits on wim's (or dsm's) commands: the command
first, tested with bats, then its page in wim's ui plugin, which only reads and writes through
RPC (the person's rule, 2026-12-22), on pasture's layers (anfs-s38n0: the ui is a consumer and
never reads the store's files). It is the work of dill's milestone (anfs-l3ntf), built in dill's
phases: each step below names its phase, and dill's Plan holds them. What the ui-kit lacks for
them is built in the sdk's `ui-kit/` and vendored.

- **The words** (Q1): the page is the item graph, our word (`wim graph show`), not Backlog.md's
  "flow"; its path is `/<org>/<space>/items/graph`, a view of the items collection beside
  `/items/board`, by the Roda apps standard (REST, plural, no tool segment); statistics likewise
  `/items/stats`. No flow names in our code.
- **No drag and drop** (Q14): the board is for viewing; a state change comes from the peek's
  buttons or the item page, through `wim update`; lanes by unit kept as a view.

## Plan

1. **The item graph** (the lead).
   - Phase 1: wim's `wim graph show --json` gains `--all` (every open item, not only those with an
     edge), `ready_next` (the open items whose only unsatisfied entry is this one) and `in_scope`
     (with `--unit`, false for the items pulled in as prerequisites), with bats (Q2); the
     recommended item, the head of `wim list --unblocked` with its reason in words (Q3); a plain
     `/items/graph` page on them.
   - Phase 2a: the ui-kit's `Anfs::GraphLayout` (a port of Backlog.md's `layoutFlow`, Q6: columns
     by `depth`, a band per chain, forks given rows, curved edges, long edges routed under the
     chain) and `Views::GraphMap` (cards as buttons over an SVG, a sticky detail bar with the
     reasons and Show blocker, a stacked list under 38rem of its own width), with Minitest on
     positions and edges; wim's plugin's Graph tab at `/items/graph` beside List, Board and
     Waiting on you, its facets the list's, drafts shown with the dashed state icon and a
     Ready-only toggle (Q4), the selection in `?at=<id>` and lit by a `graph` Stimulus controller
     (Q5). The headless check at 1440, 900 and 390 wide, light and dark.
2. **The peek** (phase 2a, Q7). No command (`wim show` exists): `?item=<id>` on List, Board and
   the item graph opens the item page's body in a native `<dialog>` with a Turbo frame; Esc and ×
   close it, focus returns to the opener, Expand goes to the item page. Its state buttons are step
   5's (phase 2b).
3. **The ui-kit's foundations**.
   - Phase 2a (Q9): the token roles (a paper level under the panels, a third ink, a soft line,
     `you`), the caption style, the radii and motion tokens with the reduced-motion block, mapped
     onto our shadcn names, the hue decided later from variants side by side; `Views::Segmented`
     (the items' views); `Empty` adopted in ListTable and the plugins.
   - Phase 2b: Geist and Geist Mono self-hosted with their OFL licence, mono for every id, count
     and date (Q10); `ChartFrame` (caption, legend, Show data as a table) and Phlex SVG charts
     (stacked bar, sparkline, histogram, heatmap, trend panels; no donut or gauge) on
     `Anfs::Scales`, a port of `scales.ts` (Q6, with the charts: Q11). Every chart palette
     validated with the dataviz skill against our surfaces.
4. **Stats**.
   - Phase 1: wim's `wim stats --json [--unit u] [--since 14d|30d|90d]` (Q8): now (waiting on you,
     blocked, ready now, active), the window's created, done and dropped by week, open scope, lead
     time and work-in-progress age from git (first commit with the trailer to the close), answer
     time from the `.qa.yml` answers, the top unblockers (`unblocks`, `ready_next`). `wim stats`
     owns the window's counting, and rsm's `activity show` reads it from `wim stats --json`, so a
     report's numbers are the page's (padlock Q14: rsm depends on wim, never the other way). A
     plain `/items/stats` page on it.
   - Phase 2b: the Stats tab (Pulse, Bottlenecks; Workload after step 8) per store and per unit,
     each tile linking to the filtered list, on step 3's charts; Home's NOW tiles.
5. **The board** (phase 2b, Q14): the card's fixed anatomy (id and priority, title in two lines,
   chips, a meta row at the foot), the column well with its count chip, lanes by unit as a view (by
   epic after crag, anfs-e1zqi), a `?` count of open questions on the card. No drag and drop: a
   state change comes from the peek's buttons or the item page, which call `wim update <id> state=`
   over RPC (Active stays git's).
6. **Search or jump to** (phase 2b, Q12): ⌘K opens a dialog in the ui-kit's Shell over `dsm search
   --json` everywhere (a Turbo frame of results grouped by kind, arrows and Enter), wim's commands
   its first group when a row is selected, landing on dsm's Search page for more; `/` stays the
   page's filter.
7. **Waiting on you** (phase 2b) adds proposed ADRs (`dsm decision list`) and drafts older than a
   week.
8. **Overlap** (phase 2b), in agm from git only: the paths each item's commits touched; a warning
   when two jobs' open items touch the same files; Stats' hotspots and Workload read it.

Not here: lamb's L6 (keys: ours already go further than Backlog.md's web ui, research 3.6; Q13),
L9 (built: `wim update --if`), L10 (the workflow's guards: pasture Q7, anfs-s38n0, venture's Q29
moved there). A capability a backend lacks hides its facet.

### Phase 1: job dill-1 (dill's plumbing, without turnip)

**Decided:** (the person, 2026-12-29) phase 1 is split: its commands (`wim graph show`, `wim stats show`, the index they need) are built right after acorn's (anfs-gzh5w) kernel merge, alongside the person's quire-orm spike; its pages (`/items/graph`, `/items/stats`) wait for the ui on anfs-model's records (cloud, anfs-7dl17), as do phases 2a and 2b. The podman exception for the job's own ui is asked when the pages start.

Written 2026-12-29 before any code (padlock Q12), against kernel main 520008cf, sdk e35bfb4 and
the document store at 0c8c9fa; paths are kernel's unless named. The job is `dill-1` (`agm job
path dill-1 kernel|sdk`), its scratch `agm job path dill-1 scratch -p`, where `timings/` keeps the
scripts and the raw rows. Its scope: elk's phase 1 (Q2, Q3, Q8 and the plain pages); turnip
(anfs-s8q3a) waits on hearth and is not here; peacock, nectar, beige and wayside are done.

**On main already.** `wim graph show [<id>|--unit u] --json` (depth, unblocks, blocked_by, cycle,
root: anfs-rbv2c), only the open items with an edge (171 of 557 on the live store); `wim list
--unblocked` (ready, not blocked, by priority, then unblocks, then the oldest; with `--limit` its
`--json` is `{rows, total, offset, next_cursor}`); `wim count` (what waits, per store); `rsm
activity show`, which counts the window's items from two `wim list --at` holdings; the item's and
the unit's pages draw graph show's rows (Mermaid and layers, `ui/views/items_graph.rb`). Not on
main: `--all`, `ready_next`, `in_scope`, a recommended item, any stats command, `/items/graph`,
`/items/stats`. dsm's `record list --keys git` gives each commit without its time, though the index
holds it (`commits.time`, `index/index.sh:146`).

1. **A commit's time from dsm.** `packages/dsm/home/.local/lib/anfs/tools/dsm/format/records.sh`
   (`_rec_list_query` and its `rg` table): each commit of `--keys git` gains `time`, its committer
   time as ISO 8601 with the offset, from the index. Nothing reads it before step 3. README's
   `--keys git` line. Test: `packages/dsm/tests/store-records.bats`, its "record list --at ...;
   --keys git" test asserts `time` on a commit made at a fixed `GIT_COMMITTER_DATE`.

2. **wim graph show: `--all`, `ready_next`, `in_scope`, the recommended item** (elk Q2, Q3;
   `graph.sh`'s awk and `_gr_cmd_graph`, `bin/wim`'s `graph show`).
   - `--all`: every open item, with an edge or none; with `--unit`, the unit's open items, edge or
     none, and the open items they wait on. With an id: refused, 64, "give an id or --all, not
     both".
   - `ready_next` on each row: the open items whose only unsatisfied `after:` entry is this item
     (the awk: an open y whose blocked_by is exactly one open item x of the store adds y to x's
     list), in the store's order; `[]` on a closed row.
   - `in_scope`: with `--unit`, true for the unit's own items and false for those pulled in as what
     they wait on; true on every row otherwise (an id's graph, the whole store's).
   - `recommended` and `reason`: true on one row, the head of `wim list --unblocked` among the rows
     in scope (ready, not blocked; by priority, then unblocks, then the oldest). The order is given
     once, `_WIM_UNBLOCKED_SORT="priority,-unblocks,created"` in `items.sh`, read by both. `reason`
     is its words, "ready, nothing open in its way; priority 1 (or: no priority); unblocks 3, 2
     ready next; created 2026-12-02", empty on every other row; no row is recommended when nothing
     can start. The text form ends with a line `Next: <id> <title> (<reason>)`.
   - `--json`: a row's keys today's (`id depth state unblocks title after blocked_by blocked cycle
     unit priority root path url store`) and `ready_next` (ids), `in_scope` (bool), `recommended`
     (bool), `reason` (string); the table spec adds `:ready_next[] :in_scope? :recommended?
     :reason`. The help names `--all`, the four keys and the recommendation's rule.
   - The rows' loop without a subshell per row (today the root flag is one: `$( [[ ... ]] && echo
     true ...)`), before `--all` multiplies the rows (below: graph show is 4.4 s at 5k).
   - Tests: `packages/wim/tests/graph.bats`, three new tests on its `machine`: "graph --all: every
     open item, with an edge or none; --unit's and what they wait on; an id with --all refused";
     "graph --json: ready_next, the items whose only open entry it is; in_scope false for a unit's
     prerequisites"; "graph: the recommended item is list --unblocked's head, its reason in words,
     the text's Next line; none when nothing can start". The file's eight tests unchanged.

3. **wim stats show** (elk Q8, as Q15 names it). `wim stats show [--unit u] [--since <n>d|<date>|all]
   [--until <date>] [--json]`, RPC `wim.stats.show`, grant read; a state kind `{name: stats,
   class: state, noun: stats}` in wim's `package.yml` (as `dispatch` and `mcp` are their own
   plural). Its library `stats.sh`, sourced by `cmd_stats_show` as `write.sh` is, so no other
   command loads it. It reads once each: `_wim_load` with git (the one `dsm record list` list
   reads, now with step 1's times), `_gr_derive`, and `dsm question list --json`. The window
   (Q16): whole days, inclusive, `--since` 14d by default, `--until` today; an empty or reversed
   window 64. Counted by the items' `created:` and `closed:` (Q16 a). A detail (detail.sh); the
   now figures are the live store's today, the rest of the values only their shape:
   ```json
   {"store": "anfs", "unit": null,
    "window": {"since": "2026-12-16", "until": "2026-12-29", "days": 14},
    "now": {"open": 558, "draft": 450, "ready": 108, "waiting": 105, "questions": 22,
            "blocked": 109, "ready_now": 73, "active": 6},
    "weeks": [{"week": "2026-W51", "start": "2026-12-14", "created": 0, "done": 0, "dropped": 0,
               "open": 0}],
    "created": [{"id": "anfs-m8uj0", "title": "...", "kind": "plan", "state": "ready",
                 "unit": "ui", "aliases": ["elk"]}],
    "done": [], "dropped": [],
    "lead_time": {"count": 0, "without_commits": 0, "median_days": 0, "p85_days": 0,
                  "buckets": [{"bucket": "<1d", "count": 0}]},
    "wip_age": {"count": 0, "median_days": 0, "p85_days": 0, "buckets": []},
    "answer_time": {"count": 0, "median_hours": 0, "p85_hours": 0},
    "unblockers": [{"id": "anfs-xd44", "title": "...", "state": "ready", "unblocks": 16,
                    "ready_next": []}]}
   ```
   - now: open (draft and ready), draft, ready, waiting (open with `needs: person`), questions (the
     open questions of open items), blocked, ready_now (`wim list --unblocked`'s count), active
     (open, progress active).
   - weeks: the ISO weeks the window touches, from Monday; `open` the items open at the week's end
     (created by then, not closed by then).
   - created, done, dropped: the items whose `created:` or `closed:` falls in the window (done and
     dropped by their state), each as rsm's lists are today (cxm reads them through rsm).
   - lead_time: the items done in the window that have a trailered commit, in days from the first
     (its earliest `time`) to `closed:`; `without_commits` the rest; the buckets <1d, 1-3d, 4-7d,
     8-14d, 15-30d, 30d+ (research 4.2). wip_age: the open items with progress active, from their
     first commit to today. answer_time: the questions answered in the window, `asked_at` to
     `answered_at`, in hours.
   - unblockers: the open items with unblocks over 0, by unblocks, then ready_next's length, the
     first 10.
   - `--unit`: every figure over the unit's items (unblocks still the store's graph).
   - Text: the now line, the window's counts, each time as median / p85 (n), the unblockers table.
   - Done and dropped are named through `_wim_active` and `I_STATE` only, so egret (anfs-ucbxp)
     binds them to the categories with the dozen places hearth lists.
   - Tests: new `packages/wim/tests/stats.bats` (a store of twelve items with `created:` and
     `closed:` dates, a code repo whose commits carry `Dsm-Item:` at fixed `GIT_COMMITTER_DATE`s, an
     answered `.qa.yml`, today fixed by `_DSM_NOW`): now's eight counts against `wim list`'s own;
     the window's lists and weeks, `--since 7d`, a date, `all`, `--until`, an empty window 64;
     lead time and wip age from the commits, a done item with none counted apart; answer time;
     the unblockers and their ready_next, cut at 10; `--unit`; the text form; `wim __schema` has
     `wim.stats.show`, read, its result declared.
   - The bench: `bench/scale --reads` gains `graph` (`wim graph show --json`), `graph.all`
     (`--all`) and `stats` (`wim stats show --json`), `bench/run`'s set those at 1k and 5k;
     `tests/scale.bats` unchanged.

4. **rsm on wim stats** (padlock Q14). `packages/rsm/home/.local/lib/anfs/tools/rsm/facts.sh`:
   `items_added` and `items_closed` are `wim stats show --since <the window's first day> --until
   <its last> --json`'s created, and done with dropped, their keys as now (`id title kind state
   unit aka`: cxm unchanged); `items_changed`, the decisions, documents and waits stay rsm's
   holdings diff (moves, not counts). rsm's `package.yml` comment names the call. Tests:
   `packages/rsm/tests/facts.bats` (claims, reconcile, evidence before the window, activity) with a
   new case, activity's items_closed equal to `wim stats show`'s done and dropped for the same
   window; `rsm.bats`, `run.bats`, `rollup.bats`, `validate.bats` pass.

   **Merge A** (kernel: steps 1-4), live at once: wim, dsm and rsm are linked. Before it: the
   named bats files, `bats packages/wim/tests` (thirteen files, small), `bats packages/rsm/tests`,
   `tests/calls.sh`, `tests/layering.sh`, `tests/ownership.sh`, `anfs tool validate` (wim, rsm: the
   grammar row passes `stats show`), `ppm validate packages/wim`.

5. **The SDK** (sdk; after Merge A is installed, since `bin/export-schema` reads the installed
   anfs): `bin/export-schema && bin/generate`: `Wim::Graph#show(all:)` and its result's four
   fields, a new `Wim::Stats#show(unit:, since:, until:)` with its typed result, the model gem's
   generated files. Tests: `cd ruby && bundle exec rake` (`drift_test.rb`, `tools_test.rb`,
   `result_test.rb`, RuboCop), `cd model && bundle exec rake` (`generated_test.rb`). **Merge B**
   (sdk).

6. **The plain pages** (kernel; wim's ui plugin). First `containers/ui/bin/vendor-sdk <sdk> main`
   (vendor/anfs-sdk at Merge B). `packages/wim/ui/plugin.rb`: `r.get("graph")` and
   `r.get("stats")` before the alias route (an alias graph or stats is not reached by
   `/items/<word>`, as board and waiting are not today); `path(:graph)` and `path(:stats)` (query
   unit, since); the rail's Items tree gains Graph and Stats beside Board (Q17). Views, in
   `Views::Items::Page`'s frame with no tab of their own yet (Q17):
   - `views/items_graph_page.rb`, `Views::Items::GraphPage` on `wim.graph.show(all: true, unit:,
     repo:)`: the recommended item first with its reason, then the layers (`WimUi::Graph.layers`),
     each row its state icon (drafts dashed, as today), id, title, unblocks, "N ready next", and
     "outside the unit" when not in scope; `?unit=` passes `--unit`. No Mermaid: it is unreadable
     at a store's size (research 2.7); the layout is phase 2a's.
   - `views/items_stats.rb`, `Views::Items::Stats` on `wim.stats.show(since:, unit:, repo:)`: the
     now figures, each a link to the List filtered where a filter exists (blocked, needs, state);
     14d, 30d, 90d as links (`?since=`); the weeks as a table; the three times as median, p85 and
     count; the unblockers as a list. No charts (phase 2b).
   - Admin (no space) says to open a space's Items, as its other pages do without a project.
   - Tests: `packages/wim/ui/test/items_graph_page_test.rb` (the rows from a fixture; the
     recommended line; in_scope's mark; the read is `wim.graph.show` with `all: true`, `?unit=`
     sent as `unit:`; `/items/<a word>` still finds an alias) and
     `packages/wim/ui/test/items_stats_test.rb` (the figures and their links; `?since=30d` sent;
     wim's error shown as the plugin's other pages show one); the fixtures
     `test/fixtures/graph-all.json` and `test/fixtures/stats.json`, recorded from Merge A's
     commands on the pinned clone (`$HOME` as `/home/me`). Run: `bin/plugin-test packages/wim/ui`,
     and the ui's own suite in the dev image (its vendored SDK changed). **Merge C** (kernel).
     The live ui shows them after `anfs ui restart`: the person's or the coordinator's, never
     the job's.

**The order of merges.** A (kernel: dsm, wim, rsm), its smoke and timings; B (sdk); C (kernel:
the vendored SDK and the pages), its smoke and timings. Each rebased onto main just before,
`git merge --ff-only`, its exit checked; the worktrees and the branch removed at the end.

**Undo** (padlock Q16), newest first: C `git revert --no-edit <before>..<after>` on kernel main
(the pages and the vendored SDK back; the ui restarted); B the same on sdk main; A the same on
kernel main (graph show's four keys, `--all` and stats show gone, rsm back to its own counting,
dsm's `time` gone: nothing else reads it). No step migrates or writes the store's data: its
commits are this Plan and the logs, reverted only if the work is.

**The smoke** after A, before B, in hearth's `pinned.sh` isolation (a temp HOME, the stubs, a
fresh clone of the store's commit then current; nothing reaches the real store): the front matter
of twenty items saved; `wim graph show --json` with the four new keys deleted equals main's on the
same clone; `--all`'s rows the open items (`wim list --state draft,ready --json | length`); the
recommended row `wim list --unblocked --limit 1 --json | .rows[0].id`; `wim stats show --json`'s
now.blocked the list's blocked count, its created the list's items created in the window; `rsm
activity show --since 14d --json`'s items_added and items_closed against main's on the clone, a
difference explained by Q16's rule in the log; then `wim create`, `wim update state=ready`, `wim
log create`, `wim validate`, `dsm validate` (no fail, main's warns), the twenty diffed (none
changed). After C, on the job's own ui (padlock Q5: its own port, its state in the job's scratch,
never the live bus): GET `/items/graph`, `/items/graph?unit=ui`, `/items/stats`,
`/items/stats?since=90d` answer 200; the headless check at 1440 and 390 wide, light and dark.

**The timings** (padlock Q17), the baseline below, then after A and after C the same way, best of
3, the raw rows in the job's scratch `timings/`: (a) wim's bench sets at 1k and 5k (`bench/run -r
3 -s "1000 5000"`, the stores outside HOME: dsm's helper refuses one under it) and
`timings/graph-bench.sh` on the same stores (graph show, `--unit u1`, `list --unblocked`; after A
`--all` and `stats show` too); (b) hearth's `pinned.sh` on a pinned clone, main's checkout against
the worktree, with the new reads; (c) the live set, `timings/live.sh <docs store>`, reads only,
under `ANFS_JOB=dill-1` for the branch, and the ui's pages warm on the live ui (GET only); cold,
and the new pages, on the job's own ui. A read in (b) or (c) over 25% slower stops that merge for
the person; the new reads are held to Q18's budgets. dsm's bench is skipped (it fails on main:
anfs-f6vqn).

**Overlap with hearth** (anfs-vpwr0, planned, not built). The same files: `packages/wim/
home/.local/bin/wim` (hearth: item show's `--detail-schema`; here graph show's `--all` and stats
show's declaration), `packages/wim/package.yml` (hearth: `depends:` quire; here the stats kind),
the sdk's `schema/anfs.openrpc.json` and every generated file (both regenerate), and
`containers/ui/vendor/anfs-sdk` if hearth vendors. Not touched here: `wim.sh` (hearth's
`WM_KINDS`, `WM_STATES`, `WM_ITEM_FIELDS` and `_wim_quire`), `write.sh`, `lint.sh`,
`tests/helper.bash` and rsm's `tests/helper.bash` (stats.bats has its own fixture functions).
Whichever lands second rebases onto main just before its merge: the hunks in `bin/wim` and
`package.yml` are apart; the generated files are never merged by hand but dropped from the rebase
and made again (`bin/export-schema && bin/generate`, then `bin/vendor-sdk`) from the installed
anfs, which then has both. If hearth's second merge is first, wim's tests link quire (its helper
does) and stats reads no kinds or states list, so it needs nothing of quire.

**Done when:** `wim graph show --all --json` gives every open item with `ready_next`, `in_scope`,
`recommended` and `reason`, the recommended row `wim list --unblocked`'s head; `wim stats show
--json` gives the shape above; rsm's items added and closed are wim's; the bats files above pass
but the known fails; the SDK has both methods typed; `/items/graph` and `/items/stats` render on
them, their Minitest passing in the dev image; calls, layering, ownership, `ppm validate` and
`anfs tool validate` clean; the smoke clean; the timings recorded, none over 25% and the new reads
within Q18; elk's phase 1 logged, dill's phase 1 done but turnip.

**The baseline on main** (2026-12-29, kernel 520008cf, store 0c8c9fa; best of 3, in ms):

| Set | Read | 1k | 5k |
|---|---|---|---|
| wim bench | show | 525 | 604 |
| | list | 265 | 368 |
| | list.page | 247 | 283 |
| | validate | 814 | 2944 |
| | graph show --json | 1005 | 4367 |
| | graph show --json --unit u1 | 454 | 1484 |
| | list --unblocked --json | 479 | 1490 |

| Live read (the real store at 0c8c9fa, reads only) | ms |
|---|---|
| `wim graph show --json` | 1323 |
| `wim graph show --json --unit ui` | 918 |
| `wim show anfs-m8uj0` (text, `--json`) | 1090, 1090 |
| `wim list` (text, `--json`) | 421, 485 |
| `wim list --unblocked --json` | 666 |
| `wim count --repo anfs/technical/docs --json` | 349 |
| `dsm question list --json` | 265 |
| `rsm activity show --since 14d --json` | 113756 |
| ui `/items` warm (first GET 711) | 49 |
| ui `/items/anfs-m8uj0` warm | 25 |
| ui `/units/ui` warm | 22 |

The bench's graph rows are `timings/graph-bench.sh` on bench/run's own stores (wim's `--time`).
Two findings: `wim graph show` is the slowest of wim's reads at 5k (4.4 s, three times `list
--unblocked`), its row loop a subshell per row (`_gr_cmd_graph`'s root flag), which step 2 takes
out before `--all` multiplies its rows (557 open items live, against 171 with an edge); and `rsm
activity show --since 14d` takes 114 s live, the two `wim list --at` holdings and the diff, a
number step 4 is timed against.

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

**Decided:** (the person, 2026-12-28) Q1 yes, amended: the page is the item graph, our word, at
`/items/graph`, statistics at `/items/stats` (no flow names: `Anfs::GraphLayout`,
`Views::GraphMap`, a `graph` controller); Q2-Q13 yes; Q14 no, reworded and taken: no drag and
drop, the board is for viewing, a state change comes from the peek's buttons or the item page
through `wim update`, lanes by unit kept as a view. And padlock (anfs-60e8g) Q14: `wim stats` owns
the window's counting, and rsm reads `wim stats --json` (Q8's "shared with `rsm activity show`"
would be a cycle); padlock Q18: the chart scales (Q6) go with the charts (Q11), in phase 2b;
padlock Q19: the screenshots stay in the store for now, 2a's brief pointing at `~/elk`.

**Decided:** (the person, 2026-12-29, phase 1) Q15 yes; Q16 c, a third option the person asked for: dsm's index records each change to a record's fields as it indexes a commit (record, field, old and new value, the commit's time), metadata in SQLite only, never front matter; wim says what done and dropped mean; wim stats show and rsm both count from it, exact and fast. Its names follow Rails conventions (record_changes, changed_at, <table>_id), the one naming standard for front matter and metadata alike (the Rails naming plan, filed the same day): step 3 is built after that rename, on the new names. Q17 yes; Q18 yes.

15. `wim stats` is `wim stats show` (RPC `wim.stats.show`): the grammar (anfs-gptfs) ends every
    command in a verb and `stats` is none; a state kind `stats`, its own plural as `dispatch` and
    `mcp` are. Rec: yes.
16. The window's counting (created, done, dropped) is by the items' `created:` and `closed:`, whole
    days (a), not by the store's commits as rsm's holdings diff counts now (b). (a) is fast and the
    page's weeks need it; rsm's reports then count whole days, so a day on the boundary of two
    back-to-back reports is in both. (b) is exact to the minute but needs a `wim list --at` per
    boundary (a week each on the page). Rec: a.
17. Phase 1's two pages are reached from the rail (Graph and Stats under Items, beside Board), with
    no tab until phase 2a gives the item graph its tab. Rec: yes.
18. The new reads' budgets: `wim graph show --all --json` within 25% of today's `wim graph show
    --json` on the live store, `wim stats show --json` under 2 s live, the two pages warm within
    25% of `/items` warm. Rec: yes.

## Log

### 2026-12-30

- Q4-Q7 and Q9 built in dill's phase 2a (job dill-phase-2a, not merged): Anfs::GraphLayout (layoutFlow ported, MIT notice kept), Views::GraphMap, the peek, the tokens, Segmented, Empty. See dill's review attachment.
- Phase 1 built and merged in dill's (anfs-l3ntf) job dill-1: Q2, Q3 (wim graph show --all and its four keys), Q8 and Q15 (wim stats show, rsm reading it), Q16 c (dsm's record_changes), the plain /items/graph and /items/stats under Items (Q17), within Q18's budgets; results, timings and undo in dill's log

### 2026-12-29

- The Rails naming plan filed: acorn (anfs-gzh5w). record_changes (id, record_id, commit_id, field, old_value, new_value, changed_at) is in its mapping, commit_id being commits.id at index schema 18; its Q12 Rec: history before a store's FORMAT 3 commit is read through the migration's map. Step 3 (wim stats show) is built after it; dill-1's new keys follow the standard (ready_next becomes ready_next_ids, unblocks unblocks_count: acorn Q13).
- Phase 1's Plan written in full before code (padlock Q12), job dill-1, in this item's Plan block (### Phase 1; no attachment type fits a plan): (1) dsm's --keys git commits carry their time; (2) wim graph show --all, ready_next, in_scope, the recommended item and its reason, the row loop without a subshell per row; (3) wim stats show (Q15), counted by created:/closed: (Q16); (4) rsm's items added and closed from it (padlock Q14); Merge A; (5) the SDK regenerated, Merge B; (6) the plain /items/graph and /items/stats pages, the SDK vendored, Merge C. Undo, smoke, timings and hearth's overlap written. Baseline on main 520008cf: bench 1k/5k graph show 1005/4367 ms, show 525/604, list 265/368; live graph show 1323, show 1090, list 421, list --unblocked 666, rsm activity show 14d 113756; ui /items warm 49. Q15-Q18 asked, needs: person.

### 2026-12-28

- state: draft → ready (claude-code): padlock (anfs-60e8g) Q18: every question answered, needs off, its steps placed in dill's phases
- padlock (anfs-60e8g) applied: a Decided line from the answers in its questions file; the Plan rewritten to Q1 (the item graph at /items/graph, no flow names: Anfs::GraphLayout, Views::GraphMap, a graph controller; /items/stats) and Q14 (no drag and drop: state changes from the peek's buttons or the item page); wim stats owns the counting, rsm reads wim stats --json (padlock Q14); each step placed in dill's phases (1, 2a, 2b), the chart scales in 2b with the charts (padlock Q18); the screenshots stay, 2a reads ~/elk (padlock Q19); needs: person off. Title's "flow" now "graph"; file name kept.
- Design write-up of Backlog.md 2.1.1's web ui attached (research): Flow first (computed and drawn, against wim graph show: depth and unblocks are the same maths; missing ready_next, in_scope, --all), the other screens, Statistics (charts read against the dataviz skill; their stage palette fails the validator), tokens, motion, states, the mapping onto ruby_ui and the ui-kit, what not to lift, the licence. 43 screens of the live demo (headless shell, GETs only) and 10 of ours. Plan rewritten on wim's commands, Flow first; Q1-Q14 asked beside the item.
