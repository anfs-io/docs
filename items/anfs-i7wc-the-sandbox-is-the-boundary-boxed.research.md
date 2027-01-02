---
type: document
kind: research
created_at: "2026-12-17T17:02:34+08:00"
---

# anfs-i7wc research: today's isolation, the subscription, two box shapes

Written 2026-12-17 against runtime main `9423365` (anfsd v0.8.0), core main `dfefad2`
(core/anfs's `anfs-work`), Claude Code 2.1.347, podman 6.2.1, git 2.52.0, on mbp2 (M1, 32 GB,
podman machine 4 GiB / 5 CPUs, applehv). Read from code, not guessed; what was not run is marked
**unverified**.

## 1. Today's isolation, precisely

### What starts a dispatched run

- **anfsd** runs on the host as the person's user: on mbp2 a launchd agent
  (`~/Library/LaunchAgents/io.anfs.anfsd.plist`: HOME, PATH, XDG_* only; no model key in its
  environment); on Linux a systemd user service.
- **The run** is `exec.Command("/bin/sh", "-c", wrapper, …, <harness argv>)` with `Setsid`, in the
  job's directory (`supervise/supervise.go`, `execute`). With `ANFSD_RUN_UNITS=systemd` (opt-in,
  never run on a Linux host yet) it is `systemd-run --user --wait` as `anfs-run-<id>.service`:
  a cgroup for killing and caps, **the same user, the same filesystem, the same network**.
- So **the harness process itself (claude, its file tools, its MCP and hooks if any) runs on the
  host, unconfined, as the person.** Only its Bash children are sandboxed, and only for claude.
- **The job** is `anfs work new <job> <repos>`: a *git worktree* per repo under `~/work/<job>/`,
  whose `.git` file points into the live clone's common directory
  (`~/.local/share/anfs/sources/<repo>/.git/worktrees/<job>`, objects and refs shared with main).
- **`anfs work run`** boxes nothing (`core/packages/anfs/home/.local/bin/anfs-work`, `cmd_run`):
  it exports `ANFS_WORK_JOB`, `ANFS_WORK_NUMBER`, `ROUNDTRIP_SRC_ROOT`, `PMM_SOCK_DIR`,
  `PMM_SSH_PORT_BASE` (2222 + 100·n) and `TMPDIR` (`/tmp/anfs-work-<uid>-<n>`, 0700), unsets
  `ANFS_WORK ANFS_WORK_SAID ANFS_EVENTS_SPOOL`, `cd`s and `exec`s. It keeps two jobs' *tests*
  apart (sockets, ports, temp dirs); it is not a security boundary. "Its limit is the sandbox"
  (anfs-f03d slice 2) means claude's Bash sandbox when the agent calls it from Bash.

### What each layer enforces

