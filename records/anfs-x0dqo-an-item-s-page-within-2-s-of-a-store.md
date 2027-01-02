---
type: item
id: anfs-x0dqo
title: "An item's page within 2 s of a store move: dsm record show runs as a tool (1.7-2 s)"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: russet
created_at: "2026-12-30T07:16:49+08:00"
generated: {by: claude, at: "2026-12-30T07:16:50+08:00"}
---

# An item's page within 2 s of a store move: dsm record show runs as a tool (1.7-2 s)

# An item's page within 2 s of a store move: dsm record show runs as a tool (1.7-2 s)

## Goal

An item's page opened in the second or two after its store's version moves (a commit in the store or a counted repo) takes 1.7-2.2 s; warm it is 25-40 ms. Found by cupboard (anfs-a58qo), 2026-12-30, on the live ui and the job's traced ui after its fixes (the units through wim.units, anfsd's watch and its reruns four at a time).

## What it is

- The page's `dsm.record.show` (its body, sections, commits, fields) is declared served by dsmd, but dsmd answers 69 (not answered here), so anfsd runs `dsm show` as a tool: 1.7-2 s.
- anfsd's watch reruns it as the version moves, so a page asked after the rerun is kept (25-40 ms); one asked while it runs joins it and waits for the rest.

## Ways to look at

dsmd answers `dsm.record.show` from its snapshot (the record's fields and sections from the index, its commits from the counted repos' history), equal to `dsm show --json`, as `views_test.go` holds the views equal; or the item page reads its body from the view and the commits on their own read, cached by store version.
