---
type: item
id: anfs-z9lwe
title: "postgres, valkey and glitchtip publish on 0.0.0.0 by default: on a Mac that is the LAN"
kind: bug
state: draft
unit_id: operations
tags: [security, opening-night]
name: parlor
created_at: "2026-12-19T13:23:08+08:00"
generated: {by: claude-code, at: "2026-12-19T13:18:46+08:00"}
---

# postgres, valkey and glitchtip publish on 0.0.0.0 by default: on a Mac that is the LAN

Seen in anfs-wt5vv (2026-12-19), `pcm ps` on this Mac: postgres `0.0.0.0:5432`, valkey
`0.0.0.0:6379`, glitchtip `0.0.0.0:8000`. On macOS podman machine publishes those on every host
interface, the LAN and the tailnet address included. telemetry and the ui bind 127.0.0.1 by
default (`TELEMETRY_LISTEN`, `ANFS_UI_BIND`). Check whether 0.0.0.0 is deliberate (a VM or
another host reaching the shared postgres) and, if not, give each a `*_LISTEN` defaulting to
127.0.0.1.