| Layer | Mechanism (file) | Enforced by |
|---|---|---|
| Environment | allow-list: PATH HOME USER LOGNAME SHELL LANG/LC_* TZ TERM XDG_*; `ANFS_*` but anfsd's own; for claude `ANTHROPIC_API_KEY` and `CLAUDE_CODE_OAUTH_TOKEN` if anfsd has them (`supervise/env.go`, `runEnv`). git: `GIT_TERMINAL_PROMPT=0`, every `credential.helper` reset (`gitNoCredentials`) | anfsd; a convenience the agent can undo by finding values elsewhere (the file says so) |
| claude's tools | `--tools` (declared names only; default `Read Grep Glob`), `--allowedTools`, `--permission-mode manual --permission-prompts none`, Read allowed on the read paths, Edit/Write on the write paths; `--setting-sources=` and `--strict-mcp-config` (no user/project settings, hooks, MCP); the person's CLAUDE.md excluded (`harness/claude.go`) | Claude Code's permission rules: in-process, application-level |
| claude's Bash | `sandbox.enabled`, `failIfUnavailable`, `allowUnsandboxedCommands: false`; `allowWrite` = job, TMPDIR, `access:` write paths, the run's spool; `denyRead` = `~/.ssh ~/.config/gh ~/.git-credentials ~/.netrc ~/.claude/.credentials.json $XDG_STATE_HOME/nats $XDG_STATE_HOME/anfs/rpc`; network: no allowed domain; `credentials.envVars` deny for the two keys; `CLAUDE_CODE_SUBPROCESS_ENV_SCRUB=1` | Seatbelt (macOS) / bubblewrap (Linux), OS-level, Bash children only |
| opencode, pi, antigravity | rules are `unavailable` since v0.8.0 ("cannot be held to a tool set", `harness.LimitsTools`) | nothing runs |
| hermes | no harness file at all (`harness.Build` knows claude, opencode, pi, antigravity) | nothing runs |
| verify: | `s.verify` (`supervise/land.go`): the rule's command in the job, `exec.Command` with `Setsid`, the run's allow-listed env | **nothing**: no sandbox |
| landing | merge (fast-forward of the job's branch in the live clone), install (`ppm install`), push: approvals, `approvals: {merge: person, install: person, push: person}` in anfs-dev's space.yml; push by hand | anfsd, the person's inbox answer |
| spend | budget per event, `--max-budget-usd`, 24 h ceiling, pause flag, breaker (anfs-f03d slice 1) | anfsd |

### The table the person asked for

| Concern | Today (dispatched claude run, job: yes) | Gap |
|---|---|---|
| Process that runs the agent | claude on the **host**, as the person, cwd the job; no box | The boundary is per-tool inside the agent's own process, not around it |
| User | the person's login user (launchd / systemd --user) | Every file and socket the person can reach, the process can reach |
| Model credential | the host's own claude login: on mbp2 the **full claude.ai OAuth login in the macOS keychain** (refresh token included), read by the unconfined claude process; an API key or setup token only if anfsd's env had one | The agent's process holds the person's account login, not a scoped token |
| Other secrets | Bash: 7 paths `denyRead`; the file tools: Read only on the read paths. Not denied to Bash: `~/.aws`, `~/.kube`, `~/.config/op`/fnox/1Password and Bitwarden sessions or agent sockets, browser profiles, other sources and jobs, the macOS keychain via `security` (**unverified** whether Seatbelt blocks the securityd lookup) | A block-list of known files, not an allow-list; anything new in HOME is readable |
| Env | allow-list; `SSH_AUTH_SOCK`, `GH_TOKEN`, `AWS_*` dropped | HOME is the real HOME; sockets are findable by path |
| Filesystem writes | Edit/Write: job, TMPDIR, access: writes (permission rules). Bash: the same plus the spool (OS) | Commits in a worktree write the **live clone's** `.git` (objects, refs, `worktrees/<job>`), outside `allowWrite`: either a sandboxed `git commit` fails or Claude's sandbox lets the git dir through (**unverified**; the one real run, db010bb4, was `job: none`). A box cannot hold "only the worktree": a worktree is not self-contained |
| Network | Bash: none. claude's own process: **open** (it needs api.anthropic.com; WebFetch/WebSearch only if declared) | The process with the login has the internet |
| What `anfs work run` boxes | nothing: variables, cd, exec | The tests' only limit is whatever sandbox called them |
| verify: | anfsd runs the rule's command (core: `packages/anfs/tests/all --changed`) **on the host, unsandboxed, as the person, with full network and HOME**, right after the run, before the person sees anything | **The largest gap**: code the agent just wrote (tests, hooks, a Makefile) runs outside every sandbox, automatically |
| post_merge: | core's full suite on main after a merge, on the host | Runs agent-written code, but only after the person approved the merge (lower) |
| Other harnesses | opencode, pi, antigravity `unavailable`; hermes absent | Four of five harnesses can't run dispatched at all: the per-harness list is why |
| Leaving the host | merge, install: approvals; push: by hand; `Denied` (git push, gh, sudo, ppm install, …) in claude's deny rules | Holds today; the box keeps it, and closes `git -C x push` (f03d's noted slip) by having no network and no credential |
| Resources | macOS: a process group; Linux: opt-in unit, no caps yet | No memory, CPU or pids cap on mbp2 |

The person's decision fixes these at the root: one boundary around the whole harness process (and
verify), the same for every harness, with nothing in it worth stealing.

## 2. The subscription question

### What the documents say (fetched 2026-12-17)

