---
type: item
id: anfs-wt5vv
title: "Grafana at /grafana on the tailnet: tailscale serve, sub-path, auth.proxy on Tailscale identity"
kind: plan
state: done
unit_id: operations
created_at: "2026-12-19T12:46:16+08:00"
closed_at: "2026-12-19T13:23:08+08:00"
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

## Done (2026-12-19)

Live on this Mac: https://roberts-macbook-pro.beardie-kardashev.ts.net/grafana/ signs in the
tailnet user (rjayroach@gmail.com, an Admin and server admin), checked with curl through serve
and headless Chrome (the profile page shows the login and `orgRole: Admin`).

- **Serve was declared nowhere**: `/` and `:8443` had been run by hand (anfs-c0gi). stack/tailscale
  0.5.0 adds the declaration: `~/.config/tailscale/serve.yml` (the host's own, not the user
  repo's shared `config.yml`) and `tsm serve apply` (adds and changes declared entries, reports
  and keeps the others, never funnel, loopback targets only; `ppm install` runs it). This Mac's
  file declares `/` → 9292, `/grafana` → `http://127.0.0.1:8080/grafana`, `:8443` → 19292;
  only `/grafana` was set.
- **stack/telemetry 0.6.0**: `GRAFANA_ROOT_URL`, `GRAFANA_SERVE_FROM_SUB_PATH`,
  `GRAFANA_AUTH_PROXY` (header `GRAFANA_AUTH_PROXY_HEADER`, default `Tailscale-User-Login`,
  auto sign-up as Viewer), `GRAFANA_AUTH_PROXY_WHITELIST` (`127.0.0.1,self`), `ANFS_UI_OPERATORS`.
  All off by default: node2 (cim's local.env) is unchanged. `grafana-start`, the new entrypoint,
  only runs `/run.sh` unless the proxy is on; then it turns password login off (no form, no basic
  auth, so the dev admin password is moot and no fnox secret was needed), sets
  `csrf_always_check` (without it another site's page could post as you: checked, now 403), fills
  `self`, and makes the operators Admins through the API on 127.0.0.1.
- **Operators**: `ANFS_UI_OPERATORS` did not exist as config; defined in telemetry's schema under
  that name, set twice for now (anfs-ru1pn).
- **This Mac**: `~/.config/pcm/containers/telemetry/local.env` (the settings above);
  `~/.config/tailscale/serve.yml`; `pcm up telemetry` healthy.
- **The impersonation check** (stack telemetry README, "Who can sign in as whom", and core
  docs/guides/grafana-on-the-tailnet.md): a forged header through serve is replaced; a local
  request with no header is 401; password login 401/400; tailnet and LAN addresses have no
  listener; another container on telemetry's network gets `auth-proxy.invalid-ip`. **Not
  provable**: podman's forwarder presents every request on the published port alike, so a
  process on the host, or any container through `host.containers.internal`, can send the header
  to 127.0.0.1:8080 and be any login, an operator's included (anfs-sakp8).
- Commits: stack 85cd56e (tailscale 0.5.0), 884206b (telemetry 0.6.0); core d9fbfff (the guide).
  Tests: tsm.bats (40), telemetry's bind.bats and the new grafana-start.bats.
- Follow-ups: anfs-sakp8 (the container gap), anfs-ru1pn (one operators list), anfs-aac8u (the
  ui's phone section still says hand-run serve), anfs-z9lwe (postgres, valkey, glitchtip on
  0.0.0.0).

## Log

### 2026-12-19

- state: ready → done (claude-code)
