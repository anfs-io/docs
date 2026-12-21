---
type: item
id: anfs-nqfrx
title: "pcm container for Headscale: a self-hosted control server for tsm, later on a cloud host"
kind: plan
state: ready
unit: tsm
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T02:44:36+08:00"}
---

# pcm container for Headscale: a self-hosted control server for tsm, later on a cloud host

The person, 2026-12-22: a pcm container for Headscale, so tsm (anfs-xa748 step 3) has a
self-hosted control server to use; later the same container runs on a cloud host (AWS or another)
to lift the Tailscale plan's limits.

## Spec

1. `stack/containers/headscale/`: compose.yml (the official `headscale/headscale` image, pinned),
   `.env.schema`, a config template, README, following the pcm-containers skill and the other stack
   containers. SQLite (Headscale's recommended store) in a pcm volume; no postgres dependency.
2. Settings for what differs per host: `server_url` (the public HTTPS URL clients reach), the
   listen port, the base domain for MagicDNS, the embedded DERP on or off. Local first (reachable
   on this machine or the tailnet); a cloud host is a later step and only needs the URL and TLS.
3. Admin through `pcm exec headscale headscale ...` (users, pre-auth keys, nodes); the README shows
   creating a user and a key and joining a client with `tailscale up --login-server`.
4. `pcm validate` passes; a local `pcm up headscale` serves `/health`.

Not in this item: tsm's Headscale support itself (anfs-xa748 step 3), a web UI (headplane), the
cloud host.
