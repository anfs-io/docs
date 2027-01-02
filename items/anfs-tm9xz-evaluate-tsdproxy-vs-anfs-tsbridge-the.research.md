---
type: document
kind: research
created_at: "2026-12-19T15:13:20+08:00"
description: "TSDProxy does not close anfs-sakp8 and carries an unfixed admin bypass; tsbridge is the better of the two (unix-socket backends, no dashboard); the gap closes best with Tailscale's own serve to a unix socket or in the service's network namespace"
generated: {by: claude-code, at: "2026-12-19T15:10:19+08:00"}
---

# Research: Evaluate: TSDProxy vs anfs, tsbridge the alternative (incorporate)

For [anfs-tm9xz](anfs-tm9xz-evaluate-tsdproxy-vs-anfs-tsbridge-the.md). Read 2026-12-19 from shallow
clones of both repos (TSDProxy at `main` and the tags `v2.3.4`, `v3.0.0-beta.4`, and the `v2` branch;
tsbridge at `main`, v0.15.2), GitHub's API, Tailscale's KB and source, and Grafana's docs. Nothing
installed or run. **Baseline**: anfs-sakp8 (the gap), anfs-wt5vv (what is live), anfs-3u87v (ui
auth), anfs-g0fl (authentik), anfs-9ttmb (Traefik deferred), stack/containers/telemetry README "Who
can sign in as whom", stack/containers/traefik (pcm's proxy role), core AGENTS.md (pcm,
`host.containers.internal`). No earlier evaluation of either project (`grep -ril tsdproxy\|tsbridge`
in the source: none).

## 1. What each is

| | TSDProxy | tsbridge |
|---|---|---|
| What | One process that gives each labelled container (or each list-file entry) its own tailnet machine (tsnet), reverse-proxies to it, with a web dashboard and API | One process that gives each configured service its own tailnet machine (tsnet) and reverse-proxies to it; no dashboard |
| Config | Docker labels (`tsdproxy.enable`, `tsdproxy.name`, `tsdproxy.port.N`), list files (YAML), Proxmox and Incus providers (v3) | TOML file (`-provider file`, the default) or Docker labels (`-provider docker`) |
| Backends | `http(s)://host:port`, TCP/UDP ports; no unix socket (no `unix` target in `internal/`) | `host:port`, `http(s)://`, **`unix:///path`** (README, configuration-reference.md) |
| Routing | one hostname per proxy; "does not do path-based routing" (why-tsdproxy.md) | one hostname per service; no paths |
| Licence | MIT (`LICENSE`, 2024 almeidapaulopt) | MIT (`LICENSE`, John Downey) |
| Language | Go, templ + htmx dashboard; image `FROM scratch`, runs as root in it | Go; image `FROM alpine:3.23` |
| Stars | 1,827 | 321 |
| Created | 2024-10-07 | 2025-06-21 |
| Contributors | 19 (API, anon); almeidapaulopt 968 commits, next human 2: **one maintainer** | 2: jtdowney 233, dependabot 85: **one maintainer** |
| Commits since 2026-09-20 | 22 on `main` (last 2026-10-07, mostly dependabot); branches pushed to 2026-12-12 | 28 (last 2026-12-13) |
| Stable release | **v2.3.4, 2026-06-02**; v3.0.0-beta.1..4 (beta.4 2026-09-30, flagged non-prerelease on GitHub, but the docs call v3 "in development", "Preview") | **v0.15.2, 2026-12-04**; minors every 1-4 months (0.13 2025-12, 0.14 2026-03, 0.15 2026-04) |
| Advisories | 3 published (below) | 0 published |
| Stated scope | homelab tool | THREAT_MODEL.md: "homelabs and development environments ... not hardened or battle-tested for production" |

## 2. Q1: does it close anfs-sakp8?

