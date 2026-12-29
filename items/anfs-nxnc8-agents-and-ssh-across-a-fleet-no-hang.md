---
type: item
id: anfs-nxnc8
title: "Agents and SSH across a fleet: no hang, ask the other host, narrow keys, every remote call seen"
kind: plan
state: draft
unit_id: remote-agents
needs: person
tags: [fleet, security]
name: mayfly
created_at: "2026-12-27T11:54:47+08:00"
generated: {by: claude-code, at: "2026-12-27T11:54:39+08:00"}
---

# Agents and SSH across a fleet: no hang, ask the other host, narrow keys, every remote call seen

**Needs the person:** 

The person (2026-12-27): during cim's development (about 2026-12-20) many agents hung because they
were running ssh to another host, which was not clear until they were cut down by hand. Once SSH
is a core function of a fleet, anfs has to know when agents go between hosts. Being a fleet member
says "we want you to do these things", and an agent trusted on one host has no obvious reason to
be distrusted on another, but once the network is involved, remote access needs thought.
NVIDIA's OpenShell (anfs-g5i69's evaluation) would refuse it; for anfs it is our domain.

## Why they hang (the coordinator's reading)

An agent's shell has no terminal, so anything ssh asks waits forever: an unknown host key, a
password, a key's passphrase, and on this Mac the 1Password SSH agent's approval (the same prompt
that held a push today). ssh's defaults add no timeout to a dead route.

## Proposals, for the person

1. **No hang, ever**: an agent's ssh runs non-interactive by anfs's own config (`BatchMode=yes`,
   `ConnectTimeout`, `ServerAliveInterval`), so a prompt is an immediate, clear error naming its
   cause (host key, key, agent approval); a fleet's host keys come from its membership, so a
   member is never "unknown".
2. **Ask the other host, don't log in**: work on another member goes through the bus to that
   host's anfs (its own agent, its own guard, its own log), the way dispatch wakes a coordinator;
   SSH stays for what the bus cannot do.
3. **Where SSH is used, it is narrow**: a forced command per purpose (as pocket's phone keys, one
   per grant), `from=` the tailnet, no pty, no forwarding; never a general shell for an agent.
4. **Seen and counted**: every remote command an agent runs is an event (who, which host, what,
   how long, its exit), so a hang or a loop is visible in the ui and `agm session list` before
   anyone cuts it down; agm's guard can require a route's rule for it.
5. **Trust stays the person's tiers**: another host is tier 3 in the person's rules today; a fleet
   membership may lower that for its members' declared purposes, decided explicitly, never by
   default.

## Log

### 2026-12-27

- Related: anfs-zkc7z, a stopped agent as an event, so a hang's cause is recorded, not reconstructed.
