---
type: item
id: anfs-tbur1
title: "Federation: machines linked over the tailnet, scoped by organisation, NATS accounts per org"
kind: idea
state: draft
tags: [christmas-2026, fleet]
name: ginger
created_at: "2026-12-23T02:49:23+08:00"
generated: {by: claude-code, at: "2026-12-23T02:49:23+08:00"}
---

# Federation: machines linked over the tailnet, scoped by organisation, NATS accounts per org

The person's idea (2026-12-23), as Claude summarised it back:

Nomenclature: a federation is a link from this machine to another over the tailnet (the machine
level). The tsm package could ship a ui plugin (under /admin): every federated host, who it is,
online or not, what it is for.

Within an organisation, its own federated hosts and connections: e.g. rws federated with the RPi
(sg-main, its cluster backplane); lgat with the cloud server running LGAT's application. The same
hosts, filtered to what each organisation uses.

NATS accounts per organisation: each organisation's events in its own account, and a federation
link carrying only that account's subjects to the other host (rws's to sg-main, lgat's to its
server; neither sees the other's). The isolation is NATS's, not a filter of ours. Under the hood a
link could be a leaf node per organisation account (NATS's own terms: accounts, leaf nodes,
gateways; "federation" does not clash with them).

Open: where a federation is declared (machine.yml for the link, organization.yml for which
organisation uses it); how the bus's current scopes (machine, spaces) map to accounts; trust and
credentials per account; what the ui shows to a team member on another node.
Related: anfs-3cypa (the person layer), anfs-4s9vo (scoping), anfs-2krrh (RWS tenants),
anfs-0qri9 (Targets: the tailnet's hosts).
