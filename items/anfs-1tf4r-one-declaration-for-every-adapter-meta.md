---
type: item
id: anfs-1tf4r
title: "One declaration for every adapter: meta.<tool>.<contract> with name, wraps, speaks, priority"
kind: plan
state: draft
unit_id: toolkit-api
blocked_by_ids: [anfs-3bcqh]
name: roadway
created_at: "2026-12-28T11:06:58+08:00"
generated: {by: claude-code, at: "2026-12-28T11:06:50+08:00"}
---

# One declaration for every adapter: meta.<tool>.<contract> with name, wraps, speaks, priority

From [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md) Q7 and Q8 (the
person, 2026-12-28): one declaration shape for every adapter, written in kernel
`docs/architecture/own-wrap-plug.md`.

## Spec

- `meta.<tool>.<contract>` with `name`, `title`, `wraps` (the engine and its tested range),
  `speaks` (contract versions and the capabilities held) and `priority`; the choice in the
  consumer's record, else priority; a machine's setting overrides.
- `meta.harness` and `meta.session_host` move under `meta.agm` (`meta.agm.harness`,
  `meta.agm.session_host`); `contracts: [coordinate]` becomes `speaks`.
- dvm's tailnet gains its declaration (`meta.dvm.tailnet`).
- vsm's sourced backend functions become an executable adapter (verbs, `--json`, exit 69 for a
  verb it does not do), as agm's adapters, dvm's tailnet and pmm's provisioners are.
- A conformance helper with a fake adapter in core's test helpers; a validate row that a declared
  adapter is there.
- Settle `speaks`' one shape first: the research has `{<version>: [capabilities]}` for a secrets
  backend and `{coordinate: [1]}` for a harness (figure Q5's map of capability to versions).
- Consumers: agm's coordinator choice, the ui, ppm list --meta; vsm's own docs.

One job, no shims. After the lib move (the adapters' new path).
