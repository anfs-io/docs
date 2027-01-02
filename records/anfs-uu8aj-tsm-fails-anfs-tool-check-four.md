---
type: item
id: anfs-uu8aj
title: "tsm fails anfs tool validate: four undocumented settings, serve list wider than 80"
kind: task
state: draft
unit_id: 88snwjneq8
name: helmet
created_at: "2026-12-19T14:55:57+08:00"
generated: {by: claude-code, at: "2026-12-19T14:55:03+08:00"}
---

# tsm fails anfs tool validate: four undocumented settings, serve list wider than 80

Found while doing anfs-atrus (stack/tailscale 0.5.2; the same on 0.5.1, so not that change's).
`anfs tool validate ~/.local/share/anfs/sources/stack/packages/tailscale`:

- `tsm settings fail undocumented: TSM_CACHE TSM_CONFIG TSM_PLATFORM TSM_SERVE` (into tsm.env, or
  its `# --- Internal ---` heading for the test hooks)
- `tsm list-width fail wider than 80: serve list 99`
