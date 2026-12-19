---
type: item
id: anfs-wt5vv
title: "Grafana at /grafana on the tailnet: tailscale serve, sub-path, auth.proxy on Tailscale identity"
kind: plan
state: ready
unit: operations
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T12:42:53+08:00"}
---

# Grafana at /grafana on the tailnet: tailscale serve, sub-path, auth.proxy on Tailscale identity

Delegate telemetry views to the Grafana already in stack/containers/telemetry; reach it on the
same tailnet name as the ui, signed in by the same identity.

1. Grafana: `GF_SERVER_ROOT_URL=https://<host>/grafana/`, `GF_SERVER_SERVE_FROM_SUB_PATH=true`,
   published on 127.0.0.1 only.
2. `tailscale serve --set-path /grafana` to it (beside `/` → the ui), declared where the ui's
   serve is declared (tsm or the host layer), never by hand.
3. Identity: `GF_AUTH_PROXY_ENABLED` with `header_name=Tailscale-User-Login`, `auto_sign_up`,
   anonymous off. The header is trusted only because Grafana listens on localhost and serve
   strips any client-sent copy; a spec or check proves a request on 127.0.0.1 without serve is
   not signed in as someone else (whitelist 127.0.0.1). Role mapping: Viewer by default, Admin
   for the operators list (same list as anfs-3u87v).
4. telemetry runs on this Mac today? It does not (pcm ps): bring it up here, its secrets through
   fnox; if a value is missing, that step needs the person.
5. Docs: core/docs how-to.