- **Claude Code legal and compliance** (code.claude.com/docs/en/legal-and-compliance):
  "OAuth authentication is intended exclusively for purchasers of Claude Free, Pro, Max, Ultra,
  Team, and Enterprise subscription plans and is designed to support ordinary use of Claude Code
  and other native Anthropic applications." "Advertised usage limits for Pro, Max, and Ultra
  plans assume ordinary, individual usage of Claude Code and the Agent SDK." Developers building
  products "should use API key authentication"; Anthropic does not permit "route requests through
  Free, Pro, Max, or Ultra plan credentials on behalf of their users. Moreover, developers may not
  collect, store, or intermediate Claude.ai credentials or session tokens — sign-in to a Claude
  account must complete through Anthropic's own flow." It does not prevent "an end user from
  signing in to the unmodified Claude Code binary with their own Claude subscription", including
  where a platform hosts Claude Code.
- **Consumer Terms** (effective 2025-10-08), section 3: no access "through automated or non-human
  means, whether through a bot, script, or otherwise", "except when you are accessing our Services
  via an Anthropic API Key or where we otherwise explicitly permit it"; section 2: "You may not
  share your Account login information … or make your Account available to anyone else."
- **Authentication** (code.claude.com/docs/en/authentication): `claude setup-token` makes "a
  one-year OAuth token" for "CI pipelines, scripts, or other environments where interactive browser
  login isn't available"; it "does not save the token anywhere; copy it and set it as the
  `CLAUDE_CODE_OAUTH_TOKEN` environment variable wherever you want to authenticate". It "can't
  establish Remote Control sessions or fetch claude.ai connectors". Bare mode does not read it.
  Precedence: `ANTHROPIC_AUTH_TOKEN` > `ANTHROPIC_API_KEY` > `apiKeyHelper` >
  `CLAUDE_CODE_OAUTH_TOKEN` > profiles > the `/login` login.
- **Sandbox environments / dev containers**: `--dangerously-skip-permissions` "inside a container,
  a VM, or the sandbox runtime"; it refuses to start as root; "Pair this flag with the network
  egress restrictions"; with it, a container does "not prevent a malicious project from
  exfiltrating anything accessible inside the container, including the Claude Code credentials";
  "prefer repository-scoped or short-lived tokens". The Bash sandbox alone "is not sufficient for
  fully unattended runs".
- **Secure deployment** (code.claude.com/docs/en/agent-sdk/secure-deployment): the recommended
  credential approach is "a proxy outside the agent's security boundary that injects credentials";
  the container example is `--network none` plus a mounted Unix socket to a host proxy,
  `--cap-drop ALL`, `no-new-privileges`, `--read-only`, non-root; `ANTHROPIC_BASE_URL` sends
  sampling requests to the proxy in plaintext so it can inject credentials; a CONNECT proxy can't
  without TLS interception. "Within your proxy's allowlist, the agent can send data to any allowed
  domain."
- **Network requirements**: inference `api.anthropic.com` (paths under `/v1/messages`); OAuth
  refresh `platform.claude.com`; the rest (Datadog, downloads, npm, github) optional, off with
  `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`. Claude Code honours `HTTPS_PROXY` (no SOCKS) and
  `NODE_EXTRA_CA_CERTS`.

### What that means for anfs

- **Allowed**: the person's own dispatched runs of the **unmodified Claude Code CLI**, on the
  person's hosts, for the person's work, on the person's Pro/Max subscription through a
  `setup-token`. That is the documented CI use of the token and "ordinary, individual usage" of
  Claude Code. Today's runs already use the subscription (the keychain login), just unboxed.
