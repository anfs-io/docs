---
type: item
id: anfs-nwl8r
title: "dsm's stores cache stays stale when a space.yml is a link or a store is added"
kind: bug
state: done
unit_id: docs-cleanup
name: nurse
created_at: "2026-12-31T13:58:45+08:00"
closed_at: "2026-12-31T14:56:42+08:00"
generated: {by: claude, at: "2026-12-31T13:58:46+08:00"}
---

# dsm's stores cache stays stale when a space.yml is a link or a store is added

## Report

rjayroach/technical (8bc08eea, 2026-12-31): adding `dsm.stores.docs` to rjayroach/technical's space.yml (a symlink into the rjayroach/anfs source) and committing the docs repo's `.anfs/id` and `store.yml` left `~/.cache/anfs/tools/dsm/stores.tsv` unchanged: `dsm store list` did not show the store and `dsm validate` said "no document store is found from it" until the cache was deleted by hand. Its guess: the freshness check reads the link's mtime, not the target's.

## Fix

The cache's freshness follows links (the target's mtime, `stat -L`) and counts a store's own `.anfs/id` and `store.yml`; a test that changes a linked space.yml and a new store's files, then lists.

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed in kernel 2d586724 (8bc08eea): bash's -nt already follows links; the cache was stamped when written, so a space.yml or store changed while dsm found the stores stayed hidden: now stamped when finding began (touch -r). A register's .anfs/id is watched too. Tests: dsm stores.bats (3 new); dsm's 22 files ok; fix suite fails match main.
