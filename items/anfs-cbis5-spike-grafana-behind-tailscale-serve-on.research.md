---
type: document
kind: research
created_at: "2026-12-19T15:37:45+08:00"
description: "serve's unix: target is in tailscale from v1.94.1 (safe from v1.104.4); Grafana on a 0600 socket in a 0700 :U dir under rootless podman is reachable by root and the account's own containers that mount it, by nobody else, still reaches its datasources, and needs no shared network namespace; serve strips the path, so sub-path serving goes off"
generated: {by: claude-code, at: "2026-12-19T15:36:31+08:00"}
---

# Research: Spike: Grafana behind tailscale serve on a unix socket (closes anfs-sakp8 on site hosts)

For [anfs-cbis5](anfs-cbis5-spike-grafana-behind-tailscale-serve-on.md). 2026-12-19. Unknown 1 comes
from Tailscale's source (raw files at tags) and changelog. Unknowns 2 and 3 were run on Linux with
rootless podman in a throwaway Debian trixie bench, the same base as cim's bench
(stack/packages/cloud-infrastructure-manager/tests/linux). The bench had podman 5.4.2,
podman-compose 1.3.0 and kernel 6.16, and ran inside podman machine on the Mac. It had an
unprivileged `bench` (uid 1000, subuids 10000+50000) running the containers, a second
unprivileged user `other` (uid 1001), and root. **tailscaled was not in the bench: root opening
the socket stands in for it** (tailscaled runs as root and dials the path, nothing more). The
bench has since been removed. Nothing in core, stack, telemetry, cim or any serve config changed.

## 1. The tailscale version floor for `unix:` targets

