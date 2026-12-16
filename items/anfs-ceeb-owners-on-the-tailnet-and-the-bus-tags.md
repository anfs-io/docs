---
type: item
id: anfs-ceeb
title: "Owners on the tailnet and the bus: tags and NATS accounts per owner, a shared agents account"
kind: plan
state: draft
unit: remote-agents
after: [anfs-j9p7]
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T16:09:37+08:00"}
---

# Owners on the tailnet and the bus: tags and NATS accounts per owner, a shared agents account

## Spec

The person, 2026-12-16: hosts have owners (the Macs: rjayroach; the Raspberry Pis: RWS; VMs: their
organizations, anfs-j9p7). Each owner's machines talk within their group, and all of them are on
a wider agent bus. A device runs one tailnet at a time (Tailscale's user switching is not
simultaneous; to verify against current docs), so owners are separated inside the layers, not by
joining several networks.

**Decided:** (the person, 2026-12-16) owners on both layers:
1. **Network: one tailnet, a tag per owner** (`tag:rjayroach`, `tag:rws`, `tag:lgat`, `tag:cnfs`;
   tsm tags today with `tag:server`), access rules saying who reaches whom; every owner may reach
   the bus hub's port. If an owner becomes separate in fact (its own admin and billing: RWS),
   its own tailnet, with the hub shared into it (Tailscale device sharing).
2. **Bus: a NATS account per owner** (their traffic isolated by default), each owner's group a
   leaf node bound to its account (a Pi for RWS, an org VM or group), and a **shared `agents`
   account** (or exports/imports) for cross-owner agent traffic: messages to a space's lead,
   events meant for all. A leaf connects with TLS and credentials, over the tailnet or not.

Today: one account, the `anfs` and `reader` users; the leaf's user has unrestricted rights on the
hub (anfs-m2a6's critique). Accounts close that. After the VM batch (anfs-xe2c, anfs-j9p7): the
org VMs are the first tenants that need it. Related: anfs-wliw (one bus), anfs-basy (messages).
