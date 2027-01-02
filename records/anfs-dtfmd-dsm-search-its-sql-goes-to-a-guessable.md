---
type: item
id: anfs-dtfmd
title: "dsm search: its SQL goes to a guessable /tmp name the sqlite3 shell then runs"
kind: bug
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T05:40:29+08:00"
closed_at: "2026-12-24T05:57:58+08:00"
generated: {by: claude-code, at: "2026-12-24T05:40:07+08:00"}
---

# dsm search: its SQL goes to a guessable /tmp name the sqlite3 shell then runs

## Spec

Finding 4 of the dsm audit ([anfs-2qwi5](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.md)):
search wrote its SQL to `${TMPDIR:-/tmp}/dsm-search.$$.sql` and ran it with the sqlite3 shell,
which runs a `.shell` line too. On a host with a shared `/tmp` another user can make that file
first.

When dsm search writes a temporary file, it shall make it with `mktemp` in dsm's own cache
directory (`$DSM_CACHE_HOME/tmp`, mode 700), never at a name another user can guess.

## Log

### 2026-12-24

- state: draft → done (claude-code): merged in kernel b3017c65
