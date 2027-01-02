---
type: item
id: anfs-djez2
title: "Epic: move to production: anfsd running an organisation's hosts"
kind: plan
state: draft
unit_id: ov6mkzcl1q
tags: [fleet]
name: hallway
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:21:59+08:00"}
---

# Epic: move to production: anfsd running an organisation's hosts

**Decided:** (the person, 2026-12-24) no organisation is in production yet: anfs, cnfs,
LGAT and RWS are all in heavy development, a proving ground, so there are no backports and no
legacy compatibility to keep. The hub's default-limits bug (anfs-ytxbm) is fixed now; the rest is
this milestone, to work towards, not started now.

## The goal

anfsd runs an organisation's own hosts for real (meaning A of anfs-ip65w: fleet nodes, a hub and
the leaves joined to it, dispatch, the inbox, the bus), for more than one person's hosts. It is
never in a product's customer path (meaning B): the products keep their decision
(AGENT-NATIVE-REVIEW.md §7, anfs-3cvx 3). Why, and what limits it today: [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md).

## What it gathers

In this order, the first three first (the research's recommendation 3):

1. anfs-ytxbm (bug, remote-agents): a hub at default limits takes one device. Fixed now.
2. anfs-5g2cf (task, remote-agents): the hub attests `host` from the stream it sourced.
3. anfs-2aubg (plan, agents): `anfs event ls` in Go.
4. anfs-dwzba (task, toolkit-api): a write through RPC says who (after anfs-qu9s8).
5. anfs-fa11x (plan, operations): anfsd's health out of band.
6. anfs-mxs1l (plan, agents): backup and restore of a host's anfs state, with a drill.
7. anfs-1ny19 (plan, remote-agents): the hub moves without re-joins.
8. anfs-5khaa (task, remote-agents): fleet version skew, tested.
9. anfs-hau7f (bug, agents): the shipper drains a backlog fairly across scopes.
10. anfs-nbnay (plan, agents): event log retention (review F8).
11. anfs-1pu8y (task, remote-agents): layer publisher users scoped by space.
12. anfs-n6t6q (plan, agents): an off-host, append-only audit copy of each host's log.
13. anfs-3djxi (plan, setup): signed releases verified at `anfs upgrade`.

Already filed and part of it: anfs-ceeb (owner accounts, TLS on the leaf listener, owner tags;
re-scoped after anfs-u8krt), anfs-xfuc (anfsd as a system service under its own user),
anfs-ca45b (ring 0 under its own identity), anfs-ewjz8 (fleet upgrades over the bus).

Before any host not the person's joins a hub, land anfs-qu9s8 (the ui's writes only for the
logins tsm's policy lists) and anfs-i7wc (runs not as the person on the host): they close the two
widest existing gaps (the research's recommendation 5).

Until this milestone is done, the supported configuration is one person's hosts, one person per
host.
