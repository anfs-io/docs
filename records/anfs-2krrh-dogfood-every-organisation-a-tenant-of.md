---
type: item
id: anfs-2krrh
title: "Dogfood: every organisation a tenant of the RWS cluster, its own VPC, deployed with pim"
kind: idea
state: draft
tags: [christmas-2026]
name: endive
created_at: "2026-12-23T02:34:52+08:00"
generated: {by: claude-code, at: "2026-12-23T02:34:40+08:00"}
---

# Dogfood: every organisation a tenant of the RWS cluster, its own VPC, deployed with pim

The person's idea (2026-12-23), as Claude summarised it back:

Dogfood our own structure in the cluster. Once RWS has its cluster up, every organisation on this
Mac (anfs, rjayroach, lgat, cnfs, rws, roteoh) becomes a tenant of the cluster with its own VPC,
runs its own machines there, and puts things in it with pim (blueprints, with a target per
tenant). Real tenants with real workloads are how cim and ctm are taken forward. LGAT is already
RWS's first tenant; this makes every organisation one.

Open: what a tenant's VPC and machines are in pim (a target per organisation on the RWS
provider?); whether an organisation's tenancy is declared in its own sources (organization.yml)
or in RWS's; the order (the cluster first, then one organisation, then the rest). RWS's own items
live in rws-io's store (read-only to agents here); this item is anfs's side.
Related: anfs-4s9vo (scoping containers and VMs to an organisation), anfs-rdnl3 (pim's milestone).
