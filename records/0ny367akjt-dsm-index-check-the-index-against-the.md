---
type: item
id: 0ny367akjt
title: "dsm index check: the index against the files and schemas, run nightly as a routine - EDIT - EDIT"
kind: idea
state: draft
unit_id: 6ee2b9sfi6
name: bobbin
created_at: "2027-01-02T16:05:49+08:00"
generated: {by: claude, at: "2027-01-02T16:05:50+08:00"}
---

# dsm index check: the index against the files and schemas, run nightly as a routine - EDIT - EDIT

## What

The person, 2027-01-02, after bug 1o6wghg85q (documents missing from the index): a check that the index holds what the store's files and schemas say it should, run periodically like the updater's check (ANFS_UPDATE_CACHE_DURATION, 86400), its interval a user setting.

## Shape (proposed)

- `dsm index check [<store>]`: walks the files on its own, independent of the loader, and compares them with the index: every record of every kind the store's schemas declare is in `records` and its tables; no row without a file; each row's blob matches its file's; the schemas' hash matches the index's key. Prints rows per finding, exits 1 on any. `--fix` rebuilds.
- Run nightly as a routine (swallow, beret stage 3): `routines/store-check/routine.yml`, `on: schedule` from a setting (ANFS_DSM_CHECK_INTERVAL, default daily), over every store on the host; a finding posts a notice to the space's coordinator and, once stagecoach lands, becomes an event an agent acts on (files the bug itself).
- The same check in the tests: run on copies of the five stores, so a loader bug is caught before it lands.
