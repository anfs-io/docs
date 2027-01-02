---
type: item
id: anfs-3u87v
title: "ui auth (Tailscale identity, passkeys later) and a browser CLI for agents (chrome-devtools-axi)"
kind: idea
state: draft
unit_id: 8mw2aomzbf
needs: person
tags: [security, opening-night]
name: guppy
created_at: "2026-12-19T06:29:25+08:00"
generated: {by: claude-code, at: "2026-12-19T06:28:22+08:00"}
---

# ui auth (Tailscale identity, passkeys later) and a browser CLI for agents (chrome-devtools-axi)

**Needs the person:** answer the numbered recommendations below (take, change or drop each).

Two research questions from the person (2026-12-19). No code changed.

## 1. Auth for the anfs UI

**Today.** No login (core/containers/ui/app.rb). The ui answers only its own host names, is
published on `127.0.0.1` (`ANFS_UI_BIND`), and is reached on localhost or through `tailscale serve`
(https://<mac>.<tailnet>.ts.net), which proxies to that same loopback port. In the container
every request comes from podman's forwarder, so `opts[:local_only]` (bind on loopback) lets
*every* viewer act, tailnet viewers included. Who can reach the page is decided by the tailnet
policy alone. `sessions` uses a per-process random secret: sessions die on restart (fine for
CSRF, not for a login). records/026wmf03oc-roda-apps.md (Auth) already names Rodauth for local accounts
and OIDC to authentik for SSO. anfs-7gf9c says "the tailnet identity is then the auth".

**Options.**

| Option | What it gives | Cost | Fit |
|---|---|---|---|
| Tailscale identity headers | serve adds `Tailscale-User-Login`, `-Name`, `-Profile-Pic` for a user's device, and strips client-sent copies ([kb/1312](https://tailscale.com/kb/1312/serve)). None for tagged devices or Funnel. `--accept-app-caps` (v1.92+) adds `Tailscale-App-Capabilities`: grants from the tailnet policy | S: ~40 lines, no gems, no DB | Matches the reach (tailnet only) and anfs-7gf9c |
| Rodauth + passkeys | its own accounts. `webauthn` (2FA), `webauthn_login` (passwordless), `webauthn_autofill` (conditional UI, usernameless) | M: 1-2 days plus specs | Needed only once the ui is reached some way other than serve |
| OIDC to authentik | SSO, MFA in the IdP | M-L: rodauth-omniauth/omniauth_openid_connect, a client, and authentik running | anfs-g0fl puts authentik on the tenant console, a separate instance. A control panel that depends on a container it manages is a bootstrap loop |
| Reverse proxy (traefik forward-auth, oauth2-proxy) | auth outside the app | M: another moving part | serve already is the proxy. No gain |

**The header path, concretely.** A `viewer` in app.rb: `Tailscale-User-Login` when present, else
`:local` (no header means it came straight to 127.0.0.1, not through serve). The allowlist is a
new `ANFS_UI_OPERATORS` (logins, comma-separated). Everyone else gets 403, or view-only if you
prefer. Actions go to `:local` plus the allowlisted logins, and `ANFS_UI_REMOTE_ACTIONS` is
retired or kept as an override. The layout shows "signed in as". Specs use rack-test headers.
Trust the header **only when `ANFS_UI_BIND` is loopback**: published on the LAN, anyone could send
it. A local process can always forge it on 127.0.0.1, but a local process already holds more
than the ui gives (same trust as today). Defence in depth: a tailnet grant limiting who reaches
the Mac's 443 (tsm's policy).

**Passkeys (WebAuthn): practical, and moderately hard.**
- Gems: `rodauth` 2.52 (needs `roda`, `sequel`), `sequel`, `sqlite3` 2.10 (precompiled for
  aarch64/x86_64-linux-gnu, so no compiler), `webauthn` 3.5 (`cose`, `bindata`, the attestation
  gems, `openssl`) and `cbor` 0.6, **a C extension with no precompiled gem: it needs a compiler.**
  The ui's Containerfile `dev` stage already installs `build-essential` and `release` builds
  `FROM dev`, so nothing new is needed. Keep that in mind if the image is ever slimmed into a
  multi-stage build without it.
