---
type: item
id: anfs-v6pqg
title: "ppm: a renamed package (replaces:), so anfs/tailscale becomes anfs/tsm without losing its cask"
kind: plan
state: draft
unit_id: 6uto690puj
name: hummus
created_at: "2026-12-22T17:25:40+08:00"
generated: {by: claude-code, at: "2026-12-22T17:25:32+08:00"}
---

# ppm: a renamed package (replaces:), so anfs/tailscale becomes anfs/tsm without losing its cask

Found in the naming cut's cutover (anfs-2l8z9), 2026-12-22. tsm left extensions as
`packages/tailscale` and is the kernel's `anfs/tsm` now; ppm lists the installed `anfs/tailscale`
as `gone` and has no way to move an install to a new name.
- `ppm remove anfs/tailscale` would release its `tailscale-app` cask: on this Mac, the tailnet
  and the ui served over it. (Today fnox's old `dep:anfs/tailscale` claim keeps it.)
- Workaround used: `ppm install -f -y anfs/tsm` (takes over the shared files), the old record
  left in place.
- Wanted: `replaces: [anfs/tailscale]` in package.yml; install moves the old record's claims,
  files and deps to the new name, keeping shared software; `ppm list` says "renamed" not "gone";
  dependants' `dep:` claims follow. Then retire the stale record here.
