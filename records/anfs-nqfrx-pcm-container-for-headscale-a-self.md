---
type: item
id: anfs-nqfrx
title: "pcm container for Headscale: a self-hosted control server for tsm, later on a cloud host"
kind: plan
state: done
unit_id: umbxis6sgz
created_at: "2026-12-22T02:45:05+08:00"
closed_at: "2026-12-22T02:48:47+08:00"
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

## Log

### 2026-12-22

- state: ready → done (claude-code)

Built `containers/headscale/` in stack (commits 7dd07cf, a439b30, unpushed): compose.yml, config.yaml, .env.schema, container.yml (0.1.1), README.md.

- Image `docker.io/headscale/headscale:v0.29.8` (latest stable, 2026-11-26; 0.30 is alpha only). SQLite in `${PCM_VOLUMES_HOME}/headscale/data`.
- The image has no shell, so there is no render step: `config.yaml` holds the fixed settings and server_url, listen port, MagicDNS base domain and embedded DERP on/off reach headscale as `HEADSCALE_*` env vars from the schema, which it reads over the file.
- Default host port 8085 (8080 clashes with telemetry). The CLI socket sits on tmpfs: chmod on a socket fails on a macOS bind mount.
- `pcm exec headscale -- headscale ...` needs the `--`, or pcm takes `--user` as its own flag.
- `pcm validate headscale`: valid, no warnings. Smoke: `pcm up` healthy, `/health` returned `{"status":"pass"}` (200), `users create` and `users list` worked, a pre-auth key was created, `pcm down` clean. Smoke data removed. The client join was not run.
