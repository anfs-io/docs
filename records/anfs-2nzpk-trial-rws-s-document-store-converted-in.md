---
type: item
id: anfs-2nzpk
title: "Trial: RWS's document store converted, in Backlog.md's app, then through anfs"
kind: task
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-tm7x2]
name: kelp
created_at: "2026-12-28T11:25:58+08:00"
closed_at: "2026-12-28T16:39:01+08:00"
generated: {by: claude-code, at: "2026-12-28T11:25:50+08:00"}
---

# Trial: RWS's document store converted, in Backlog.md's app, then through anfs

From [lamb (anfs-gbdqc)](anfs-gbdqc-evaluate-backlog-md-2-1-vs-the-document.md), decided by the
person 2026-12-28 (y all): its Q9 and Q12 c, step (5) of Q8's order.

## Spec

RWS's document store (small) runs in Backlog.md's app and then through anfs, on one converted copy,
so the person sees both sides working on the same items.

## Plan

- A clone of RWS's document store in a job's scratch (`agm job path <job> scratch -p`), never
  pushed (rws-io is the person's beyond `.anfs`).
- Converted with `wim export --backend backlog-md`.
- Backlog.md installed as the backend's declared package, never by hand.
- The person's click-through (below).
- Then the anfs run-through on the same copy through the backend: sample items created, worked in
  a job, asked, answered and closed through wim, agm and the ui; both sides see the same items.
- Recorded on this item: what worked, what did not, and whether the person worked in the terminal
  (the terminal-ui idea's question).

**Needs the person:** the click-through, once the copy is converted: Backlog.md's browser and
terminal ui (Q12 c: its own terminal ui for the trial), clicking through and adding tickets.

## Log

### 2026-12-28

- state: draft → dropped (claude-code): dropped (the person, 2026-12-28): task backends for Backlog.md and Jira closed after trowel's (anfs-l6q2n) critical eval; the Quire idea goes on in an item of its own
