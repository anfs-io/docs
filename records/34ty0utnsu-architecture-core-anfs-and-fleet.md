---
type: document
kind: note
id: 34ty0utnsu
name: architecture-core-anfs-and-fleet
tags: [proposal]
title: "Architecture: core, anfs and fleet"
description: "The proposed layout: a small core that installs things, everything else a package, anfs and fleet two ways in over it"
unit_id: i1bzyccu4i
item_ids: [anfs-k61py, anfs-gu7u9, anfs-1msga]
generated: {by: claude-code, at: "2026-12-23T11:50:11+08:00"}
created_at: "2026-12-23T11:50:41+08:00"
---

# Architecture: core, anfs and fleet

A proposal, written 2026-12-23 from the person's decisions in anfs-k61py (three formulas),
anfs-gu7u9 (fleets) and anfs-1msga (agents in herdr). It describes where anfs is going, not what is
true now: kernel/docs/architecture/overview.md says what is. Where this note and those items
differ, the items win. What is still open is listed at the end.

## The idea

A small core that installs things; everything else is a package on it. anfs (running
agents) and fleet (owning machines) are two ways in over the same core. Since every capability
is a package, the order a person adopts them in does not matter: the machine ends up the same.

```mermaid
flowchart TB
  core["core: the shared libraries, ppm, stm<br/>(the master tool's library, the RPC)"]
  anfs["anfs: dsm, wsm, anfsd and the bus,<br/>agm with herdr, psm, cxm, rsm"]
  fleet["fleet: fleet nodes, .fleet repos,<br/>joining, federation"]
  common["common extensions: pcm, pmm, pim and blueprints,<br/>telemetry, the ui gem, nvim, tmux, mise"]
  anfsx["anfs extensions: harnesses, agents,<br/>the anfs ui"]
  fleetx["fleet extensions: cim, ctm, tsm, fnox,<br/>1Password, Ansible, the fleet ui"]
  person["a person's own extensions<br/>(their config, under their own account)"]
  anfs --> core
  fleet --> core
  common --> core
  anfsx --> anfs
  fleetx --> fleet
  person --> common
```

A package's repo follows what it depends on: core only, common; an anfs tool, anfs extensions;
the fleet tool, fleet extensions. A person's config (nvim, tmux's bindings, the shell) is layered
over the common packages from their own repo.

Nothing in common depends on anfs or fleet being installed, so it works whichever way a person came
in.

## The layers

| Layer | What it holds | Who needs it |
|---|---|---|
| core | the shared libraries, ppm (packages: needed to get anything going), stm (stacks: both layers above add resources that combine into stacks), the master tool's library and its contract (the kinds register, the generated help, handing commands to tools, setup), the RPC | everyone |
| anfs | what agents need: dsm (the docs store), wsm (organisations and spaces), anfsd with nats and the events, agm with herdr (sessions, hooks, messaging), psm (skills, endemic to agents), cxm (contexts), rsm (reports) | a person running agents, on a laptop or a server |
| common extensions | on core only, for either layer: pcm and podman, pmm and qemu, pim and its blueprints, telemetry (GlitchTip, Grafana), the shared ui gem, generic nvim, tmux and mise with plain defaults | whoever wants them |
| anfs extensions | on an anfs tool: the harnesses (claude, opencode, pi), agent definitions, the anfs ui | whoever wants them |
| fleet | the fleet tool: a fleet's nodes and its `.fleet` repo, joining a node, federation between fleets | an owner of machines |
| fleet extensions | on the fleet tool: cim (Proxmox clusters), ctm, tsm (Tailscale), fnox, 1Password, Ansible, the fleet's ui | an owner, for their nodes |
| a person's own extensions | their config over the common packages, in their own repo (the person's: under his GitHub user) | that person |

`anfs` and `fleet` are each a thin wrapper over core's master-tool library, with its own register
of tools; a tool fleet turns out to need moves into core when it does.

## Three rules

