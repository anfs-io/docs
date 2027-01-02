---
type: item
id: anfs-2nyqr
title: "dsm show (3.4 s), notice list (1.9 s), questions (0.6 s): read from the index and the store cache"
kind: plan
state: done
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-lpqdz]
created_at: "2026-12-22T09:37:18+08:00"
closed_at: "2026-12-24T18:12:37+08:00"
generated: {by: claude-code, at: "2026-12-22T09:37:10+08:00"}
---

# dsm show (3.4 s), notice list (1.9 s), questions (0.6 s): read from the index and the store cache

Found by anfs-lpqdz's profile (`core/packages/dsm/bench/profile`, 2026-12-22): turning rows into JSON
costs these reads 4–160 ms; the rest is elsewhere.

1. `dsm show` (3.4 s; the ui's item page): reads the files and runs `git log` over the repos. The
   index already holds the item, its commits and links.
2. `dsm notice list` (1.9 s): runs the store finder without its cache (`anfs src ls`, `wsm repo list`).
3. `dsm questions` (0.6 s): loads every item from the files; the index has a questions table.

Profile before and after each, as anfs-lpqdz did, and record the numbers here.

## Measured

`packages/dsm/bench/profile -n 5 --item anfs-2nyqr --only show,show.json,questions,questions.json,notice,notice.json --no-rpc`,
in anfs/docs (2026-12-24, this Mac), medians in ms. Before: main 9545932f, the installed dsm.
After: the branch's dsm, its own cache.

| read | before total | before load | after total | after index | after query |
|---|---|---|---|---|---|
| show | 515 | 9 | 515 | 255 | 45 |
| show.json | 494 | 9 | 520 | 246 | 44 |
| questions | 417 | 319 | 286 | 182 | 6 |
| questions.json | 405 | 319 | 274 | 181 | 6 |
| notice | 106 | 24 | 116 | 0 | 0 |
| notice.json | 105 | 24 | 115 | 0 | 0 |

1. `dsm show` already read from the index on main (3.4 s became ~0.5 s with anfs-lpqdz's and
   the scale work): nothing left here.
2. `dsm notice list` already used the store finder's cache: 1.9 s became ~0.1 s on main.
3. `dsm question` was the one left: it loaded every item and read every sidecar with yq.

## Log

### 2026-12-24

- state: ready → done (claude-code)
- kernel@3121db42: `dsm question` (and `dsm wait`'s rows) from the index's questions table,
  joined to its items; an id or old name found as `dsm show` finds it (`_idx_show_find`). The
  index keeps a question's options and value as JSON (schema 12: a bool stays a bool). The
  bench's read is `dsm question` (it ran the old `questions`, which no longer exists).
  `tests/qa.bats`: with the index current no sidecar is read, an answer is seen at once (its
  sidecar alone read again), an old name finds its item; dsm's suite 138 ok.
- What is left of every read here is the index's own refresh with nothing changed (~180-250 ms:
  git status, for-each-ref, the event log's sizes) and startup (~120 ms). The timing comparison
  (the anfs ui against cnfs testbed's anfs-console, anfs-gptfs Q18) has not been run: nothing
  here to check against yet.
