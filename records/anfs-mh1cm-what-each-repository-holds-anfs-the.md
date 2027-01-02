---
type: item
id: anfs-mh1cm
title: "What each repository holds: .anfs the organisation, sources definitions, spaces instances"
kind: plan
state: draft
unit_id: shqle1y94k
name: oboe
created_at: "2026-12-30T04:21:15+08:00"
generated: {by: claude, at: "2026-12-30T04:21:15+08:00"}
---

# What each repository holds: .anfs the organisation, sources definitions, spaces instances

## Goal

The person (2026-12-30): define what an organisation's `.anfs` is for, so it is clear what is in it and why, and everything else is outside it. Found discussing where a fleet's nodes and services go: `.anfs` defines containers and images, and a fleet's services refer to them, which felt like information in two places.

## The rule (decided, 2026-12-30)

A definition says what a thing is; an instance says where one runs and for whom. A reference from an instance to its definition (`container: anfs/glitchtip`) is one fact each, not the same fact twice: as a Gemfile names a gem, a Helm release its chart. pim already splits them (blueprints in sources, deployments in a space's repository); cim too (its kinds in its package, rws's site in rws/technical's `infra`).

| Repository | Holds | For example |
|---|---|---|
| **`.anfs`** | the organisation itself: who it is and how it is organised | `organization.yml` (its name, its sources), its spaces, its people, its policies |
| **a source** (a package repository) | definitions: what things are | packages, containers, images, blueprints, stacks, skills; public when published (talc, anfs-xd0jk), private when the organisation's alone |
| **a space's repository** | instances: what runs, where, for whom | pim's deployments, cim's sites, the docs store; the fleet (nodes, services, fleet devices, the tailnet's values) in an operations space's repository |

The test for anything new: what something is: a source; this one, here: a space's repository; the organisation's identity or structure: `.anfs`.

## What it changes (to decide with the person)

1. **badger (anfs-gu7u9) Q1 reopens.** Answered (a) on 2026-12-30 (nodes in the owner's `.anfs`); by this rule nodes are instances: an operations space's repository. Most of bellows' (anfs-30gku) case against (a) goes with it (the access boundary, a node hosting several organisations).
2. **Fleet devices.** A person's record stays in `.anfs` (hrm's `people/<handle>/person.yml`: identity); a fleet device is an instance in the operations repository naming its person: `fleet/devices/<person>/<name>.yml`, `kind:` inside.
3. **rooster (anfs-e1qgw)'s setting** names the operations space's repository instead of another source; whether a space's repository can be a fleet's home as a source can (clone, pull, `fleet join`'s write) is the design's.
4. **What `.anfs` holds today and must move**: an audit of every organisation's `.anfs` (anfs, rjayroach, roteoh, rws, cnfs, lgat) against the rule: what is a definition (to a source), what is an instance (to a space's repository), what stays.
5. **The docs**: the rule in `kernel/docs/concepts/sources-and-the-catalog.md` (the consumers'), the terms through the domain-modeling skill (definition, instance, operations space, if they are new words).
6. **pim's deployments and the fleet's tailnet** (badger's later sections) both in the operations space's repository, fleet writing the tailnet deployment's values there.

**Decided:** (the person, 2026-12-30, "yes to all") the rule as written; 1: the fleet (nodes, services, fleet devices, the tailnet's values) goes in an operations space's repository, reversing badger Q1 a; 2: a person's record stays in `.anfs`, a fleet device is `fleet/devices/<person>/<name>.yml` in the operations repository, `kind:` inside; 3: rooster's setting names the operations repository, fleet learns a space's repository as its home; 4: an agent audits every organisation's `.anfs` against the rule and proposes what moves, moving nothing; 5: the rule in the consumers' sources page, new words through the glossary; 6: pim's tailnet deployment in the same operations repository, its values written by fleet.

## Log

### 2026-12-30

- Q3's 'rooster's setting names the operations repository' is reversed by wombat (anfs-imyze, built 2026-12-30): a repository entry's instances: true and the kind's directory in it say where instances are; no setting, no space's name.
- anfs's operations repository (anfs-io/infra) now holds pim's deployments/ (anfs-io: the zone; website) and targets/cloudflare (infra b40395b); cloudflare/tofu removed. pim reads targets from sources only, so the target in the operations repository is not found yet: arch (anfs-ilpsg).
- Operations repositories (the person, 2026-12-30, badger anfs-gu7u9 Q1 a): roteoh's made, the space roteoh/operations with maxcole/roteoh-operations (private; not on GitHub yet: badger's log); anfs's is anfs/technical's `infra` (anfs-io/infra), standing in, nothing moved or renamed: today `cloudflare/` (the anfs.io zone in OpenTofu, the get.anfs.io Worker), no pim deployment (none on this Mac), the website's deploy not yet in it (anfs-mu2l); fleet finds it by `ANFS_FLEET_REPOSITORY=anfs/technical/infra`. rws's waits on rws/technical.
