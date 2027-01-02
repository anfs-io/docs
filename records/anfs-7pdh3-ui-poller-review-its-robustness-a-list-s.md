---
type: item
id: anfs-7pdh3
title: "ui poller: review its robustness (a list's failure kept until the next reconcile, 300 s)"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: plateau
created_at: "2026-12-22T14:23:15+08:00"
generated: {by: claude-code, at: "2026-12-22T14:23:06+08:00"}
---

# ui poller: review its robustness (a list's failure kept until the next reconcile, 300 s)

Seen at the cutover (2026-12-22): the ui started while the toolkit API's listener was down; Sources
and Stacks served "closed the connection without an answer" for up to 300 s after the listener was
fixed, while the pages read on demand (Items) recovered at once. The poller (containers/ui's
lib/anfs/poller.rb) keeps each list in memory, re-read on a bus event or every RECONCILE (300 s).

To analyse (the person: "maybe it is already as robust as it can be"): retry a failed read sooner
(a backoff from seconds up to RECONCILE) instead of keeping the failure a whole period; whether the
listener coming back is an event the ui can hear; what a page shows while a list is stale (its age,
"retrying"), so a stale error is never shown as current.
