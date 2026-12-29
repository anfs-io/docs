---
type: item
id: anfs-gu7u9
title: "Fleets: a .fleet repo per owner, the machines an organisation owns and what anfs runs on each"
kind: plan
state: draft
unit_id: platform
tags: [fleet]
name: badger
created_at: "2026-12-23T10:29:56+08:00"
generated: {by: claude-code, at: "2026-12-23T10:29:56+08:00"}
---

# Fleets: a .fleet repo per owner, the machines an organisation owns and what anfs runs on each

The person, 2026-12-23: the machine-level configuration (this machine's organisations and their
policies, `~/.config/anfs/machine.yml`) belongs to a layer above organisations, concerned with all
the machines that run anfs; it should have a repository. The change of perspective: not "I, the
user, configure this machine", but the machine's own level, where Tailscale and the password
manager operate.

## What is true now

- `~/.config/anfs/machine.yml` (the organisations, their origins and priorities) is in no repo;
  `organizations/*.yml` are links into each organisation's `.anfs` source.
- rjayroach is an organisation (priority 1) whose source mixes the person (nvim, the theme,
  dotfiles) with this machine (fnox and the password manager, Tailscale, ssh).
- Facts between machines live nowhere: the bus's leaf link to Sapphire has failed auth all day on
  a stale value in one machine's `nats.local.env`.

## Decided (the person, 2026-12-23)

**Decided:** a fleet is the machines one owner holds, declared in that organisation's `.fleet`
repo, beside its `.anfs` (the standard for agent-native organisations); one repo for the whole
fleet. Owners now: rjayroach (the laptops) and rws (its cluster); roteoh and lgat later, if ever.

**Decided:** rjayroach wears two hats: the fleet's owner (rjayroach/.fleet) and a person, whose
own packages (nvim and the rest, rjayroach/.anfs) go onto any machine of any fleet he works on,
with his package manager.

**Decided:** no overlap with cim: cim provisions and manages Proxmox clusters. A fleet may invoke
cim for its cluster (how depends on RWS); RWS's fleet uses cim for its cluster.

**Decided:** federation (the buses of two fleets, a cluster's and a laptop's) is decided at the
fleet level.

## Proposal (Claude, 2026-12-23, not decided)

A fleet repo: the fleet's own file (its tailnet, which bus is the hub and which are leaves, the
federations with other fleets, defaults for its machines) and `machines/<name>.yml` (a machine's
role, OS, the organisations it hosts and their order, its secrets backend, its tailnet node and
serves, its bus links, its agents and budget). References only, never a secret's value. A
machine's `~/.config/anfs/machine.yml` becomes a link to its entry, written by commands with
`--commit`; tsm, fnox and anfsd read the machine's entry. The cascade gains the fleet at its top.

## Open questions

1. A machine is in exactly one fleet (its owner's), and any number of people work on it?
2. Joining: how a new machine learns its fleet and its entry (`<command> join
   rjayroach/roberts-mbp` at install; its identity: hostname, or an id written at join)?
3. The word: pmm already has `machine.yml` (a VM resource, the machines unit), and anfs has
   `~/.config/anfs/machine.yml`; a fleet's `machines/` would be a third meaning. Through the
   glossary (domain-modeling): fleet, and what a fleet's member is called.
4. The tool: a kernel tool for fleets (the concept and its file format in the kernel; tsm, fnox
   and cim extensions read it), and its name.
5. The bootstrap secret: a machine needs one credential to reach its secrets backend before
   anything else (with the OpenBao items).
6. Federation's shape: what both fleets declare for a bus link (and a shared tailnet, or nodes
   shared between tailnets).
7. A fleet's machines as code: the stacks each machine role installs (a server: agents; a laptop:
   agents and ui), so a machine is rebuilt from its entry (with lab as code, anfs-j0v8).
8. Moving now: which of rjayroach/.anfs's packages are the machine's (fnox's config, tailscale,
   ssh) and move to rjayroach/.fleet.

## Answers (the person, 2026-12-23)

**Decided:** the word: pmm's `machine.yml` stays (in anfs, a machine is a virtual machine); in a
fleet, a machine is the physical one. `~/.config/anfs/machine.yml` moves into the fleet's repo.
(Claude flagged that one word for two concepts goes against the glossary's one term per concept;
the glossary records both meanings with their contexts.)

**Decided:** a machine is in exactly one fleet; it may join several tailnets on behalf of the
organisations it hosts. One operator works on it: on the Mac rjayroach, the default user; on
RWS's machines whoever manages them, mostly Ansible configuring them remotely. Keep it simple.

**Decided:** the fleet's tool joins a machine to its fleet. A machine is identified by an id
within its fleet; host-level identities (its tailnet host and the like, hopefully few) are
attributes of its entry.

**Decided:** the bootstrap secret is one credential per machine, for its secrets backend (with
1Password, a service account's token, for example). Mechanisms later: the concept first, since
the fleet is the key to federating machines, and to third parties on behalf of an organisation.

**Decided:** (the person, 2026-12-23) a fleet's member is a **fleet node** (the developers'
glossary until the fleet's tool ships). A cluster's physical nodes (RWS's Proxmox boxes, managed
by cim) are its fleet's nodes: the fleet lists every physical box, and cim's site refers to them
(replacing the proposal to list the cim site rather than its nodes). A lab's nodes, pmm VMs, are
not fleet nodes.

**Decided:** (the person, 2026-12-23) a fleet's owner is an account (a person or an
organisation), not necessarily an anfs organisation: rjayroach owns a fleet and has no `.anfs`.
How a person's own extensions repo is found (named by their fleet, or added by hand) is deferred.

## Log

### 2026-12-29

- The order (the person, 2026-12-29): fleet (badger, anfs-gu7u9) before the phone (marsh, anfs-ouae5); the phone is a client of the fleet (a token's scope on a bus link, stores on other hosts), so it comes after, the cherry on top. Reverses 2026-12-28's marsh-then-fleet.

### 2026-12-28

- Roadmap (the person, 2026-12-28): fleet comes after three milestones: Quire settled (pasture, anfs-s38n0), the anfs ui at Backlog.md's quality (dill, anfs-l3ntf), the phone (marsh, anfs-ouae5). Meanwhile Roteoh's Mac and LGAT's Mac get one scoped bus link (the link plan), a step towards fleet with RWS's clusters.
