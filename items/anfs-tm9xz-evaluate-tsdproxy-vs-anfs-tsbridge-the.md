---
type: item
id: anfs-tm9xz
title: "Evaluate: TSDProxy vs anfs, tsbridge the alternative (incorporate)"
kind: plan
state: draft
unit_id: operations
needs: person
tags: [fleet]
name: maple
created_at: "2026-12-19T15:13:20+08:00"
generated: {by: claude-code, at: "2026-12-19T15:10:15+08:00"}
---

# Evaluate: TSDProxy vs anfs, tsbridge the alternative (incorporate)

## Spec

The person, 2026-12-19: "evaluate TSDProxy (github.com/almeidapaulopt/tsdproxy, docs
almeidapaulopt.github.io/tsdproxy) for anfs, and compare it with tsbridge (github.com/jtdowney/tsbridge)
as the nearest alternative", for the gap anfs-sakp8 (any container or local process can reach the
host's loopback and forge `Tailscale-User-Login`). Six questions: does it close sakp8; rootless
podman and the socket; naming and TLS; fit with pcm and cim; maturity; the full solution for the
Mac and for site hosts like node2, with what replaces Grafana's auth.proxy. Focus: incorporate
(adopt or integrate). Evidence from their docs and source, not guesses.

## Plan: the evaluation

The research, with the code paths, numbers and sources:
[anfs-tm9xz-evaluate-tsdproxy-vs-anfs-tsbridge-the.research.md](anfs-tm9xz-evaluate-tsdproxy-vs-anfs-tsbridge-the.research.md).

### Verdict

