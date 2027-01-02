---
type: item
id: anfs-uay60
title: "Epic: organisations as code: .anfs records, delegation, references, work across organisations"
kind: plan
state: draft
unit_id: 4s0uotm6r0
blocked_by_ids: [anfs-c5s5e]
name: gibbon
created_at: "2026-12-22T04:41:34+08:00"
generated: {by: claude-code, at: "2026-12-22T04:41:17+08:00"}
---

# Epic: organisations as code: .anfs records, delegation, references, work across organisations

**Decided:** (the person, 2026-12-22) a milestone to work towards, after anfs-c5s5e; not started
now: its prerequisites come first.

## The goal

Every organisation is defined by one repo, `<org>/.anfs`, the authoritative record that
bootstraps it and declares its resources, people, hosts and spaces; names under it are
delegated DNS-style to other repos; organisations reference each other's records and grant one
another narrow access over the tailnet and the bus. Two use cases prove it end to end
(anfs-rrwzu): a consultancy (Roteoh) working on a client's (LGAT's) bus, and a monitoring service
one organisation runs for others.

## What it gathers

1. The record and the sources (anfs-pydub): `<org>/.anfs`; `anfs src add <owner>` (done);
   `~/.config/anfs/sources.yml` and `sources/<org>.yml` with the tool's default as the lowest
   layer; pin priorities; two- and three-segment addresses; spaces under `~/spaces/<org>/`; the
   moves (anfs-io's repos merged, renamed on GitHub, clones re-pointed).
2. Stable ids under labels (anfs-w3tnj): references by id, paths asked for (`wsm path`), never
   written; a space moved on disk with notice (anfs-582d5).
3. Delegation and references (anfs-pydub's use cases 1-7): the delegation table, what the tools
   check, references across organisations, policy a delegate cannot override.
4. People and hosts as records (anfs-vbp1v, anfs-ox8dn hrm, anfs-pz4sy's tiers), the IdP as the
   source of identities at scale (anfs-g0fl, authentik).
5. Automation as the organisation (anfs-bjxsp: one GitHub App per organisation; anfs-4tfzx: git as
   a core tool with forge plugins, https and the credential helper).
6. The network (anfs-xa748: tsm in core, Headscale; anfs-nqfrx: its container; anfs-nlio0: host
   checks) and the bus across organisations (leaf nodes, accounts that import only what is
   granted).
7. Pinning and upgrades (anfs-eg9ko), so organisations run releases, not main.
8. The monitoring service (anfs-rrwzu 2, anfs-9rxb telemetry): a blueprint any organisation
   deploys, clients pushing, tenants apart.

## Prerequisites

anfs-c5s5e (the tap, the SDK stable), the first real release (0.51.0), the sandbox for dispatch,
and the open questions in the items above. The order inside the milestone is to be planned when it
starts.
