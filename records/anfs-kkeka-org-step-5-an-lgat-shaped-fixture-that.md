---
type: item
id: anfs-kkeka
title: "Org step 5: an LGAT-shaped fixture that proves steps 1-4 end to end"
kind: task
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-zil8n]
created_at: "2026-12-19T17:13:36+08:00"
closed_at: "2026-12-19T20:00:34+08:00"
generated: {by: claude-code, at: "2026-12-19T17:13:35+08:00"}
---

# Org step 5: an LGAT-shaped fixture that proves steps 1-4 end to end

A fixture (spec/test data, a throwaway tree under a temp HOME) shaped like LGAT: `lgat` (docs, the
top register), `lgat/technical` (its own docs; rails and solana as stub repos), `lgat/marketing`
(no docs: inherits). Prove: governance by nearest store; inheritance of reads; a reference from
technical to an lgat item and its backlink; a notice from marketing (the brand guideline) with
technical Responsible and product Consulted, the responses, the in-force view a new space sees.
The person then imports real LGAT documents (a later item; he chooses what and where).

## Built

- stack `1d226ce`, chorus 0.29.1. `packages/chorus/tests/fixtures/org-tree.bash`: a reusable LGAT
  tree for any test (`load helper; load fixtures/org-tree; setup() { chorus_setup; org_tree; }`):
  `lgat` (docs, prefix lgat, the register; `policy: {guard: block, notices: {demand:
  [lgat/marketing]}}`; an item `lgat-v1s0`, a unit, `guides/brand-guideline.md`),
  `lgat/technical` (docs, prefix tech; `rails` and `solana` code repos; `tech-r41l` refs
  `lgat-v1s0`), `lgat/marketing` (no docs; `website`), `lgat/product` (docs, prefix prod).
  `org_space <space>` adds a space later (it inherits its nearest docs); `org_own_docs <space>
  <prefix> <id> [files]` is a split; `org_item`, `org_store`, `org_code` the parts; `ORG_*_ID` the
  store ids.
- `packages/chorus/tests/org.bats`, one test per claim, 6/6:
  1. Governance by nearest store: rails and solana's main is blocked by `tech`, website's by
     `lgat`; a branch is allowed; `store list` has tech and prod under lgat.
  2. Inherited reads: from rails, `list --up`, `show lgat-v1s0` and `search` reach lgat's item
     and guide; from website, the brief is lgat's, `notice list --in-force` and `store show lgat`
     (orient's steps 0-2) are lgat's register and store.
  3. A reference and its backlink: `tech-r41l` refs `lgat-v1s0`; `chorus show lgat-v1s0` has it
     under Backlinks (text and JSON); lint clean.
  4. A notice: marketing publishes "Brand guideline v1" (document `{store: lgat's id, id:
     guides/brand-guideline.md}`, technical Responsible, product Consulted, a comment period)
     under lgat's demand grant; final is held for product; product responds from its docs
     directory (commented); final; technical's item refs it (acting, then done); `lgat/sales`,
     made after publishing, has it in force (by `--space` and from its directory) and its brief
     is lgat's.
  5. Supersession: v2 `--supersedes` v1; v1 superseded; in force is v2 alone for every space.
  6. A split: marketing gains its own store (`role: docs`, prefix mkt); website's check, brief and
     `store list` move to mkt; mkt's new item's refs to lgat's guide and v1 resolve, as do
     tech-r41l's and `show lgat-v1s0` from the website; `notice list` and a new publish from
     marketing still go to lgat's register.

## Bugs found and fixed (each with a regression test)

1. A space's directory with no docs and no repos of its own (a department just made: lgat/sales)
   was no store's: `chorus brief` printed nothing (so the orient skill stopped at step 1), and
   `list`, `search` there failed ("not a chorus source"); only `notice` worked. The cache now
   records each installed space's directory and the store its docs resolve to (`#d` lines from
   `wsm ls` and `wsm role ls`, cache v5, each space.yml watched); `_project_of_dir` falls back to
   the deepest space holding the directory, and the brief says "the directory of space X, which
   has no docs store of its own". Regression: `hierarchy.bats` "a space's directory with nothing
   of its own in it reads the store its docs resolve to" (the space installed after the cache was
   built).
