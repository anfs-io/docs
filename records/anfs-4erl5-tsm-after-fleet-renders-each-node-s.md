---
type: item
id: anfs-4erl5
title: "tsm after fleet renders: each node's config.yml and serve.yml, approvals rendered, teal's login"
kind: plan
state: draft
unit_id: umbxis6sgz
blocked_by_ids: [anfs-imyze, anfs-gu7u9]
tags: [fleet]
name: canyon
created_at: "2026-12-30T06:45:23+08:00"
generated: {by: claude, at: "2026-12-30T06:45:24+08:00"}
---

# tsm after fleet renders: each node's config.yml and serve.yml, approvals rendered, teal's login

The parts of soccer (anfs-zob9x) that wait on fleet's renders, decided by the person 2026-12-30
(soccer's Decided line); soccer's 1-5 (the host's client, serve apply's removal, the control
leftovers, approval through the blueprint, the words) are built.

1. **Q3's first half**: fleet renders each node's `config.yml` from `node.yml`'s `tailnet:` over
   `fleet.yml`'s defaults into `fleet/nodes/<id>/`, linked as `~/.config/tailscale/config.yml` on
   the node; tsm reads the file, never fleet; rjayroach's one shared `config.yml` goes (oboe's
   audit row).
2. **Q5**: fleet is `serve.yml`'s one writer on a fleet node (rendered and linked, badger Q8 a);
   cim's pcm-telemetry play records a fleet service for Grafana instead of writing `/grafana` into
   the file: an interaction to rws/technical (`agm interaction create`) when this starts.
3. **Q6 a's render**: the fleet's nodes and fleet devices rendered as the `anfs/tailnet`
   deployment's `authorized_devices` (the input is built: extensions 3b7039e).
4. **Q7**: a person's laptop that is a fleet node joins by `tsm join`'s login mode (no key, a
   browser login, its values from its entry), teal (anfs-4y7p) folded in, its `doctor` and
   `device ls` kept as the host's reads.

**Waiting on:** badger (anfs-gu7u9)'s later parts (Spec 3, 6, 7) besides wombat.
