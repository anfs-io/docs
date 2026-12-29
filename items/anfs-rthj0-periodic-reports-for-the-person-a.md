---
type: item
id: anfs-rthj0
title: "Periodic reports for the person: a schedule's time apart from its frequency, a readable summary"
kind: idea
state: draft
tags: [deferred]
name: glider
created_at: "2026-12-24T16:17:40+08:00"
generated: {by: claude-code, at: "2026-12-24T16:17:39+08:00"}
---

# Periodic reports for the person: a schedule's time apart from its frequency, a readable summary

The person ran the anfs space's weekly summary by hand on 2026-12-24 (`rsm run --space anfs --since 7d weekly-summary`, reports/2026-12-24T1614-weekly-summary.md, not committed) to see a report before scheduling one. Kept in view by the person.

What the run showed:

1. A schedule's time of day is a field of its own, apart from its frequency (the person: `daily 19:00` mixes the two).
2. The anfs space declares no rsm entries, so nothing is ever due; anfsd's clock is ready.
3. No narrative: RSM_NARRATIVE is unset on this host, so the report is the counted sections only (139 done, 14 dropped, 494 added, 67 waiting, 96 findings: 79 blocking).
4. It does not read as a summary: the front matter lists 1,300 lines of item ids, Added lists all 494 items one a line, and Findings gives only the counts.
5. Delivery: a written report sends the person a message (`agm message send --to person`), and later the ui's push.
6. The audience: a project manager's seat, if the person wants one other than the owner.