| Release | `unix:` HTTP serve target | Evidence |
|---|---|---|
| ≤ v1.92.5 | no | no `unix` in `cmd/tailscale/cli/serve_v2.go`, `ipn/serve.go`, `ipn/ipnlocal/serve.go` |
| v1.94.0 (RC only) | yes | commit [f4d34f38](https://github.com/tailscale/tailscale/commit/f4d34f38bece35652ec0c4d73e2a9ffaf1fa6823) "cmd/tailscale,ipn: add Unix socket support for serve" (2025-12-04, from PR #16700, issue #9771). The compare API shows v1.94.0 ahead of it and v1.92.5 diverged. |
| **v1.94.1** (2026-01-26) | yes: **the first stable release** | [changelog](https://tailscale.com/changelog): "1.94.0 was a release candidate". The changelog does not mention the feature. |
| v1.98.9 (2026-07-14) | security | "Tailscale Serve Unix socket proxy targets are restricted to the root user", [TS-2026-005](https://tailscale.com/security-bulletins#ts-2026-005) |
| v1.102.0 | additions | TCP forwards and Services to `unix:` targets, and `serve status` shows them |
| **v1.104.4** (2026-10-28) | security | "restricts TCP forwards to Unix socket backends and revalidates backend paths on each connection", [TS-2026-016](https://tailscale.com/security-bulletins#ts-2026-016). The HTTP dial goes through `dialServeUnixSocket` (pinned `O_PATH` descriptor, `ipn/ipnlocal/serve_unix_linux.go`) from this release. |
| v1.106.x | the CLI says "requires root, run with sudo" | `serve_v2.go`; v1.106.5: "The macOS standalone version no longer supports tailscale serve for Unix sockets" (the Mac is shelved anyway) |

**Floor: v1.94.1 for the feature, and v1.104.4 for tsm to accept a `unix:` target** (two serve
security fixes for exactly this path). This Mac has 1.106.5. node2's version was not readable from
here; the node2 script prints it, refuses below 1.94.1, and warns below 1.104.4.

Behaviour that matters, from `ipn/ipnlocal/serve.go` at v1.106.0:

- **The mount path is stripped** (`http.StripPrefix(mountPoint)`, "#6571"), and a `unix:` target has
  no path of its own. `/grafana/api/user` reaches the socket as `/api/user`. So Grafana keeps
  `root_url = https://<host>/grafana/` but needs **`serve_from_sub_path = false`**. The bench showed
  `/` gives `<base href="/grafana/">` and an unstripped `/grafana/api/health` gives 302.
- **`Host: localhost`** goes to a socket backend (`r.Out.Host = rp.url.Host`), with
  `X-Forwarded-Host` set to the real name. Grafana's CSRF check then needs the real name in
  `csrf_trusted_origins`, which grafana-start already sets. The bench sent what serve sends: Origin
  set to the trusted name gave 200, a foreign Origin gave 403.
- **Identity headers**: serve first deletes any `Tailscale-User-*` the client sent, then sets them
  only for a user's device. A tagged node, such as node2 itself, gets none.
- **A symlink is followed.** `pinUnixSocketPath` first tries `RESOLVE_BENEATH`, then falls back to
  plain `openat2` with only `RESOLVE_NO_MAGICLINKS`. Only tailscaled's own socket is refused. Grafana's
  container owns the socket dir, so a compromised Grafana could replace the socket with a symlink to
  another root-only socket, and tailscaled would proxy tailnet users' HTTP to it. That matters only
  if a root HTTP API socket exists, such as rootful `podman.socket` or `docker.sock`. **A host that
  serves a `unix:` target must have none** (a cim check, below).

## 2. Grafana on a unix socket under rootless podman

The compose service used telemetry's Grafana 11.6.16 with `GF_SERVER_PROTOCOL=socket`,
`GF_SERVER_SOCKET=/run/grafana/grafana.sock` and `GF_SERVER_SOCKET_MODE=0600`. The socket dir was a
host bind mount `<dir>:/run/grafana:U`, with the dir made `0700` first. There was no `ports:` entry.
The healthcheck was `curl -fsS --unix-socket ... http://localhost/api/health` (the image has curl).

**As root (tailscaled) sees it:**

```
drwx------ 10471:1000 <volumes>/grafana-run              # :U chowned to Grafana's uid 472 -> 10000+471
srw------- 10471:1000 <volumes>/grafana-run/grafana.sock # owner 472 mapped, group = container gid 0 = the account
```

`socket_gid` is not needed: root needs no group, and a gid inside the container maps to a subgid
nobody else holds.

| Who | Result |
|---|---|
| root, `curl --unix-socket` (tailscaled's part) | 200; `Tailscale-User-Login: alice@example.com` → signed in as alice (auto sign-up, Viewer); no header → 401 |
| `other` (an unprivileged local user) | cannot connect; cannot list the dir (Permission denied) |
| the account itself (`bench`), from the host | cannot connect (0700 dir owned by the subuid); `podman unshare` can: 200. It owns the containers anyway |
| a container on Grafana's compose network, `grafana:3000` + forged header | no listener (connection refused): Grafana has no TCP port |
| a container, `host.containers.internal:3000` | no Grafana there. In the nested bench that address is podman machine's gvproxy, which is the Mac (a dev server answered 403), not this host: anfs-sakp8 again, outside the spike |
| a container that does not mount the dir | the path does not exist in it |
| **a container of the same account that bind-mounts the dir** | **signed in as mallory** (as uid 472, and as container root: 200). Not as uid 1234 (0700 dir). |
| socket mode 0660 | group is the account's gid; still closed to a container uid ≠ 472 by the 0700 dir |

So the boundary is the dir and its mount. Root (tailscaled) can open the socket, and so can any
container of the same rootless account that is given the mount: they share one user namespace, and
container root has `CAP_DAC_OVERRIDE` over every mapped uid. Nothing else on the host can. On a site
host that means: only telemetry's compose mounts `grafana-run`, and pcm's `x-pcm.allow_mounts` is
already the gate for a foreign mount. Write this in the README table.

**auth.proxy whitelist over a socket**: the whitelist must be **empty**. With `127.0.0.1` every
request over the socket is `401 auth-proxy.invalid-ip`, because there is no client IP. With the
socket as the only path, an empty whitelist is right. grafana-start's `self` logic goes away for
the socket.

## 3. The rest of telemetry, and the network namespace

- Grafana → VictoriaMetrics: the provisioned datasource (`http://victoriametrics:8428`) answered
  through Grafana's datasource proxy over the socket (`vector(1)` → `status: success, 1`). The
  listener is the only thing that changes. Outbound traffic stays on the compose network by service
  name, so Tempo (`tempo:3200`) and VictoriaLogs (`victorialogs:9428`) go the same way. Neither was
  run separately.
- Nothing in telemetry calls Grafana: the collector writes to Tempo, VM and VL. So no
  "rest of telemetry → Grafana" path breaks.
- **No shared network namespace is needed**: serve reaches Grafana by the socket file, not a
  network. `network_mode: service:` and pods are not needed.
- Under podman-compose, health needs systemd timers. The bench had none, so it used
  `podman healthcheck run`. A site host has systemd.

## 4. What the telemetry slice must change (found, not built)

- `grafana-start`'s `operators()` calls `http://127.0.0.1:3000`. Over a socket that becomes
  `curl --unix-socket /run/grafana/grafana.sock http://localhost...`. The healthcheck changes the
  same way.
- `ports:` must go when the socket is on. Compose cannot drop a port by a variable, so this is a
  design choice for the slice: a second compose file or profile, or the port bound to a dead
  address. Question 1 on the item.
- `GRAFANA_SERVE_FROM_SUB_PATH=false` with the socket, because serve strips the path. The whitelist
  is empty and the dir is `${PCM_VOLUMES_HOME}/telemetry/grafana-run`, made `0700` by the bind hook
  before `:U`.

## 5. The node2 end-to-end script

`/private/tmp/claude-501/s/890545998482/scratchpad/cbis5/node2-e2e.sh` (`up | check | down | all`),
relayed to node2's session. It uses its own compose project (`cbis5-spike`) and its own dir
(`~/.cache/anfs-cbis5`). Grafana and VM run at telemetry's pins with no port. It runs
`sudo tailscale serve --bg --https=443 --set-path=/spike unix:<sock>` and refuses if `/spike`
already serves something else. Its checks cover:

1. The socket as root sees it: its mode, not a symlink, no port.
2. Root over the socket: health, 401 with no header, the VM datasource.
3. Through serve from node2: health 200, and a forged header is not mallory.
4. Containers: no listener on the network, nothing on `host.containers.internal`, no socket without
   the mount, and through serve with a forged header.
5. `nobody`: cannot open the socket, and 127.0.0.1 has no port.
6. curl lines for a tailnet user's device: your login, a forged header is still you, CSRF 403/200.

`down` turns `/spike` off only when it points at the spike's socket, then removes the containers,
the network and the dir; it can be repeated. `all` traps `down`. It was dry-run in the bench with a
`tailscale` stand-in: 15 checks ok, and the only failure was "through serve", since the bench has
no tailscaled. A second `down` changed nothing.

## Sources

- https://github.com/tailscale/tailscale/commit/f4d34f38bece35652ec0c4d73e2a9ffaf1fa6823
- `cmd/tailscale/cli/serve_v2.go`, `ipn/serve.go`, `ipn/ipnlocal/serve.go` at v1.90.0, v1.92.0,
  v1.92.5, v1.94.0, v1.98.9, v1.102.0, v1.104.2, v1.104.4, v1.106.0;
  `ipn/ipnlocal/serve_unix_linux.go` at v1.106.0 (github.com/tailscale/tailscale)
- https://tailscale.com/changelog (v1.94.1, v1.98.9, v1.104.4, v1.106.5)
- https://tailscale.com/security-bulletins (TS-2026-005, TS-2026-016)
- https://tailscale.com/kb/1312/serve
- Grafana configuration: `[server] protocol = socket`, `socket`, `socket_mode`, `socket_gid`;
  `[auth.proxy] whitelist`