**The gap, restated.** Grafana trusts `Tailscale-User-Login` because it listens on 127.0.0.1 and
`tailscale serve` strips client copies. But podman's forwarder presents every request to the
published port alike, and `host.containers.internal` reaches the host's loopback on both platforms
(core AGENTS.md, anfs-zwoc: gvproxy on macOS, pasta's `--map-host-loopback 169.254.1.3` on Linux).
So any container, and any host process, can be any login. Closing it needs a path to the backend
that **only the proxy can use**.

### TSDProxy

- **Headers** (`internal/proxymanager/port_http.go`, `proxyRewrite`, v3.0.0-beta.4): strips every
  `consts.TrustedProxyHeaders` from the client request, then, when the tailnet Whois has a user ID,
  sets `x-tsdproxy-id`, `x-tsdproxy-username`, `x-tsdproxy-displayname`,
  `x-tsdproxy-profilepicurl`, `Remote-User`, `X-Forwarded-User`, `X-Auth-Request-User`,
  `X-Forwarded-Email`, `X-Auth-Request-Email` (all the login name), `X-Forwarded-Preferred-Username`
  (display name), and overwrites `X-Real-IP`/`X-Forwarded-For` with the peer. **Not
  `Tailscale-User-Login`**: Grafana's `header_name` would change (`X-Forwarded-User`). Tagged
  requesters get nothing (`whois.go`: "Reject tagged nodes"), as serve does. Per-container opt-out
  `tsdproxy.identity_headers: "false"`.
- **Transport**: plain HTTP from the TSDProxy container to the backend's container IP or published
  port (advanced/docker-networking.md: a shared bridge network, or `host.docker.internal`). Either
  way **every other container on that network can send the same headers to the backend**. The
  backend can restrict trust only by source IP (Grafana's `auth.proxy.whitelist`): TSDProxy on a
  network of its own with only the backend, a fixed `ipv4_address`. That holds against other
  containers but not against the host's user, and not if TSDProxy targets a published port (the
  forwarder again). No unix socket backend, no shared namespace mode (one TSDProxy serves many).
- **Its own surface**: the dashboard/API on :8080. In a container it forces
  `http.hostname: 0.0.0.0` and `adminAllowLocalhost: true` (`internal/config/config.go:316-323` at
  v3.0.0-beta.4), and `IsTrustedSource()` counts loopback, RFC 1918 and 100.64.0.0/10. **Issue
  #573 (open, 2026-12-07)**: an explicit `adminAllowLocalhost: false` is ignored in Docker, so
  "every request ... from a private or CGNAT address gets full admin access: restart/pause/resume/
  reauth, webhook test, /metrics, and the access-log SSE streams. That holds even when admins: is
  set", including "every container on a shared Docker network with tsdproxy". Same code on v2.3.4,
  main and beta.4.
- **Advisories** (GitHub API, all `<= 2.3.4`, "patched `>= 2.3.5`"):
  - GHSA-g936-7jqj-mwv8 (**critical**, 2026-06-03): the internal `x-tsdproxy-auth-token` was
    forwarded to every backend, so a backend could escalate on the management API.
  - GHSA-pqg7-v6wh-3pfp (high, 2026-06-03): client `X-Forwarded-For`/`X-Real-IP` passed through.
  - GHSA-j8rq-87gr-gm9q (high, 2026-05-17): unauthenticated dashboard control and access-log
    streams in the documented default deployment.
  - **No v2.3.5 exists** (tags end at v2.3.4): the fixes are commits 434819b and fa6e04c on the
    `v2` branch (2026-06-03, after v2.3.4's tag) and are in the v3 betas' code. The latest stable
    release is vulnerable to a critical.
- **Verdict on Q1: no.** It moves the forgeable listener from the host's loopback to a container
  network, and adds a management API that #573 opens to that same network.

### tsbridge

- **Headers** (`internal/middleware/whois.go`, `whois_enabled = true`, default off):
  `X-Tailscale-User` and `X-Tailscale-Login` (login name), `X-Tailscale-Name`,
  `X-Tailscale-Profile-Picture`, `X-Tailscale-Addresses`. `StripTailscaleHeaders` deletes every
  incoming `X-Tailscale-*` unconditionally (`internal/service/service.go`), **added only in v0.14.0
  (2026-03-08)** (CHANGELOG). No tagged-node check: a tagged requester's profile is Tailscale's
  `tagged-devices` pseudo-user, so Grafana's auto sign-up would make a `tagged-devices` Viewer
  (*unsure*: read from the code, not run).
- **Transport**: `backend_addr = "unix:///path"`. Grafana can listen on a socket
  (`[server] protocol = socket`, `socket`, `socket_mode`, `socket_gid`: Grafana docs). Then nothing
  but a process that can open the socket file reaches Grafana: no TCP listener, no forwarder. A
  directory shared by tsbridge's and Grafana's containers only (a `PCM_VOLUMES_HOME` bind) is the
  boundary. **This closes sakp8 for the containers**; the host's user can still open the file
  (that user already owns everything Grafana has).
- **Its own surface**: no dashboard or API; metrics off by default ("no authentication; bind to
  127.0.0.1"). No published advisories.
- **Verdict on Q1: yes, with a unix socket backend**, but the Grafana header name changes, and
  tagged devices sign in as `tagged-devices` unless Grafana refuses them.

### What Tailscale already gives (the comparison that matters)

- **serve's headers** (kb/1312): `Tailscale-User-Login`, `Tailscale-User-Name`,
  `Tailscale-User-Profile-Pic`; "not populated for traffic originating from tagged devices"; Funnel
  has none; client copies removed "to avoid header spoofing".
- **serve proxies to a unix socket**: `tailscale serve unix:/var/run/myservice.sock`
  (`cmd/tailscale/cli/serve_v2.go` on main: "Linux/macOS/BSD only"; `ipn/ipnlocal/serve.go`:
  "HTTP over unix socket", refuses the tailscaled socket itself). kb/1312: "Serving a file,
  directory, or Unix socket requires root." Present in the CLI from v1.94.0 (absent at v1.90.0),
  HTTP-over-unix handling as on main from v1.102.0 (*unsure* of the exact first release: read from
  tags' sources). This Mac has 1.106.5.
- **The container image** (`cmd/containerboot`, BSD-3-Clause): `TS_CLIENT_ID`/`TS_CLIENT_SECRET`
  (OAuth), `TS_HOSTNAME`, `TS_STATE_DIR`, `TS_USERSPACE` (the default: no `/dev/net/tun`, fits
  rootless), `TS_SERVE_CONFIG` (a serve config file, watched). As a sidecar it runs serve inside a
  container, so its backend can be a socket in a shared volume, or 127.0.0.1 in a shared network
  namespace, neither reachable by other containers.

So the two mechanisms that close sakp8 (a unix socket, or the service's own namespace) are available
without either project, with the header Grafana already reads.

## 3. Q2: rootless podman and the socket

- **What the socket grants**: the podman API of the account it belongs to: create a container with
  any bind mount the account can read, exec into every container, read every container's env
  (secrets). Rootless, that is the account itself (not host root); on macOS it is the podman
  machine's user, whose mounts include the Mac's home: in practice the person's files. `:ro` on the
  socket's bind mount restricts nothing (a socket is connected, not written). pcm exposes it as
  `PCM_PODMAN_SOCKET` (`x-pcm.allow_mounts`); traefik is the one user, with `label=disable`.
- **What each calls** (read from the code): TSDProxy `ContainerInspect`, `ServiceInspect` (swarm),
  `Events`, `ContainerList`, `NetworkList` (`internal/targetproviders/docker/docker_client.go`);
  tsbridge `Ping`, `Info`, `ContainerList`, `Events`. All reads, so a filtering proxy works:
  TSDProxy's own docs (security/docker-socket.md) show `tecnativa/docker-socket-proxy` with
  `CONTAINERS=1 EVENTS=1` (TSDProxy also needs `NETWORKS=1`). Against podman's compat API that is
  *unsure* (not tried). Both also run with **no socket at all**: TSDProxy's lists provider,
  tsbridge's TOML file.
- **TSDProxy on podman**: not in its docs or CI. Issues: #33 (Fedora/podman, "panic: no safe place
  found to store log state": workaround `STATE_DIRECTORY=/data`), #79 (macOS podman 5.3: needed
  `privileged: true`, then `could not find default bridge network`, worked around with
  `targetHostname`; the code looks for Docker's `com.docker.network.bridge.default_bridge` option,
  `docker.go:397`), #267 (podman, gave up). Works with effort; nobody maintains it.
- **tsbridge on podman**: nothing in docs or issues either way (*unsure*). The file provider needs
  no podman API.

## 4. Q3: naming, TLS, tags, rebuilds

- **Names**: both make one tailnet machine per service, `<name>.<tailnet>.ts.net`, with a
  Tailscale (Let's Encrypt) certificate through tsnet: `https://grafana-node2.<tailnet>.ts.net`.
  Our `/grafana` on the host's own name (same origin as the ui) is gone: Grafana's
  `GF_SERVER_ROOT_URL` becomes the new host and `GF_SERVER_SERVE_FROM_SUB_PATH` false. TSDProxy v3
  adds "Services mode" (Tailscale VIP Services: one tsnet node, FQDN per service, OAuth required)
  and "shared" mode (SNI, own domains): beta only.
- **Tags and OAuth**: both take an OAuth client (`clientId`/`clientSecret` + `tags`; tsbridge
  `oauth_client_id_env`/`_secret_env` + `default_tags`); an OAuth-minted node must be tagged, which
  matches our client and `tag:lab`. tsbridge documents tag ownership (a `tag:tsbridge` owning the
  service tags). Ephemeral is per service and off by default in both (`tsdproxy.ephemeral`,
  `ephemeral = true`).
- **Rebuilds**: identity lives in the state dir; lose it and the next node is `grafana-1`.
  TSDProxy: `preventDuplicates: true` (OAuth only) deletes an **offline** device with the same
  hostname and tags before joining (warning: it deletes ACL/admin settings with it), and v3's
  `reconcileInterval`. tsbridge: nothing; issue #179 (open) "Stale State Folders Prevent Startup".
  Either way the rule is a persistent state dir under `PCM_VOLUMES_HOME`, never ephemeral for a
  named service.

## 5. Q4: fit with pcm and cim

- pcm already has the pattern for a label-driven proxy: `x-pcm.provides: proxy`, `x-pcm.ingress`
  on a service, and the proxy's `labels` and `bind` hooks (stack/containers/traefik). A tailnet
  proxy is a different role from the LAN/localhost proxy (PCM_PROXY picks a single active one), so
  it would be a new role (`provides: tailnet`, *a design question*), its labels written by a hook
  from `x-pcm.ingress`, never by hand. TSDProxy's labels (`tsdproxy.enable`, `.name`, `.port.1`)
  and tsbridge's (`tsbridge.enabled`, `.service.name`, `.service.backend_addr`,
  `.service.whois_enabled`) both fit that hook.
- Neither replaces `tsm serve`: they make **other** machines; the host's own name (the ui on `/`,
  `:8443`) stays serve's. They sit beside it.
- A pcm definition for either: one compose service, its state dir under `PCM_VOLUMES_HOME`, the
  OAuth secret from fnox (an `@sensitive` schema variable), the podman socket through
  `PCM_PODMAN_SOCKET` (or none, with the file provider), `label=disable` for the socket on SELinux,
  `memory:`.
- cim would have to know: the OAuth client secret per site (its secrets dir), the tags, the
  service's tailnet name (for `cim service show`'s endpoints), and that Grafana is no longer
  reachable with a password.

## 6. The node2 blockers

- **One `TELEMETRY_LISTEN` for every port**: a socket answers it for Grafana: Grafana publishes
  no port at all (`protocol = socket`); the other ports keep `TELEMETRY_LISTEN`. No second listen
  variable needed.
- **cim's pcm-telemetry assumes password login** (its step 5 logs the admin in with cim's password
  over the API, else resets it with `grafana cli`; `GRAFANA_AUTH_PROXY` turns password login off,
  telemetry's `grafana-start`). Whatever fronts Grafana, cim's checks then need another way in:
  `grafana cli` in the container for the admin, and a service-account token (cim's secrets) over
  the socket (`curl --unix-socket` in a one-off) for `dashboards/check` and the API.

## 7. Sources (read 2026-12-19)

- https://github.com/almeidapaulopt/tsdproxy: `LICENSE`, `README.md`, `SECURITY.md`, `Dockerfile`,
  `docs/content/docs/` (getting-started, advanced/tailscale.md, advanced/docker-networking.md,
  security/docker-socket.md, security/auth-methods.md, providers/docker-reference.md,
  providers/lists.md, deployment/standalone.md, examples/grafana-stack.md, why-tsdproxy.md,
  changelog.md, v3/), `internal/consts/proxymanager.go`, `internal/proxymanager/port_http.go`,
  `internal/proxyproviders/tailscale/whois.go`, `internal/targetproviders/docker/{docker.go,docker_client.go}`,
  `internal/config/config.go` (tags v2.3.4, v3.0.0-beta.4; branch v2)
- https://api.github.com/repos/almeidapaulopt/tsdproxy (repo, releases, contributors, commits since
  2026-09-20, security-advisories, issues #33 #79 #267 #555 #573)
- https://almeidapaulopt.github.io/tsdproxy (the same docs, rendered from `docs/content`)
- https://github.com/jtdowney/tsbridge: `LICENSE`, `README.md`, `THREAT_MODEL.md`, `SECURITY.md`,
  `CHANGELOG.md`, `Dockerfile`, `docs/{configuration-reference,docker-labels,quickstart}.md`,
  `internal/middleware/{whois,strip_tailscale_headers}.go`, `internal/service/service.go`,
  `internal/docker/*.go`
- https://api.github.com/repos/jtdowney/tsbridge (repo, releases, contributors, commits,
  security-advisories, open issues)
- https://tailscale.com/kb/1312/serve (identity headers, tagged devices, unix socket needs root);
  https://tailscale.com/kb/1242/tailscale-serve; https://tailscale.com/kb/1282/docker
- https://github.com/tailscale/tailscale `LICENSE`, `cmd/tailscale/cli/serve_v2.go` (main, v1.86.0
  to v1.106.4), `ipn/ipnlocal/serve.go`, `cmd/containerboot/main.go` (v1.106.4)
- https://grafana.com/docs/grafana/latest/setup-grafana/configure-grafana/ (`[server] protocol =
  socket`, `socket`, `socket_mode`, `socket_gid`)
