---
type: document
kind: research
created_at: "2026-12-19T23:22:10+08:00"
description: "FTS5 stays: the query is 10-30 ms where rg is 20 ms on the real store and 1 s at 100x; chorus's own overhead (startup, freshness, a quadratic hint, a fork per row) is what is slow; rg is worth adding only as a --grep mode for regex and substrings"
generated: {by: claude-code, at: "2026-12-19T23:19:39+08:00"}
---

# Research: Benchmark chorus search: the SQLite FTS5 index against ripgrep, for speed and query flexibility

For [anfs-h6hz7](anfs-h6hz7-benchmark-chorus-search-the-sqlite-fts5.md).

## Method

- **Stores.** The real anfs-dev store (632 items, 45 units, 217 docs, 915 files, 7.7 MB; its index
  also 2,649 commits of 6 code repos and 13,473 events) and rws (4 items, 6 units, 4 docs, 20
  commits, 13,376 events). Synthetic: a copy of anfs-dev's tracked files with its items,
  attachments and documents repeated 10x and 100x, every copy's ids renamed consistently and ~3% of
  its words swapped for others of the store (x10: 6,320 items, 2,134 docs, 8.7k files, 72 MB; x100:
  63,200 items, 21,304 docs, 86.5k files, 720 MB). Units not repeated; no code repos (one commit);
  their events the host scope's (13,380). x1 is the same copy at 1x, for refresh costs.
- **Isolation.** All under the session's scratch dir; `CHORUS_CACHE_HOME` pointed at a scratch
  cache with a hand-written `projects.tsv` that adds the synthetic stores as projects (a source no
  store owns cannot be indexed: [anfs-3smkn](anfs-3smkn-chorus-index-a-source-no-store-owns.md)), and
  for the store walk rws's `up` set to x10 (so rws -> x10 -> anfs). The real stores were only read.
- **Timing.** No hyperfine on this machine; a small Python runner (`subprocess`, wall clock),
  medians of 7 runs (real stores), 5 (x10), 3 (x100). macOS, Apple Silicon, rg 16.0.0, SQLite
  3.54.0. "sqlite3" rows run the exact SQL `chorus search` builds (search.sh's `_sr_store_sql`,
  sourced), with no chorus around it; "rg" is `rg -i -l` over the store's directory.
- **Cold.** Cold here is the index built from nothing (what the first search on a new machine
  pays). A page-cache-cold run of rg could not be made (`purge` needs root); every store fits in
  RAM, so warm is the normal case for both.

## Speed

### Cold: the index from nothing

| Store | Files | Build (`chorus index`, no index) | Index size |
| --- | ---: | ---: | ---: |
| rws | 14 | 1.0 s | 5.5 MB |
| anfs-dev | 915 (+2,649 commits, 13k events) | 5.8 s | 17 MB |
| x10 | 8.7k | 28.7 s | 92 MB |
| x100 | 86.5k | 439 s (175 s user, 261 s sys) | 856 MB |

rg needs no build. At x10 and x100 the build also lost its links and item bodies to ARG_MAX
([anfs-939eo](anfs-939eo-chorus-index-awk-over-every-path-hits.md)).

### Warm queries, one store (median ms)

anfs-dev (`chorus search --here --limit 0`; sqlite3 with and without the events part):

| Query | chorus | sqlite3 | sqlite3, no events | rg -l | Rows (chorus) |
| --- | ---: | ---: | ---: | ---: | ---: |
| one rare word (`ripgrep`) | 228 | 19 | 12 | 19 | 7 |
| one common word (`index`) | **705** | 28 | 21 | 21 | 86 |
| three words, all (`sqlite index refresh`) | 241 | 19 | | 37 (3 chained) | 2 |
| any of three (`OR`) | 293 | 20 | | 21 | 27 |
| phrase (`'git stays the single truth'`) | 220 | 17 | | 20 (-F), 19 (-U \s+) | 2 |
| prefix (`orient*`) | 248 | 19 | | 21 | 15 |
| regex (`chorus (search\|list) --[a-z]+`) | - | - | | 19 | - |
| filter: `--kind plan --state done --unit chorus index` | **670** | 10 (SQL WHERE) | | 50 (front matter, chained) | 9 |

