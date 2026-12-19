---
type: item
id: anfs-jc8v3
title: "cim: node2's Grafana on the socket behind serve (anfs-cbis5 slice c)"
kind: task
state: ready
unit: deploy
after: [anfs-v7yph, anfs-1gpkt]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T15:52:43+08:00"}
---

# cim: node2's Grafana on the socket behind serve (anfs-cbis5 slice c)

Slice (c) of anfs-cbis5, after (a) and (b). cim's pcm-telemetry on a site host: GRAFANA_SOCKET on
and `/grafana -> unix:<socket>` declared through tsm's serve.yml when the site asks for it
(services.yml); checks: the socket's owner and mode as root sees them, no root HTTP API socket on
the host (tailscaled follows symlinks at the path), serve shows the route; dashboards/check and
verify use a Grafana service-account token over the socket instead of the admin password login,
and no longer reset the password. Then node2: applied and verified (node2's session runs it), and
/grafana works there signed in by the tailnet identity. Clean up by compose label, never by image
(the spike's incident).
