---
type: item
id: anfs-c3tc
title: "Agent credentials by proxy: VMs get placeholders, the host injects the real values"
kind: plan
state: draft
unit_id: 9s74kxc69o
created_at: "2026-12-16T15:51:57+08:00"
generated: {by: claude-code, at: "2026-12-16T15:51:56+08:00"}
blocked_by_ids: [anfs-i7wc]
tags: [fleet, security]
name: crocus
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
- What each harness in stack allows: Claude Code (`ANTHROPIC_BASE_URL`, `apiKeyHelper`; a
  subscription login, not an API key, is the hard case), OpenCode, Pi, Antigravity, Hermes; git
  over https vs ssh (an ssh agent forwarded is the simpler half), gh.
- Where it lives in anfs: pmm (per machine, on the host side of user-mode networking), pcm's edge
  (Caddy) or a small daemon; secrets from fnox/1Password on the host, never written to the guest.
- The threat it answers (an agent in the VM reading or leaking a key) and what it does not
  (an agent misusing an allowed API through the proxy).
- Reuse devvm itself (MIT, over Lima) or its design only.

Then a recommendation and the person's decisions; then a pilot on one organization VM.
Related: anfs-j9p7 (the VMs), anfs-xvox, records/9s74kxc69o-secrets.md.

## Plan

### Step 1: the evaluation (2026-12-16)

Findings with sources: [anfs-c3tc-agent-credentials-by-proxy-vms-get.research.md](anfs-c3tc-agent-credentials-by-proxy-vms-get.research.md).
In short:

- **devvm's mechanism**: a per-VM proxy on the host (loopback, a per-VM password in
  `Proxy-Authorization`); the guest gets `HTTPS_PROXY` in `/etc/environment` and is confined
  (Linux: QEMU `restrict=on` plus one `guestfwd` to the proxy; macOS: a Seatbelt profile on
  Lima's hostagent), so nothing bypasses it. A per-VM CA in the guest's trust store
  (`NODE_EXTRA_CA_CERTS`, `SSL_CERT_FILE`) lets it intercept only hosts with a bound secret,
  where it swaps a per-VM placeholder in one header (Bearer, `token`, Basic password) for the
  value. No client base URLs. Limits: code in the VM can still *use* every bound secret on its
  hosts; Claude's login capture follows undocumented requests; SNI-only checks elsewhere.
- **Claude Code's subscription can be proxied**: Claude Code sends the OAuth access token as
  `Authorization: Bearer` to `api.anthropic.com`, so the proxy swaps a placeholder. Simplest: a
  `claude setup-token` (1 year, inference only) held on the host, the VM's
  `CLAUDE_CODE_OAUTH_TOKEN` a placeholder. devvm's full-login way (placeholder
  `.credentials.json`, host-side refresh) works too, but follows undocumented endpoints and needs
  a login separate from the host's. Anthropic's terms allow the subscription in Claude Code only:
  pi and OpenCode use API keys.
- **pmm fits it better than Lima does**: pmm runs its own qemu with `-netdev user` on macOS and
  Linux alike, so `restrict=on` plus `guestfwd` is one code path for both. pcm's edge does not
  fit: its proxy is Traefik (not Caddy), for inbound routing.

### Recommendation

**Adopt devvm's design, not devvm.** Running devvm would mean a second VM manager beside pmm,
with Lima, Ubuntu, and none of pmm's images, snapshots or sources, and its own secret store
instead of fnox. Instead:
- pmm owns a per-machine host proxy, started and stopped with the machine.
- The guest is confined (`restrict=on`, `guestfwd`), gets a per-machine CA and placeholders, and
  is on an allowlist by default.
- The values come from fnox on the host, with a per-organization prefix (`LGAT__GH_TOKEN`).
- Credentials: Claude Code with a setup token; pi and OpenCode with per-organization API keys;
  GitHub over https with a per-organization fine-grained PAT, for both gh and git. No ssh agent
  forward at first.
- The pilot's engine is mitmproxy with a small addon. The lasting engine is a fork of devvm's
  `internal/proxy` (stdlib Go, MIT), unless the pilot shows mitmproxy is enough.

