---
type: item
id: anfs-xgekb
title: "Register notice.* event types in anfs-io/events' type registry"
kind: task
state: draft
unit_id: 1y234rcrkc
name: snail
created_at: "2026-12-19T19:37:11+08:00"
generated: {by: claude-code, at: "2026-12-19T19:36:28+08:00"}
---

# Register notice.* event types in anfs-io/events' type registry
dsm (since `chorus` 0.29.0, anfs-zil8n) publishes `notice.published`, `notice.responded`, `notice.final` and
`notice.withdrawn` (subject: the notice's id; data: register, publisher, state, space, role,
question, response, reason as each applies), in the register's space only. They are not in
anfs-io/events' type registry, as `question.asked` and `question.answered` were not (anfs-e79i2):
register them with those. Open question: whether an addressed space should also get the event in
its own space's log (today a space's listener hears its notices only through the register's
space).
