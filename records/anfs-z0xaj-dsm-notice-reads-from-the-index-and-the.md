---
type: item
id: anfs-z0xaj
title: "dsm notice reads from the index and the store finder's cached tree, not wsm each read"
kind: task
state: draft
unit_id: 1y234rcrkc
name: ravine
created_at: "2026-12-23T08:31:17+08:00"
refs: [anfs-z1jkv, anfs-adru2]
generated: {by: claude-code, at: "2026-12-23T08:10:29+08:00"}
---

# dsm notice reads from the index and the store finder's cached tree, not wsm each read

From anfs-z1jkv (item 3 of its "What to do"): `dsm notice list --space --in-force` took 2.7-3.8 s,
the last link of a cold Home's longest chain. Approved by the person 2026-12-23.

Where the time went (bench/profile --wrap, warm, this store, which has no notices): not the
notices' files (one yq, ~0 here) but the spaces' tree `_nt_tree` built on every read: the store
finder's `_pj_lists` (anfs source ls, wsm repo list: 1.9 s) and `_pj_roles` (wsm ls, a yq over
the space.yml files: 0.5 s), then wsm ls again (0.5 s).

## Done

- The store finder's cache (stores.tsv) carries the tree: a `#t` line per space (parent, docs,
  register, where the register comes from, directory), written with the `#d` lines and found again
  with them (the same watched paths: a space.yml, a space, a source). `_nt_tree` reads it; a cache
  from before the `#t` lines is found again once. An older dsm skips them.
- The index (schema 7) keeps each notice whole (`notices.doc`) and each responses' sidecar
  (`notice_qa`); `_nt_load` reads them, the register's index brought current first as dsm list's
  (the working tree's changes too), the files only when there is no index (DSM_INDEX=off, no
  sqlite3). A register with no notice reads nothing.
- Output unchanged: text and --json of notice list (in force, --space, --repo, columns), show
  and counts diffed before/after on anfs/docs (equal but indexed_at); bats compares every read
  from the index with DSM_INDEX=off on a register with notices and responses.

## Log

### 2026-12-23

- (claude-code) Built and measured; see the commit's Dsm-Item trailer.
