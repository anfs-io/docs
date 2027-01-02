---
type: item
id: anfs-udrnk
title: "A job's own anfsd and bus in its sandbox, so a trial ui or an RPC test never meets the live one"
kind: task
state: draft
unit_id: 65cb1y2n5d
tags: [security]
name: chestnut
created_at: "2026-12-28T22:51:07+08:00"
generated: {by: claude-code, at: "2026-12-28T22:50:58+08:00"}
---

# A job's own anfsd and bus in its sandbox, so a trial ui or an RPC test never meets the live one

## Spec

A job's sandbox (`agm help sandboxes`) gives a shell its own XDG and ANFS homes and the job's tools
first, but starts no services: a call over RPC still reaches the live anfsd, and the live bus. The
trial uis (anfs-zdd5z, anfs-7hf2x) and the quire-orm spike (anfs-2ie2u) each worked around it by
hand: an anfsd or ui of their own, in the foreground, on their own port and state, the bus URL
pointed nowhere (one trial joined the live bus for a minute before it was noticed).

- A job can have its own anfsd (and nats, if anfsd needs one) in its sandbox's homes: its own port,
  token and state, never the live bus; started and stopped by a command (`agm sandbox up|down`, or
  what the grammar makes it), the job's ui pointed at it.
- Removed with the sandbox; refused while the job's tools are not the ones on PATH.
- The briefs' trial-ui steps then use it instead of hand-set variables.
