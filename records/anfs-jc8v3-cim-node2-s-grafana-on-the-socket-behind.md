---
type: item
id: anfs-jc8v3
title: "cim: node2's Grafana on the socket behind serve (anfs-cbis5 slice c)"
kind: task
state: done
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-v7yph, anfs-1gpkt]
created_at: "2026-12-19T15:52:44+08:00"
closed_at: "2026-12-19T17:02:07+08:00"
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

## Built (2026-12-19; not yet applied on node2)

stack `00988db` **telemetry 0.8.1** (dashboards/check `--socket`, `--token-file`) and `41a4258`
**cloud-infrastructure-manager 0.14.0**. Design and detail: cim's
`kinds/pcm-telemetry/README.md`, "Grafana on its socket".

```yaml
# services.yml
telemetry:
  kind: pcm-telemetry
  host: node2
  grafana:
    socket: true          # false: GRAFANA_SOCKET=false alone; no key: as before (nothing of this)
    serve_path: /grafana  # the default
    # root_url: https://node2.<tailnet>.ts.net/grafana/   # the default, from tailscale status
```

- local.env: cim owns `GRAFANA_SOCKET`, `GRAFANA_ROOT_URL`, `GRAFANA_AUTH_PROXY` (true) with
  the socket on; `ANFS_UI_OPERATORS` stays the person's line.
- serve.yml: `443: {/grafana: unix:<PCM volumes>/telemetry/grafana-run/grafana.sock}`, the rest
  of the file kept; `tsm serve apply` (sudo, checked with `sudo -n` first); `tsm serve list` must
  show it. tsm never removes, so `socket: false` leaves the route for the person.
- Checks (plan, apply, verify): no `/run/podman/podman.sock` or `/var/run/docker.sock` (refused
  before anything); as root: `/api/health` over the socket, the socket 0600 and its dir 0700,
  neither a symlink, both Grafana's uid on the host (`/etc/subuid` start + 471), the socket's
  group the account's.
- No password login and no reset with the socket: cim's service account `cim` (Viewer), made over
  the socket inside the container by the proxy header; its token in
  `~/.local/state/cim/sites/<site>/secrets/services/telemetry/grafana-token` (0600), sent to curl
  on stdin, never printed. Every run of a playbook kind now masks the entry's secrets files in
  its output and log (`<CIM_SECRET_GRAFANA_TOKEN>`). A recreate (fresh Grafana database) makes
  verify fail on the token; the next apply makes another.
- Socket off: the same plays and plan lines as 0.13.1 (the existing play tests unchanged).
- Tests: the plays on this Mac with a scratch venv (cim's README: they run on a Mac), 7/7
  pcm-telemetry play tests (2 new: the socket end to end against the fake, now on a unix socket
  with service accounts; socket false and a bad `grafana:`); in the Linux bench, the playbook
  kinds' and service tests and the new masking test (27 ok, the rest skipped for no venv there);
  telemetry's dashboards.bats 7/7. The bench's containers were removed by its compose project.
  `anfs tool check` on cim has three failures that are on main already: anfs-4uh9n.

## node2: apply it (node2's session runs this)

As the account cim runs as on node2, after the person has pushed stack (`41a4258`):

1. Update and check the floors:
   ```sh
   anfs src update core stack
   yq .version "$(pcm path telemetry)/container.yml"         # 0.8.1
   yq .version ~/.local/share/anfs/sources/stack/packages/cloud-infrastructure-manager/package.yml   # 0.14.0
   yq .version ~/.local/share/anfs/sources/stack/packages/tailscale/package.yml                       # 0.6.0
   pcm --version                                              # 0.18 or later (x-pcm.overrides)
   tailscale version | head -1                                # 1.104.4 or later
   sudo -n true && echo sudo-ok                               # tsm serve apply and the root checks need it
   for s in /run/podman/podman.sock /var/run/docker.sock; do sudo test -e "$s" && echo "PRESENT $s"; done   # nothing printed
   grep -q '^ANFS_UI_OPERATORS=.' ~/.config/pcm/containers/telemetry/local.env && echo operators-set   # else add the person's tailnet login (the person's line)
   ```
   Stop and report if any is not so.
2. Declare it in the site (its repo): `yq -i '.telemetry.grafana = {"socket": true}' "$(cim site show --json | yq -p=json -r .dir)/services.yml"`
   (or edit `services.yml` by hand: the entry name is the site's telemetry entry), commit there.
3. `cim service plan telemetry`. Expect: `local.env: GRAFANA_SOCKET=true`,
   `GRAFANA_ROOT_URL=https://node2.<tailnet>.ts.net/grafana/`, `GRAFANA_AUTH_PROXY=true`, `pcm up
   telemetry` (its settings and definition changed), `serve.yml: 443 /grafana -> unix:...`, `tsm
   serve apply on node2 ... (sudo)`, `grafana: cim's service-account token ...`, and the note that
   the socket is checked after pcm up. No `admin password set` line.
4. `cim service apply telemetry -y`, then `cim service verify telemetry`: passes, ending
   `Grafana on its socket at https://node2.<tailnet>.ts.net/grafana/, <n> dashboards by its token`.
5. By hand, on node2:
   ```sh
   tsm serve list                                             # /grafana -> unix:.../grafana-run/grafana.sock
   sock=~/.local/share/pcm/volumes/telemetry/grafana-run/grafana.sock
   sudo stat -c '%F %a %u:%g %N' "$sock" "$(dirname "$sock")"   # socket 600 100471:<gid>, directory 700, no ->
   podman port "$(podman ps -q --filter label=com.docker.compose.project=telemetry --filter label=com.docker.compose.service=grafana)"   # nothing
   podman unshare python3 "$(pcm path telemetry)/dashboards/check" --quiet --socket "$sock" \
     --token-file ~/.local/state/cim/sites/<site>/secrets/services/telemetry/grafana-token
   cim service show telemetry --json | yq -p=json '.grafana, .grafana_socket'
   ```
6. From another tailnet device (the person's Mac; node2 cannot reach its own serve URL, the
   spike's finding): `https://node2.<tailnet>.ts.net/grafana/` signed in as the tailnet user, and
   the curl lines of telemetry's README ("Who can sign in as whom": a forged
   `Tailscale-User-Login` still you, a foreign Origin's POST 403).

Anything to clean up: none (nothing outside telemetry and serve.yml changes). Back out:
`yq -i '.telemetry.grafana.socket = false' .../services.yml`, plan and apply (Grafana back on its
port), then `sudo tailscale serve --https=443 --set-path=/grafana off` (tsm never removes). If a
container must go, by its compose project's label, never by image (the spike's incident).
Report: the plan's lines, apply's and verify's last lines, step 5's output (no secret: the token
file is never printed), step 6.

State stays `ready` until node2 has applied and verified it.

## Applied on node2 (2026-12-19)

node2's session: stack 41a4258 (telemetry 0.8.1, cim 0.14.0, tsm 0.6.0, pcm 0.18.0), tailscale
1.106.6; no root API socket; services.yml `telemetry.grafana: {socket: true}`; plan as expected
(no admin password line); apply rc 0, verify rc 0 ("Grafana on its socket ..., 6 dashboards"),
replan no changes. Socket 0600 in a 0700 dir, not symlinks; no published port; nothing on :8080.

From the person's Mac: `/grafana/api/user` the tailnet user, Grafana admin; a forged
Tailscale-User-Login still the tailnet user; foreign-Origin POST 403, same-Origin 200;
`/grafana/` 200; the six dashboards listed. anfs-sakp8 is closed on site hosts.

## Log

### 2026-12-19

- state: ready → done (claude-code)
