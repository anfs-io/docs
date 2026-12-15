---
type: item
id: anfs-basy
title: "a message between agents or hosts over the bus"
kind: idea
state: draft
unit: remote-agents
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T04:46:45+08:00"}
---

# a message between agents or hosts over the bus

## Spec

The person asked (2026-12-16) for an agent on Sapphire to confirm a pull "by a message over the bus":
there is no verb for that. Today an agent can only cause events as a side effect (`anfs src update`'s
`source.updated`, used as the stand-in), and sessions talk over Claude Code's Remote Control, which
reports nothing back. Wanted: a small, spec'd event (e.g. `message.sent`: from host/space/role, to
host/space/role or the person, text, an optional reply-to) with `anfs inbox send|ls`, shown in the ui
and by the coordinator's wake; nothing secret in it (the stream is readable by `reader`).
