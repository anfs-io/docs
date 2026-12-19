---
type: item
id: anfs-v7yph
title: "telemetry GRAFANA_SOCKET: Grafana on a unix socket, no published port (anfs-cbis5 slice a)"
kind: task
state: ready
unit: operations
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T15:52:22+08:00"}
---

# telemetry GRAFANA_SOCKET: Grafana on a unix socket, no published port (anfs-cbis5 slice a)

Slice (a) of anfs-cbis5 (read it and its research attachment: the spike proved the design on
node2). `GRAFANA_SOCKET=true` (default off): Grafana `protocol = socket`, socket
`/run/grafana/grafana.sock` mode 0600, the dir `${PCM_VOLUMES_HOME}/telemetry/grafana-run` made
0700 by the bind hook and mounted with `:U`; no published port; `serve_from_sub_path=false` (serve
strips the path) with `root_url` keeping `/grafana/`; auth.proxy whitelist empty. grafana-start's
operator sync and the healthcheck over `curl --unix-socket`.

Dropping the port: the person chose the recommendation (2026-12-19): a compose override file
chosen by `GRAFANA_SOCKET`, if pcm's compose list can take one; if it cannot, add that to pcm (its
own version bump) rather than a profile. The README's "Who can sign in as whom" gains the socket
rows (the mount is the gate: pcm allow_mounts). Off by default: the Mac and other sites unchanged.
