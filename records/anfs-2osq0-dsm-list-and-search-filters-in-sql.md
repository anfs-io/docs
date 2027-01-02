---
type: item
id: anfs-2osq0
title: "dsm list and search: filters in SQL, client paging with --limit and --after, no default limit"
kind: task
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T13:58:51+08:00"
closed_at: "2026-12-24T13:58:51+08:00"
generated: {by: claude-code, at: "2026-12-24T12:48:49+08:00"}
---

# dsm list and search: filters in SQL, client paging with --limit and --after, no default limit

**Decided:** (the person, 2026-12-25) list commands page like SQL: no default limit (no `--limit`:
you get them all); the client adds `--limit N` and `--after <cursor>`; the filters are pushed into
the SQL WHERE of the index, not applied in shell after reading everything. dsm first (its sqlite
index; `dsm list --json` took 7.5 s and 12 MB at 20k items in the speed audit, anfs-9v6kv), and
`dsm search` sharing the same filters and paging.

**Decided:** (the person, 2026-12-25) the filter flags' shape, the standard for every tool's list:
a field filter is `--<field> <value>` (`--state ready`, `--kind bug`, `--unit dsm`, `--needs
person`); a comma list on one field is OR (`--state draft,ready`), different flags AND; no other
operators (no NOT, ranges or expressions). A derived condition keeps a named flag (`--unblocked`):
`dsm list --state ready --unblocked` is ready and nothing in the way. Bound parameters in SQL.

**Decided:** (the person, through the coordinator, 2026-12-25) the filter flags and paging are core's
table library's (`distro/lib/anfs/table.sh`), so every tool's list has them: it parses `--<field>
a,b` (a declared column, else a usage error naming the columns), filters and pages in-memory rows
itself, `--limit`/`--after` with `next_cursor`. A tool with an index (dsm) is given the parsed
filters (an API of table.sh) and says them as its WHERE with bound parameters, the same meaning;
tests in core's table tests for the library and dsm's for the SQL path, the same results both ways.

## What changed (kernel, branch list-paging)

- **Paging is table.sh's** (with cli.sh's parsing), so every list has it: `--limit N` (from 1) and
  `--after CURSOR` are list flags beside `--sort` and `--columns`, applied after the filters and the
  sort. The cursor is opaque (hex): the tool, the command, the list's order (`--sort`'s keys, else
  `ANFS_LIST_ORDER`, the key a command gives its rows in, else the command's own) and the last
  row's values of it, then its id; a page is stable while rows before or after it come and go. A
  cursor of another list or order is a usage error. Paged, `--json` is `{"rows": [...],
  "next_cursor": "..."}` (`next_cursor` only when there are more); a table says `next: ... --after`
  on stderr. A key named `limit` or `after` (dsm list's `after:`) has no filter flag any more; a
  command's own `--opt` of either name stays its own (`event ls --after <id>`; event ls refuses
  `--limit`). The toolkit API has `limit` and `after` params on every list (methods.sh).
- **The API for an index** (table.sh): `anfs_list_filters` (the parsed patterns and filters: key,
  column, list or not, values), `anfs_list_filtered` / `anfs_list_paged <next>` (done by the
  command: not again), `anfs_list_cursor` / `anfs_list_cursor_read`, `anfs_list_page_json`.
