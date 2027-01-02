---
type: item
id: 43zj1tmiuo
title: "A store's id and settings in store.yml at its root; child stores inside one repository"
kind: plan
state: done
unit_id: 6ee2b9sfi6
name: spigot
created_at: "2027-01-02T04:15:08+08:00"
closed_at: "2027-01-02T12:06:22+08:00"
generated: {by: claude, at: "2027-01-02T04:15:09+08:00"}
---

# A store's id and settings in store.yml at its root; child stores inside one repository

## What

The person, 2027-01-02: a store is described as a space is. `space.yml` at a space's root holds its
id; a store's `store.yml` should sit at the store's root with its id in it, not in `.anfs/`, which
is not a standard place. A repository can then hold more than one store: a directory with its own
`store.yml` is a child document store (the words of anfs-s38n0 Q26), for example `backend/` and
`frontend/` beside the root store's own records.

## Today (FORMAT.md 3.2, sections 1 and 2.6)

- `.anfs/id` (the store's id, which names its index and its cross-store references),
  `.anfs/store.yml` (prefix, format, glossary settings), `.anfs/commits-map.tsv` (written once by
  an old migration).
- The record directories are declared by each kind in its package.yml (the kinds register):
  `items/` and `units/` (wim), `reports/` (rsm), `releases/` (vrm), `notices/` (the register),
  `adr/` and `standards/` (the document types with a home). Other documents live anywhere
  (`notes/`, `guides/`, the root). There is no `documents/` directory.
- `.anfs/` exists in the five docs stores on this host and in rjayroach's infra repository:
  `wsm repo create` writes `.anfs/id` into every repository it makes, and only dsm reads it.

## Questions

See anfs-836z7 Q7 for the remote's name (`docs-<id>`, the store's id), which this keeps.

## Log

### 2027-01-02

- state: draft → done (claude): landed: kernel 0ee1ad74, sdk 3d8197d, five stores at format 4
- landed: merged, the five stores migrated, pushed
  - landed 2027-01-02: kernel 0ee1ad74 (8 commits, rebased on 55f191cb) and sdk 3d8197d merged and pushed; the five live stores migrated (anfs 3.1->3.2->4, 105 s, 1591 moved, 175 ids, 3163 references; cnfs 25 s; rws 19 s; roteoh 11 s; rjayroach 10 s), each validate with no fails (anfs dsm ok 2099 warn 2, wim warn 86), wim list and dsm question list read in each, the ui's items page 200; pushed. The other spaces' coordinators told before and after. Rollback heads: /private/tmp/claude-501/s/890545998482/scratchpad/landing/heads.tsv.
- the person's go on landing
  - The person's go (tier 3), 2027-01-02: 'Yes to landing Spigot once the rebase reports clean, definitely': merge spigot-build into kernel and sdk main, migrate the five live stores to format 4, push. By: human:rjayroach, recorded by the coordinator.
- OKF re-evaluated for the bundle concept: keep store.yml (coordinator, 2027-01-02)
  OKF is v0.3 (SPEC 12), pre-1.0, no releases, 2 contributors; v0.3 broke v0.2 twice (13.1). Bundle metadata lives only in the root index.md's front matter (8.1); no manifest file, no bundle in a bundle; an index.md below the root has no front matter (8), and conformance (11.1.2) requires it, so a child store marked by an index.md with front matter would make the parent non-conformant. store.yml is an asset to OKF (3.2), so it never touches OKF. store.md would either become a concept (with a type) or be skipped, and repeats index.md's title and description. Spigot breaks no OKF rule (no layout is set; <id>-<slug>.md and .log.md are fine; per-directory index.md is optional, so FORMAT 6.1 listing it as a departure is slightly wrong). Nothing beyond today is enabled: OKF's own tools (visualize, okf-consume and okf-generate skills, validate.py) already work on a conformant bundle; GitBook has no OKF import or publishing. Recommendation a: keep store.yml with the root index.md as the OKF marker; add license to index.md; let Quire accept x- keys (OKF producers keep unknown keys, 4.1); a child store's description in its store.yml, never an index.md with front matter. Optional: run OKF's validate.py in dsm validate's tests. Sources: github.com/open-knowledge-format/open-knowledge-format (README, SPEC), discussions/46, gitbook.com/blog/what-is-okf-open-knowledge-format.
- the index reviewed for the layout change (coordinator, 2027-01-02)
  One SQLite database per store in dsm's cache (~/.cache/anfs/tools/dsm/<store id>.sqlite3; anfs's 44 MB), never in the repo, rebuilt from git. Tables: records (items 1217, units 47, reports 7: front matter whole as JSON, body in FTS5), docs (293 other .md, type from front matter), attachments 406, questions 151, notices, commits 7454 with trailers and commit_items (progress), links 12984 and record_links (references), events 29989, record_changes 12720 (field history). Every read checks freshness with one git status, one for-each-ref per repo and one stat of the event cursor, and re-reads only changed paths. Counts are SQL count(*): kind by state over anfs's items in 37 ms; no file listing or grep. What the layout change touches: the index tells a file's role by its path (index.sh _idx_kind, format/records.sh: the items' and units' declared directories, notices/), and records.type holds the directory's kind name (items, units, reports), which wim's items.sh and views.sql and 29 queries filter on. With one directory the role comes from the front matter's type and kind, read already; records gains type (item, document) and kind columns. Optional: kind and state as indexed columns generated from front_matter (json_extract has no index; 37 ms today). A flat directory costs nothing per read (only changed paths are read); attachments are still told by <id>-<slug>.<part>.
