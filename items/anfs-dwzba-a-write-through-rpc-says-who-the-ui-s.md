---
type: item
id: anfs-dwzba
title: "A write through RPC says who: the ui's viewer in each call, and in approval.given's actor"
kind: task
state: draft
unit_id: toolkit-api
blocked_by_ids: [anfs-qu9s8]
tags: [security, opening-night]
name: bittern
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:07+08:00"}
---

# A write through RPC says who: the ui's viewer in each call, and in approval.given's actor

A write through the toolkit API carries a grant (read, write, terminal), never a who: the ui holds
the write token, and every write it makes is anonymous in the events (`approval.given` has no
person behind it). Tokens are made once and never rotated.

The fix, after anfs-qu9s8 (writes only for the logins tsm's policy lists): the ui passes its
viewer's login with each call; anfsd records it in the run's and the approval's actor
(`approval.given` by a login, resolved to a person by hrm); a token rotation command. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md)
(section 3, The RPC socket and its grants).
