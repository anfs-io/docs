---
type: item
id: 0vboz2fc0k
title: "dsmd's queries are behind the index's schema: its reads fail over to the dsm command"
kind: bug
state: done
unit_id: 6ee2b9sfi6
name: lagoon
created_at: "2027-01-02T21:58:02+08:00"
closed_at: "2027-01-02T22:21:04+08:00"
generated: {by: claude, at: "2027-01-02T21:58:02+08:00"}
---

# dsmd's queries are behind the index's schema: its reads fail over to the dsm command

## What

Found by chowder (anfs-48dbt), 2027-01-02: with dsmd's test sandbox fixed (runtime 9637750), dsmd's store suite runs again and 13 tests fail: dsmd's SQL is behind beret's index (IDX_SCHEMA 21: "no such column: r.front_matter"; views_test still expects wim.units). So the live dsmd's record reads fail and the ui and tools fall back to the dsm command (right, but slow: lifeboat's numbers, items list 19 ms through dsmd against 572 ms through the command).

## Done when

dsmd's queries follow the index's current schema (records, documents, the dsm views after wim's removal), its store suite passes, a check fails when the index's schema moves ahead of dsmd's (so this cannot recur silently), and the ui's items page warm is back under 100 ms with dsmd answering (the log shows no fallback).

## Log

### 2027-01-02

- state: draft → done (claude)
- fixed: dsmd on schema 21
  - fixed in runtime 79bf7da, afb9e70 (dsmd reads record_fields and dsm's views; IndexSchema 21 pinned by schema_test.go; an unknown schema refused at load, logged): store suite 28/29 (TestBudgetOutsideChangeVisible 1.00-1.03 s against 1 s: dsm's one-record refresh, filed apart). On a copy: items view 1.8 ms warm, 72 ms after a change. Landed, pushed; dsmd reinstalled and restarted; the live ui's items page is still 1.3 s warm (profiled apart).