- Storage: Sequel + SQLite is fine (one operator, a few rows). Tables: `accounts`,
  `account_webauthn_user_ids`, `account_webauthn_keys`, plus `account_remember_keys` if
  `remember` is used. `/app` is mounted read-only, so the DB goes in a writable state mount
  (e.g. `~/.local/state/anfs/ui/auth.db`, under `x-pcm.allow_mounts`). Migrations run at start.
  The session secret must become persistent (a file in that state dir, mounted like the bus
  reader's password), or every restart logs you out.
- RP ID / origin: a passkey is bound to its RP ID. `localhost` is a valid RP ID and a secure
  context, so it works over plain http. `ts.net` is on the Public Suffix List, so the widest
  RP ID available is `<tailnet>.ts.net` (every machine on the tailnet) or the machine's full
  name. **A passkey made on localhost does not work on the ts.net origin, and the other way
  round.** Either register one per origin (rodauth's `webauthn_rp_id` / `webauthn_origin` can be
  per-request) or treat localhost as `:local` (as above) and require passkeys only through serve.
  serve terminates TLS, so the app sees `http`. Set `webauthn_origin` explicitly (from
  `opts[:tailnet]`, which already knows the serve URL) rather than trusting
  `X-Forwarded-Proto`, which serve's docs don't promise. iCloud Keychain syncs a passkey between
  the Mac and the phone for the same RP ID.
- Views: Rodauth renders through Roda's `render` plugin (tilt, ERB templates). Override
  `login_view` and the webauthn views to return Phlex output. Its webauthn JS is served from
  its own routes (`script-src 'self'`, which the CSP allows). It uses `route_csrf`, already on.
- Bootstrap: no `create_account` route. A `bin/` task creates the one account, and the first
  passkey is registered from localhost (or from a one-time setup link).

**Recommendation: Tailscale identity headers now. Rodauth passkeys when the ui leaves the
serve-only shape** (bound off loopback, a release image on a server, an operator not on the
tailnet). Costs: headers ~half a day, no dependencies. Passkeys 1-2 days, 8 gems (one compiled),
a SQLite file, a persistent secret, Phlex views for the rodauth pages. authentik stays with the
tenant console (anfs-g0fl).

## 2. firstmate and a browser CLI for agents

**What firstmate is.** [kunchenguid/firstmate](https://github.com/kunchenguid/firstmate) (MIT,
~9.7k stars) is an "agent distro", an orchestrator: one first-mate agent dispatches crewmates into
worktrees on herdr. We already package it: stack/packages/firstmate (unit firstmate-foundation,
complete; records/op6dkcqdek-orchestrators-eval.md). It is not installed on this Mac.

**The wrapper: confirmed, with a correction.** firstmate does not contain it. It depends on its
author's separate [chrome-devtools-axi](https://github.com/kunchenguid/chrome-devtools-axi) (MIT,
npm, node >= 20), and our firstmate package already declares it
(`home/.config/mise/conf.d/firstmate.toml`: `npm:chrome-devtools-axi` 0.1.39; latest 0.1.46). It
is a CLI over Google's [chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp),
built to the author's [AXI](https://github.com/kunchenguid/axi) principles for agent-ergonomic
CLIs. How it saves tokens:
- An accessibility-tree **text snapshot** with refs (`uid=g1:1 link "More information"`), not a
  screenshot. Refs carry a generation, so a stale one fails with `STALE_REF` rather than
  clicking the wrong thing.
- Combined steps (`open` navigates and returns the snapshot), truncation at ~16k chars
  (`--full` lifts it), TOON instead of JSON (~40% smaller), and next-step hints, all of which
  mean fewer turns.
- No tool schemas in the context (it is a CLI, not an MCP server). A detached bridge
  (localhost:9224) keeps one browser across commands. Headless by default
  (`CHROME_DEVTOOLS_AXI_HEADED` to show it), named sessions, `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH`.
- Also `screenshot <path>` (to a file, read only when needed), `console`, `network`, `lighthouse`,
  `perf-*`, `eval`.
