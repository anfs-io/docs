---
type: item
id: anfs-xa748
title: "tsm moves to core as an optional extension, with Headscale as a second control server"
kind: plan
state: draft
unit: tsm
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T21:42:43+08:00"}
---

# tsm moves to core as an optional extension, with Headscale as a second control server

The person and Claude, 2026-12-21, during the Tailscale walkthrough.

**Decided:** (the person, 2026-12-21)
1. tsm moves from stack to core as an optional extension (`anfs package install core/tsm`), not
   part of the base install; this reverses "tsm stays ppm" (anfs-vlxf0). anfs's network is a
   tailnet, as its bus is NATS: a choice of concrete infrastructure, not a stack or harness name.
2. tsm supports Headscale (self-hosted, the normal Tailscale client) as well as Tailscale's own
   control server, a per-tailnet setting, so an organisation can run its own.
3. The move is mechanical and queues after vrm's tap step (anfs-vlxf0), on Sonnet.

Open (the person asked for more, not decided): what of the person's tailnet setup stays the
person's (the per-host values in their source's layer, the policy file's owner); how dvm uses tsm
when it is installed and works without it. Also open from the walkthrough: `tsm policy apply`
from a file in the lab-as-code repo (anfs-j0v8) now, Terraform through the `resources/` kind
(anfs-mnbg) later.