### Pilot (after anfs-j9p7 lands and is tested; the person wants the VMs first)

On Sapphire, a throwaway `lgat-pilot` from `solana-dev` (19 s to boot), not `lgat-solana`.
Core runs on a branch:
1. pmm: a machine setting (`egress: proxy`, name to be settled in design) adds `restrict=on`, a
   `guestfwd` to the proxy, and one `guestfwd` per declared host service (surfpool 8899/8900).
   It starts and stops the proxy with qemu, and validate refuses it with `networks:`.
2. The guest step writes `/etc/environment` (proxy URL with the machine's password, `NO_PROXY`,
   `NODE_EXTRA_CA_CERTS`, `SSL_CERT_FILE`, `REQUESTS_CA_BUNDLE`), installs the machine's CA, and
   sets the placeholders `CLAUDE_CODE_OAUTH_TOKEN`, `GH_TOKEN` and `ANTHROPIC_API_KEY` (pi).
3. The proxy is mitmproxy, one per machine, with its own confdir. It runs an allowlist: Anthropic
   and GitHub hosts, Debian, crates and npm registries, and Agave/Anchor downloads. It has
   bindings for the Claude Code setup token (Bearer, `api.anthropic.com`), the Anthropic API key
   (`x-api-key`) and the GitHub PAT (`token`/Basic on github.com and api.github.com). Values come
   from `fnox get` on the host.
4. Checks, each a command with its expected result:
   - `env` and `grep -r` in the guest find only placeholders.
   - `claude -p ok`, `pi`, `gh api user`, and a `git push` of a scratch branch over https all
     work.
   - `curl https://example.com` gets a 403, and `curl --noproxy '*' https://1.1.1.1` fails.
   - A placeholder sent to an unbound host arrives unchanged.
   - `anchor build` and surfpool on the host still work.
5. LGAT's agents work there for a few days. Then read the blocked-host log, tune the allowlist,
   and measure the latency.
6. Then design (pmm's setting, the secret catalog, the engine) as a plan of its own.

Question:
1. Claude Code in organization VMs: use a setup token (1 year, no claude.ai connectors or Remote
   Control) held in 1Password, or devvm's full subscription login with host-side refresh?
   *Recommended: the setup token.*
2. Whose model account does an organization VM use? *Recommended: your setup token while only
   your agents run there. Once anyone else uses the VM, that organization's own Console workspace
   key with a spend cap, never your subscription. pi and OpenCode always use API keys (Anthropic's
   terms).*
3. GitHub from a VM: https with a fine-grained PAT per organization that the proxy injects, or a
   forwarded ssh agent? *Recommended: https plus PAT, scoped to the organization's repos. No
   agent forward until ssh remotes are needed, and then a relay that allows list and sign only.*
4. Network default for organization VMs: an allowlist, or open internet with the proxy for
   secrets only? *Recommended: an allowlist, with host services (surfpool) declared per machine.*
5. Pilot engine: mitmproxy plus an addon, then a fork of devvm's Go proxy for the lasting
   version? *Recommended: yes.*
6. Mainnet keys: the proxy can't protect a signing key. Confirm the rule that mainnet signing
   happens on the host only, and make that an item of its own. *Recommended: yes.*


**Decided:** (the person, 2026-12-16) written up and **deferred**: the evaluation stands (the
research attachment, the recommendation, the pilot plan, the six questions with recommendations);
picked up after anfs-j9p7's VMs land and are tested. The questions are asked then.

## Log

### 2026-12-17

No longer deferred: it now waits on [anfs-i7wc](anfs-i7wc-the-sandbox-is-the-boundary-boxed.md).
The person decided that a dispatched run's boundary is a box anfs controls, the same for every
harness, and that agents should use the subscription rather than API keys. That makes this proxy
the box's only way out: it holds the setup token and API keys on the host, and boxes get per-run
placeholders. anfs-i7wc's recommendation narrows the first engine to a base-URL reverse proxy
inside anfsd for the model APIs, with no CA; this item's mitmproxy/CA design is the fallback.
The organization VMs (this item's pilot) reuse that proxy in its slice 5. Questions 1, 2 and 5 here
are asked again in anfs-i7wc's terms.
