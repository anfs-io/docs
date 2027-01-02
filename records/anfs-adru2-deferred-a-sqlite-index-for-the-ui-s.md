---
type: item
id: anfs-adru2
title: "A SQLite index of a source (items, Q&A, events, commits, docs); git stays the single truth"
kind: plan
state: done
unit_id: mwuwe6que9
created_at: "2026-12-19T06:30:50+08:00"
closed_at: "2026-12-19T13:45:08+08:00"
generated: {by: claude-code, at: "2026-12-19T06:30:42+08:00"}
---

# A SQLite index of a source (items, Q&A, events, commits, docs); git stays the single truth

Taken up by the person (2026-12-19), no longer deferred: the reason is not list speed (12k
events, 554 items are fine in Ruby) but what an index makes possible: the Q&A inbox
(anfs-nvjor), search and orientation (anfs-yntw1), digests (anfs-dmmqr). Split from anfs-8fdma's
point 3.

The rule: anything a future agent should know is in git; the index holds only what can be
rebuilt from git (plus nothing else). Deleting it loses nothing.

1. **Owned by chorus**, one database per source in its XDG cache
   (`$XDG_CACHE_HOME/chorus/<source>.sqlite3`), never in the repo. Tables: items (front matter
   columns, body), attachments (research, review, findings, qa, session), questions (from the
   Q&A sidecars), events (from the event log), commits (sha, date, author, subject, trailers:
   `Chorus-Item` links commits to items), docs pages. FTS5 over titles, bodies, questions,
   commit subjects.
2. **Freshness**: incremental by git (last indexed commit per repo; changed paths only) and the
   event log's offset; `chorus index [--rebuild]`; every read checks it is current first (cheap:
   a rev-parse) so nothing reads stale rows.
3. **Readers**: `chorus list` and the ui's lists (facet counts as GROUP BY, sorting in SQL) move
   onto it behind the existing interfaces (`ChorusUi::Filters`, `Anfs::Facets` apply), so pages
   do not change; click-through still reads the file.
4. **Measure** before and after on the real source; specs prove a rebuild equals the incremental
   result.
5. Not here: search's CLI and ui (anfs-yntw1); embeddings.

## Done

stack/chorus 0.25.0 (`a2d5d21`): `packages/chorus/home/.local/lib/chorus/index/index.sh`, its own
module (format.sh's `_fmt_cmd_list` calls it first: two lines; bin/chorus: `chorus index`).

- **Where**: `$XDG_CACHE_HOME/chorus/<project>.sqlite3` for a project's own source (a worktree of
  it, or a source no project has: `<directory>-<hash>.sqlite3`). 16 MB for this source.
- **Tables**: items (front matter columns as chorus list reads them, needs_line, tasks, body),
  units, features (catalog rows a `<unit>#<slug>` trailer names), docs (every other .md), attachments
  (research, review, findings, log, qa, session), questions (from `items/<id>.qa.yml`, anfs-nvjor's
  format), repos, commits (all of each repo's default branch and other branches), commit_items (the
  `Chorus-Item` trailers), branches, branch_ids, event_files, events (the lines of the scopes the
  project lives in: its source's and repos' spaces, `host` for a repo in none). FTS5 (external
  content, `snippet()` works): items_fts, units_fts, docs_fts, questions_fts, commits_fts. Every
  file's row carries its blob (git's hash as read) and the last commit that changed it (none: read
  from a working tree that differs).
- **Freshness**: every read checks first (one `git status --porcelain=v2 --branch` of the source,
  one `for-each-ref` per repo, one `stat` of the month files): 0.16 s for `chorus index --check`.
  Stale, it reads again only the changed paths (between the commit indexed and HEAD, plus what
  differs from HEAD now or did then), a repo's new commits (all again after a rewrite; their order
  from the branch's whole `git log`, so it is git's), its other branches when they moved, each month
  file from its offset (a half-written line waits). One transaction with a guard: a refresh another
  finished first is redone from what that one wrote. A failed refresh does not fail a read: chorus
  list reads the files.
