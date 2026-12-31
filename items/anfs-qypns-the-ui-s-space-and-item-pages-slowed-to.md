---
type: item
id: anfs-qypns
title: "The ui's space and item pages slowed to 7-11 s today"
kind: bug
state: draft
unit_id: ui
name: harvest
created_at: "2026-12-31T13:09:30+08:00"
generated: {by: claude, at: "2026-12-31T13:09:30+08:00"}
---

# The ui's space and item pages slowed to 7-11 s today

## Why

The person (2026-12-31): the ui is slower than ever. Measured: /anfs/technical 10.9 s, an item page 7.2 s (3.2 s this morning), while /anfs 0.16 s and the items list 0.8 s (load 31-37, two agents running suites). Today's merges touching those pages: crag-rollup (an epic's progress and derived done: item show may read the whole store), piston (two new optional calls, wsm and dsm), jersey (the RPC table cache), rugby/hamster (the space page's Agents and Add a space).

## What

Find the cause by measuring each RPC call the two pages make (anfs-ui's timing log, the RPC calls one by one at the same load), fix it with a test that pins the call count or the time, and bring both pages under 1.5 s warm.
