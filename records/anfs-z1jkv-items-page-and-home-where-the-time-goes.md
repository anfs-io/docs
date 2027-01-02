---
type: item
id: anfs-z1jkv
title: "Items page and Home: where the time goes (RPC spawns, uncached wsm show, not facet counts)"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: felt
created_at: "2026-12-23T06:53:06+08:00"
generated: {by: claude-code, at: "2026-12-23T06:51:34+08:00"}
---

# Items page and Home: where the time goes (RPC spawns, uncached wsm show, not facet counts)

Found 2026-12-23 (the person's two questions: the items page's facet counts, and Home's 21.2 s and
8.6 s in Tempo). Measured on this Mac against the anfs document store (787 items: 324 draft, 124
ready, 325 done, 14 dropped); bench rows in this machine's `~/.local/state/dsm/profile.tsv`,
labels `perf-1223-warm`, `perf-1223-warm-norpc`, `perf-1223-cold` (packages/dsm/bench/profile,
anfs-lpqdz; dsm f155b0c). Related: anfs-adru2 (the index), anfs-lpqdz (the profile), anfs-d0ple
(the ui's traces).

## Verdict

- **The list is read from the SQLite index, its JSON made by SQLite; the facet counts are Ruby**,
  over the whole list, in the ui. They cost 8–10 ms of a 50 ms render: not worth moving to SQL.
- **Nothing on the read path goes over the bus (NATS).** The ui's `ANFS_BUS_URL` is its own event
  subscription; no `nats`/bus call in packages/dsm or in `anfs rpc`'s dispatch.
- **What costs is processes**: every read is a TCP connection, a fresh `anfs rpc` (bash), a
  `<tool> __argv` spawn, the tool's own spawn and a `yq` re-parse: ~450 ms of overhead on top of
  the tool, per read, before the tool's own time.
- **Home's 21 s is (by inference) its ~10 RPC reads in sequence, cold**, with one uncached 7 s read
  (`wsm show anfs`) on every Home load. The traces cannot prove it: each holds one span.

## 1. The path (file:line, kernel f155b0c)

UI (container) → RPC:
- `packages/dsm/ui/plugin.rb:125` `list = -> { DsmUi::Lists.read(plugin, project) }`;
  `lib/lists.rb:20` first `Counts.version` (a `dsm.counts` read, `lib/counts.rb:31`), then
  `lib/lists.rb:35` `plugin.read { it.dsm.list(repo:, up: true) }` (the page reads `--up`).
- `plugin.rb:127-129` `DsmUi::Filters.parse(r.query_string, rows)` over every row.
- `containers/ui/lib/anfs/plugin.rb:144-146` `read` → `cached(..., READ_TTL=15)` (`:83`), stale
  served while one thread revalidates (`:186-213`); no single-flight on a miss.
- `containers/ui/lib/anfs/rpc.rb:44-47` the SDK's Socket client when `ANFS_RPC_URL` is set (the ui
  has `tcp://host.containers.internal:47100`); `vendor/anfs-sdk/lib/anfs/sdk/transport.rb:89-98`
  one new connection per request.

Host → dsm:
- `distro/lib/anfs/rpc.sh:1-11,58-95` launchd inetd (`Wait false`): one `anfs rpc --token` process
  per connection.
- `distro/bin/anfs:1907` `cmd_rpc` → `:1511` `_rpc_call` (a `yq` on the params) → `:1495`
  `"$bin" __argv` (**dsm spawn 1**, the method's argv) → `:1418` `exec "$bin" --json ...` (**dsm
  spawn 2**, output to a file) → `:1446` `yq -p json -o json -I0 . "$dir/out"` (**the whole
  555 KB re-parsed** to check it is one value) → `_rpc_result`.

dsm list --json --up:
- `packages/dsm/home/.local/bin/dsm:757` `cmd_list` → `lib/dsm/format/format.sh:1312` (`--up`)
  `_fmt_list_up` → `:1330` `_fmt_list_up_json` → `:1360` `_idx_list_ready && _idx_json_lines`.
- `lib/dsm/index/index.sh:1255` `_idx_list_ready` → `_idx_refresh` (`:351`, git status,
  for-each-ref, the event log's sizes); `:1165-1207` `_idx_json_lines`: one `sqlite3` query,
  `SELECT json_object(...) FROM out ORDER BY path` (`_idx_json_obj`, `:1229-1251`); bash joins the
  lines (`_idx_json_array`). **The Markdown files are not parsed** on a warm index.

Facet counts:
- `containers/ui/lib/anfs/facets.rb:205-230` `choices` → `counts` → `tallies`: one Ruby pass over
  every record, each facet's values counted in a `Hash.new(0)`. No `GROUP BY` for them anywhere
  in dsm; dsm counts (index/counts.sh) is SQL but counts waiting/questions/notices, not facets.

## 2. Numbers

profile, median of 5, ms (total = the dsm command; rpc = the same read through `anfs rpc`):

| read | warm total | warm rpc | warm --no-rpc | cold total | cold rpc |
|---|---|---|---|---|---|
| list.json | 335 | 670 | 357 | 11 497 | 11 595 |
| list.ready | 352 | 632 | 369 | 11 658 | 12 145 |
| list.up | 337 | 675 | 352 | 12 242 | 12 466 |
| counts.json | 286 | 546 | 302 | 12 137 | 12 372 |

Warm list.json's phases: startup 122, source 6, index (refresh, nothing changed) 180, derive 36,
query (SQL incl. JSON) 31, rest 39. Cold: index build 8.5–9.2 s plus source 2.8 s.

The page's list read through the ui's own transport (TCP + token, as the container does), warm,
taken apart by hand: **~880 ms** = `anfs rpc` start and token ~200 + `dsm __argv list` 184 +
`dsm list --json --up` 430–445 + `yq` re-parse 40 + moving 555 KB.

The Ruby side, in the ui's dev image (bin/plugin-test with an uncommitted timing test, the real
787-row list as the fixture, RPC faked), median of 7, ms:

