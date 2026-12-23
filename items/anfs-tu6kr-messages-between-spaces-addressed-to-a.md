---
type: item
id: anfs-tu6kr
title: "Messages between spaces: addressed to a space's coordinator, routed by package; a bug one type"
kind: plan
state: draft
unit: agents
after: [anfs-9h15d]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:33+08:00"}
---

# Messages between spaces: addressed to a space's coordinator, routed by package; a bug one type

From anfs-3x19l's second Decided (the person, 2026-12-24): messages are the direction for
reports, designed in their own item after the migration's steps. Supersedes [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s
recommendation 10's routing (`ANFS_REPORT_TO`, or routing a report to the owning space).

What: design messages between spaces: addressed to a space's coordinator, routed by package to
its organisation; a bug report is one type of message.

- A diagnostics command stays (what `anfs bug check` and `report diag` give today).
- `anfs bug`'s filing and `ANFS_REPORT_TO` retire.
- `agm interaction` folds in: an interaction is another type of message.
- After the handler contract (anfs-9h15d): delivery is a handler's.

Why: a bug report is one case of a space asking another's coordinator for work; one mechanism,
addressed and routed, replaces a report flow of its own.
