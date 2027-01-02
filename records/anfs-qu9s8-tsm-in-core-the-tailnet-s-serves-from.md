---
type: item
id: anfs-qu9s8
title: "tsm in core: the tailnet's serves from the CLI and a ui plugin, a secure configuration checked"
kind: plan
state: ready
unit_id: umbxis6sgz
created_at: "2026-12-23T23:31:42+08:00"
generated: {by: claude-code, at: "2026-12-23T23:31:42+08:00"}
blocked_by_ids: [anfs-0ha10, anfs-02x3x]
tags: [fleet, security, opening-night]
name: onyx
---

# tsm in core: the tailnet's serves from the CLI and a ui plugin, a secure configuration checked


After the 0.51.0 release. Raised by anfs-0ha10's evaluation (Round 2, point 1): every device on
the tailnet can run the ui's writes through `tailscale serve` today; the person's tailnet policy is
allow-all.

**Decided:** (the person, 2026-12-23) the tailnet belongs to core's collection: an individual
connects their phone and their development machine. tsm (today layer fleet-extensions) moves
there, and provides a ui plugin that changes what the machine serves through tsm, so the person
does not go to Tailscale's admin console for it. tsm offers a secure configuration and warns on
anything outside it, in its CLI first, then in the ui.

## Proposal (Claude's)

- Serves: `tsm serve` lists, adds and removes this machine's serves (the local `tailscale` CLI:
  no admin login is needed to serve from one's own node); the plugin shows them and calls those
  commands through RPC. Agents never run `tailscale serve/up/set` or `tsm serve apply` themselves
  (the standing rule): the person's command, or the person's click in the ui.
- A check, `tsm check`: warns on Funnel on (public internet), an app behind a serve that also
  listens beyond 127.0.0.1 or the tailnet address, a write-capable app served with no identity
  check, an allow-all policy (when the policy can be read), a node key about to expire. Its rows
  in the ui's machine page, as `anfs bus status`'s are.
- Identity: `tailscale serve` adds the visitor's login to proxied requests (`Tailscale-User-Login`,
  to verify on this tailnet); the ui-kit allows writes only to the logins a setting lists (default:
  the person's own), reads to any of the tailnet's users; a request with no login (another way
  in) gets reads only.
- The admin API, optional: the policy and devices through Tailscale's API with an access token or
  OAuth client held by the secrets manager (never in a file of ours): `tsm policy show`, `check`,
  later `apply` with a diff, asked first, the previous policy kept for `tsm policy revert`
  (reversible).

**Decided:** (the person, 2026-12-23) the checks are policy, not code: tsm ships a small policy
file (tsm's settings, the defaults tight) whose keys loosen or tighten each one (Funnel allowed or
not, apps behind a serve bound to 127.0.0.1 or the tailnet address only, writes only with an
identity, the logins allowed to write, a key's expiry warning), and `tsm check` reads it: a
finding is anything outside it. The ui's writes are limited to the logins that policy lists, the
person's own by default. The admin API is out of this item's scope (a later item, when wanted).

## Log

### 2026-12-30

- soccer (anfs-zob9x) Q8, built 2026-12-30: tsm's admin API and policy (tsm policy show|apply|revert) dropped, never built; ui-kit's Anfs::Writers no longer asks tsm.policy.show, ANFS_UI_WRITERS only (sdk d04b918). What is left of onyx is the client's checks (funnel off, a serve's target on loopback only).

### 2026-12-23

- state: draft → ready (claude-code)

**Decided:** (the person, 2026-12-25) the order: the REST grammar (anfs-gptfs) and the validate family's step 1 (anfs-g2buy), then the SDK rebuilt (anfs-ts6zw), then the ui framework on it (anfs-02x3x), then this item, so its plugin is built on what is current. Its names follow them: `tsm check` becomes `tsm validate`, the serves `list`, `create`, `remove`.
