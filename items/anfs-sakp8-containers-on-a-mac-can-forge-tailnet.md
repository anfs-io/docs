---
type: item
id: anfs-sakp8
title: "Containers on a Mac can forge tailnet identity headers via host.containers.internal"
kind: bug
state: draft
unit_id: operations
tags: [fleet, security, opening-night]
name: crow
created_at: "2026-12-19T13:23:08+08:00"
generated: {by: claude-code, at: "2026-12-19T13:18:49+08:00"}
---

# Containers on a Mac can forge tailnet identity headers via host.containers.internal

Found in anfs-wt5vv (2026-12-19). On a Mac, podman machine's `host.containers.internal`
(192.168.127.254, gvproxy) reaches the host's 127.0.0.1. Any container can therefore call a
service published on the host's loopback, and the published port's forwarder presents that
request exactly as it presents `tailscale serve`'s. A service that signs people in by
`Tailscale-User-Login` cannot tell them apart: a container that sends the header is that login.

Proven against telemetry's Grafana (auth.proxy, stack/containers/telemetry README, "Who can sign
in as whom"):

```sh
podman run --rm --entrypoint curl docker.io/grafana/grafana:11.6.16 \
  -s -H 'Tailscale-User-Login: mallory@example.com' http://host.containers.internal:8080/grafana/api/user
# 200, signed in as mallory@example.com; an operator's login is a Grafana Admin
```

A container on Grafana's own compose network is refused (whitelist), and a direct tailnet or LAN
request has nothing to reach (127.0.0.1 only). The same holds for the ui's planned header auth
(anfs-3u87v), and today any container can already act in the ui (`local_only`).

Options to weigh:

1. Turn off podman machine's host-loopback access, if no pcm service needs to reach the host
   (check what uses `host.containers.internal`: the ui's bus, anfsd?).
2. A secret only serve's path knows: not possible with serve alone (it adds no custom header).
3. A tsnet listener in the service's container (the service reached on its own tailnet node,
   not through the host's loopback): no forwarder in between.
4. Accept for a single-person Mac and say so in each service's README (done for Grafana).

Closed on site hosts (2026-12-19): Grafana on a unix socket behind tailscale serve (anfs-cbis5, anfs-v7yph, anfs-1gpkt, anfs-jc8v3), verified on node2. The Mac keeps the documented gap (the person: no further Mac work).