| step | ms |
|---|---|
| JSON.parse of the 555 KB response | 1.9 |
| fake read + SDK typing of 787 rows | 12.5 |
| Filters.parse + shown/closed | 4.5 |
| every facet's choices with counts | 9.9 |
| GET /items, read cached | 49.2 |
| GET /items, read cached, counts stubbed to 0 | 41.1 |
| GET /items, cache cleared (fake RPC) | 62.1 |

So **with counts 49 ms, without 41 ms**: counting is ~8 ms. The page on a cold ui cache is its
RPC reads in sequence: `dsm.store.list` 450 + `wsm.repo.list` ~2 000 (DsmUi.context) + `dsm.counts`
~800 (the version) + `dsm.list --up` ~880 + ~60 Ruby ≈ **4.2 s**; within 15 s and an unchanged
store version, ~50 ms. Of the 4.2 s: process spawn and RPC plumbing ~1.8 s (≈450 ms × 4),
the tools' own reads ~2.3 s (wsm's the most), JSON parse 2 ms, counting 8 ms, rendering ~40 ms.

## 3. Home (GET /anfs)

Both traces (a9b9709c965667acf1cf0425dd581c81, 21 160 ms; d649dcf24318603795aa97fc400a1d29,
8 620 ms, started as the first ended, 2026-12-23 06:27:21 and 06:27:42 +08) hold **one span each**:
the Rack server span `GET`, no children. **Too coarse to attribute**: anfs-d0ple's route naming
plus a child span per RPC read (Anfs::RPC#result_of: method, exit, ms) would make it provable.
Concurrent at 06:27:28: GET /new (1.6 s) and GET /admin (2.4 s).

What Home reads (organization_routes.rb:89-104, the plugins' attentions and space sections), each
timed now through the TCP socket, warm, median of 3:

| read | ms | cached in the ui? |
|---|---|---|
| `wsm.show(space: anfs)` (root_space, `:101`) | **7 020** (wsm alone 5 600) | **no**: the app's `rpc.read` (`app.rb:334`, `rpc.rb:58`) |
| `dsm.notice.list(space:, in_force:)` (lib/space.rb:46) | 3 830 (dsm alone 2 700) | 15 s |
| `wsm.repo.list` (dsm_ui.rb:53) | 1 970 (wsm alone 660) | 15 s |
| `dsm.list(repo:)` (lib/space.rb:45; not `--up`, its own key) | 940 | 15 s |
| `dsm.counts` (the three attentions, the rail) | 780–1 280 | 15 s |
| `dsm.store.show(space:)` | 640 | 15 s |
| `chorus.store.show(space:)` | 620 | 15 s |
| `anfs.organization.list` | 575 | the org list's own |
| `dsm.store.list` | 450 | 15 s |

In sequence that is ~16.8 s; with the concurrent /new and /admin on the same host, **21 s fits a
Home on a cold ui cache**; 8.6 s fits the next Home, the cached reads hit and `wsm show` (7 s,
never cached) read again. Both are inference, not span evidence.

## What to do (largest first)

1. **Cache `wsm.show(space:)` on Home** (the plugins' read: 15 s, stale while revalidating) and
   find why `wsm show anfs` takes 5.6 s on its own: 7 s off every Home.
2. **Cut the per-read process cost** (~450 ms each): one long-lived `anfs rpc` per ui connection
   (the SDK opens one per request), or `__argv` resolved in-process / cached per tool version, and
   no `yq` re-parse of a read's output (check the first byte, trust the tool's JSON). Under the
   launchd path wsm.repo.list is 2.0 s against 0.66 s direct: worth a look on its own.
3. `dsm notice list --space --in-force` at 2.7 s direct: from the index, as list is.
4. Facet counts: leave in Ruby (8 ms).
5. Child spans per RPC read in the ui (with anfs-d0ple), so the next slow Home names its read.

## Log

### 2026-12-23

- Done 1, and Home's reads in parallel (kernel da0ab0f, claude-code): `Anfs::ReadCache`, the one
  cache (stale while revalidate, now single-flight on a miss) for a plugin's reads, the ui's own
  (`rpc.cached`: wsm show on Home and every space page) and the catalog; cleared at any job's end.
  `Anfs::Concurrent` (threads, ≤ 8): Home's attentions, root space and catalog at once, a space
  page's plugin sections, `Plugin#read_all` for plugins (dsm: stores + store show, list beside its
  version, item 3 reads, unit 5). Home's Observe tiles (Grafana, GlitchTip; a new tab when their
  URL is set). Trial ui on :9393 against the real RPC, read grant (before = main 2eee906, wsm's
  yq batching already in): Home cold 28.8 → 10.9 s, warm 3.7 → 0.05 s; /anfs/items cold 8.7 →
  6.7 s, warm 0.07 → 0.09 s. Cold Home is now its longest chain (wsm show, then the dsm section's
  stores, then notice list --in-force). Headless shell check of Home and items, 1440/390, light and
  dark: no page errors, tiles open in a new tab. telemetry_test's request-log test fails on main
  too (not this change).
