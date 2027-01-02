---
type: document
kind: research
created_at: "2026-12-16T16:03:18+08:00"
---

# anfs-c3tc research: agent credentials by proxy (2026-12-16)

The evaluation behind [anfs-c3tc](anfs-c3tc-agent-credentials-by-proxy-vms-get.md), step 1. Research
and reading only: nothing installed, no account made. Sources:

- **devvm**: its source, `github.com/devvmhq/devvm` at 9315624 (2026-12-12, VERSION 0.2.1, MIT,
  Go), cloned read-only into a scratch directory; its docs are in the repo
  (`docs/content/docs/...`, the same text as devvm.dev). Paths below are relative to the repo.
- **Harnesses**: Claude Code's docs (code.claude.com `authentication`, `network-config`, read
  2026-12-16); pi 0.80.3's own `docs/` (installed on mbp2 by mise); opencode.ai `docs/network`;
  hermesagent.com `docs/user-guide/configuration`; stack's package.yml files.
- **anfs**: core's AGENTS.md (pmm, pcm), `packages/pmm/.../qemu.sh`, `topics.sh`,
  `packages/pcm/.../ingress.sh`, records/9s74kxc69o-secrets.md, adr/op-001, anfs-j9p7, anfs-xvox.

**[unverified]** marks what no primary source confirmed this session.

## 1. How devvm does it

### Where the proxy runs

- **One proxy per VM, on the host**, as two processes (`internal/proxy/README.md`): a broker,
  `devvm _proxy` (secret lookups, OAuth token exchange, the ssh-agent relay; it holds the only
  copy of values), and a sandboxed child, `devvm _proxy-child` (Landlock+seccomp on Linux), which
  parses all VM traffic and asks the broker over a socketpair for each value. Go standard library
  only, ~11k lines without tests (`internal/proxy/*.go`, of which ~900 are a Nix cache).
- It listens on a **loopback port**; every request must carry the VM's random password in
  `Proxy-Authorization` (user `devvm`), since any host process can reach the port. It exits with
  the VM's Lima hostagent.

### How the guest is pointed at it: proxy env + confinement + a per-VM CA

1. **Env, not base URLs.** Lima's `env:` writes `/etc/environment` at every boot:
   `HTTPS_PROXY`/`HTTP_PROXY` (with the password), `NO_PROXY` naming only the VM
   (`docs/content/docs/internals/lima.md` "Guest environment"). Daemons that ignore env (apt,
   sudo, Docker, Nix) get systemd drop-ins; ssh gets a `ProxyCommand` (CONNECT through the proxy).
   No agent is given a custom base URL: the clients keep talking to `api.anthropic.com`.
2. **Confinement so nothing bypasses it.** Linux host: a QEMU wrapper adds **`restrict=on`** to
   Lima's `-netdev user` plus one **`guestfwd`** (192.168.5.4:3128 → the proxy, one process per
   connection, max 256); it refuses to start QEMU if the netdev isn't the expected shape. macOS
   host (vz): the hostagent runs under a **Seatbelt** profile that can connect only to the ssh
   port, the proxy, Lima's sockets and the agent relay. Guest DNS is `127.0.0.1` with nothing
   there, so direct lookups fail fast; names resolve in the proxy. An optional "transparent
   mode" (dnsmasq+nftables+socat inside the guest) catches tools that ignore proxy env
   (`internals/network.md` "Tools that skip the proxy"). A launch self-check verifies a direct
   connection fails.