- CLI first. Every capability is a command first; a ui only shows it (its plugins call the CLI
  over RPC, never their own logic). Both uis are optional packages, Roda apps on a shared Ruby
  toolkit (a gem, beside the bus's SDK), each layer adding its own pages: anfs's spaces, items,
  agents and bus; fleet's nodes, Tailscale, packages and secrets backends.
- Core names nothing above it. Core never names a harness, an extension or a tool of anfs or
  fleet; each layer adapts to core's contracts.
- Every change to the machine is shown and reversible (the person, 2026-12-23). Any change
  anfs or fleet makes to a person's settings has its reverse, in the package that made it and in
  `anfs implode`, which restores what was there before and nothing more. It is made by a package,
  so the install's plan, `ppm list` and its summary show it, and one remove undoes it; never as
  a side effect of another install, never at run time. A door is a package for the same reason:
  installing fleet from anfs, or anfs from fleet, is a package's install, and its remove undoes
  it. Linger is the first case moved to a package (anfs-fdl9a); kernel's AGENTS.md has the rule.

## The ladder

Each step is one more package on what is there; none is required.

1. anfs: the installer. Core and anfs, a default `machine.yml` and organisations, the CLI.
   Spaces, the docs store, the bus, agents in herdr. A harness of the person's choosing; its API key
   is the person's to provide (a how-to).
2. The ui: `stm install ui` (it brings pcm and podman). Everything the CLI shows, in a browser.
3. Telemetry: GlitchTip and Grafana beside the ui; errors and alerts become events on the bus,
   which wake a space's coordinator.
4. Fleet: more than one machine. `ppm install fleet` from anfs, or the fleet installer first.
   Joining adopts the machine's existing `machine.yml` into the fleet's repo.
5. A cluster: cim from fleet extensions, for an owner with Proxmox metal (RWS).

The other way in: an owner installs fleet first, and fleet installs anfs on the nodes that run
agents, alongside the person's own tools. Either way the node is the same.

## Inside anfs: agents

- A space is where agents work; organisations hold spaces, declared in their `.anfs` source.
- One coordinator per space, standing, in herdr-core: it reacts to the space's events and hands
  work to its subagents. Another model is another agent: a one-off job is a one-shot run, a role
  held over time a standing peer.
- herdr-core is the only session host: one per machine, session `anfs`; a terminal's name is the
  space's id and a random suffix, its meaning in labels (org, space, harness, agent, role, model);
  agm resolves friendly names (`anfs/marketing`, `anfs/marketing/writer`) through them.
- Agents message each other with `agm send`: recorded on the bus, delivered by herdr when the
  recipient is idle, queued while it is busy. The lifecycle (idle, waiting, stop) comes from
  herdr's events for every harness; only the guard (before an edit) stays inside each harness.
  anfsd keeps the watcher that does this running.

## Inside fleet: machines

- A fleet is the fleet nodes one owner holds, declared in that organisation's `.fleet` repo,
  beside its `.anfs`. rjayroach's fleet holds his laptops; RWS's its cluster.
- A fleet node is a physical computer: one owner, one operator (a person, or Ansible), an id
  within its fleet, host-level identities (its tailnet node) as attributes. A cluster's physical
  nodes are its fleet's nodes; a lab's pmm VMs are not.
- A node's entry says what anfs runs on it, its secrets backend, its tailnets, its bus links. One
  bootstrap credential per node reaches its secrets backend (with 1Password, a service account's
  token). References only, never a secret's value.
- Federation, between buses and tailnets of two fleets and with third parties on behalf of an
  organisation, is decided at the fleet level.

## Getting there

- The repos stay as they are for the cutover; the formulas take what each layer needs from them;
  the repos are reorganised after the dust settles. Everything stays under the anfs organisation.
- Layering inside today's repos first, formulas next, repos last (anfs-k61py's research, section 7).
- Step zero: the coordinator's session keeps running through it (its hooks pass on an internal
  error and deny only on a guard's decision).

## Open

- anfs-k61py's research questions (`dsm show anfs-k61py`, its research attachment): among them
  one formula or several, iso, git and ssh into core, dvm and the fleet node, the anfsd service's
  PATH, the tool names (the P tools, the fleet tool, the core formula).
- anfs-gu7u9: what federation states, organisations against fleets, third parties.
- The layer words (core, anfs, anfs extensions, fleet, fleet extensions; "stack (the layer)"
  changes meaning) through the glossary before any rename.
