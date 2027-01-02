---
type: item
id: anfs-9v6kv
title: "dsm at scale: show answers from the index, lint reads it; the curve at 1k, 5k and 20k items"
kind: task
state: done
unit_id: 1y234rcrkc
created_at: "2026-12-24T05:34:44+08:00"
closed_at: "2026-12-24T05:34:44+08:00"
generated: {by: claude-code, at: "2026-12-24T04:55:42+08:00"}
---

# dsm at scale: show answers from the index, lint reads it; the curve at 1k, 5k and 20k items

The person asked on 2026-12-24 what two years of docs do to dsm. This store held 858 items, 47
units, 8.7 MB and 1912 commits that day, and it grows by about 700 items a month, so 10-20k items
is plausible. On this store `dsm show <id>` took 4.6-5 s and `dsm lint` 10 s; rg took 0.03 s,
`dsm search` 0.5 s and `dsm list` 0.67 s.

## Where the time went

Measured with dsm's functions wrapped (inclusive times, this store):

- **show**: it read the whole store every time:
  - `_fmt_load`: every unit's and item's front matter (~0.9 s), through a bash loop over each
    line awk gave it;
  - `_doc_ready`: every document, plus `_doc_relations`, a links awk and a git log over the
    whole history (1.4 s);
  - `_fmt_progress`: a git log over the code repos (~1 s);
  - the graph of `after:` over every item;
  - references, bodies and rows (~0.8 s).
- **lint** (11.2 s):
  - `_doc_ready` 2.0 s;
  - `_fmt_lint_git` 2.0 s: progress again, plus `git log -M` for renames over the whole history;
  - xref 1.6 s: `_ref_scan` over every file;
  - glossary 1.5 s;
  - bodies 1.2 s;
  - `_fmt_unit_block` 0.9 s: quadratic, each unit looped over every item;
  - `_fmt_load` 0.8 s;
  - a subshell, or a process, per unit, per document and per finding.

Both grew faster than the store. On the synthetic store, show went from 2.5 s at 1k items to
80 s at 20k, and lint from 5 s to 372 s.

## What changed (kernel 2829767b on main, `Dsm-Item: anfs-9v6kv`)

- **`dsm show <item>` answers from the index.** index.sh's `_idx_show_find` and
  `_idx_show_item` find the item by id or aka. Then they read:
  - its own file;
  - the documents the index says name it (the docs table's new `fm_unit` and `fm_items`);
  - its commits and branches (one SQL);
  - the part of the `after:` graph around it. A recursive CTE over the new `afters` table finds
    its ancestors and descendants, and graph.sh's awk derives the values with `ONLY=<id>`.
  The text and the `--json` are the same bytes as main's. This was compared item by item: 59
  items of the 1k store and 40 of this store, backlinks included. A unit, a catalog row and a
  document's path are still read from the files.
- **`dsm lint`**:
  - xref is read from the index's links. A malformed `refs:` entry is the new `ref_bad` table,
    and a file the index does not hold is scanned.
  - Unmerged commits come from the index's commits (the same SQL as dsm list's).
  - Renames come from `<store id>.renames` beside the index, read on from the last lint's commit
    (all again after a history rewrite).
  - Without an index (`DSM_INDEX=off`) it reads the files and git as before. The findings are the
    same both ways.
- **Both**:
  - Front matter is read by one awk that writes bash's assignments, with no bash loop over its
    records, and awk stops at the end of the front matter (`nextfile`).
  - The units' lists are joined in one sort and awk.
  - The units' generated lists are read in one awk, the catalogs in one grep.
  - The accepted ADRs' histories are one `git log`, and their files one `git cat-file --batch`
    (when the history has no merge).
  - The bodies' and the vocabulary's awks put a cheap `index()` or one regular expression in
    front of their many regular expressions.
  - No subshell per document, per unit or per finding.
