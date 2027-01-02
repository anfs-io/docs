---
type: item
id: anfs-e79i2
title: "Register question.asked and question.answered in anfs-io/events' type registry"
kind: task
state: draft
unit_id: 1y234rcrkc
name: prawn
created_at: "2026-12-19T13:23:30+08:00"
generated: {by: claude-code, at: "2026-12-19T13:23:26+08:00"}
---

# Register question.asked and question.answered in anfs-io/events' type registry

dsm (since `chorus` 0.24.0, anfs-nvjor) publishes `io.anfs.question.asked` (data: `round`, `questions`, a comma
list of Q ids) and `io.anfs.question.answered` (data: `question`, `state`, `round`), subject the
item's id, into the source's space (kernel `packages/dsm/FORMAT.md` 2.10). The event spec's
registry (anfs-io/events SPEC.md, REGISTRY) does not list them yet; `anfs events validate` may
flag them as unregistered. Add both, with their data keys.
