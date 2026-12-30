---
type: item
id: anfs-2080u
title: "wsm, cxm, rsm and the ui's missing?: not found as 66, core's code (after jackdaw)"
kind: task
state: draft
unit_id: toolkit-api
name: eden
created_at: "2026-12-30T22:30:26+08:00"
generated: {by: claude, at: "2026-12-30T22:30:27+08:00"}
---

# wsm, cxm, rsm and the ui's missing?: not found as 66, core's code (after jackdaw)

## Why

jackdaw (anfs-dg1wh) gave not found and no store exit codes of their own (core's log.sh:
`ANFS_EX_NOTFOUND` 66, `ANFS_EX_NOSTORE` 68; AGENTS.md "Exit codes"), carried as the toolkit
API's error code (the SDK's `NotFound`, `NoStore`), and dsm and wim keep them. The other tools
still exit 1 for not found: wsm, cxm and rsm define `EX_NOTFOUND=1` of their own, and the ui's
`missing?` (containers/ui/app.rb, wsm space and skill show) reads exit 1 as a 404.

## What

- wsm, cxm and rsm take core's `ANFS_EX_NOTFOUND` (and `ANFS_EX_NOSTORE` where they say no
  store), their tests with them; then the ui's `missing?` reads 66 (`Anfs::SDK::NotFound`).
- Any other tool's not-found `anfs_die` moves as it is touched.

## Log

### 2026-12-30

- cnfs (report 0b6bfbdd, 2026-12-30): a space with no document store still exits 1, not 68: dsm.doc.list, dsm.question.list, dsm.record.show, wim.item.list, wim.item.show with space=cnfs/marketing ('none of its repositories here is a document store') raise CallFailed; only a named store that is missing (dsm store show nonesuch) is 68. The space-resolving path needs ANFS_EX_NOSTORE too.