**Do not adopt TSDProxy.** It does not close sakp8: it proxies over plain HTTP on a container
network, so every container on that network can still send the identity headers, and the backend
can only fall back on an IP whitelist. Worse, its own dashboard API gives full admin to any RFC 1918
source when it runs in a container (open issue #573, same code in v2.3.4 and v3.0.0-beta.4), and the
latest stable release, v2.3.4, carries a critical advisory whose "2.3.5" fix was never released.
**tsbridge is the better of the two**: it has unix-socket backends (which do close sakp8), no
dashboard, read-only Docker calls, and a file provider that needs no podman socket. But it is one
maintainer's homelab tool, and it signs tagged devices in as `tagged-devices`. Both lose our
same-origin `/grafana`, because each service becomes its own tailnet machine. **What closes the gap
best is Tailscale itself, through the same `Tailscale-User-Login` that Grafana already reads**:
`tailscale serve` to a unix socket (from v1.94 to v1.102, *unsure* which) on a Linux host, or
Tailscale's container as a sidecar on the Mac. Grafana listens on a socket that only serve can open.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Header trust (sakp8) | TSDProxy: HTTP to a container IP; tsbridge: `unix://` backends | serve → 127.0.0.1, forgeable (anfs-sakp8) | large | **lift** the socket idea; use serve's own `unix:` | the socket is the boundary; Tailscale has it |
| TSDProxy as a whole | labels, dashboard, many providers | none | n/a | **ignore** (watch v3) | #573, unreleased critical fix, one maintainer, podman unsupported |
| tsbridge as a whole | small tsnet multiplexer, TOML or labels | none | n/a | **watch** | right shape; too young, tagged-device gap |
| Per-service tailnet names | `grafana.<tailnet>.ts.net`, a tsnet node each | `/grafana` on the host (anfs-wt5vv) | small | **not a goal** now | the same origin is simpler; anfs-9ttmb keeps subdomains for later |
| Duplicate machines | TSDProxy `preventDuplicates` (deletes an offline twin) | tsm (stack/tailscale) | small | **lift** the rule: a persistent state dir, never ephemeral | the `-1` names come from lost state |
| Label-driven tailnet routes | `tsdproxy.*` / `tsbridge.*` labels | pcm `x-pcm.ingress` + proxy hooks (traefik) | medium | **watch** | a `tailnet` role is a design question, for when services multiply |
| Socket exposure | both document a filtering socket proxy; both run without one | `PCM_PODMAN_SOCKET` (traefik) | small | **lift** the call lists | a read-only filter is possible |
| Sign-in | headers only | auth.proxy (telemetry 0.6.0); authentik (anfs-g0fl) | medium | OIDC later on sites | headers are fine once the path is private |

### Ideas to lift

1. **A unix socket as the trust boundary** (tsbridge's `backend_addr = unix://`): Grafana's
   `[server] protocol = socket`. No TCP listener, so no forwarder and no `host.containers.internal`
   path. Goes to stack/telemetry.
2. **serve's `unix:` target** (Tailscale CLI, `tailscale serve unix:/path`, needs root on Linux):
   lets `tsm serve apply` accept `unix:` targets beside loopback ones. Goes to stack/tailscale.
3. **Reject tagged requesters** (TSDProxy's `whois.go`): serve already does this. Any header
   consumer of ours (the ui, anfs-3u87v) treats "no header" as no user, never as a default.
4. **Strip by prefix and overwrite forwarding headers** (both): a rule for any proxy we write.
5. **A persistent tsnet state dir per tailnet machine**, and duplicate cleanup only through the
   OAuth API with a hostname-and-tag match, offline only (TSDProxy's safety checks). Goes to stack/tailscale.

### Our distinct ground, and where we are behind

Ours: one declaration of what the host serves (`serve.yml`, `tsm serve apply`), the same origin for
the ui and Grafana, cim's per-site declarations, and secrets through fnox. Behind: no private path
from serve to a container (sakp8), no tailnet identity for a service apart from its host, and cim's
Grafana checks depend on password login.

### Risks

- TSDProxy: a critical (GHSA-g936) and two highs in the last stable release. #573 is unfixed. The
  dashboard binds 0.0.0.0 inside a container. It needs the podman socket (the account's full API) or
  a list file. Podman needs workarounds (#33, #79). It has a single maintainer.
- tsbridge: header stripping only since v0.14.0 (2026-03). It has a single maintainer, its threat
  model says "not for production", and tagged devices sign in as `tagged-devices`.
- Ours, in the recommendation: the unix-socket serve needs root (sudo on node2, which cim has) and
  a recent tailscaled (*unsure* of the exact version: check in slice 1). The Mac sidecar is one more
  tailnet machine, `grafana-<mac>`, with the OAuth secret in a container. podman-compose's
  `network_mode: service:` and socket permissions under rootless uid mapping are *unsure* until
  tried.

**Needs the person:** answer each (yes to all is valid).

1. TSDProxy: drop it (no adoption, no package)? Options: drop / watch v3 / trial. Recommendation:
   drop, and watch only through the news item (below).
2. tsbridge: watch rather than adopt? Recommendation: watch. Revisit if we want many per-service
   tailnet names, and only if it rejects tagged requesters.
3. Site hosts (node2): Grafana on a unix socket (`GRAFANA_SOCKET`, no published port), served by
   the host's `tailscale serve /grafana unix:<volumes>/telemetry/grafana/grafana.sock`, declared in
   `serve.yml` (tsm accepting `unix:` targets, applied with sudo by cim)? This keeps `/grafana` on
   node2's name and `Tailscale-User-Login`, closes sakp8 there, and removes the TELEMETRY_LISTEN
   blocker for Grafana. Options: host serve to the socket / a Tailscale sidecar as on the Mac.
   Recommendation: host serve to the socket.
4. The Mac: a Tailscale sidecar (`tailscale/tailscale`, userspace, OAuth `tag:lab`, persistent
   state, `TS_SERVE_CONFIG` to Grafana's socket) giving `https://grafana-<mac>.<tailnet>.ts.net`,
   opt-in in telemetry? Host serve cannot reach a socket inside the podman machine. Options:
   sidecar / accept sakp8 on a one-person Mac (its option 4). Recommendation: sidecar, opt-in,
   with the README saying the same-origin `/grafana` stays only where the risk is accepted.
5. Sign-in: keep Grafana's auth.proxy on `Tailscale-User-Login` (safe once the socket is the only
   path), and move site hosts to OIDC through the operators' authentik (anfs-g0fl's second,
   tailnet-only instance) once that is production-ready? Recommendation: yes. auth.proxy now, OIDC
   when there is more than one operator per site, no new proxy.
6. cim: pcm-telemetry stops assuming password login. The admin goes through `grafana cli`, and the
   API (`dashboards/check`, verify) through a service-account token in cim's secrets over the
   socket. Recommendation: yes, in the same slice as 3.
7. Slices, in order: (a) telemetry: `GRAFANA_SOCKET` and its sakp8 check in the README table;
   (b) tsm: `unix:` targets in `serve.yml`, root where needed; (c) cim: node2 on (a)+(b), plus 6;
   (d) telemetry: the Mac's opt-in sidecar (4); (e) OIDC (5) after g0fl. File them as items?
   Recommendation: yes, (a)-(c) first.

### Follow-ups proposed (not filed)

- task, operations: telemetry `GRAFANA_SOCKET` (Grafana on a unix socket, no port), sakp8 checks.
- task, operations: tsm 0.6, `unix:` serve targets (version floor checked, sudo on Linux).
- task, operations: cim pcm-telemetry on the socket: serve, token-based checks, no password login.
- task, operations: telemetry's Mac sidecar (`tailscale/tailscale`, OAuth, persistent state).
- idea, ui: the ui's header auth (anfs-3u87v) on the same socket pattern (Roda/Puma can bind a
  unix socket).
- bug-note on anfs-sakp8: link this evaluation as the chosen option 3 variant.

### Follow

For anfs-pu32 (proposed, not written): "follow tsbridge: a small tsnet multiplexer with unix-socket
backends; watch for tagged-requester rejection and a 1.0. Follow TSDProxy v3: watch for a release
that fixes #573 and a stable v3."

### Sources

Read 2026-12-19; every link, path and commit is in the research's §7 (the two repos and their
advisories and issues, tailscale.com/kb/1312, Tailscale's serve and containerboot source, Grafana's
configuration docs).

**The person (2026-12-19):** the Mac stays as built (Grafana at /grafana, this Mac's metrics) and moves no further: the Mac sidecar and a macOS memory dashboard are not to be done.
