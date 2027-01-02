---
type: item
id: anfs-ewcu3
title: "pcm: a resource cannot require a pcm version (telemetry 0.8.0 needs pcm 0.18's x-pcm.overrides)"
kind: task
state: ready
unit_id: 2fsc6hvq0z
name: kiln
created_at: "2026-12-19T16:19:08+08:00"
generated: {by: claude-code, at: "2026-12-19T16:18:58+08:00"}
---

# pcm: a resource cannot require a pcm version (telemetry 0.8.0 needs pcm 0.18's x-pcm.overrides)

Found doing anfs-v7yph. stack/telemetry 0.8.0 moves Grafana's published port out of compose.yml
into `grafana-socket.false.yml`, which `x-pcm.overrides` (core/pcm 0.18.0) merges in. A pcm
older than 0.18 ignores the key: it would start Grafana with no port and no healthcheck, and
`pcm validate` would not say so. Nothing lets a resource say which pcm it needs: container.yml
has `depends` (packages, no version) and `requires` (shared services' versions), no floor for pcm
itself, and a source has no "needs core >= x".

Today it holds because core and stack are pushed and pulled together. Options:

1. container.yml `pcm: ">=0.18"` (or `requires: {pcm: "0.18-"}`), checked by validate and up.
2. validate warns on an unknown `x-pcm` key: an older pcm then says the key is not read (it
   would only help from the release that adds the warning on).
3. Both.
