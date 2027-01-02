---
type: item
id: 2ivfbdlsk1
title: "A dev daemon binary is never rebuilt: runtime fixes land while the old dsmd and anfsd run"
kind: bug
state: draft
unit_id: 6ee2b9sfi6
name: moray
created_at: "2027-01-02T22:57:34+08:00"
generated: {by: claude, at: "2027-01-02T22:57:35+08:00"}
---

# A dev daemon binary is never rebuilt: runtime fixes land while the old dsmd and anfsd run

## What

Found by bundle (tspkdu43yn), 2027-01-02: this Mac runs dsmd and anfsd from dev builds (~/.local/share/anfs/tools/{dsmd,anfsd}/dev/, named by ANFS_DSMD_BIN and ANFS_ANFSD_BIN) made on 2026-12-30. `ppm install -r anfs/dsmd` and `anfs/anfsd` restart that binary but never rebuild it, so runtime fixes (chowder's WAL load, lagoon's schema) landed and were reported live while the old binary kept running. Rebuilt by hand from runtime 1538509 (old kept as *.pre-lagoon).

## Done when

A runtime change reaches the running daemons without a hand build: either the packages build from the runtime clone when it is ahead of the binary (and say so), or `ppm install` warns when a dev binary is older than the runtime's main; `anfs doctor` (or the daemon's version) shows the commit each daemon runs, so a stale one is visible.
