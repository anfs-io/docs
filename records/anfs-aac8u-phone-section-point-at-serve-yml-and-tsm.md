---
type: item
id: anfs-aac8u
title: "Phone section: point at serve.yml and tsm serve apply, not a hand-run tailscale serve"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: yam
created_at: "2026-12-19T13:23:08+08:00"
generated: {by: claude-code, at: "2026-12-19T13:18:50+08:00"}
---

# Phone section: point at serve.yml and tsm serve apply, not a hand-run tailscale serve

stack/tailscale 0.5.0 (anfs-wt5vv) declares what a host serves in
`~/.config/tailscale/serve.yml`, applied by `tsm serve apply` (and on `ppm install`). The ui's
phone section (core/containers/ui/views/phone.rb) still tells the person to run
`tailscale serve --bg <port>` by hand. Point it at the file and the command instead; anfs-c0gi's
automation can write the ui's entry there. Left alone in anfs-wt5vv: core/containers/ui was
another job's (anfs-nvjor).