3. **TLS interception only where a secret is bound.** A per-VM CA (ECDSA P-256, 30 days, the
   next one pre-installed a week early) goes into the guest trust store
   (`/usr/local/share/ca-certificates/devvm-proxy.crt`, `update-ca-certificates`) and
   `/etc/ssl/devvm.pem`; the guest env sets `NODE_EXTRA_CA_CERTS=/etc/ssl/devvm.pem`,
   `SSL_CERT_FILE`, `REQUESTS_CA_BUNDLE`, `PIP_CERT`, `UV_SYSTEM_CERTS=1`. Hosts with a bound
   secret (and agents' OAuth token endpoints) on :443 are intercepted; everything else is a
   blind CONNECT tunnel, with SNI required to match the CONNECT host. Keys never enter the VM.

### What a placeholder is

- A string per secret per VM, ending in the VM's own random salt (not the password), e.g.
  `devvm-proxy-managed-<name>-<salt>`, or in a token's own shape for Claude
  (`sk-ant-oat01-…` + salt, `internal/agentlogin/claude.go`). The VM gets it in env
  (`GH_TOKEN`, `CLAUDE_CODE_OAUTH_TOKEN`, `OPENROUTER_API_KEY` …) or in the agent's own files
  (`~/.claude/.credentials.json`, opencode/pi `auth.json`), with settings copied in redacted.
- **Bindings** (`run/secrets.json`, mode 600, no values): name, kind (`secret` | `login`),
  hosts, header, placeholder, optional path prefix and methods. The proxy swaps the placeholder
  only when the header value is exactly the placeholder, or `Bearer|Token <ph>`, or `Basic`
  whose password is the placeholder (git's `x-access-token:<ph>`); never in a username, body,
  or a doubled placeholder (places servers echo). A request with a bound placeholder to another
  host gets `421`; other hosts just see the placeholder.
- Values are looked up on demand (Keychain or devvm's secrets folder, or the agent's login file),
  cached 5 min (30 s for logins), never logged, never in argv.

### Agents' logins, Claude Code's subscription included

- **Claude Code OAuth (subscription)**: the real login lives in devvm's store
  (`~/.local/share/devvm/logins/claude/.claude/.credentials.json`). The VM's copy holds a
  placeholder access token, **refresh token `managed`, `expiresAt` 2099**, so Claude Code in the
  VM never refreshes; the proxy injects `Authorization: Bearer <real>` on `api.anthropic.com`
  and `mcp-proxy.anthropic.com` (claude.ai connectors) and **refreshes on the host** when due,
  under a lock (`using/coding-agents.md`, `internal/agentlogin/claude.go`).
- **Login capture**: `devvm agent login claude` runs `claude auth login --claudeai` *inside* the
  VM; the proxy intercepts `POST platform.claude.com/v1/oauth/token` (and the older
  `console.anthropic.com`), sends it itself, saves the tokens on the host, and returns the VM a
  reply with placeholders and no refresh token. It refuses any other reply on that host that
  names `access_token`/`refresh_token`/`id_token`. It keeps no login with the
  `org:create_api_key` scope (Console logins), so no API key is minted into a VM. devvm notes
  this follows **undocumented** requests from Claude Code 2.1's bundle and can break on a release.
- **Or a setup token**: `claude setup-token` (1 year, `user:inference`) saved as a secret; every
  VM gets `CLAUDE_CODE_OAUTH_TOKEN=<placeholder>`. No refresh, no capture.
- Same capture model for Codex/opencode's ChatGPT login (`auth.openai.com/oauth/token`); API
  keys of opencode and pi bound per provider host and header (`internal/agents/agents.go`:
  anthropic `x-api-key` on `api.anthropic.com`, openai `Authorization`, OpenRouter below
  `/api/` only, …).

### git, gh, ssh

- `GH_TOKEN` is a placeholder; `gh` sends `Authorization: token <ph>`, git over https sends
  `Basic x-access-token:<ph>`; both swapped on GitHub's hosts. The proxy **refuses** GitHub API
  calls that would mint a credential with the token (deploy/user keys, runners, webhooks).
  Users can deny pushes (`github.com --path '/*/*/git-receive-pack'`) or API writes by method.
- **ssh agent**: off, your agent, or devvm's own agent (only keys you add, 12 h). Either way the
  VM gets a **relay socket** from the broker that passes only *list*, *sign* and
  `session-bind@openssh.com`, so the VM can't remove/lock/add keys; it can still sign while
  connected.

### Network tiers

`open` (unconfined), `internet` (everything but internal addresses), `allowlist` (default:
built-in hosts, secrets' hosts, yours; rules by host, port, method and path), `none`. Internal
addresses (loopback, RFC1918, link-local, CGNAT, the host's own) are refused unless named. A
malformed deny fails closed.

### devvm's own stated limits (`internals/network.md` "Known gaps", `internals/security.md`)

- Code in the VM **can still use** every secret bound to it, on its hosts: the proxy stops
  reading/leaking, not misuse. With Claude's subscription login, devvm doesn't restrict paths
  on `api.anthropic.com`, and connectors (`mcp-proxy.anthropic.com`) come along.
- Any VM with an agent can replace the store's login (log every VM into an account of its
  choosing).
- SNI-only checks on tunnelled hosts: a CDN routing by `Host` can reach other sites it fronts.
- Keys in free text it doesn't recognise, and logins it can't bind, stay in the VM's copies;
  mounted agent folders are shared as-is.
- `open` tier: no protection. A VM not opened within its next CA's lifetime breaks on bound
  hosts. Escapes through Lima/QEMU/vz bugs are out of scope.

## 2. What each harness allows

| Harness | Proxy env + CA | Base URL | Key from | Subscription/OAuth | In an org VM |
|---|---|---|---|---|---|
| **Claude Code** | `HTTPS_PROXY` (no SOCKS), `NODE_EXTRA_CA_CERTS`, OS store by default (`CLAUDE_CODE_CERT_STORE`) | `ANTHROPIC_BASE_URL` (a gateway) | `ANTHROPIC_API_KEY` (`x-api-key`), `ANTHROPIC_AUTH_TOKEN` (Bearer), `apiKeyHelper` (script prints a key; re-run on 401/TTL), `CLAUDE_CODE_OAUTH_TOKEN` | Linux: `~/.claude/.credentials.json` 0600 (`claudeAiOauth{accessToken, refreshToken, expiresAt}`); macOS Keychain. Refreshes itself at `platform.claude.com/v1/oauth/token`. Setup token: 1 year, inference only, no connectors/Remote Control | yes (stack/claude, mise) |
| **OpenCode** | `HTTPS_PROXY`, `NODE_EXTRA_CA_CERTS` (Bun); the background service needs `opencode service set env` | per provider `baseURL` | env (`{env:VAR}`), `auth.json` | ChatGPT/Codex OAuth; Anthropic OAuth not permitted (below) | yes |
| **Pi** | `httpProxy` setting (applied as `HTTP(S)_PROXY`); Node | per provider `baseUrl` in `models.json` / extension | env, `auth.json`, `apiKey: "!command"` | not for Anthropic (below) | yes |
| **Hermes** | **[unverified]** (Python: httpx/requests honour `HTTPS_PROXY`, `SSL_CERT_FILE`/`REQUESTS_CA_BUNDLE`) | `base_url` (OpenAI-compatible) | `~/.hermes/.env` | Nous Portal OAuth in `~/.hermes/auth.json` | stack ships it macOS-only (brew) |
| **Antigravity** | **[unverified]** | none documented | Google account login | Google OAuth only | stack ships it macOS-only (cask): host-side, out of scope |
| **gh** | Go: `HTTPS_PROXY`, `SSL_CERT_FILE`/system store | n/a | `GH_TOKEN` (stack/git already wraps it via fnox) | `gh auth login` writes `hosts.yml` (avoid) | yes |
| **git https** | `https_proxy`/`http.proxy`, system CA bundle | n/a | credential helper (e.g. `gh auth git-credential`) → `Basic x-access-token:<tok>` | | yes |
| **git ssh** | ProxyCommand through a CONNECT proxy | n/a | ssh agent | | yes |

**The Claude Code subscription answer.** A subscription login *can* be proxied: Claude Code
sends its OAuth access token as `Authorization: Bearer` to `api.anthropic.com` itself, so a proxy
that intercepts that host only swaps a placeholder; nothing needs `ANTHROPIC_BASE_URL`. Two
ways:
1. **Setup token** (`claude setup-token`, 1 year, `user:inference`): VM gets
   `CLAUDE_CODE_OAUTH_TOKEN=<placeholder>`, host holds the token (1Password via fnox). Documented,
   no refresh, nothing undocumented to follow. Loses claude.ai connectors and Remote Control.
2. **Full OAuth login** (devvm's default): placeholder `.credentials.json` with a never-expiring
   date; the host refreshes. Needs the token endpoint intercepted, which is undocumented and can
   change with any Claude Code release; and the VM's login must be a **separate login** from the
   host's own (refresh tokens rotate: two refreshers of one login log each other out).

`apiKeyHelper` doesn't help a subscription (it supplies API keys, and a helper that printed the
real key would put it in the VM). `ANTHROPIC_BASE_URL` pointed at a host-side gateway works for
**API keys** (the gateway adds `x-api-key`; the VM holds nothing) and is the no-CA alternative
for API-key harnesses.

**Policy, not mechanism**: Anthropic's Claude Code legal page (and its 2026-02 clarification,
reported by The Register 2026-02-20) limits subscription OAuth to Claude Code and Anthropic's own
apps; using it in another product or harness (OpenCode, Pi, the Agent SDK in a product) is not
permitted. So **pi and OpenCode in a VM use API keys**; only Claude Code uses the subscription.
The consumer terms also bar sharing an account: a VM other people use should not run on the
person's personal subscription.

## 3. Where it lives in anfs

- **pmm, per machine, host side.** pmm already runs its own qemu with
  `-netdev user,…,hostfwd=tcp:127.0.0.1:<port>-:22[,…]` (`lib/pmm/qemu.sh` `qemu_argv`) on
  **both** macOS (hvf) and Linux (kvm). So devvm's Linux confinement applies to pmm unchanged
  on both hosts: add `restrict=on` (the guest reaches neither the host nor the outside;
  explicit forwards still work) and a `guestfwd=tcp:10.0.2.100:3128-cmd:<connect to the
  proxy's loopback port>`. No Seatbelt path is needed, because slirp runs inside pmm's own
  qemu process. pmm starts the proxy with the machine and stops it with qemu's pid, as it keeps
  `state.yml` and the ssh_config entry today.
  - Today a guest reaches host services at `10.0.2.2` (LGAT's socat forwards to surfpool on
    8899/8900, anfs-j9p7's log). Under `restrict=on` that stops: a machine declares host
    services it needs, and pmm adds a `guestfwd` for each (or they go through the proxy).
  - Bridged/libvirt networks (Linux) bypass slirp: a confined machine has no `networks:`
    (validate refuses the pair), as devvm refuses a second NIC.
- **The guest side** is a provision step or cloud-init: `/etc/environment` (`HTTPS_PROXY` with
  the machine's password, `NO_PROXY`, the CA variables), the CA in the trust store, placeholders
  in env, `resolv.conf` at 127.0.0.1. It is regenerated at each `pmm up` (the CA rotates).
- **pcm's edge is the wrong direction.** pcm's ingress proxy is **Traefik**
  (`stack/containers/traefik`, `x-pcm.provides: proxy`), not Caddy, and it routes *inbound*
  hostnames to services; edges (`cloudflare-tunnel`, `local`) publish them. Egress interception
  per VM with per-VM CA and bindings shares nothing with it but the word "proxy".
- **Secrets**: the proxy's broker resolves values through **fnox on the host** (1Password via
  vsm's accounts), by name, cached briefly, never written to the guest or to a file pmm writes.
  The secrets unit's per-command prefix maps naturally: a machine's binding names a fnox
  variable (`LGAT__GH_TOKEN`, else `GH_TOKEN`), so an organization gets its own values with
  one more entry in `secrets.toml`, and the person's own never reach an org VM unless named.
- **Declaration** (design, step 2): in the organization's `machine.yml`, e.g.
  `egress: {tier: allowlist, allow: [...], secrets: [claude, github]}`, secret kinds from a
  catalog (host, header, shape: devvm's `agents.go` table is a good, MIT-licensed start).

## 4. The threat it answers, and what it doesn't

**Answers**: an agent (or a compromised npm/cargo package, or a prompt injection) in the VM
reading a credential and sending it anywhere: env, files, process memory, `.credentials.json`,
`~/.config/gh` hold placeholders; the allowlist blocks exfiltration hosts; a placeholder sent
elsewhere is worthless. Revocation and rotation are host-side only.

**Doesn't answer**:
- **Misuse through the proxy**: the agent can spend the subscription/API quota, push to any repo
  the GitHub token reaches, open issues/gists through allowed GitHub hosts, use claude.ai
  connectors (full OAuth login only). Narrowed by scope (a fine-grained PAT for the org's repos,
  an org Console workspace with a spend cap), by method/path rules, never removed.
- **Exfiltration of data** (not keys) through allowed hosts: code to GitHub, text to the model.
- **Signing keys**: a Solana keypair signs locally; there's no header to swap. The proxy model
  does nothing for **mainnet keys**: they stay out of the guest by rule, and signing happens on
  the host (hardware wallet / a host-side signer) — a design of its own.
- The proxy's own bugs, QEMU escapes, and anything the person puts in the project folder or a
  mounted source.

## 5. Reuse devvm, or its design

| Option | For | Against |
|---|---|---|
| **A. devvm itself** (MIT, over Lima) | Complete, tested, maintained; all of the above for free | A second VM manager beside pmm (Lima, Ubuntu images, one VM per folder), none of pmm's images, snapshots, sources or `<source>-<name>` machines; secrets in Keychain/its own folder, not fnox/1Password; one more upgrade stream |
| **B. Run `devvm _proxy -config` from pmm** | The hardened engine without Lima | A hidden internal command and config format with no stability promise; its lookups go to devvm's store, not fnox; devvm's login store shared across VMs |
| **C. Fork devvm's `internal/proxy`** (stdlib Go, MIT) into an anfs package, with a broker that asks fnox | Its header-swap rules, SNI checks, 421s, GitHub key-minting guard, agent relay | ~10k lines to own (less without the Nix cache and login capture); Go in a bash toolkit (mise builds it) |
| **D. mitmproxy + a small addon** (per machine `--set confdir`, allow list, header swap) | Days to a working pilot; mature TLS interception | Python dependency on the host; a general MITM with more surface than needed; no agent relay |
| **E. ssh-agent forward + short-lived keys per VM** | No CA, no interception | The key is in the VM. Anthropic has no short-lived API keys (per-org Console workspace + spend cap + revocation is the best bound); a subscription can't be scoped; a forwarded agent can remove/add keys and sign for any host while connected |
| **F. 1Password service account / Connect** (adr op-001's model) | Already used for remote hosts | The SA token in the VM reads the whole vault: worse than one key. Connect likewise hands real values to the client |
| **G. Egress allowlist only** | Necessary anyway | The key is readable and usable; exfiltration through allowed hosts remains |

**Recommendation**: **adopt devvm's design, not devvm** — a per-machine host proxy owned by pmm,
the guest confined with `restrict=on` + `guestfwd` (one code path for macOS and Linux), a
per-machine CA and placeholders, values from fnox, allowlist by default. Claude Code with a
**setup token** first (documented; full-OAuth capture only if connectors are wanted later);
pi/OpenCode with **per-org API keys**; GitHub over **https with a per-org fine-grained PAT**
injected by the proxy (gh and git alike); no agent forward at first, devvm's filtered relay
(list/sign only) later if ssh remotes are needed. Engine: **D for the pilot** (proves pmm's
side, which is most of the work and engine-agnostic), then **C** (devvm's code, MIT, credited)
for the lasting one, unless the pilot shows mitmproxy is enough.

## Sources

- devvm: https://github.com/devvmhq/devvm (9315624), https://devvm.dev/docs/internals/network/,
  https://devvm.dev/docs/internals/security/, https://devvm.dev/docs/using/coding-agents/
- Claude Code: https://code.claude.com/docs/en/authentication,
  https://code.claude.com/docs/en/network-config, https://code.claude.com/docs/en/legal-and-compliance
- https://www.theregister.com/2026/02/20/anthropic_clarifies_ban_third_party_claude_access (3P)
- OpenCode: https://opencode.ai/docs/network/
- Pi 0.80.3: `docs/settings.md` (`httpProxy`), `docs/custom-provider.md` (`baseUrl`),
  `docs/containerization.md` (Gondolin: tools in a micro-VM, auth on the host)
- Hermes: https://hermesagent.com/docs/user-guide/configuration
