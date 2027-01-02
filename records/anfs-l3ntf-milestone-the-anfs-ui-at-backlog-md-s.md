---
type: item
id: anfs-l3ntf
title: "Epic: the anfs ui at Backlog.md's quality for the AI tools"
kind: plan
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-0326r, anfs-zdd5z, anfs-s8q3a, anfs-7hf2x, anfs-54g1f, anfs-m8uj0, anfs-1vgw0, anfs-l2a6f, anfs-89xei]
name: dill
created_at: "2026-12-28T16:59:28+08:00"
generated: {by: claude-code, at: "2026-12-28T16:59:19+08:00"}
---

# Epic: the anfs ui at Backlog.md's quality for the AI tools

## Spec

The person's roadmap (2026-12-28), its second milestone, after Quire is settled (pasture, anfs-s38n0):
a high-quality ui for the AI tools in the anfs ui app, lifted from what Backlog.md's web ui does well
(its flow, board, statistics and task views; the write-up on elk, anfs-m8uj0). cnfs's ui waits.

- The ui-kit gains the patterns the write-up names (tokens, layout, components, keyboard shortcuts,
  empty and error states), and the anfs ui's pages for wim (the item graph first, Backlog.md's flow
  and the person's favourite; then board, statistics, the task view, search) are built on them.
- Each page is on wim's commands: the command first, then its ui (the space's rule), and on
  pasture's layers (the ui is a consumer; it never reads the store's files).
- The person tests it end to end in the ui.

## Plan

