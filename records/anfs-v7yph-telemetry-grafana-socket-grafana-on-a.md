---
type: item
id: anfs-v7yph
title: "telemetry GRAFANA_SOCKET: Grafana on a unix socket, no published port (anfs-cbis5 slice a)"
kind: task
state: done
unit_id: ov6mkzcl1q
created_at: "2026-12-19T15:52:44+08:00"
closed_at: "2026-12-19T16:19:32+08:00"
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

## Done (2026-12-19)

- **core 9fba409, pcm 0.18.0**: pcm's compose list could not take a file of the definition's own,
  so it gained one: `x-pcm.overrides`, compose files beside compose.yml, each name expanded with
  the service's env, merged after compose.yml (before pcm's generated override) by every up, run
  and down. validate checks the picked file's mounts, ports and privileges as compose.yml's, and
  that it exists, is beside compose.yml and holds only `services:` of compose.yml's (no image,
  build, x-pcm, volumes); `pcm show`'s ports read it. tests/overrides.bats (8); help
  configuration, README, the pcm-containers skill.
- **stack 0c54337, telemetry 0.8.0**: compose.yml's `x-pcm.overrides:
  [grafana-socket.${GRAFANA_SOCKET}.yml]`. Compose merges by adding and cannot remove a port, so
  the port and the TCP healthcheck moved from compose.yml to `grafana-socket.false.yml` (the
  default: podman-compose's merged config is the same as 0.7.0's, x-pcm aside); `.true.yml` has
  the socket (`protocol = socket`, mode 0600, `grafana-run:/run/grafana:U`, sub path off,
  whitelist empty, healthcheck over the socket). README "On a unix socket" and the socket rows of
  "Who can sign in as whom"; tests/grafana-socket.bats (5), grafana-start.bats (+3).
- **0700, a change from the body above**: grafana-start makes the dir 0700, not the bind hook. The
  bind hook runs only for a dependent, never on telemetry's own up; grafana-start runs as uid 472,
  which owns the dir after `:U`, before Grafana creates the socket, on every start. A chmod that
  fails stops it.
- **Proved on Linux** (throwaway Debian trixie bench, rootless podman 5.4 and podman-compose 1.3
  under real pcm from the core worktree, root standing in for tailscaled; removed by its compose
  project label): 30 checks, socket on, then off (127.0.0.1:8080, TCP health), then on again over
  the stale socket. On: dir 0700, socket 0600 not a symlink, no port, health; root: 401 without
  the header, signed in with it, the operator a server admin (the sync over the socket), the VM
  datasource, `/grafana/` not served but `<base href="/grafana/">`, foreign Origin 403, trusted
  200; `other` cannot list or open, the account from the host cannot open, `grafana:3000` refused,
  no socket in a container without the mount. `pcm validate telemetry` passes both ways (bench
  and Mac). This Mac's telemetry was not restarted and has GRAFANA_SOCKET off.
- Order: pcm 0.18 before telemetry 0.8.0, or Grafana starts with no port (an older pcm ignores the
  key): anfs-ewcu3.

## Log

### 2026-12-19

- state: ready → done (claude-code)
