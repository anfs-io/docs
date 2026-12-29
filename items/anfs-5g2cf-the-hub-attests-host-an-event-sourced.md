---
type: item
id: anfs-5g2cf
title: "The hub attests host: an event sourced from a leaf's stream is that leaf's, whatever it says"
kind: task
state: draft
unit_id: remote-agents
tags: [fleet, security]
name: teacher
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:15+08:00"}
---

# The hub attests host: an event sourced from a leaf's stream is that leaf's, whatever it says

The hub trusts each event's own `host`: `cloudevent.Foreign` is `e.Host != "" && e.Host != host`,
and dispatch, the report sink and notify skip only foreign events. A leaf that writes an event
into a shared space with no `host`, or the hub's name, has it treated as the hub's own: it can
start the hub's paid runs. The hub knows which staging stream it sourced each event from and does
not use it.

The fix: an event sourced from `ANFS_SRC_<device>` is that leaf's; the hub stamps `host` from
the stream, or refuses the event when the line says another host. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 3, Actors).
