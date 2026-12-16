---
type: item
id: anfs-c3tc
title: "Agent credentials by proxy: VMs get placeholders, the host injects the real values"
kind: plan
state: draft
unit: secrets
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T15:51:56+08:00"}
---

# Agent credentials by proxy: VMs get placeholders, the host injects the real values

## Spec

The person, 2026-12-16: with organization VMs running agents (anfs-j9p7), devvm's credential
proxy is wanted in this batch. Until now only noted (anfs-xvox step 3: "credentials carried, not
copied"; devnet/test keys may live in a guest, **mainnet keys never enter one**).

devvm's model (devvm.dev docs, 2026-12-16): agent logins and secrets live on the host; the VM
gets placeholders; a per-VM proxy injects the real values into requests to allowed hosts only
(api.anthropic.com, github.com); agent settings copied in with secrets redacted; network
allowlist by default.

**Step 1, an evaluation before any design** (the research):
- How devvm does it exactly: where the proxy runs, how the guest is pointed at it (env, CA
  certificate for TLS interception, or the clients' own base-URL settings), what a placeholder is.
- What each agent harness in stack allows: Claude Code (`ANTHROPIC_BASE_URL`, `apiKeyHelper`; a
  subscription login, not an API key, is the hard case), OpenCode, Pi, Antigravity, Hermes; git
  over https vs ssh (an ssh agent forwarded is the simpler half), gh.
- Where it lives in anfs: pmm (per machine, on the host side of user-mode networking), pcm's edge
  (Caddy) or a small daemon; secrets from fnox/1Password on the host, never written to the guest.
- The threat it answers (an agent in the VM reading or leaking a key) and what it does not
  (an agent misusing an allowed API through the proxy).
- Reuse devvm itself (MIT, over Lima) or its design only.

Then a recommendation and the person's decisions; then a pilot on one organization VM.
Related: anfs-j9p7 (the VMs), anfs-xvox, units/secrets.md.