- **Not allowed**: the subscription behind pi, OpenCode or Hermes (they are not Claude Code; the
  research of anfs-c3tc cites Anthropic's February 2026 clarification); runs for anyone else
  (an RWS tenant, LGAT's users, an organization VM others use): those take a Console API key under
  the Commercial Terms, billed to whoever's work it is.
- **Limits**: the plan's usage limits (5-hour and weekly windows) apply to dispatched runs as to
  interactive ones: a busy dispatch day eats the person's interactive quota. "Ordinary, individual
  usage" is a soft ceiling: keep dispatched concurrency low (1 per role today) and the daily
  ceiling on. `--max-budget-usd` and anfsd's spend are notional on a subscription (cost
  estimates), still useful as a brake.
- **The proxy and the terms, honestly**: "developers may not collect, store, or intermediate
  Claude.ai credentials or session tokens" is written for third-party apps offering a claude.ai
  login to *their* users. A host process holding the person's own setup token for the person's own
  unmodified Claude Code is, in my reading, the same as the CI secret store the docs send the token
  to; the docs do not address it in so many words. Keep the proxy narrow so it stays that: it
  serves only Claude Code (no other client on the subscription), never makes requests of its own,
  never logs in or refreshes for anyone, and only swaps one header. If the person wants no grey
  at all, the fallback is the token in the box's environment (below), which is the docs' own
  example.

### The other harnesses' providers (brief)

| Harness | Subscription path | Automated use | In a box |
|---|---|---|---|
| Claude Code | Pro/Max via `setup-token` | documented (CI) | setup token, via the proxy |
| OpenCode | ChatGPT/Codex OAuth (opencode's own); Anthropic OAuth not permitted | OpenAI documents ChatGPT-managed auth only for its own `codex exec`, "advanced", trusted private runners, one `auth.json` per runner, refreshed every ~8 days and written back; "The right way to authenticate automation is with an API key" (learn.chatgpt.com/docs/auth/ci-cd-auth) | API key (OpenAI, OpenRouter), via the proxy |
| Pi | none for Anthropic | API keys | API key, via the proxy |
| Hermes | Nous Portal OAuth (`~/.hermes/auth.json`) | not documented | API key (OpenAI-compatible base URL), via the proxy |
| Antigravity | Google AI Pro login | Terms section 6 permit "running the unmodified Antigravity harness through its supported interfaces" and "the Antigravity CLI in headless mode"; restricted: using its OAuth tokens "directly within third-party software … outside the official Antigravity runtime", pooling or reselling (antigravity.google/terms) | stack ships it as a macOS cask: no Linux box. Host-only, unboxed: stays `unavailable` |

So "the agents use the subscription" holds for Claude Code (and Antigravity, outside any box);
the others run on API keys, and the proxy is what lets them hold none.

### The credential proxy

A host process the box can reach, holding the credentials, forwarding only to model APIs.

- **Mode: base URL, not CONNECT.** The box gets `ANTHROPIC_BASE_URL=http://127.0.0.1:<port>`
  (a relay in the box to the proxy's socket) and `CLAUDE_CODE_OAUTH_TOKEN=<the run's
  placeholder>`. Claude Code sends `Authorization: Bearer <placeholder>`; the proxy checks the
  placeholder (one per run, issued when the run starts, dead when it ends), replaces it with the
  setup token, and forwards over TLS to `https://api.anthropic.com`. No CA in the box, no TLS
  interception. **Unverified**: that Claude Code 2.1.347 sends an OAuth token as Bearer to a custom
  base URL unchanged (and with its `anthropic-beta` OAuth header), and accepts a placeholder in the
  token's shape. That is slice 0's first check. Fallback: devvm's way (anfs-c3tc research):
  `HTTPS_PROXY` plus a per-box CA, intercepting only `api.anthropic.com`.
- **Allow-list by path and header, not just host**: `POST /v1/messages` and
  `/v1/messages/count_tokens` (and the OAuth-model paths the check shows Claude Code needs);
  every other path refused; any `x-api-key` or other credential the box sends is dropped. This
  closes the channel the docs warn about: a box that can reach `api.anthropic.com` directly can
  send the job's data to an attacker's account with the attacker's key (or the Files API). Behind
  the proxy, the only account the box can talk to is the person's.
- **The other harnesses**: the same proxy, a route per provider (`/openai/…`, `/openrouter/…`),
  each harness pointed at it by its own base-URL setting, the placeholder swapped for the API key
  (`x-api-key` or Bearer).
- **Per run**: the placeholder names the run, so the proxy logs requests per run and can read
  `usage` from responses: a server-side spend meter and cap (anfs-3cvx decision 7's option b,
  without LiteLLM).
- **Where**: inside anfsd (Go, `net/http/httputil.ReverseProxy`, a few hundred lines), which
  already knows each run, its budget and its end. Values from fnox on the host at start; never
  written into a box, a log or an event.

### Proxy versus a scoped token in the box

| | Setup token in the box (`CLAUDE_CODE_OAUTH_TOKEN`) | Host proxy, placeholder in the box |
|---|---|---|
| Documented | yes, the docs' own CI example | the pattern is Anthropic's recommendation; the OAuth-over-base-URL detail is unverified |
| A compromised run can take | a 1-year inference token for the person's subscription, usable anywhere until revoked | a placeholder worthless outside this run |
| Exfiltration through the allowed host | open: direct egress to api.anthropic.com accepts any account's key | closed: path allow-list, credentials stripped, only the person's account |
| Egress the box needs | api.anthropic.com (+ platform.claude.com for nothing: setup tokens don't refresh) via an SNI allow-list | only the proxy's socket: `--network none` works |
| Per-run log, meter, cap | no | yes |
| Revocation | regenerate the token, update every host | stop the run; rotate one place |
| Work | nothing new | a small proxy in anfsd, a relay in the box |

Recommendation: the proxy. The token-in-box is slice 0's fallback if the base-URL check fails
and the CA path is not wanted, and then only with egress pinned to api.anthropic.com.

## 3. Two box shapes

Common to both:

- **In and out as git bundles.** A worktree is not self-contained (its objects and refs live in
  the live clone), and a box that can write the live clone's `.git` can move `main`. So for a
  boxed job, anfsd makes a bundle of each repo at the job's base; the box clones it into its own
  writable `/work/<repo>` (core 46 MB, stack 17 MB, anfs-dev 2.3 MB of `.git`: seconds); at the
  end the box writes `git bundle create` of the job's branch; anfsd `git bundle verify`s it and
  fetches the branch into the live clone as `<job>`. From there landing is today's (merge,
  install, push). anfsd never runs git inside a repository the agent wrote. The same transport
  for container and VM, and no host directory is ever writable by the box.
- **Read paths** (`access:` read, e.g. `~/.local/share/anfs/sources`) mounted read-only.
- **The run's spool** (`ANFS_EVENTS_SPOOL`): a directory the box writes, anfsd reads (bind mount
  on Linux; on macOS through the podman machine's virtiofs share, small files only).
- **Inside: fully permissive.** claude `--dangerously-skip-permissions` as a non-root user (it
  refuses root), `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`, a fresh HOME per run; opencode,
  pi, hermes with their default permissions. `tools:` stays as an optional narrowing, no longer
  the boundary. anfsd's refusal of `dangerously` in a rule stays: the box passes it, a rule never.
- **verify: runs in the box** after the agent (the same image, the same `/work`, no proxy
  placeholder): agent-written tests never run on the host before the person has approved.
- **Output**: the harness's stdout streams to `out.log` as today (`podman run` attached, or ssh).

### (a) Lightweight: a pcm container

- **Runtime**: rootless podman, `--userns=keep-id`, `--cap-drop=ALL`,
  `--security-opt=no-new-privileges`, `--read-only` root with tmpfs `/tmp` and HOME,
  `--memory`/`--cpus`/`--pids-limit`, non-root user.
- **Image**: one `anfs-agent` image (debian-13-slim, the Linux harnesses: claude, opencode, pi,
  hermes; git, bash 5, bats, yq, jq, socat; the toolkit's test deps), versions pinned from stack's
  mise pins. One image, not five: the harnesses are small beside the shared base, and the rule
  picks the CLI. Built like `anfs-dev/containers/anfs-test-debian` (a Containerfile in a source).
- **Network**: Linux: `--network none` plus the proxy's Unix socket bind-mounted, `socat` in the
  box serving `127.0.0.1:<port>`. macOS: a podman machine cannot carry a macOS Unix socket into a
  container (virtiofs does not pass sockets), so: an `--internal` podman network (no gateway), the
  box on it, and a small relay container anfs owns, on both that network and the default one,
  forwarding one port to `host.containers.internal:<proxy port>` with the run's placeholder
  required. **Unverified**: the relay's reach to macOS loopback through gvproxy.
- **Isolation**: namespaces, a shared kernel (on macOS, the podman machine's Linux kernel, itself
  inside a VM: a container escape lands in the podman VM, not on macOS). Enough for the person's
  own repos and reports.
- **Can't**: Docker or podman inside (without `--privileged`, which the anfs-test harness uses for
  its `--nested` mode and which would undo the box), systemd, KVM.
- **Start**: ~1-2 s with the image cached (**estimate**, measure in slice 1); first pull or build
  minutes.
- **Cost on mbp2**: the 4 GiB podman machine fits about two boxes (claude's node process plus a
  bats suite, ~0.5-1.5 GiB each, **estimate**); maintainer concurrency is 1. File I/O on the
  bundle-cloned `/work` is inside the podman VM's own disk, not virtiofs: fast.
  **On Sapphire** (Ryzen, Linux): native rootless podman, no machine, sub-second starts.

### (b) Heavyweight: a pmm VM

- **Image**: `agent-vm` `from: debian-13` (as `stack/machines/images/app-host`, which adds
  Docker Engine; and `anfs-dev/machines/images/anfs-dev`, debian-13 with the toolkit); the same
  harnesses and tools as the container image, plus Docker or podman per job. A job that deploys
  with Kamal uses `app-host` (or a child of it) directly.
- **Network**: pmm's own qemu `-netdev user,restrict=on` with one `guestfwd` to the proxy on host
  loopback (anfs-c3tc's plan step 1: one code path on macOS and Linux). No other egress.
- **In and out**: the bundles over the VM's ssh (pmm already has it) or a read-only share; the
  out-bundle back the same way.
- **Isolation**: its own kernel; the strongest local separation (anfs-c3tc, Anthropic's "strongest
  separation" row). A snapshot per image makes each run start from a clean disk.
- **For jobs that need**: Docker or podman in the box (Kamal deploy tests into app-host, pcm's
  container suites), systemd (anfsd's units, the lifecycle loops), KVM (pmm's own tests booting
  VMs: **Sapphire only**: the M1 has no nested virtualization under HVF), and stronger isolation
  for untrusted input (a third party's report text, a tenant's repo).
- **Start**: a boot from a snapshot, ~20 s (anfs-c3tc measured `solana-dev` 19 s on Sapphire;
  on mbp2 under HVF **unmeasured**, estimate 20-40 s); a first image build minutes (LIFECYCLE.md:
  base image ~5 min).
- **Cost on mbp2**: 2-4 GiB per VM outside the podman machine (32 GB host): fine for one at a
  time. **On Sapphire**: KVM, room for several, the only place for KVM-needing jobs.

### One proxy for both

Yes: one proxy in anfsd, three ways in. Linux container: the Unix socket. macOS container: the
internal network and the relay. VM (both): qemu `guestfwd` to the proxy's loopback port. The
proxy identifies a run by its placeholder whichever way it came.

### Which by default, and a rule

- **Default: container.** Most dispatched work (a report's fix in core or stack, bats suites,
  Go tests in runtime, docs) needs nothing a container lacks, starts in seconds and runs on
  mbp2's podman machine.
- **A rule picks the VM**: `box: container` (default) | `box: vm` | `box: {vm: <image>}` on a role
  or a rule, the rule's replacing the role's (as `tools:`). A host that can't give the box (no
  podman, no pmm, `vm` needing KVM on an M1) makes the rule `unavailable` with the reason, as a
  missing harness does today.
- **No `box: none`** for dispatched runs once boxes are the default: `job: none` probes go in a
  container too (they are cheap). Interactive sessions are not dispatched runs and stay as they
  are.

## 4. Sources

- runtime `go/internal/harness/{harness,claude,opencode,pi,antigravity}.go`,
  `go/internal/supervise/{supervise,env,land,units}.go`, `go/internal/land/land.go` (9423365)
- core `packages/anfs/home/.local/bin/anfs-work` (dfefad2); `~/spaces/anfs-dev/space.yml`
- items anfs-g47v (02d: the env allow-list, denyRead), anfs-f03d (slice 2: tools), anfs-c3tc and
  its research, anfs-3cvx (decisions 3, 4, 7), anfs-xfuc
- https://code.claude.com/docs/en/legal-and-compliance
- https://code.claude.com/docs/en/authentication
- https://code.claude.com/docs/en/sandbox-environments
- https://code.claude.com/docs/en/devcontainer
- https://code.claude.com/docs/en/agent-sdk/secure-deployment
- https://code.claude.com/docs/en/network-config
- https://www.anthropic.com/legal/consumer-terms
- https://learn.chatgpt.com/docs/auth/ci-cd-auth
- https://antigravity.google/terms
