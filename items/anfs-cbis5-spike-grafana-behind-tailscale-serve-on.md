---
type: item
id: anfs-cbis5
title: "Spike: Grafana behind tailscale serve on a unix socket (closes anfs-sakp8 on site hosts)"
kind: task
state: ready
unit: operations
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T15:17:42+08:00"}
---

# Spike: Grafana behind tailscale serve on a unix socket (closes anfs-sakp8 on site hosts)

From anfs-tm9xz's verdict (2026-12-19), the person: spike it. Grafana listens on a unix socket and
publishes no port; only tailscaled can open the socket, so `Tailscale-User-Login` (auth.proxy) can
be trusted, and node2's TELEMETRY_LISTEN blocker for Grafana goes away. Site hosts (Linux) only;
the Mac is shelved.

Settle the three unknowns, with evidence:
1. Which tailscale release first serves a `unix:` target (`tailscale serve --set-path /x
   unix:/path`), from Tailscale's source and changelog; the version on node2 (tsm 0.5.x).
2. Grafana on a unix socket (`protocol = socket`, `socket`, `socket_mode`, `socket_gid`) under
   rootless podman: the socket on a host bind mount, its owner and mode as tailscaled (root) sees
   it, and that no other container or local unprivileged user can open it.
3. podman-compose: whether the rest of telemetry still reaches Grafana's datasources and Grafana
   reaches VictoriaMetrics, VictoriaLogs and Tempo with Grafana on a socket (no port), and whether
   a shared network namespace is needed at all.

Then one end-to-end run on node2 (its session runs it): serve → socket → Grafana, signed in as the
tailnet user; a forged header from a container and from a local user refused.
