---
type: item
id: anfs-85xwz
title: "End to end: an agent finds a slow ui page from telemetry and fixes it, unprompted"
kind: plan
state: draft
unit_id: operations
blocked_by_ids: [anfs-rlvxb]
name: poet
created_at: "2026-12-22T19:25:09+08:00"
generated: {by: claude-code, at: "2026-12-22T19:25:00+08:00"}
---

# End to end: an agent finds a slow ui page from telemetry and fixes it, unprompted

Stage 3 of anfs-mszto (the person, 2026-12-22), the real end-to-end test. The case: a ui space page the person found slow and timing out (cnfs/partitia, 2026-12-22), left unfixed on purpose; nobody writes down its cause. Done when: the alert fires on its own, an agent is started by it, finds the cause from the trace, fixes it on a branch with tests, and the person approves; the page is then fast, and the alert clears. The policy (anfs-m1y4f) says what the agent may do without asking.
