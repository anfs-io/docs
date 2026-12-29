---
type: item
id: anfs-9i7j
title: "chorus-notify: other hosts' approval.requested and run.resolved, without doubling"
kind: idea
state: done
unit_id: remote-agents
created_at: "2026-12-15T19:46:31+08:00"
closed_at: "2026-12-20T09:55:10+08:00"
generated: {by: claude-code, at: "2026-12-15T19:45:42+08:00"}
---

# chorus-notify: other hosts' approval.requested and run.resolved, without doubling

Found 2026-12-15 while preparing runtime v0.5.0 ([anfs-l00k](anfs-l00k-one-bus.md)).

Today each event type has one notifier (runtime README, "Several hosts, one bus"): anfsd's notify
sink owns `approval.requested`, `run.resolved` and a space's `notify:` types, on the host that
wrote them only (since v0.5.0 it skips other hosts' events); chorus-notify owns `report.filed`,
`report.closed` and `site.failed`, every host's. So the person at the hub is not told of a leaf's
approval waiting, unless they are at the leaf.

Adding `approval.requested` to `CHORUS_NOTIFY_EVENTS` would notify this host's own approvals twice
(anfsd's sink and chorus-notify). The idea: a per-type host scope in chorus-notify, for example
`CHORUS_NOTIFY_REMOTE_EVENTS="approval.requested run.resolved"`, notified only when the event's
`host` is not this host's, with the message naming the host and `anfs inbox` there.

## Log

### 2026-12-20

- state: draft → done (human:robertroach): Landed in runtime@a36c097 (anfsd v0.10.0) with anfs-hgiui step 3: the hub (or a host alone) notifies of every host's events through anfs notify, naming the foreign host; a leaf runs no sink, so nothing doubles. Released with anfs-xqfz8.
