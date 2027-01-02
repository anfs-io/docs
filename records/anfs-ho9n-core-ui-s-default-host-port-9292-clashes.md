---
type: item
id: anfs-ho9n
title: "core/ui's default host port 9292 clashes with gemstash"
kind: bug
state: ready
unit_id: 4oxn1ouk65
name: gopher
created_at: "2026-12-15T20:18:35+08:00"
generated: {by: claude-code, at: "2026-12-15T20:18:26+08:00"}
---

# core/ui's default host port 9292 clashes with gemstash

## Spec

Found 2026-12-15 on the other Mac (`anfs install chorus`): `pcm: warning: core/ui: warning: host
port 9292 is also published by cnfs/gemstash`. core/ui's `ANFS_UI_PORT` defaults to 9292 (Rack's
default), the same as gemstash's conventional port (cnfs's `GEMSTASH_PORT=9292`). Whichever starts
first holds it.

Workaround (per host): `ANFS_UI_PORT=9293` in `~/.config/pcm/containers/ui/local.env`, then
`pcm down ui && pcm up ui`.

Fix: move core/ui's default host port to one unlikely to be taken (e.g. in the 47xxx range anfs's
NATS uses), keep the container's 9292; update the README, COMMANDS.md and the `next:` hints naming
the url. pcm's warning was right; consider making a clash on `pcm up` an error naming both services
and the local.env override.
