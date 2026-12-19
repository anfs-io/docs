---
type: item
id: anfs-adru2
title: "A SQLite index of a source (items, Q&A, events, commits, docs); git stays the single truth"
kind: plan
state: ready
unit: chorus
created: 2026-12-19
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