- **dsm list**: the filters are the index query's WHERE (index.sh `_idx_where`: table.sh's
  meaning, globs as GLOB over lower(), a cell's `-` and `~`, a list key's items, `<org>/<name>`),
  every value a bound parameter (sqlite3's `.parameter`, loaded with `.import` from a file of dsm's:
  never in the SQL's text). The page is the same query: `(path, id) > cursor ORDER BY path LIMIT
  n+1`. A filter SQL cannot say (a `\`, a `[:class:]`, an extglob, non-ASCII) is left to table.sh
  over what the WHERE kept, and table.sh pages then, with the same cursor (`ANFS_LIST_ORDER=path`).
  `--sort` and `--up` page in table.sh.
- **dsm search**: no default 20 (every match); its filters the same WHERE, bound (its own LIKE
  translation, interpolated, is gone); its page the ranking's keyset (group, rank, store, type,
  ref; the cursor's row never again), LIMIT n+1, the extra row dropped before any snippet is made.
  `--grep` pages in table.sh.
- **The ui**: its search reads a page of 200 (`{rows, next_cursor}`): `DsmUi.page_rows`.

Where paging lives: **table.sh** (the person's call, and the only place every tool's list gets it);
dsm supplies the query.

## The bench (bench/stores of bench/scale, best of 3, the host under load: load average 10-50)

| dsm list --json | 1k before | 1k after | 20k before | 20k after | 20k bytes |
|---|---|---|---|---|---|
| (all) | 0.24 s | 0.26 s | 8.1 s | 8.2 s | 12.4 MB |
| `--state=ready` | 0.27 s | 0.24 s | 8.1 s | 6.1 s | 3.5 MB |
| `--state=^done,dropped --kind=task` | 0.32 s | 0.24 s | 8.5 s | 5.6 s | 2.5 MB |
| `--limit 50` | - | 0.25 s | - | 5.0 s | 31 KB |
| `--limit 50 --state=ready` | - | 0.25 s | - | 5.0 s | 31 KB |
| `--sort=-created --limit 50` | - | 0.53 s | - | 11.4 s | 31 KB |

The floor at 20k is no longer the filtering: 4.9 s of the 5.0 is `_idx_derived`, the `after:`
graph (blocked, blocked_by, depth, unblocks) derived for every item by graph.sh's awk before the
query; the paged query itself is 0.7 s. Next: derive the graph for the page's rows only (as `dsm
show` does, its recursive CTE over `afters`) when no filter names a derived key.

## Open

1. **No NOT** (the person's 2026-12-25 shape): `^` still negates in table.sh and dsm's WHERE.
   Removing it breaks lists that use it today: kernel tests in agm, wsm, ppm, iso, anfsd, events
   and core; extensions' cim (`cim device list --status=^enrolled`, which cim prints as a next
   step), obsidian and ventoy. A change of its own, across both repos.
2. **Globs**: a value is still a glob (`--assignee 'agent*'`, `deb*` for `anfs/debian-13`); is a
   glob an "operator" the shape rules out?
3. **The SDK**: a paged result is `{rows, next_cursor}` while the methods' result schema says an
   array; the ui unwraps it (`DsmUi.page_rows`). The SDK (anfs/sdk) needs a page result type.

## Log

### 2026-12-24

- state: draft → done (claude-code)
- merged: kernel@abd5ab36 on main (not pushed). Suites: dsm search, index, records, commands, graph 56/56; core table, rpc, registry, events 182/187, the 5 failing on main too in the same harness (columns.yml, summaries, __schema, emit space, event ls order); ui plugin 128/128; ownership and layering 0; anfs tool validate packages/dsm no new fail (claude-code)

**Decided:** (the person, 2026-12-25) all recommended: (1) `^` (NOT) is removed, its own change across kernel and extensions (cim's `--status=^enrolled` next step, obsidian, ventoy, about ten kernel packages' tests); (2) no globs, `--json | jq` instead; (3) the SDK's paged result type goes with the SDK rebuild (anfs-ts6zw); (4) working out what blocks what for the page's rows only (5 s to under 1 s at 20k), a task; (5) the cursor keeps `--after`; dsm's `after:` field filter is `--after-item`; `event ls` moves its `--after <id>` onto the cursor.

**Decided:** (the person, 2026-12-25) (6) `approvals:` stays all person (a run's landing; runs are paused); the anfs space's AGENTS.md now says work the coordinator briefs is merged by its agents under the person's standing go (anfs/anfs, this change).

### 2026-12-24 (filters-2: the Decided's 1, 4 and 5)

- merged: kernel@8af7c982, kernel@18779bac, kernel@d3523a9d, extensions@cba6023 on main (not pushed) (claude-code)
- (1) no NOT: table.sh drops `ANFS_LF_NEG`/`_AL_NEG` (a `^` is a character of the glob), no alias; dsm's WHERE, dsm search's `--type`, dsm `--needs`/`--unit`, event ls `--severity` lose their own `^`; cli.sh's help and completion say so. Callers list the values instead: cim's next step and examples (`device list --status=discovered,defined,present,prepared`; host and network list the statuses that need something), ovm's problems by name, ventoy, and the tests of agm, wsm, ppm, iso, core (table, registry, events) and dsm (claude-code)
- (5) `--after` is the cursor everywhere: `event ls` (anfs's and wsm's) pages by id on the standard cursor (`--limit`, `--after` a page's `next_cursor`; `--json` `{rows, next_cursor}`), `-f` takes `--after` but no `--limit`, `--cursor FILE` neither; `anfs_event_ls_cursor` gives wsm listen's `... N more: wsm event ls --after <cursor>`. dsm list's `after:` filter is `--after-item` (claude-code)
- (4) dsm list works out blocked, blocked_by, depth and unblocks for a SQL page's rows alone (`_idx_graph_for`, dsm show's graph made for many ids); a filter or sort on a derived key (`--unblocked`), an unpaged list, `--up`, or `--after` without `--limit` derive every item first, then page. Output byte-identical to before on the 1k and 20k bench stores (8 reads, JSON, the table, stderr). bench/scale and bench/run time `list.page` (`dsm list --limit 50`) (claude-code)
- Bench (bench/scale's stores, best of 3, wall clock, load 3-9): 1k `list --limit 50` 0.22 → 0.18 s; 20k `list --json --limit 50` 4.71 → 0.62 s, `--limit 50 --state=ready` 4.72 → 0.63 s, the table's `--limit 50` 4.70 → 0.62 s; `--limit 50 --unblocked` 4.67 → 4.45 s (every item's, by design); unpaged `list --json` 7.89 → 7.47 s. `scale --ms`: list.page 167 ms at 1k, 604 ms at 20k (claude-code)
- Suites (rebased on main, temp HOME, fakes for podman/brew/ssh): dsm all 16 files; core table, registry, events, rpc; wsm listen, skills; agm work, agm, message, interaction; ppm validate-installed; iso; obsidian spaces; ventoy: all pass but 7 that fail on main too in the same harness (events: emit space, event ls order; registry: columns.yml, summaries, __schema; ventoy: ls store, isos). cim not run (never on macOS). ownership, layering, calls 0; anfs tool validate on every touched package no new fail (claude-code)
- Open: the ui still reads a leading `^` in its URLs (anfs-ui-kit's `Anfs::Facets`, vendored from the SDK; dsm's ui/lib/filters.rb and its README call it dsm list's form): the ui's own, beside `not=`, a change in the SDK (claude-code)