- The index's schema goes to 8, so each machine rebuilds its index once.
- New: `tests/synth.bash` (`synth_store <n>`, a synthetic store of n items with units, `after:`,
  attachments, notes, ADRs, a glossary, ~2 commits an item, and a code repo with trailers and
  unmerged branches), `bench/scale` (the curve) and `tests/scale.bats`. scale.bats checks that
  show and lint from the index equal the files' on the synthetic store, with a finding of each
  rule the index now serves (xref, link, vocabulary, items-list, unmerged, frozen, renamed), and
  that a lint's refreshes leave the index as a rebuild makes it. The touched files'
  suites pass: scale, index, records, docs, glossary, refs, graph, features, write and migrate.

## Before and after

`packages/dsm/bench/scale -r 3` (lint before: `-r 1`), this Mac, the median in seconds. Before:
main 3f98a7ae. After: the branch that became 2829767b. "lint" is from nothing: no renames read
yet, as on a fresh cache. "lint again" is the next one.

| read | 1k before | 1k after | 5k before | 5k after | 20k before | 20k after |
|---|---|---|---|---|---|---|
| show | 2.50 | 0.48 | 12.0 | 0.44 | 79.7 | 0.72 |
| show --json | 2.38 | 0.56 | 11.8 | 0.50 | 81.4 | 0.73 |
| list | 0.48 | 0.46 | 1.81 | 1.87 | 10.7 | 9.88 |
| list --json | 0.22 | 0.23 | 0.79 | 0.78 | 7.73 | 7.47 |
| search | 0.17 | 0.17 | 0.19 | 0.20 | 0.37 | 0.36 |
| lint (from nothing) | 5.07 | 1.84 | 40.5 | 10.1 | 372 | 75.5 |
| lint again | - | 1.72 | - | 7.43 | - | 26.1 |

This store (867 items, its own cache): show went from 5.3-6.9 s to 1.0 s, and lint from 9.5 s to
3.3 s.

**At 20k items:**

- show stays under a second. What is left is the index's refresh (git status over 22k files,
  ~90 ms), the backlinks query and one awk over the subgraph.
- lint is ~26 s, and it now grows with the store linearly: 1.7, 7.4, 26 s. The rest is mostly
  bash's loops over every file (loading ~8 s, documents ~4 s, xref ~2.5 s, the units' lists
  ~2 s). Making it incremental (findings kept per file by blob, with `--all` for everything)
  would take it to seconds. That is the next step if lint is run on every commit.
- list is 7.5-10 s, the same as before. This change did not touch it, but it is the ui's main page.

## Other scaling risks

1. **list and the ui's pages**: `dsm list --json` takes 7.5 s at 20k items. Every list page in the
   ui and the rail's counts pay that. Next: the derived graph values and progress kept in the
   index, not derived on every read.
2. **unit and document show**: they still read the whole store. `dsm show u1` takes 65 s at 20k
   and `dsm show adr/...md` 62 s. Next: the same index path as an item's (the unit's items and
   documents are in the index already).
3. **git history**: the synthetic store at 20k is 40k commits and a 290 MB .git. This store's
   .git is 50 MB at 1.9k commits, about 26 KB a commit, so ~1 GB at 40k commits. A clone of the
   synthetic 20k store took 36 s locally, and a network clone is slower. Full-history reads are
   gone from show and lint, but the first lint on a cache still runs `git log -M` over all of it
   (~45 s at 20k).
4. **the index**: it is 112 MB at 20k items and a full rebuild takes ~150 s. That happens on
   every schema bump, after a cold cache, and on every machine. Each read's refresh runs git
   status over the store (~90 ms at 22k files).
5. **agents reading whole files**: items average 6 KB here, and the largest are 57 KB
   (anfs-orrt's spec). A unit's generated list grows a line per item, so a unit with 1,000 items
   has a 1,000-line `## Items` section that every reader of the unit loads. Agents should search
   (`dsm search`, rg) and show, not read units or a directory whole. At 20k items, `dsm list --json`
   without filters is itself 12 MB.
6. **`items/` as one directory**: 20k items plus their attachments is ~22k entries. Globbing it
   costs ~50 ms (`_fmt_attachments`), and editors and file browsers slow down with it.

## Log

### 2026-12-24

- state: draft → done (claude-code)
