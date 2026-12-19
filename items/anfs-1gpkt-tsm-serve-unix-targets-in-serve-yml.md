---
type: item
id: anfs-1gpkt
title: "tsm serve: unix: targets in serve.yml (tailscale >= 1.104.4; anfs-cbis5 slice b)"
kind: task
state: ready
unit: tsm
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T15:52:23+08:00"}
---

# tsm serve: unix: targets in serve.yml (tailscale >= 1.104.4; anfs-cbis5 slice b)

Slice (b) of anfs-cbis5. `~/.config/tailscale/serve.yml` accepts `unix:/abs/path` targets beside
loopback URLs: the path must be absolute, exist as a socket and not be a symlink; tailscale >=
1.104.4 (TS-2026-005, TS-2026-016; `unix:` first in 1.94.1); `tsm serve apply` uses sudo on Linux
for them (named), refuses them on macOS (serve cannot reach a socket inside the podman machine);
`tsm serve list` shows them. The spike found serve strips the mount path and sends Host: localhost
for a unix target: document it.