rws: chorus 173-205, sqlite3 17-19 (the events part is most of it: 13k events, a handful of
items), rg 9-13.

x10 (`--limit 0`):

| Query | chorus | sqlite3 | rg -l | Rows |
| --- | ---: | ---: | ---: | ---: |
| one rare word | 334 | 21 | 105 | 44 |
| one common word | **25,910** | 108 | 121 | 768 |
| three words, all | 255 | 21 | 131 | 20 |
| any of three | **3,011** | 51 | 114 | 233 |
| phrase | 225 | 25 | 108 | 11 |
| prefix | **1,006** | 32 | 112 | 116 |
| regex | - | - | 106 | 131 files |
| filter (kind, state, unit) | **29,628** (1 run) | 15 | 241 | 90 |

x100 (chorus at its default `--limit 20` and the ui's 200; sqlite3 limited to 20 and not):

| Query | chorus 20 | chorus 200 | sqlite3 20 | sqlite3 all | rg -l | Matches |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| one rare word | 448 | 2,381 | 45 | 48 | 916 | 413 files |
| one common word | 1,319 | 3,630 | 901 | 909 | 1,033 | 7,358 files |
| phrase | 421 | 1,066 | 27 | 29 | 932 | 101 |
| prefix | 530 | 2,766 | 139 | 137 | 951 | 1,144 files |
| three words, all | 426 | | 43 | | 999 | 208 files |
| regex | | | | | 958 | 1,270 files |
| filter (kind, state, unit) | not run (x10: 30 s) | | 59 | | 1,959 | 903 files |

The common word at x100 is slow in SQL too, and it is chorus's SQL, not FTS5: the snippet is made
for every match inside the CTE before the dedupe and the sort. For items alone (`index`, x100):

| SQL | ms |
| --- | ---: |
| chorus's (snippet in the CTE, then window, then ORDER BY) | 419 |
| the same query, snippet in the outer SELECT with ORDER BY ... LIMIT 20 | 27 |
| rank first (LIMIT 20), snippet for those 20 | 16 |
| count(*) of the matches | 9 |

The documents part is the same (471 ms). Snippets for the top rows only make the common word at
x100 ~50 ms instead of 900 ([anfs-k5trr](anfs-k5trr-chorus-search-snippets-for-the-top-rows.md)).

### Where chorus's time goes (anfs-dev, one rare word, ~228 ms)

| Part | ms | How measured |
| --- | ---: | --- |
| bash start, libraries, the command line | 70 | `chorus search` with no word (exits at the usage error) |
| the source and the store chain (projects cache, `_fmt_source`) | ~15 | xtrace phases |
| freshness: git status (14), for-each-ref of 6 code repos (46), meta read (2 sqlite3, ~10), event-log stat | ~100 | `chorus index --check` 184 total; components timed alone |
| the query (one sqlite3) | 15-20 | as the sqlite3 column |
| rows: a `$(anfs_row ...)` fork per row (~0.6 ms each), anfs_table, the list cache | 15-30 | xtrace |
| the one-phrase hint, `${out//[[:space:]]/}` over the whole output | 42 ms at 7.8 KB, 3.7 s at 78 KB, 12.2 s at 146 KB | timed alone on real output |
| `--repo` (what the ui passes): wsm repo list | +600 | `--repo anfs-dev/docs`: 867 ms (rare), 1,354 ms (`index`, 200) |

The hint (anfs-rbv2c's, stack@27edadb) is the quadratic: it is most of the 705 ms on the real
store, the 25.9 s at x10 and the 2.4-3.6 s at x100 with `--limit 200`
([anfs-tbopc](anfs-tbopc-chorus-search-the-one-phrase-hint-is.md)). A filter reads up to 2,000 rows
and matches each in bash, so it pays the hint and the forks on 2,000 rows (30 s at x10); it also
caps `--limit 0` at 2,000 silently.

### Across stores

| Stores | sqlite3 ATTACH (chorus's SQL, LIMIT 20) | chorus search from rws (walks up) | rg -l over the dirs |
| --- | ---: | ---: | ---: |
| 1 (rws `--here`) | 17 | 189-195 | 9 |
| 2 (rws + anfs-dev) | 26-29 | | 19 |
| 3 (rws + x10 + anfs-dev) | 37-39 | 388-422 | 117 |

ATTACH costs ~10 ms a store; chorus pays each store's freshness check (~100 ms) on top. chorus walks
only up the tree: no sideways search of sibling stores.

### Refreshing after an edit

| Store | No change (`chorus index`) | One file edited, not committed | One file edited and committed | Edit, then `chorus search` |
| --- | ---: | ---: | ---: | ---: |
| x1 (anfs-dev, no code repos) | 169 | 286 | 326 | 316 |
| x10 | 157 | 285 | 335 | 366 |
| x100 | 319 | 455 | 549 | 561 |

One edit costs ~120 ms over the check, a commit ~170 ms, at any size; what grows is the check (git
status over 86k files: 173 ms). rg is always current and pays nothing.

## Flexibility

| | chorus search (FTS5 as chorus exposes it) | FTS5 could | rg over the files |
| --- | --- | --- | --- |
| AND | the default: every word, anywhere in the row | | per line; per file needs chained `-l` |
| OR | `a OR b` (capitals) | | `-e a -e b`, alternation |
| NOT | `a NOT b`; `a NOT NOT b` is an FTS5 syntax error | | per line `-v`; per file `--files-without-match` chains |
| Phrase | one quoted argument; matches across line wraps | `NEAR(a b, n)` too | `-F` only within a line; across wraps `-U 'a\s+b'` (the store is hard-wrapped: `the index` 30 files with -F, 32 with -U) |
| Prefix | `word*` | a `prefix='2 3'` index (x100 `orient*` 139 ms vs 27 for a word) | `\bword\w*` |
| Substring, infix | no (`dex` does not find index) | the trigram tokenizer | yes |
| Regex | no | no (the CLI's REGEXP is a full scan) | yes, PCRE2 too |
| Fuzzy, typos | no | no (spellfix1 is not shipped) | no |
| Case | folded | | sensitive unless `-i`/`-S` |
| Diacritics | folded (`cafe` finds Café: unicode61, remove_diacritics 1) | 0, 1, 2 | not folded |
| Stemming | none: `index` 43 items, `indexes` 5, `index*` 47 | `porter unicode61` | none |
| Punctuation, code | letters and digits only: `backlog.md` is `backlog md`, `_sr_cmd` is `sr cmd`; `->>`, `--limit` find nothing, silently (a word starting `-` is taken as an option unless after `--`) | | exact bytes, any token |
| Field scope | no: `title:search` is the phrase "title search" | `{title}: word`, `title : word` | `^title:.*word` on front matter |
| An item's id | not indexed: `chorus search h6hz7` finds what refers to anfs-h6hz7, not the item | an id column | the file name (`rg --files \| rg id`) |
| Ranking | bm25, title x4 over body | weights per column | none (file order) |
| Snippet | 14 tokens around the match, marked « » | `highlight()` for whole fields | the line, `-C n` context, `--json` byte offsets |
| Counts | no count output (rows, `--limit 0`) | `count(*)`: 9 ms at x100 | `-c`, `--count-matches`, `--stats` |
| Structured filters | `--type`, `--since`, any list key (`--kind --state --unit --store`), applied after the query in bash, at most 2,000 rows | SQL WHERE on the item's columns (10 ms) | front-matter regexes, chained, approximate (a body line `kind: plan` counts) |
| Git history | commit subjects (FTS5); not bodies, not diffs | bodies, trailers | none; `git log --grep / -S / -G` |
| Events | substring, every word AND, unranked; OR and NOT ignored, so `a NOT b` returns the events with both ([anfs-r06oj](anfs-r06oj-chorus-search-events-ignore-or-and-not-a.md)) | FTS5 over type, subject, data | substring and regex over the month files |
| Freshness | brought current on every read (100-320 ms) | | always current |
| Errors | `the query is not one FTS5 reads: <words>`: no position, no hint | | rg's regex errors name the position |
| Stores | the store and every one above it, nearest first, a ref once (nearest wins) | | any dirs, no dedupe, no order |

What the ui needs from a result, and who has it:

| Field | chorus search --json | rg |
| --- | --- | --- |
| ref (id, path, `repo@sha`, `item#Q1`) | yes | the path; an item's id from its file name |
| type (item, unit, doc, qa, notice, commit, event) | yes | from the path, roughly; commits and events not at all |
| title, kind, state, unit, date | yes | only by reading the front matter |
| store, store_id, url | yes | no |
| snippet with the match marked | yes | the line (`--json` gives offsets to mark) |
| order by relevance | bm25 | no |

## Verdict

- **Speed.** The FTS5 query is not the problem: 10-30 ms on the real stores, 27-140 ms at x100 for
  anything but a very common word, and that one is chorus's SQL (snippets for every match), not
  FTS5. rg matches it on the real store (~20 ms) and falls behind with size (100 ms at x10, ~1 s at
  x100), and never gives ranks, types or links. What a person waits for is chorus around the query:
  ~70 ms to start, ~100 ms of freshness per store, a fork per row, and the quadratic hint, which
  alone turns 20 ms of SQL into 0.7 s on the real store and 26 s at x10. The ui adds 600 ms of
  `--repo` (anfs-4gg9e).
- **Flexibility.** FTS5 has what a search of the work needs (all-words, OR, NOT, phrases across
  wraps, prefixes, diacritics, bm25, snippets, filters by kind/state/unit, commits, several stores
  in one query). rg has what a search of text needs: regex, substrings, punctuation and code
  tokens, exact case. Neither is fuzzy. Chorus leaves FTS5 features on the table: field scope
  (`title:`), the item's own id, stemming, counts.

## Recommendation

1. **Keep FTS5** as the search. No hybrid by default: rg at x100 is slower and returns less.
2. **Fix chorus around it first**, in this order (the first two are most of the time):
   [anfs-tbopc](anfs-tbopc-chorus-search-the-one-phrase-hint-is.md) (the hint: test emptiness, a
   one-line fix), [anfs-k5trr](anfs-k5trr-chorus-search-snippets-for-the-top-rows.md) (snippets
   for the top rows, no fork per row, filters in SQL),
   [anfs-r06oj](anfs-r06oj-chorus-search-events-ignore-or-and-not-a.md),
   [anfs-939eo](anfs-939eo-chorus-index-awk-over-every-path-hits.md),
   [anfs-3smkn](anfs-3smkn-chorus-index-a-source-no-store-owns.md), and anfs-4gg9e for the ui.
3. **Add `chorus search --grep`** (rg over the stores' files), as part of anfs-k5trr: the same
   store walk and REF TYPE STORE SNIPPET rows, each file joined back to the index by path for its
   id, type, title, kind, state and url (or, with `CHORUS_INDEX=off`, read from the file, where
   chorus search now fails with exit 69). It is for regex, substrings and code tokens, and the
   answer to a query that has no FTS5 token (`->>`): chorus can say so and name `--grep`. Cost: rg
   becomes an optional dependency (`anfs_require` when used), ~100-150 lines of bash and specs;
   speed ~90 ms of chorus plus rg (20 ms real, 1 s at x100), no freshness check needed.
4. **Index changes** (one schema bump, one rebuild: 6 s on anfs-dev): the item's id (and aliases)
   in `items_fts`; `title:`/`body:` words mapped to FTS5 column filters; `porter unicode61` (recall
   for prose: `index` finds indexes; the cost is stemming surprises, and exact forms need a second
   table); a `prefix='2 3'` index only if short prefixes turn out common. A better parse error:
   name what FTS5 rejected (a doubled or leading operator) and suggest quoting it or `--grep`.
