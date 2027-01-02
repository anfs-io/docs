---
type: item
id: tspkdu43yn
title: "The ui's items page takes 1.3 s warm with dsmd answering; dsm's one-record refresh 0.75 s"
kind: bug
state: draft
unit_id: 6ee2b9sfi6
name: bundle
created_at: "2027-01-02T22:21:09+08:00"
generated: {by: claude, at: "2027-01-02T22:21:10+08:00"}
---

# The ui's items page takes 1.3 s warm with dsmd answering; dsm's one-record refresh 0.75 s

## What

2027-01-02 22:20: with dsmd fixed (lagoon 0vboz2fc0k, runtime 79bf7da; dsmd's items view 1.8 ms warm on a copy) and restarted, the live ui's /anfs/technical/items still takes 1.3 s warm (three GETs in a row, nothing changing). Also: dsm's refresh after one record changes takes 700-790 ms against 160 ms with nothing changed (dsmd's TestBudgetOutsideChangeVisible: 1.00-1.03 s against its 1 s budget).

## Done when

The page's time is accounted for (a trace or timing per call: which reads go to dsmd, which to a tool, what else the page computes), the slow part fixed so the warm items page is under 200 ms with the log showing dsmd answering; dsm's one-record refresh measured and cut, or its cost named for the Go engine plan if it is structural.
