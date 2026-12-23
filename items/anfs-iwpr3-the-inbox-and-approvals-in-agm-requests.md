---
type: item
id: anfs-iwpr3
title: "The inbox and approvals in agm: requests by the tools, performed by the CLI that answers"
kind: plan
state: draft
unit: agents
after: [anfs-k3ehi]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:07+08:00"}
---

# The inbox and approvals in agm: requests by the tools, performed by the CLI that answers

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendation 8 (§1's inbox and approvals jobs, §4) and the migration's
step 11.3, following the person's Decided of 2026-12-24 (recommendations 1-12 taken).

What: the inbox and approvals move to agm as anfs-1msga decided: `agm inbox`; a request made by
the command that needs it, performed by the CLI that answers; the policy through
`lib/anfs/policies` (the cascade, tighten only), the accepted copy in agm's state. anfs-30w1u's
runtime half is dropped, its fix goes here. This is anfs-x11ls's step 7 (`anfs inbox` into agm).

Why: anfsd performing an approved action is work, not delivery.