- **CLI**: `chorus index [--rebuild] [--check] [--path]`; `CHORUS_INDEX=off` reads the files.
- **Readers**: `chorus list` (the same bytes as the files' read: `--json` from SQLite when no list
  flags, else the rows through anfs_table). The ui's Items, Board, unit pages and Home's waiting
  count read `chorus list --json` through anfs rpc, so they read the index; their pages did not
  change. The display (`chorus show`, the item's page) still reads the files.
- **Dependency**: package.yml `system: {debian: [sqlite3], fedora: [sqlite]}`; macOS's own
  `/usr/bin/sqlite3` (3.54) serves. Needs 3.38+ (JSON `->>`), FTS5.
- **Specs**: `tests/index.bats` (6): list from the index equals list from the files (JSON, table,
  filtered); what it holds and its stamps, FTS5 snippets, questions; a stale index found
  (`--check` exits 1) and refreshed before a read (a commit, an uncommitted edit, an edit of a
  dirty file, a revert, code commits, a branch, the event log growing); a rebuild equals the
  incremental refreshes (items added, edited, removed, a catalog row, a sidecar, an aka trailer, a
  branch merged, main rewritten, a half-written event line, a new month file), and deleting it loses
  nothing; four reads at once leave it whole; a source that is no git work tree is read from its
  files. Run on macOS and in debian:trixie (sqlite3 3.46.1) with chorus.bats: all pass. chorus.bats,
  qa.bats, write.bats, docs.bats, help.bats, the ui plugin's specs and RuboCop pass.

## Measurements

On this source (588-590 items, 866 files indexed, 2526 commits in 7 repos, 13030 events), best of
3-5, this host:

| Read | Before (files) | After (index) |
|---|---|---|
| `chorus list --json` in the source | 2.54 s | 0.20 s |
| `chorus list` (table) | 2.04 s | 0.35 s |
| `chorus list --repo anfs-dev/docs --json` (what the ui's rpc runs) | 3.17 s | 0.80 s (0.6 s of it `wsm repo list`: anfs-4gg9e) |
| a read after 2 files changed (incremental) | - | 0.21 s |
| `chorus index --rebuild` | - | 4.1 s |
| ui `/items`, first load after `pcm down ui && pcm up ui` | 10.3 s | 9.4 s |
| ui `/items`, `/items?state=done`, `/items/board` (cached read) | 21-54 ms | 22-32 ms |
| ui `/events`, `/events?severity=error` | 100-180 ms, 60 ms | 100-125 ms, 52 ms |

The ui's cold page is still slow: every chorus read pays `wsm repo list` (anfs-4gg9e), and the
page makes several (each project's list for the waiting count, the questions read from the files:
`chorus questions` 1.1 s). Its warm pages were already served from the ui's 15 s cache; what the
index changes there is the re-read behind it (3.2 s to 0.8 s).

## Decisions

1. **The ui does not open the database.** Its facet counts and sorting stay in `Anfs::Facets`
   over `chorus list --json`'s rows (a few milliseconds of the 22 ms page), not GROUP BY: the ui runs
   in a podman container, on macOS through a VM's bind mount, where SQLite's file locks are not
   shared with the host's writer, and freshness needs git on the host anyway. So no gem in the ui's
   Gemfile and no mount; "behind the existing interfaces" is `chorus list --json`. If the ui ever
   needs SQL (search, anfs-yntw1), it asks chorus through rpc (a `chorus search --json`).
2. **Events stay in the ui's memory** for the Events page (loaded at start, then the bus): 0.1 s, not
   worth a second path. The index holds the project's scopes' lines for digests and search
   (anfs-dmmqr, anfs-yntw1); the event log's files stay the truth, their offsets the freshness.
3. **The commit a row came from** is the last commit that changed the file (git log over the range),
   not HEAD at index time, so a rebuild and an incremental refresh stamp alike.
4. **Progress stays computed at read time** in SQL from commits, trailers, aka and catalog rows (the
   same rules as `_fmt_progress`), so a change to an item's `repos:` or `aka:` needs no commit
   re-read.

## For anfs-nvjor's inbox

The questions are in the index (`questions`: path, item, round, qid, prompt, type, options, state,
value, note, asked_by, session, asked_at, answered_by, answered_at, blob, commit; FTS5 over prompt
and note). To move the inbox onto it: `_qa_cmd_questions` reads `SELECT ... FROM questions JOIN
items` after `_idx_usable && _idx_refresh` (as `_idx_list` does), keeping its `--json` keys; the
page then needs no change, and `chorus questions` drops from 1.1 s to about 0.2 s.

## Log

### 2026-12-19

- state: ready → done (claude-code)

- 2026-12-19: index.sh, chorus index, chorus list on it; specs; Debian run; merged (stack
  `a2d5d21`, chorus 0.25.0 after anfs-nvjor's 0.24.x); installed with ppm; ui restarted
  (`pcm down ui && pcm up ui`). Headless Chrome (Playwright, channel chrome) at 1440x900 and
  390x844, light and dark: `/items` renders 590 items, ticking state ready gives "119 of 590 items"
  and `?state=ready`, sort by priority, `/events` and `?severity=error`, the item's page; no page
  errors. Findings: anfs-4gg9e (`--repo` through wsm), anfs-7xlta (check.bats's cache test fails on
  main).

**Confirmed by the person (2026-12-19):** the three departures: the ui never opens the database; the Events page stays in memory; a row is stamped with the last commit that changed its file.
