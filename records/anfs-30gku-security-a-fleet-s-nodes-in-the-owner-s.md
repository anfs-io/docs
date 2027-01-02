---
type: item
id: anfs-30gku
title: "Security: a fleet's nodes in the owner's .anfs, the case against reviewed"
kind: plan
state: draft
unit_id: i1bzyccu4i
blocked_by_ids: [anfs-gu7u9]
tags: [security, fleet, opening-night]
name: bellows
created_at: "2026-12-30T03:42:49+08:00"
generated: {by: claude, at: "2026-12-30T03:42:49+08:00"}
---

# Security: a fleet's nodes in the owner's .anfs, the case against reviewed

## Goal

badger (anfs-gu7u9) Q1 a (the person, 2026-12-30): a fleet's nodes ship in the owner's `.anfs` for now, to keep it simple while in development. This item reviews the case against, as security, after fleet and before the first public release.

## The case against nodes in the owner's `.anfs` (from badger's Q1, 2026-12-30)

- **The access boundary.** Anyone who can write the organisation's `.anfs` (its spaces' agents, any operator of its spaces) can edit a node's `machine.yml`, which says what that host pulls and installs: write access to the operation is write access to the machines.
- **A node writing its own entry.** `fleet join` and unattended updates write the node's entry; with nodes in `.anfs`, a node's credential (yoga's deploy key or GitHub App) must write the whole `.anfs`, not its own entry.
- **Every host clones every node.** Each host working for the organisation clones `.anfs`, so each holds every node's entry (this Mac would hold lgat's and rws's where it works for them).
- **A node hosts several organisations.** This Mac runs anfs, cnfs, rws and Roteoh; its entry in one owner's `.anfs` records the others' presence on it.
- **Another organisation writing the `.anfs`.** Roteoh writes `lgat-io/.anfs` for dresser's join (anfs-74cd8).
- **Public until made private.** Until talc (anfs-xd0jk) and each owner make their `.anfs` private, the entries (hostnames, the tailnet, serves, bus links) are public; rooster's public-repo check is the only safeguard.
- **Different lifecycles.** A node's entry changes with hardware (joins, reinstalls, addresses); the operation with spaces and policies: one history for both.
- **An owner who is a person** (rjayroach's laptops) needs an organisation-shaped repository to hold machines.

## The alternative to weigh

A private source of the owner's own (`fleet`, rooster's setting names it): only the fleet's operators read and write the entries; a node's credential writes its own fleet repository only; hosts outside the fleet do not clone it. Its cost: two repositories to clone, push and grant (one GitHub App installation can cover both).

**Needs the person:** after fleet: keep a, move every fleet to b, or b only where another organisation writes the `.anfs`; asked once fleet's joins have run.

## Log

### 2026-12-30

- Mostly answered by oboe (anfs-mh1cm, the person, 2026-12-30): the fleet goes in an operations space's repository, not the owner's .anfs (badger rewritten, 7108003), so the .anfs write boundary, every host cloning every node, a node's several organisations recorded in one .anfs, and the shared lifecycle go. Left for this review after the joins: who may write the operations repository (it says what each node pulls), a node's credential for it (yoga: now two private repositories a node), and the public check where that repository is public.
- Read against the repository scope rule (oboe, anfs-mh1cm, 2026-12-30): .anfs the organisation, sources definitions, a space's repository instances.
- Sweep applied (the person's yes, 2026-12-30): security added to 80 items, opening-night to 63 (119 items changed, 24 gaining both; bellows had both already; none skipped, none done or dropped). Gaps filed, all opening-night, security on all but squid and hawk: arrow (anfs-c1lgf), dowel (anfs-ujktl), squid (anfs-92lxs), silk (anfs-z6pyj), gerbil (anfs-pmb5y), tuba (anfs-ro9so), washboard (anfs-gglym), hawk (anfs-k3rmw), clipper (anfs-5crka); the epic cuckoo (anfs-hqw4w, a plan titled Epic: until wim has an epic kind, anfs-e1zqi).
