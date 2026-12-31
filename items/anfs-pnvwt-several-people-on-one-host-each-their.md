---
type: item
id: anfs-pnvwt
title: "Several people on one host: each their own Claude subscription, agent and Remote Control"
kind: plan
state: draft
unit_id: agents
name: samba
created_at: "2026-12-31T08:59:28+08:00"
generated: {by: claude, at: "2026-12-31T08:59:29+08:00"}
---

# Several people on one host: each their own Claude subscription, agent and Remote Control

## Why

The person (2026-12-31): two people on one machine, each with their own Claude subscription and their own Remote Control from their phone, working on the same system: e.g. the person's Claude in roteoh/technical and Melissa's in anfs/marketing. The use case that matters: anfs deployed on one cloud instance (an EC2 VM) shared by several people, each with their own agent, subscription and phone. Distributed (fleet) works too, but the single shared host must as well.

## What

A design, researched first (an agent thinks it through), with questions for the person:
1. What Claude Code allows: separate config directories per session (`CLAUDE_CONFIG_DIR`, its credentials per directory; on macOS the Keychain entry, on Linux the credentials file), Remote Control per login, and the terms (a subscription is one person's; each person their own is fine).
2. The isolation options: (a) one OS user per person (their own HOME, subscription, keys, sessions; the cleanest boundary, as a shared Linux host does it); (b) one OS user, a config directory per person or per space (simpler, but each agent can read the other's files and tokens); (c) containers or VMs per person.
3. What anfs must know: a person (hrm's people record) owns a session; a space's seat says who may run its agent; agm session create runs as that person (their user or their config directory); the ui knows who is clicking (login, tailnet identity); approvals and messages go to the right person.
4. The smallest first step, and what fleet changes.