The phases, from this item's log (the person, 2026-12-28) and padlock (anfs-60e8g: Q4, Q5, Q18,
Q19). Each job's agent writes and logs its item's Plan before code, says its undo and takes its
timings (padlock Q12, Q16, Q17: the standard paragraph on pasture's follow-ups).

**Proven** (padlock Q5, as amended): the ui's Minitest in the dev image (the person's podman
exception: kernel `containers/ui/README.md`'s Test section; `bin/plugin-test` for a plugin); the
headless checks and the ui's timings on a job's own ui, on its own port, its state in the job's
scratch, never on the live bus; no test gems on the host.

1. **Phase 1, the plumbing**: one job, merged to main, each step timed before and after.
   - turnip (anfs-s8q3a): the ui's states, priorities and file pattern from wim's commands, after
     hearth (padlock Q13).
   - elk Q2 and Q3 (its step 1's commands): `wim graph show --json`'s `--all`, `ready_next` and
     `in_scope`, and the recommended item.
   - elk Q8 (its step 4's command): `wim stats --json`, which owns the counting; rsm reads `wim
     stats --json` (padlock Q14).
   - peacock (anfs-7hf2x): the ui serving a document's images, on a dsm read of an attachment's
     file (padlock Q15).
   - nectar (anfs-54g1f): `path(record)` over today's results (padlock Q4); cloud (anfs-7dl17),
     after piglet and flicker and outside these phases, makes it final on anfs-model's records.
   - The plain `/items/graph` and `/items/stats` pages (elk steps 1 and 4).
   peacock and nectar start now, beside the rename job (padlock Q4).
2. **Then sagebrush's three** (pasture Q15, padlock Q12), each its own job, after optic: bangle
   (anfs-1vgw0), island (anfs-l2a6f), sagebrush (anfs-89xei); the timings taken again, beside
   pasture's first.
3. **Phase 2a**, one job from that clean main: elk Q4-Q7 and Q9. Built on its branch and **not
   merged**: the person reviews it first. Its brief points at `~/elk` for the screenshots (padlock
   Q19); they stay in the store until peacock has its own fixture and this phase is reviewed.
4. **Phase 2b**, a separate job after 2a's review: elk Q10-Q14, with the chart scales (elk Q6)
   beside the charts (Q11) (padlock Q18).

Elk's Plan steps by phase:

| Step | Phase 1 | Phase 2a | Phase 2b |
|---|---|---|---|
| 1. The item graph | the command's `--all`, `ready_next`, `in_scope`; the recommended item; the plain page | `Anfs::GraphLayout`, `Views::GraphMap`, the Graph tab, drafts, lit paths | |
| 2. The peek | | the dialog | |
| 3. The ui-kit's foundations | | the token roles, caption, radii, motion; Segmented; Empty | the fonts; ChartFrame, the charts, `Anfs::Scales` |
| 4. Stats | `wim stats --json`, rsm reading it; the plain page | | the Stats tab, Home's tiles |
| 5. The board (no drag) | | | all, with the peek's state buttons |
| 6. Search or jump to | | | all |
| 7. Waiting on you | | | all |
| 8. Overlap | | | all |

Steps 7 and 8 answer no question of elk's; they go with 2b, after the review. Then pocket's
milestone (anfs-mhofg's discussions: the ui on the phone, the PWA, push), then fleet.

### Phase 1: the build (job dill-1, 2026-12-30)

Written before any code (padlock Q12), against kernel main 7fe93523 and sdk main 2fb9c4d (keel
landed: the ui reads through anfs-model and anfsd's forward), the store at 33f361d. It replaces
elk's "Phase 1: job dill-1" block of 2026-12-29 where they differ: turnip is in (hearth is done);
elk Q16 c (the index records each field change: `record_changes`, acorn's schema 18 table, still
empty) replaces that block's step 1 (a commit's time: `commits.committed_at` is in the index
already, and wim's views read it); the new keys follow the naming standard (acorn Q13:
`ready_next_ids`); the pages are on wim's typed SDK reads, not the models (keel: every other page
stays on the SDK's results until cloud). Elk Q15-Q18 are answered: nothing here waits on the
person. Scratch `agm job path dill-1 scratch -p` (`timings/`, the job's ui state); the bench
stores and the test HOMEs outside HOME (`/private/tmp/claude-501/s/890545998482/scratchpad/dill-1`).

**Merge A** (kernel: dsm, wim, rsm; live at once, the tools are links):

1. **dsm: `record_changes` filled** (elk Q16 c; acorn Q12). `index/index.sh`: a new part of the
   refresh, after the repos' commits: the source's commits on its first-parent line from
   `changes_head` (internal_metadata; all of them on a full build, or when it is not an ancestor
   of HEAD) to HEAD, one `git log --raw` over the record types' directories, the blobs through
   one `git cat-file --batch`, an awk reading each blob's front matter's top-level keys. Per
   record (its front matter's `id:`, else the file name's), per commit: a row for each key whose
   value differs (old NULL: the record appeared; new NULL: it went), `changed_at` the committer
   time (ISO 8601, its offset), `commit_id` the source's row in `commits`. A value as written, a
   scalar unquoted, a list as `[a, b]`. Keys of a commit before format 3 and 3.1 read through
   `format/names3.tsv`'s item and unit `key` rows; a commit that changes the store's declared
   format (`.anfs/store.yml`'s `format:`, README's before it) records nothing. `_idx_current`
   wants `changes_head` at HEAD, so an index of schema 18 fills itself at its next read (no
   schema change: dsmd loads the same file). Test: `packages/dsm/tests/index.bats`, a new test
   "record_changes: each field a commit changed, a rename none, a migration none, the old names
   mapped" (a store of three items over five commits at fixed `GIT_COMMITTER_DATE`s, one a slug
   rename, one a `format:` change with renamed keys); the file's tests unchanged.
2. **wim graph show: `--all`, `ready_next_ids`, `in_scope`, `recommended`, `reason`** (elk Q2,
   Q3). In `graph.sh`'s views query: `--all` every open item, edge or none (with `--unit` the
   unit's, and the open items they wait on); an id with `--all` refused, 64. `ready_next_ids`: the
   open items whose only unsatisfied entry is this one, in the store's order (`[]` on a closed
   row). `in_scope`: false only for a `--unit` graph's prerequisites. `recommended` on one row,
   `wim list --unblocked`'s head among the rows in scope (its order, `priority,-unblocks_count,
   created_at`, given once in `items.sh` and read by both), `reason` its words ("ready, nothing
   open in its way; priority 1; unblocks 3, 2 ready next; created 2026-12-02"); none when nothing
   can start; the text's last line `Next: <id> <title> (<reason>)`. The rows' loop without its
   subshell per row. The table spec gains `:ready_next_ids[] :in_scope? :recommended? :reason`.
   Tests: `packages/wim/tests/graph.bats`, three new (elk's names); its tests unchanged.
3. **wim stats show** (elk Q8, Q15). `wim stats show [--unit u] [--since <n>d|<date>|<time>|all]
   [--until <date>|<time>] [--json]`, RPC `wim.stats.show`, read; a state kind `{name: stats,
   class: state, noun: stats}`; its library `stats.sh`, loaded by its command alone. One views
   query (dsm record list --sql) over the index: now (open, a count per open state, waiting,
   questions, blocked, ready_now, active), the window (whole local days for a date or `<n>d`,
   default 14d to today; an instant as given, for rsm: Q16 c's exact), its ISO weeks (created,
   done, dropped, open at the week's end), the lists created, done and dropped, lead_time and
   wip_age (days, from an item's first trailered commit's `committed_at`), answer_time (hours,
   the questions answered in the window), the top 10 unblockers with their `ready_next_ids`.
   Created is an item's first `record_changes` row, done and dropped the change of `state` to a
   state of that category (Quire's categories, as `wim item-type show` gives them: no state name
   in the code), each falling back to `created_at` and `closed_at` when the history has none.
   `--unit`: every figure over its items. An empty or reversed window 64. The detail's keys are
   elk's (`store unit_id window now weeks created done dropped lead_time wip_age answer_time
   unblockers`), each object's JSON Schema declared (`--detail-schema`, one schema file), so the
   SDK types it; the text a line per figure and the tables. Tests: new
   `packages/wim/tests/stats.bats` (elk's list: now's counts against `wim list`'s, the window's
   lists and weeks, `--since 7d`, a date, an instant, `all`, `--until`, an empty window 64, lead
   time and wip age from commits, a done item with none apart, answer time, the unblockers cut at
   10, `--unit`, the text, `__schema`'s `wim.stats.show` read with its result).
4. **rsm on wim stats** (padlock Q14). `facts.sh`: `items_added` and `items_closed` are `wim
   stats show --since <window start> --until <window end> --json`'s created, and done with
   dropped, in rsm's keys as now; the rest stays rsm's holdings diff. Tests:
   `packages/rsm/tests/facts.bats` a new case (activity's items_closed are wim stats' done and
   dropped for the window); `rsm.bats`, `run.bats`, `rollup.bats`, `validate.bats` pass.

   Before Merge A: the named bats files, `bats packages/wim/tests`, `bats packages/rsm/tests`,
   `bats packages/dsm/tests/index.bats` and the dsm files the index touches (`store-records.bats`,
   `counts.bats`), `tests/calls.sh`, `tests/layering.sh`, `tests/ownership.sh`, `anfs tool
   validate wim rsm dsm`, `ppm validate packages/wim`. A failure counts only where main lacks it.

**Merge B** (sdk; after A is live, `bin/export-schema` reads the installed anfs): `bin/export-schema
&& bin/generate`: `Wim::Graph#show(all:)` with its four keys, `Wim::Stats#show(unit:, since:,
until:)` typed; `ruby` and `model`'s `bundle exec rake`. Its generated files are never merged by
hand: on a conflict, dropped and made again from the installed anfs.

**Merge C** (kernel: the ui), `containers/ui/bin/vendor-sdk <sdk> main` first:

5. **turnip** (anfs-s8q3a): wim's ui plugin's states, the closed states and the priorities from
   the store's item type (`wim.item_type.show`, which the models read already: its states, their
   categories, the priority's schema range), no constant of them (`wim_ui.rb`'s STATES,
   PRIORITIES, CLOSED and ITEM_FILE, which nothing reads, go; `filters.rb`, `views/items.rb`,
   `plugin.rb`'s writes, `graph.rb`, `space.rb` take the store's). Tests: the plugin's
   `items_test.rb` (the facets and the state menu from a fixture's item type with a state of its
   own; a write of a state the type lacks refused).
6. **The plain pages** (elk steps 1 and 4; Q17: Graph and Stats under Items in the rail, beside
   Board, no tab): `r.get("graph")`, `r.get("stats")` before the alias route; `path(:graph)`,
   `path(:stats)`. `views/items_graph_page.rb` on `wim.graph.show(all: true, unit:, store:)`: the
   recommended item and its reason, then the layers (each row its state icon, id, title, unblocks,
   "N ready next", "outside the unit" when not in scope), `?unit=`. `views/items_stats.rb` on
   `wim.stats.show(since:, unit:, store:)`: the now figures (each a link to the list filtered where
   a filter exists), 14d, 30d and 90d links, the weeks as a table, the three times as median, p85
   and count, the unblockers. No charts, no Mermaid. Admin (no space) says to open a space's
   Items. Tests: `packages/wim/ui/test/items_graph_page_test.rb`, `items_stats_test.rb` (elk's
   cases), fixtures recorded from Merge A's commands (`$HOME` as `/home/me`). Run:
   `bin/plugin-test packages/wim/ui`, the ui's suite in the dev image (its vendored SDK changed).
   The headless check on the job's own ui (its own port, 9294; its state in the job's scratch;
   the bus pointed nowhere, never the live one) at 1440x900 and 390x844, light and dark. Then
   `anfs ui restart` and the two pages checked live.

**Undo** (padlock Q16), newest first: C `git revert --no-edit <before>..<after>` on kernel main
and `anfs ui restart`; B the same on sdk main; A the same on kernel main (graph show's keys and
`--all`, stats show and rsm's counting gone; `record_changes` left filled in the indexes, which
nothing else reads: `dsm index --rebuild` empties it, since a rebuild by A's revert has no filler).
No step writes the store's data but this Plan and the logs.

**The smoke** after A, on a scratch clone of the store (a temp HOME; nothing reaches the real
store): twenty items' front matter saved; `wim graph show --json` less the four keys equals
main's; `--all`'s rows are the open items; the recommended row is `wim list --unblocked --limit
1`'s; `wim stats show --json`'s now.blocked and created against `wim list`'s; `rsm activity show
--since 14d --json`'s items_added and items_closed against main's, a difference explained in the
log; `wim create`, `wim update state=ready`, `wim log create`, `wim validate`, `dsm validate`; the
twenty diffed (none changed).

**The timings** (padlock Q17), before (main, `timings/main-2026-12-30`), after A and after C,
best of 3: wim's bench sets at 1k and 5k and `timings/graph-bench.sh` on its stores (after A
`--all` and `stats show` too); `timings/live.sh` on the real store, reads only (`ANFS_JOB=dill-1`
for the branch); the ui's pages warm, on the live ui after the restart and the job's own ui before
it. A live read over 25% slower stops that merge for the person; the new reads are held to elk
Q18 (`--all` within 25% of `graph show --json`, `stats show` under 2 s live, the two pages warm
within 25% of `/items` warm).

**Beside it**: another agent finishes keel's budgets (cupboard anfs-a58qo, anfs-q78qb: dsmd and
anfsd, wim's units view, the root pages' store lookup). Not touched here; each merge rebased onto
main just before.

**Done when**: the three merges are on main; the bats above pass but main's own fails; the two
pages render live; the timings recorded and within budget; turnip and elk's phase 1 logged and
turnip done; dill's phase 1 logged done.

### Phase 2a: the build (job dill-phase-2a, 2026-12-30)

Written before any code (padlock Q12), against kernel main e3b8b0ab and sdk main 54b48f9, the
store at 087c242e. Elk Q4-Q7 and Q9 (Q1 amended, Q14 reworded): its steps 1-3's phase 2a column.
Built on the branch `dill-phase-2a` in both repos and **not merged**: the person reviews it first.
Scratch `agm job path dill-phase-2a scratch -p` (`ui/`, `timings/`, `headless/`, `shots/`).

**No command is missing.** The pages read what phase 1 built and what was there: `wim graph show
--all` (depth, blocked_by_ids, unblocks_count, ready_next_ids, recommended, reason), the items
list on the models (the facets' fields: needs, kind, tags, unit), `wim item show` and dsm's
record and questions (the item page's reads, for the peek). No CLI change, so no bats and no
CLI timings; nothing writes.

**Merge S** (sdk `ui-kit/`, then vendored into kernel's `containers/ui/vendor/anfs-ui-kit`):

1. **The tokens as data** (toolbox Q8: DTCG is the source of truth; elk Q9). `ui-kit/design/
   tokens/`: `base.tokens.json` (radii, motion, the type's sizes), `light.tokens.json` and
   `dark.tokens.json` (the colours, oklch), `anfs.resolver.json` (DTCG 2025.10's resolver: the
   base set, the theme modifier light and dark). `bin/tokens` (Ruby, no Node) writes
   `public/tokens.css`, each colour `light-dark(<light>, <dark>)`; `public/styles.css` imports it
   into the app layer before app.css, whose hand-written `:root` values go (its old names stay
   aliases). Today's values carried over as they are, plus elk Q9's roles on our shadcn names:
   `--paper` (a level under the panels), `--ink-2` and `--ink-3` (three inks with the
   foreground), `--line-soft`, `--you` and `--you-surface` (waits on a person), `--accent-strong`
   (selection, focus, a lit path: our near-black primary until the hue is chosen from variants
   side by side, Q9); mapped in `app.tailwind.css` (`bg-paper`, `text-ink-3`, `border-line-soft`,
   `text-you`). Test `test/anfs/tokens_test.rb`: every colour has a light and a dark value in
   DTCG's shape; `public/tokens.css` is the build's (drift); the text roles 4.5:1 and the marks
   3:1 on paper, surface and muted, light and dark (their rule, computed from oklch).
2. **The caption, radii, motion** (Q9): `.caption` (mono 11px, uppercase, 0.08em, ink-3) and
   `.chip` in `app.tailwind.css`; `--radius-panel` 12, `--radius-control` 8, `--radius-chip` 5;
   `--motion-ease-enter` (out-expo), `--motion-ease-exit` (in-quart) and the durations by kind
   (popover 140/100, dialog 185/135, sheet 240/170, backdrop 200/170; exits shorter), the
   reduced-motion block covering them. The fonts are 2b's (Q10): ui-monospace until then.
3. **`Views::Segmented`** (the items' views): links, one `aria-current`, the thumb drawn by CSS on
   the current segment; `Views::PageTabs` stays for the pages that use it. Test
   `test/views/segmented_test.rb`.
4. **`Views::Empty`** on ruby_ui's Empty (title, what to do next, an action), adopted in
   `Views::ListTable`'s "nothing matches" (Clear the filters its action) and in wim's plugin
   (below). `test/views/list_page_test.rb`'s none case asserts it.
5. **`Anfs::GraphLayout`** (elk Q6), a port of Backlog.md 2.1.1's `layoutFlow`
   (`src/web/lib/flow-layout.ts`) with its MIT notice in the file's header and a line in the
   README: columns by `depth`, a band per chain (connected components both ways, the
   recommended one's first), forks given rows, cubic edges from a card's right to the next's
   left, an edge that skips a column and would cross a card routed under the chain; independent
   items and the unresolved (a cycle, a depth with no edge in the map) apart; `path(id)` the
   item, its ancestors and its descendants, each way alone. Test `test/anfs/graph_layout_test.rb`:
   positions of a chain, a fork's rows, two chains apart, the recommended chain first, a straight
   and a routed long edge, independent and unresolved, the path without siblings.
6. **`Views::GraphMap`** (elk Q4, Q5): the cards as `<button>`s over an SVG of the edges, in a
   scroller; column heads "Now", "1 step away" (a count chip each); a card its state icon
   (drafts dashed), mono id, P0/P1, the you mark, two lines of title, "outside the filter" for a
   prerequisite pulled in; the independent items as a dense list under the map, then Unresolved;
   the legend (ready, active, waiting) `aria-live`; a sticky detail bar for the selection (with
   none, the recommended item): its link (opens the peek), the reasons (wim's recommendation
   reason, "Blocked by …", "Makes … ready", "Holds N downstream"), Show blocker. Under 38rem of its
   own width (a container query) a stacked list, the SVG hidden and each card saying "Blocked by
   …" in text. The `graph` Stimulus controller (`public/controllers/graph_controller.js`): a click
   or Enter selects, lighting the path from the ids each card carries (`data-up`, `data-down`),
   the bar rewritten from the card's data, `?at=<id>` replaced in the address; no round trip. The
   server draws the first selection lit, so the page reads with no script. Test
   `test/views/graph_map_test.rb` (cards placed, edges, the lit path of `at`, the bar, the
   narrow list's text, an empty map's Empty).
7. **`Views::Peek`** (elk Q7): a native `<dialog>` holding a Turbo frame (`peek`), opened by
   `?item=<id>` or a click on a link marked `data-peek` (not with a modifier key: those still open
   the page); the frame's `src` the item's page; a panel from the right, `clamp(32rem, 56%,
   44rem)` wide, full width on a phone, the sheet's motion; Esc and × close it and the focus goes
   back to its opener, `?item=` leaves the address; Expand goes to the item's page. The `peek`
   controller. Test `test/views/peek_test.rb`; `test/js` for the controllers' pure parts (the
   path, the address).

**Merge K** (kernel; after S, `containers/ui/bin/vendor-ui-kit <sdk worktree>`): wim's plugin.

8. **The items' views as a Segmented**: List, Board, Graph, Waiting on you (Q1: the Graph tab;
   the rail keeps Graph and Stats under Items, Stats a tab in 2b).
9. **The Graph tab** (`/items/graph`, elk step 1): `Views::Items::GraphPage` in the list's frame
   (`Views::ListPage`: the header, the count "N of M", Clear, the filter sidebar, which folds;
   the phone's sheet) with the list's facets (`WimUi::Filters` over the models' items, no counts,
   as the List): the items the filters show, and the open prerequisites they wait on pulled in
   and marked outside the filter (never a dangling edge); `?unit=` is the Unit facet, so a unit's
   page links to its graph so (`?unit=<unit>`); a Ready only toggle (Q4: `state=ready`, the
   drafts that block a ready item stay, outside the filter); `?at=<id>` the selection (Q5). One
   read of `wim graph show --all` per store (kept by the plugin's read cache across filters).
   Admin keeps "open a space's Items", as an Empty.
10. **The peek on List, Board and the graph** (`?item=<id>`, elk step 2): the title link of a row,
    a card's, the graph's bar and its independent rows open it; a GET of an item's page with
    `Turbo-Frame: peek` answers the item's body alone (`Views::Items::Item` with `peek: true`: no
    crumbs, no pane layout, no row data, one column) in the frame. Its state buttons are 2b's.
11. **Empty** in wim's pages: the graph's none, the board's empty columns where they say so, Waiting
    on you with nothing, a unit with no items.
12. Tests: `packages/wim/ui/test/items_graph_page_test.rb` rewritten (the map from the fixture,
    the facets filtering, a prerequisite outside the filter, `?unit=`, Ready only, `?at=`, the
    recommended selection, Admin's), `items_test.rb` (the Segmented's four, the peek's dialog on
    List and Board, `data-peek` links, `?item=` opening it, the frame request answering the body
    alone, a 404 in the frame), fixtures recorded from the live commands (`$HOME` as `/home/me`).

**Proven** (padlock Q5, amended): the ui-kit's Minitest and RuboCop in the ui's dev image
(`localhost/anfs-ui:dev`, a throwaway container, read-only mounts: the ui-kit's `bin/test`), the
ui's suite in the dev image as README's Test, `bin/plugin-test packages/wim/ui`; `node --test
test/js`. A failure counts only where main lacks it. The headless check on the job's own ui (its
own port, 9293; its state in the job's scratch; the bus pointed nowhere; the API through a pipe,
never the live anfsd) at 1440x900 and 390x844, light and dark: no console errors, no overflow; a
card selected (the path lit, the bar and `?at=` changed), Show blocker, a facet ticked (the map
narrows, prerequisites marked), Ready only, the filters folded, the phone's sheet, the stacked
list; the peek opened from List, Board and the graph, Esc and × (focus back, `?item=` gone),
Expand, a reload with `?item=`. Screenshots of each new view (list, graph, peek; both themes;
phone width) in the job's scratch `shots/`, attached to this item (a review attachment) for the
person.

**The timings**, warm, best of 3, on the job's ui (the same set-up before and after, the
baseline on main e3b8b0ab taken, `timings/ui.tsv`): `/items`, `/items/board`, `/items/graph`,
`/items/graph?unit=ui`, `/items/stats`, an item's page, `/items?item=<id>` and the peek's frame
request. A page over 25% slower stops it for the person; the graph page warm within 25% of
`/items` warm (elk Q18's rule for the new page). The live ui is not touched: nothing is merged.

**Undo**: nothing lands until the person's review: dropping the job (`agm job remove
dill-phase-2a`) takes both branches. Once merged: `git revert` of K's range on kernel main and
`anfs ui restart`, then S's range on sdk main. No step writes the store but this Plan, the logs
and the review attachment.

**Beside it**: another agent walks dill's step 2 chain (egret, zinc, optic, bangle, island,
sagebrush: dsm and wim internals) and merges meanwhile; this job touches none of its files
(wim's `ui/` and the ui-kit only) and rebases onto main as it lands.

**Done when**: both branches built, rebased on main, their suites passing but main's own fails;
the headless checks clean; the timings within budget; the screenshots attached; the job's ui left
running on 9293 for the person; phase 2a logged here and on elk; nothing merged.

### Phase 2b: the build (job dill-phase-2b, 2026-12-30)

Written before any code (padlock Q12), on kernel main 5bb159af and sdk main 9a57e38 (2a merged,
accent A), from step 4 above and elk's decided Q6, Q10-Q14 and steps 3-8. Not merged: the person
reviews it on the job's own ui (port 9303, 9292 + the job's number 11; never the live bus, its
header says so), the screenshots attached to this item's review.

**Merge S** (the sdk's `ui-kit/`, vendored into kernel's `containers/ui/vendor/anfs-ui-kit`):

1. **The fonts** (Q10): Geist and Geist Mono (variable woff2, Backlog.md 2.1.1's copies) in
   `public/fonts/` with their `OFL.txt`; `@font-face` and the base tokens' `type.sans` and
   `type.mono`; mono (tabular) for ids, counts and dates.
2. **`Anfs::Scales`** (Q6, with the charts): a port of Backlog.md's `charts/scales.ts` with its MIT
   notice: nice axis ticks, the chart number format, the smooth line and area paths; no donut arc
   (Q11). Minitest.
3. **`Views::ChartFrame`** (Q11): the caption, the legend (a swatch and words, never colour
   alone), Show data as a table (a `<details>`, no script), the chart in its slot.
4. **The charts**, Phlex SVG on the server, each with its table: `Charts::StackedBar` (a store's
   states as parts), `Charts::Sparkline`, `Charts::Histogram` (lead time, WIP age),
   `Charts::Trend` (the weeks' created and done as bars, open scope as a line; one axis each:
   two panels). The series palette validated by the dataviz validator on the light and dark
   surfaces; the states' bars on the state tokens.
5. **Search or jump to** (Q12): `Views::Jump`, a `<dialog>` in the Shell opened by ⌘K anywhere, its
   field's words fetched into a Turbo frame (`jump`) from the search plugin's page (dsm's
   `/docs/search?q=`, which answers the frame with its results grouped by kind, arrows and
   Enter); a page's own commands (wim's palette for the selected row) as its first group; its
   last row "All results" to the search page. `/` stays the page's filter.

**Merge K** (kernel; after S, `bin/vendor-ui-kit`):

6. **The Stats tab** (elk step 4): `/items/stats` as Pulse and Bottlenecks (a Segmented,
   `?view=`), per store and per unit (`?unit=`), the window (14d, 30d, 90d): NOW tiles (waiting on
   you, blocked, ready now, active), each a link to the list filtered; the period's figures and the
   states' stacked bar; throughput and open scope (Trend); the unblockers with their bars; waiting
   on human input; lead time and WIP age (Histogram). All from `wim stats show --json`.
7. **Home's tiles**: the Items tile on Home reads `wim stats show`'s NOW (waiting on you, blocked,
   ready now, active), each a link.
8. **The board** (elk step 5, Q14): the card's anatomy (id and priority, the title in two lines,
   chips, a meta row), the column's well and count chip, lanes by unit as a view (`?lanes=unit`),
   a `?` count of open questions; no drag. **The peek's state buttons**: the item's next states as
   buttons in the peek (PATCH `state=`: `wim update` over RPC, as the item page's).
9. **Waiting on you** (elk step 7): proposed decisions (`dsm decision list`) and drafts older than a
   week, beside the messages and the questions.
10. **Overlap** (elk step 8): `agm job overlap [--json]` from git only (each job's branch against
    main, per repo: the paths changed; a row per path two or more jobs touch, their items), bats;
    the ui's Waiting on you warns of it, Stats' Bottlenecks lists the hotspots. The command first,
    then its ui.

**Proven**: as 2a's (the ui-kit's Minitest and RuboCop, `node --test test/js`, the ui's suite in its
dev image, `bin/plugin-test` for wim and dsm, agm's bats under timeout); the headless check on the
job's ui at 1440x900 and 390x844, light and dark (no console errors, no overflow; ⌘K, the tabs,
the board's lanes, the peek's buttons present); screenshots in the job's scratch, attached to the
review. **Timings**: `/items`, `/items/board`, `/items/stats`, Home and a ⌘K search, warm, on the
job's ui before and after; a page over 25% slower stops it for the person.

**Undo**: nothing lands until the person's review (`agm job remove dill-phase-2b`); once merged, a
`git revert` of each range and `anfs ui restart`.

## Log

### 2026-12-30

- phase 2c merged and live (dill-phase-2c): org Home warm in ms (store show kept), Home's Items tiles, agm job overlap and its Jobs page, Waiting's decisions, old drafts and overlap; sagebrush's ui step re-applied; review section Phase 2c, as built
- Phase 2b built so far on job dill-phase-2b (port 9303, not merged; the review's Phase 2b section): the faces, the board's card, lanes by unit and the peek's state buttons, Search or jump to (⌘K), the Stats tab drawn (Pulse, Bottlenecks); the list's 10-12 s first load fixed on main (job dill-warm: Anfs::Warmup, a read served stale while the ui runs; kernel b1e9e7f6, sdk a80f09a; not pushed); left: Home's Items tile, Waiting's decisions and drafts, overlap
- Phase 2b planned (job dill-phase-2b, on kernel 5bb159af and sdk 9a57e38; not merged: the person reviews it on port 9303): Merge S (fonts, Anfs::Scales, ChartFrame, the charts, Search or jump to), Merge K (the Stats tab, Home's tiles, the board and the peek's state buttons, Waiting on you's decisions and old drafts, agm job overlap and its ui)
- Phase 2a merged (the person's go, accent A): sdk 54b48f9..9a57e38, kernel bed1685e..5bb159af, ff-only, live on 9292, not pushed; sagebrush Q3 taken (wim_ui.rb's id grammar copy gone, a ref resolved by the store; plover's two-word names); the peek's Loading for good fixed (Turbo's hover prefetch answered the peek's frame with the whole page: a peek's link is never prefetched). Live warm: list 337 ms, graph 269 ms, peek 97-226 ms.
- Phase 2a built on the job dill-phase-2a, not merged (sdk 6 commits, kernel 4, rebased on main 3198c094): the graph map, the peek, the DTCG tokens, Segmented, Empty. Suites as on main; headless 114 checks all ok (1440x900, 390x844, light, dark); pages within 25% of main. Review: records/anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.review.md (16 screens). The job's ui runs on 9293. Waits on the person: the review, the merge (agm job merge dill-phase-2a), the accent's hue.
- Phase 2a's build planned (job dill-phase-2a, on kernel e3b8b0ab and sdk 54b48f9; not merged: the person reviews it): Merge S (the ui-kit: DTCG tokens and Q9's roles, caption, radii, motion, Segmented, Empty, GraphLayout, GraphMap, Peek), Merge K (wim's Graph tab on the list's facets, the peek on List, Board and the graph); no command missing; proven, timings and undo in the Plan; baseline taken on the job's ui (timings/ui.tsv)
- Phase 1 built and merged (job dill-1): Merges A, B and C, the timings within budget, the pages live; anfs-jwm19 (the no-priority sort) needs the person
  Merged ff-only: kernel 632f78ef, 750d8771, ebb6c724 (Merge A: dsm fills record_changes; wim graph
  show --all, ready_next_ids, in_scope, recommended, reason; wim stats show; rsm's items added and
  closed from it), c365c6cb (a fix found by the smoke: an image in items/, its NULs, threw the
  blob batch's count off and lost 513 of 8578 blobs, so records' first rows; only record files'
  blobs are read now, a NUL a space; the live, cnfs and rws indexes rebuilt), 33c4efe4 (turnip),
  9151aa66 (the sdk vendored), c78ca7e1 (the pages); sdk 3c34777 (Merge B). `anfs ui restart`
  done; both pages answer live on 9292.

  Timings (ms, best of 3; main 2026-12-30 then after; timings/ in the job's scratch): live graph
  show --json 1044 to 558, --unit ui 577 to 487, wim show 2045 to 1711, list 488 to 510, list
  --unblocked 791 to 803, dsm question list 314 to 325, rsm activity 14d 138507 to 124026, wim
  count 59 to 77 (the job's shim: run from the worktree, 61 against 62); new reads: graph show
  --all 730 (Q18: within 25% of 1044), stats show 912 (under 2000), stats --since all 977; ui
  warm /items 56 to 45, /items/graph 19, /items/stats 5. Bench 5k: graph show 3765 to 599,
  --unit 2103 to 1944, list --unblocked 1686 to 1681, stats show 664. The first /items/graph
  after the ui's restart took 34 s (the restart's cold reads); 0.5 to 1 s cold after.

  Proven: the named bats (graph, stats, index, facts, store-records, counts) and wim's, rsm's
  and dsm's in the changed set (607 passed; the 15 fails main's too: registry, isolation, wsm
  list 17-19 under agm job run, rpc-declared 13, settings 1, system 6); tool validate wim rsm
  dsm as main's; the ratchets; the plugin's suite 136 runs (dimple Q1's fail is main's); the
  ui's suite as main's (4 fails each); sdk model 129 runs (its fail, wim unit list --unit, is
  sdk main's too), ruby 98 runs (on ruby 4.0.10: ruby/vendor/bundle is 4.0's, the shell's ruby
  4.1 lacks minitest 5.27 and json 3.3.1); headless at 1440x900 and 390x844, light and dark, no
  console errors, no overflow, on the job's ui and live. The smoke on a scratch clone: graph
  show less its four keys is main's (184 rows), --all is the open items (584), the recommended
  row is list --unblocked's head, stats' blocked and created agree with wim list's, create,
  update, log create, wim and dsm validate 0 fails, twenty items' front matter unchanged; rsm
  activity on 2026-12-16T12:00 to 2026-12-30T12:00: items added 779 to 783, closed 361 to 368,
  each one an item made or closed after the before (06:22).

  Undo: git revert c78ca7e1 9151aa66 33c4efe4 c365c6cb ebb6c724 750d8771 632f78ef on kernel
  main, then `anfs ui restart`; sdk: git revert 3c34777. The index's record_changes rows stay
  (schema 18, unread by main before this).
- gathered by anfs-s6o0e (the person, 2026-12-30): the organisation's and spaces' home pages redesigned for people after dill, with the design tools' integration (toolbox) as the precursor.
- Phase 1's build planned (job dill-1, rebased on kernel 7fe93523, sdk 2fb9c4d): Merge A (dsm fills record_changes, elk Q16 c; wim graph show --all, ready_next_ids, in_scope, recommended and reason; wim stats show; rsm's items added and closed from it), Merge B (the sdk), Merge C (turnip; the plain /items/graph and /items/stats pages); undo, smoke and timings in the Plan. Baseline on main being taken (timings/main-2026-12-30). Nothing waits on the person: elk Q15-Q18 are answered.

### 2026-12-29

- Phase 1 (job dill-1) planned on elk (anfs-m8uj0), all but turnip: elk Q2, Q3, Q8 and the plain pages in three merges; the baseline on main taken; elk Q15-Q18 wait on the person.

### 2026-12-28

- padlock (anfs-60e8g) applied: after: the concrete items (turnip, peacock, nectar, elk, sagebrush's three), not pasture (Q18); the Plan written with the phases from this log: phase 1 the plumbing, then sagebrush's three and the timings again, 2a unmerged for the person's review, 2b; each of elk's steps placed, the chart scales in 2b with the charts (Q18); the ui on anfs-model's records left phase 1 for cloud (anfs-7dl17, Q4); how a ui step is proven (Q5 amended); 2a's brief points at ~/elk (Q19).
- Pasture's (anfs-s38n0) follow-ups placed in this milestone (2026-12-28): turnip (anfs-s8q3a, pasture Q14: the ui's states, priorities and file pattern from wim's commands) is part of phase 1, the plumbing; sagebrush (anfs-89xei, pasture Q15: the document layers' debts refactored, the timings taken again) sits after phase 1 lands and before phase 2 starts.
- Phase 2 split again (the person, 2026-12-28): 2a delivers elk Q4-Q9 (the graph's drafts and lit paths, the layout ported, the peek, the colour roles) on its branch, then a review by the person; 2b, a separate job after, takes Q10-Q14 once they are answered (Q12's ⌘K liked; Q14's drag and drop doubted).
- Built in two jobs (the person, 2026-12-28): phase 1, the plumbing, one job merged to main: wim graph show's --all, ready next and in scope (elk Q2), the recommended item (Q3), wim stats --json (Q8), the ui on anfs-model's records, the path glue (anfs-54g1f), plain /items/graph and /items/stats routes, the ui serving a document's images (anfs-7hf2x), each step timed before and after. Phase 2, the ui, a second job from that clean main: elk Q4-Q7, Q9-Q14.
