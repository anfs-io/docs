---
type: item
id: anfs-umsto
title: "Harness sign-in: detect an expiring Claude Code login, sign in from the ui without a terminal"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [security]
name: cliff
created_at: "2026-12-20T08:32:23+08:00"
generated: {by: claude-code, at: "2026-12-20T08:32:17+08:00"}
refs: [anfs-zpilh, anfs-zzmqe, anfs-hgiui]
---

# Harness sign-in: detect an expiring Claude Code login, sign in from the ui without a terminal

The person (2026-12-20): when a host's Claude Code subscription login expires, the person (or a
co-creator) should not need to know how to log a harness in. Detect it, prompt in the ui, and do
the copy and paste for them: insulate them from the tool. Starts after anfs-hgiui (or beside its
phase 2b).

**Paused by the person (2026-12-20): do not start.** Plan steps 1, 2 and 6 below put the
Claude-specific probe in core (anfsd's harness layer). Core knows no specific agent: agents
(harnesses) are stack's. To redo before it starts: core defines only the contract (the
`harness.login.expiring|expired|signed-in` events, the ui's banner and its sign-in flow, a
generic "sign in" action through anfs rpc's detach); each harness's probe and login (`claude auth
status`, `claude auth login`) is an adapter a stack package provides and core discovers, the way
the ui finds a package's plugin. See the layering item filed the same day.

Facts (Claude Code docs, 2026-12-20: cli-reference, authentication, headless, errors, hooks):
`claude auth status` (JSON; exit 0 logged in, 1 not; `authMethod`, `loginExpiresAt` from
v2.1.318, `configDirectory`); whether an expired stored login still exits 0 is not documented, so
check the date too. `claude auth login` reads the pasted code from stdin; the documented remote
flow is a printed URL, sign in on any browser, paste the code back. No device-code flow is
documented. `claude setup-token`: a one-year token for `CLAUDE_CODE_OAUTH_TOKEN`, but it cannot
start Remote Control sessions. The `StopFailure` hook's `authentication_failed` matcher fires when
a turn fails on sign-in. Credentials: the macOS login Keychain, else (a locked Keychain over SSH)
`~/.claude/.credentials.json`.

Plan:
1. **Detect, per host, in core**: anfsd's harness layer (`internal/harness`, one adapter per
   harness) probes `claude auth status` on a schedule and publishes `harness.login.expiring`
   (before `loginExpiresAt`) and `harness.login.expired` (exit 1 or past the date), with the
   host, the harness, the store in use (Keychain or file); never a credential.
2. **In a running session**: a `StopFailure` hook on `authentication_failed` publishes the same
   `expired` event at once.
3. **The ui**: a banner on every page, "Claude Code on <host> needs signing in" (or "ends in N
   days"), with a Sign in button; the notifier may show it once a space's `rules:` turn it on
   (off by default, anfs-hgiui decision 8).
4. **Sign in for them**: the button starts `claude auth login` on that host in a herdr terminal
   (`hc`), as a detached run (anfs rpc's detach, anfs-zpilh); the ui reads the sign-in URL from
   the terminal and shows it as a button; the person signs in on any device and pastes the code
   into a field; the ui sends it to the terminal (`hc send`), never to disk or a log; the probe
   runs again, the banner clears, an event records the sign-in.
5. **Fallback for headless hosts**: `claude setup-token`'s token, kept by the secrets layer
   (OpenBao/fnox), never pasted around; said to lack Remote Control.
6. **Other harnesses** (opencode, pi): the same events and button, an adapter each, later.

Security: the code field and the Sign in button only for a viewer who may act; today the ui
trusts anyone on the tailnet (anfs-zzmqe's gap 2), so this ships with the operator check. The
code is short-lived and single-use, held only in memory between the field and `hc send`.

Questions (the person):
1. Claude Code first, the other harnesses as later adapters?
2. Warn how long before `loginExpiresAt` (3 days proposed)?
