---
type: item
id: anfs-zwoc
title: "On Linux (rootless pasta) the ui container cannot reach the bus on 127.0.0.1"
kind: bug
state: done
unit_id: 2fsc6hvq0z
created_at: "2026-12-16T05:39:29+08:00"
closed_at: "2026-12-16T07:38:00+08:00"
generated: {by: claude-code, at: "2026-12-16T05:38:48+08:00"}
---

# On Linux (rootless pasta) the ui container cannot reach the bus on 127.0.0.1

## Spec

Found 2026-12-16 trying anfs-c0gi's option B: the chorus stack in a core/debian-13 guest (podman
5.4.2, rootless, pasta). The ui's Overview says

```
Bus unreachable ...: cannot connect to nats://host.containers.internal:47222 (is it running? anfs bus status):
Connection refused - connect(2) for 169.254.1.2:47222
```

with `anfs-nats` active, listening on `127.0.0.1:47222` (core/nats binds loopback only). Under
pasta, `host.containers.internal` is 169.254.1.2, which pasta maps to the host's own address
(`--map-guest-addr`), not to its loopback: a host service bound to 127.0.0.1 is not reachable from
the container. On macOS the podman machine's gvproxy does reach the host's loopback, so the same
`ANFS_UI_BUS_URL` default works there. core/anfsd (a user service, on the host) is fine; only
containers are cut off from the bus on Linux, so the ui has no live events or bus-backed panels.

Fix (to decide): pasta's `--map-host-loopback 169.254.1.2` for the ui (compose `network_mode:
pasta:--map-host-loopback,169.254.1.2`, or containers.conf's `pasta_options`, which core/podman
could write), rather than binding NATS beyond loopback. A test on a Linux machine (pmm's debian-13):
the ui's bus status is connected after `anfs install chorus`.

## Log

### 2026-12-16

- state: draft → done (claude-code): core 5de32be: core/podman links (Linux) containers.conf.d/50-anfs.conf, host_containers_internal_ip 169.254.1.3 + pasta --map-host-loopback; fresh guest: the ui's Overview says Bus connected
- (claude-code) Not fixed: it needs trying on a Linux guest, and the fresh `vm-bugs/bugs` guest
  stopped when mbp2's disk filled (anfs-f73n). The fix proposed, unverified: core/podman links
  (Linux only, `links: [{path: .config/containers/containers.conf.d/50-anfs.conf, platforms:
  [linux]}]`) `[containers] host_containers_internal_ip = "169.254.1.3"` and `[network]
  pasta_options = ["--map-host-loopback", "169.254.1.3"]`, so `host.containers.internal` reaches the
  host's loopback as gvproxy gives it on macOS (the ui's bus and the toolkit API alike), with
  podman's own `--map-guest-addr 169.254.1.2` left as it is. To check in the guest first: `podman
  run --rm alpine nc -z host.containers.internal 47222` before and after; then the ui's Overview.
