---
type: item
id: anfs-c662z
title: "Items page: stop counting the facets; measure the ui's speed before and after"
kind: task
state: done
repo_names: [kernel, sdk]
created_at: "2026-12-24T21:46:58+08:00"
closed_at: "2026-12-24T22:20:16+08:00"
generated: {by: claude-code, at: "2026-12-24T21:46:54+08:00"}
---

# Items page: stop counting the facets; measure the ui's speed before and after

The person: the anfs ui is super slow. Take the counts off the Items page (the per-choice counts
in the filter sidebar's facets and any count pills: stop counting), and compare the page's speed
with and without them, server and browser, cold and warm. Find where the time goes on
`/anfs/items`, a filtered items URL, one item and `/anfs`, fix the cheap plainly right ones in the
ui's own code, list the rest.

## Log

### 2026-12-24

- state: ready → done (claude-code)

- 2026-12-24 (Claude): done. The Items list counts nothing: `Views::FilterSidebar` takes
  `counts:` (default true) and `Anfs::Facets#choices` `counted: false` lists the same choices with
  no count and never runs the count pass (sdk 252bf30, vendored into the ui); dsm's plugin passes
  `counts: false` for the List only. The Board, Events, Skills, Spaces, Questions, the Register and
  the rest keep their counts (they share the code, so a page turns it off). Kept on the List: the
  header's "490 of 916 items" (the list's own size), a group's row count, "All done and dropped
  (n)". A choice with no count is no longer dimmed (`nil.to_i` was 0). Tests: dsm plugin 129 runs
  (a new one: the List's sidebar has no count, nothing dimmed, `tallies` never called; the Board's
  counts), ui-kit facets 7 (`counted: false`), ui list_page, events, skills, spaces, agm plugin,
  0 failures; ui-kit's 5 fails and ui organizations_test's 5 are on main too; RuboCop clean;
  ownership, layering, calls ok. Headless Chrome (Playwright's headless shell) on a trial ui:
  1440x900 and 390x844, light and dark, no count in the List's sidebar, ready ticked (490 → 94 of
  916, Clear shown), the Board's 74 counts, no page errors; shots in `~/work/ui-counts-shots/`.

  Before and after, a trial ui from the worktree (port 9395, the read grant, no bus), this Mac at
  load 5 (other agents). Server: cold is the first request after a fresh start (one each), warm
  timing.sh's p50 of 20 after 2. Browser: Playwright's headless shell, 1440x900; cold a fresh
  start and an empty cache, warm the median of 5 with the cache filled. ms.

  | page | server cold | server warm p50 | HTML | browser cold DCL / load | browser warm TTFB / DCL / load |
  |---|---|---|---|---|---|
  | /anfs/items | 4693 → 5212 | 43 → 36 | 220 → 215 KB | 4708/4716 → 4694/4701 | 44/116/124 → 38/109/116 |
  | items?state=ready&kind=task | 4684 → 5114 | 37 → 34 | 138 → 132 KB | 4708/4713 → 4762/4767 | 40/101/107 → 35/97/102 |
  | /anfs/items/anfs-gptfs | 6800 → 7685 | 47 → 43 | 191 KB | 6703/6712 → 6861/6871 | 49/144/155 → 52/152/163 |
  | /anfs | 22796 → 21332 | 20 → 18 | 115 KB | 20606/20610 → 22792/22797 | 22/87/92 → 23/89/95 |

  The counts were ~5-10 ms of a 40 ms warm page (Facets' tallies 2-5 ms, the sidebar's render);
  the cold differences are noise. Where the time goes (a profile per request: every SDK call with
  its wait, Facets, each component):
  - Cold is the tools' reads, nothing else: each `anfs rpc` call runs a tool, 0.1-2 s, and on the
    host every client's calls go through one `anfs rpc` pipe, one request at a time (the SDK's
    Transport::Exec; three pipes: the app's, the plugins', the poller's), so the ui's reads "at
    once" (read_all, Lists.first) are one after another. Items: dsm.store.show 0.3 + dsm.store.list
    0.3 + wsm.repo.list 1.1 + dsm.item.list 0.8 + dsm.count 0.7 in turn, anfs.organization.list 1.0
    beside them. One item: the same three context reads, then dsm.item.show 1.6, item.question.list
    0.5, graph.show 0.6 in turn (2.7 s; warm 45 ms), Views::Markdown 730 ms on its first render.
  - `/anfs` (an organisation's Home): nine `anfs.catalog.list`, one per resource kind (Anfs::Catalog,
    kept 15 s), ~1.8 s each in turn: 17 of its 21 s; then wsm.space.show, agm.hook.list,
    agm.guard.show, dsm.count twice, dsm.store.show.
  - Warm is fine (server 18-47 ms, the browser's DOM content loaded 90-150 ms). The reads are kept
    15 s and served stale up to 600 s, so a page is cold again after 10 minutes idle or after a
    job ends (changed! clears them).
  - The HTML is not compressed: Items 215 KB, 21 KB gzipped; a row is 2.5 KB, half of it classes.

  Through anfsd's resident socket instead of the pipes (a trial-only override, the SDK's `socket:
  true`, the read grant) the waits are gone, but on this loaded Mac the wall times did not drop
  (Items 5.1 s, Home 22 s): the calls run at once and each runs slower. The cost is the tools'
  own run time.

  Not done, each a design question (no cheap fix in the ui's own code found beyond the one above):
  1. Home's catalog: one `anfs catalog list` of every kind in one call, or the catalog kept by the
     poller and read from the store, not on the page (cuts ~17 s cold).
  2. The native ui on anfsd's socket (`socket: true`) or a pool of pipes, so reads made at once run
     at once; worth it when the tools are faster or the machine idle.
  3. The plugin's main reads (dsm list, count, store list, wsm repo list) refreshed by the poller in
     the background, so no page waits on them after an idle spell or a job.
  4. Rack::Deflater for HTML (not /updates' stream): 10x less over the tailnet.
  5. Lighter rows (the classes on every cell), and the dsm reads' own cost (dsm.count 0.6-1.5 s,
     dsm.item.show 1.6 s).
  Commits: sdk 252bf30, kernel 98be9794. Restart: the live ui runs the old ui-kit and dsm plugin until `anfs ui restart` (the
  coordinator's).
