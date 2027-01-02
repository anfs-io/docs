---
type: item
id: anfs-cbis5
title: "Spike: Grafana behind tailscale serve on a unix socket (closes anfs-sakp8 on site hosts)"
kind: task
state: done
unit_id: ov6mkzcl1q
created_at: "2026-12-19T15:17:43+08:00"
closed_at: "2026-12-19T17:02:08+08:00"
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

## Findings (2026-12-19, bench; node2's run still to come)

Evidence, commits and sources:
[anfs-cbis5-spike-grafana-behind-tailscale-serve-on.research.md](anfs-cbis5-spike-grafana-behind-tailscale-serve-on.research.md).

1. **Version floor**: `unix:` targets are in tailscale from **v1.94.1** (commit f4d34f38, first in
   the v1.94.0 RC). tsm should require **v1.104.4**, where TS-2026-005 (v1.98.9) and TS-2026-016 are
   both fixed. node2's version is checked by the script.
2. **Socket under rootless podman** (Debian trixie bench, root standing in for tailscaled): with
   `socket_mode 0600` in a `0700` dir mounted with `:U`, root sees `10471:<account gid>` (Grafana's
   uid 472, mapped). Root opens it and signs in by the header. Another local user cannot open it,
   and neither can a container that does not mount the dir. A container of the same account that
   mounts the dir can open it (one user namespace), so the mount is the gate (pcm `allow_mounts`).
   The auth.proxy whitelist must be empty: `127.0.0.1` refuses everything over a socket.
3. **Datasources and namespaces**: Grafana still reaches VictoriaMetrics over its compose network
   (datasource proxy, `status: success`), and nothing in telemetry calls Grafana. **No shared
   network namespace is needed.**
4. Also found: serve **strips the mount path** for a `unix:` target and sends `Host: localhost`.
   Grafana therefore needs `serve_from_sub_path=false`, with `root_url` keeping `/grafana/`. CSRF
   still holds through `csrf_trusted_origins` (200 for the trusted Origin, 403 for a foreign one).
   tailscaled **follows a symlink** at the socket path. Only its own socket is refused. A host that
   serves `unix:` must therefore have no root HTTP API socket (rootful podman or docker).

End-to-end on node2: `node2-e2e.sh up | check | down | all` (research §5), relayed to its session.

## Slices to build after node2's run (not built)

- **(a) telemetry `GRAFANA_SOCKET`**: Grafana on `${PCM_VOLUMES_HOME}/telemetry/grafana-run/grafana.sock`
  (the bind hook makes the dir 0700 before `:U`), `socket_mode 0600`, no published port, and
  serve_from_sub_path off. The whitelist is empty. grafana-start's operator sync and the
  healthcheck go over `curl --unix-socket`. The README's "Who can sign in as whom" table gains
  the socket rows (the mount is the gate).
- **(b) tsm `unix:` targets** in `serve.yml`: an absolute path that must be a socket and not a
  symlink, and tailscale ≥ 1.104.4. `tsm serve apply` uses sudo on Linux for these. Refused on
  macOS.
- **(c) cim on node2**: (a)+(b). Checks: the socket's owner and mode as root sees them, no root
  HTTP API socket on the host, and serve shows `/grafana → unix:`. `dashboards/check` and verify
  use a service-account token over the socket rather than password login (anfs-tm9xz Q6).

**Needs the person** (after node2's run):

1. How the slice drops Grafana's `ports:` with the socket on: a compose override file chosen by
   `GRAFANA_SOCKET`, a compose profile, or pcm support for a conditional port? Recommendation: an
   override file, if pcm's compose list can take one; else a pcm feature.
2. File (a)-(c) as items once node2 confirms? Recommendation: yes.

## The node2 run (2026-12-19)

node2's session ran `node2-e2e.sh all` (tailscale 1.106.6, podman 5.4.2, kernel 6.12.107): 14 ok, 2
failed; both failures were the host requesting its own serve URL (a host's connection to its own
tailnet address gets 000; a container on the same host got an answer through serve), so that check
moves to another node. Socket `UNKNOWN(100471):ansible(1000)` 0600 in a 0700 dir; no published
port; nobody and an unmounting container refused; a forged header from a container through serve
answered `auth.unauthorized`. `down` left nothing.

From the person's Mac, through serve (/spike up again for it):

| Check | Result |
|---|---|
| `/api/user` | signed in as the tailnet user, org 1 |
| forged `Tailscale-User-Login: mallory@example.com` | still the tailnet user (serve replaces it) |
| POST, foreign Origin | 403 (CSRF) |
| POST, same Origin | 200 |
| `/spike/` | 200, `appSubUrl` `/spike` |

Proven: serve to a unix socket closes anfs-sakp8 on a site host. Incident during the run: a cleanup
by image (`podman rm -f --filter ancestor=grafana`) also removed telemetry's Grafana (same image);
restored with `pcm up telemetry` in about 2 minutes, no data lost, cim plan no changes. Lesson for
the script and slices: filter by the compose project's label, never by image.

## Log

### 2026-12-19

- state: ready → done (claude-code)