- Benchmark (the author's own, Sonnet 4.6, 14 tasks x 5): axi $0.074/task, 4.5 turns, 100%.
  Vercel agent-browser $0.088, 4.8 turns, 99%. Raw chrome-devtools-mcp $0.101, 6.2 turns, 99%
  (57% fewer input tokens than raw MCP). Playwright MCP and playwright-cli were not tested. No
  independent replication.
- Caveat: unless `CHROME_DEVTOOLS_AXI_MCP_PATH` is set, it runs `npx -y chrome-devtools-mcp@latest`
  at run time, an unpinned download.

**What our agents do now** (anfs-oyg9s, anfs-kygen, anfs-xhlj): they write a Playwright script
per check and run it from an npx cache that happens to be on the machine (Playwright 1.60,
declared nowhere). Each run launches headless Google Chrome, and the output is whatever the
script prints, or screenshots, which cost image tokens. It works, but it is undeclared, costs
more turns to write, and can't be reproduced on another machine.

**Alternatives.** [Vercel agent-browser](https://github.com/vercel-labs/agent-browser) (Apache-2.0,
~56k stars, the same ref-snapshot model, close behind in the benchmark).
[Microsoft playwright-cli](https://github.com/microsoft/playwright-cli) (Apache-2.0, the CLI
counterpart to [Playwright MCP](https://github.com/microsoft/playwright-mcp), and the one to pick
if Playwright parity matters, e.g. anfs-1fws's `toHaveScreenshot` baselines). Playwright MCP
itself puts tool schemas and full snapshots in the context, which costs the most of the three.

**Recommendation: adopt chrome-devtools-axi as its own package**, so it does not ride inside
firstmate.

## Recommendations

1. ui auth: Tailscale identity headers (`Tailscale-User-Login`), with an `ANFS_UI_OPERATORS`
   allowlist, trusted only when `ANFS_UI_BIND` is loopback. No header means `:local`. Actions
   go to `:local` plus the allowlist, retiring `ANFS_UI_REMOTE_ACTIONS`. A task, S (~half a day).
2. Add a tailnet grant restricting who reaches the Mac's serve port, as defence in depth under
   recommendation 1 (stack/tailscale's policy). Later, optionally `--accept-app-caps` so the
   grant itself carries "operator".
3. Passkeys: defer. When the ui leaves the serve-only shape, use Rodauth `webauthn_login` +
   `webauthn_autofill`, Sequel + SQLite in a state mount, a persistent session secret, the RP ID
   being the machine's ts.net name, localhost as `:local`, and `webauthn_origin` set from the
   serve URL. M (1-2 days). `cbor` compiles, which the image's `build-essential` covers.
4. OIDC to authentik and a reverse proxy: not for the operator ui. authentik stays with the
   tenant console (anfs-g0fl). Record that line in records/026wmf03oc-roda-apps.md (Auth) with
   recommendation 1.
5. Browser: a `chrome-devtools-axi` package (mise `npm:`, pinned 0.1.46), with
   `npm:chrome-devtools-mcp` pinned beside it (axi takes the one on `PATH`; no `@latest` at run
   time). Depends on node. The browser is a pinned Chrome for Testing, never the system Google
   Chrome (amended 2026-12-23, anfs-pi1lb, anfs-g00vb: each killed headless launch of Google
   Chrome leaves a ~2 GB `code_sign_clone` on macOS; Chrome for Testing makes none): fetched by
   `@puppeteer/browsers` at a pinned version, named by `CHROME_DEVTOOLS_AXI_EXECUTABLE_PATH`, and
   `CHROME_DEVTOOLS_AXI_IDLE_TIMEOUT_MS` set so an abandoned bridge quits with its browser.
   anfs/firstmate does this today (its README, "chrome-devtools-axi's browser"); the package takes
   it over. Never run `setup hooks`. firstmate's package then depends on it and drops its own
   lines.
6. A short skill or standard line: agents check a page with chrome-devtools-axi, text first (the
   accessibility snapshot and the console; open/snapshot/click), on Chrome for Testing, and take a
   screenshot to a file only when the look matters. It replaces ad-hoc Playwright scripts from the
   npx cache. Playwright stays for scripted flows and pixel baselines only, on its own headless
   shell, never `channel: "chrome"` (amended 2026-12-23, anfs-pi1lb).
7. Trial before committing: rerun one past ui check (anfs-kygen's) with axi and with
   agent-browser, and keep whichever uses fewer turns and tokens. Keep Playwright (declared, as
   a package, without `channel: "chrome"`) only for scripted flows and pixel baselines if
   anfs-1fws adopts them.
