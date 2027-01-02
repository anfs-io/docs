---
type: item
id: anfs-1gpkt
title: "tsm serve: unix: targets in serve.yml (tailscale >= 1.104.4; anfs-cbis5 slice b)"
kind: task
state: done
unit_id: umbxis6sgz
created_at: "2026-12-19T15:52:44+08:00"
closed_at: "2026-12-19T15:59:20+08:00"
generated: {by: claude-code, at: "2026-12-19T15:52:23+08:00"}
---

# tsm serve: unix: targets in serve.yml (tailscale >= 1.104.4; anfs-cbis5 slice b)

Slice (b) of anfs-cbis5. `~/.config/tailscale/serve.yml` accepts `unix:/abs/path` targets beside
loopback URLs: the path must be absolute, exist as a socket and not be a symlink; tailscale >=
1.104.4 (TS-2026-005, TS-2026-016; `unix:` first in 1.94.1); `tsm serve apply` uses sudo on Linux
for them (named), refuses them on macOS (serve cannot reach a socket inside the podman machine);
`tsm serve list` shows them. The spike found serve strips the mount path and sends Host: localhost
for a unix target: document it.

## Done (stack 2cbbb13, tailscale 0.6.0)

- `serve.yml` takes `unix:/abs/path` beside loopback URLs. Each is checked before anything
  changes: Linux only (macOS refused with the reason), tailscale >= 1.104.4 (the error names the
  version found), absolute, exists, a socket, not a symlink. stat runs as the user, else
  `sudo stat` (a 0700 socket dir owned by a container uid). Any failure refuses the whole file.
- Linux: applied with `sudo tailscale serve ...` (plain as root), named in the output
  (`(with sudo)`) and in `-n`. **The operator is not enough**, from tailscale's source at
  v1.104.4: `ipn/localapi/serve.go` `authorizeServeConfigForGOOSAndUserContext` needs
  `IsLocalAdmin` for any config with a unix target, and `ipn/ipnserver/actor.go`
  `connIsLocalAdmin` takes root, or the operator only when `sudo --list tailscale` passes for it
  (so it could sudo anyway). The check covers the whole config sent, so once a socket is declared
  or served, apply sends every serve change (loopback ones too) through sudo.
- `tsm serve list` / `--json`: kind `unix`, no port.
- README "A unix socket target": the checks, sudo, and what the app sees (mount path stripped,
  `Host: localhost` with `X-Forwarded-Host`, no client IP); no root HTTP API socket on the host.
- tests/tsm.bats: 7 new tests (stubbed tailscale, sudo, stat); 54/54 pass.
- Not checked: symlinks in the directories above the socket (tailscaled follows those too); the
  README says to keep the dir the app's own.

## Log

### 2026-12-19

- state: ready → done (claude-code)