2. `chorus show <doc path>` had no refs or backlinks (only its own store's links), though a
   document is a `{store, id}` target (the brand guideline every department refs). Regression:
   `refs.bats` "show of a document: its backlinks from every store, and its own refs".

Filed, not fixed: anfs-g87qk (a split: moving items with their ids; an item's commits in repos
another store governs disappear from it after a split), anfs-ds7iv (a notice's document as a
backlink; the ui's document page has no References).

## Importing real documents (for the person)

The same steps are in stack `packages/chorus/README.md` "An organisation's documents".

1. **The tree.** One space per department (`wsm new lgat/<dept>`, `wsm id --new lgat/<dept>`). A
   department that keeps its own records gets a docs store: a repository in its `space.yml` with
   `role: docs`, cloned by `wsm install`, with `chorus.yml` (`prefix: <unique on its branch>`)
   and `.anfs/id` (`wsm repo id --new <repo>`, committed). One without reads its parent's; start
   with one store at lgat and split later. Code repos are the other `repositories:`; the nearest
   store governs them at its `policy.guard`. Check with `chorus store list` and `chorus brief <dir>`.
2. **Where files go.** In the owning space's store: living documents by type (`chorus new doc
   --type guide|standard|note|adr '<title>'`, or a file copied into `guides/`, `standards/`,
   `notes/`, `adr/` with `type:` and `title:` front matter), work as items (`chorus new item
   --kind plan|task|bug|idea '<title>'`). What everyone follows (vision, brand) goes in lgat's
   store. `chorus lint` after each batch; commit in that repo with `git commit --only -- <paths>`.
3. **Refs.** In front matter, `refs: [{store: <the store's .anfs/id>, id: <item id or doc
   path>}]`, or an item id in prose (its prefix names the store). `chorus show <id or path>` lists
   what it names and its backlinks across stores; lint checks every `refs:` entry.
4. **Notices.** Publish what everyone must know to lgat's register instead of copying it: from
   the publisher's directory, `chorus notice publish '<title>' --summary '<what it says>'
   --document '{store: <lgat id>, id: <path>}' --responsible <spaces> --consulted <spaces>
   [--comment-by <date>]`; a peer may be named only under `policy.notices.demand: [<publisher>]`
   in lgat's space.yml. Consulted respond (`chorus notice respond <id> --comment ...`), the
   publisher runs `chorus notice final <id>`, Responsible spaces act through an item whose `refs:`
   names the notice; a new version `--supersedes <old>`. Every space reads `chorus notice list
   --in-force` first.
5. **A split** later: add the department's docs repo (`role: docs`) to its space.yml; its repos
   move to it, references keep resolving, the register stays lgat's. Existing items stay where
   they were written (moving them is anfs-g87qk).

## Log

### 2026-12-19

- state: ready → done (claude-code)
- Built in `~/work/anfs-kkeka` (stack), merged ff-only (1d226ce), worktree removed. Tests:
  org 6/6, refs 5/5, hierarchy 6/6; stores, docs, brief, notices, chorus, index, write, qa,
  project, help, skip, hooks, claude pass; check.bats 13/14, its cache test the known anfs-7xlta.
  shellcheck: no new findings (19 before and after on the changed scripts; the fixture clean).
- Live: `ppm upgrade stack/chorus` 0.29.1, `pcm down ui && pcm up ui`. anfs list (622 items) and
  rws list (4) the same JSON as before but this item's deleted branch; lint unchanged (anfs 1
  warning, anfs-l9vlw; rws clean); `chorus check` on stack and core main still blocks.
