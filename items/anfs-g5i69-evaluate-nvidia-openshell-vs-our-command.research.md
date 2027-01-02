---
type: document
kind: research
created_at: "2026-12-22T22:24:23+08:00"
description: "OpenShell is a shipped, Apache-2.0 version of the box anfs-i7wc and anfs-c3tc decided: a supervisor outside a no-network sandbox, per-binary egress, placeholder credentials; spike it as anfsd's box, lift its mechanisms, demote the command policy"
generated: {by: claude-code, at: "2026-12-22T22:22:36+08:00"}
---

# Research: Evaluate: NVIDIA OpenShell vs our command policy, pmm VMs and pcm boxes (incorporate, lift)

For [anfs-g5i69](anfs-g5i69-evaluate-nvidia-openshell-vs-our-command.md).

Read 2026-12-22 from a shallow clone of ai-openshell/openshell at `7cccb5a` (main, 2026-12-22;
latest release v0.1.13), of ai-openshell/driver-macos-appsandbox (main), GitHub's API, and NVIDIA's
launch blog. Nothing installed or run. Baseline: anfs-ca45b (ring 0 and userland), anfs-zu0n9
(harness enforcement), anfs-m1y4f (the command policy and its two audit rounds), anfs-i7wc (the
sandbox is the boundary: box, proxy, bundles, decided 2026-12-17), anfs-c3tc (credentials by
proxy, deferred), kernel AGENTS.md (pmm's 9p volumes). No earlier evaluation of OpenShell in the
store (`grep -ril openshell items notes`: none).

## 1. What it is

- Name and home: OpenShell, "the safe, private runtime for autonomous AI agents". Started by
  NVIDIA (repo created 2026-02-24, announced as "early preview" at GTC, blog 2026-03-23), now a
  CNCF project: development moved to github.com/ai-openshell/openshell (README note; the CNCF tier,
  Sandbox, is from an NVIDIA page and the RITS post, unsure). The person's "October-November"
  matches v0.1.0 (2026-09-25, the "stable cadence" line) and the CNCF move and the repo split
  (desktop and macOS driver repos created 2026-10-30; RFC 0019).
- Licence: Apache-2.0 (the LICENSE file; every repo checked). Code may be copied with the notice.
- Stack: Rust (gateway, supervisor, sandbox runtime, prover with an SMT solver), Go/Python/TS SDKs
  in their own repos, a React console. Packaged as an installer, Homebrew, Debian/RPM, snap, Helm.
- Maturity (API, 2026-12-22): 22,676 stars, 2,208 forks, 952 open issues, 162 contributors, 932
  commits in the last 90 days, weekly stable releases v0.1.0 to v0.1.13 (Tuesdays), security fixes
  for the current and previous minor. 14 maintainers (11 NVIDIA, 3 Red Hat). Still 0.x: Stable
  interfaces keep compatibility within a minor, Experimental ones may go in a patch.
- Telemetry: anonymous counts on by default (`OPENSHELL_TELEMETRY_ENABLED=false` turns it off).

## 2. What it isolates, and how

The shape (docs/about/architecture.mdx): a gateway (control plane, SQLite, auth, policy store), and
per sandbox a trusted supervisor outside the boundary and an `openshell-sandbox` runtime inside it
that owns the agent's process tree. The workload's only egress is one authenticated HTTP/2 channel
to the supervisor; the supervisor decides, resolves DNS, adds credentials, opens connections.

| Concern | Mechanism |
|---|---|
| Boundary | a container or VM per sandbox, built by a compute driver: Docker, Podman (rootless), Kubernetes, MicroVM (libkrun: KVM on Linux, Hypervisor.framework on macOS), out of tree macOS App Sandbox (alpha), Windows MXC (branch) |
| Network | workload has no network (container `--network none`, VM with no NIC, k8s NetworkPolicy); seccomp user-notification intercepts every TCP open and DNS query and hands it to the supervisor; sockets bound to loopback; socket families other than unix, route netlink and brokered inet refused; deny by default |
| Per-program egress | each connection tied to the calling executable, read from trusted `/proc` data, not argv; rules list hosts, ports and `binaries`; L7 rules per method and path (REST, GraphQL, WebSocket) via TLS inspection with a per-sandbox CA; SSRF guard (loopback, link-local, metadata always blocked) |
| Filesystem | Landlock (ABI 3, Linux 6.2+): read-only and read-write path lists, workdir read-write; a mandatory baseline protecting `/.openshell`; fixed at start |
| Process | one non-root UID, no capabilities, `no_new_privs`, seccomp; root images refused |
| Credentials | providers: a profile (credential names, header style, allowed endpoints, allowed binaries) and a stored value; the agent gets a placeholder, the supervisor swaps it only on a request to an allowed endpoint; unknown or misdirected placeholders fail closed |
| Fail closed | the agent does not start until the supervisor confirms the boundary; a lost supervisor freezes it |
| Policy | YAML, five sections; source order: a gateway-global policy (replaces all), the sandbox's saved one, the image's, a restrictive default (no network); network rules change live, the rest at start; Cedar for gateway authorisation |
| Changes | the policy advisor (off by default): a blocked agent proposes a narrow network rule; a human approves (auto-approval opt-in, only when the prover flags nothing); the prover checks a policy against a boundary policy (for CI, or a parent agent's ceiling for a child) |
| Code in and out | `sandbox upload` / `download` (copy), named volumes, or bind mounts behind `enable_bind_mounts` (warned: they "can bypass workspace isolation and filesystem policy"); VM mounts via virtiofs, with "libkrun does not confine a compromised guest kernel to the configured source directory" |
| Multi-user | workspaces with OIDC roles (platform admin, workspace admin, user); a local gateway treats every authenticated user as admin |

## 3. macOS

- The Linux mechanisms (Landlock, seccomp) run in a Linux kernel: on a Mac that is Docker Desktop's
  or the podman machine's VM, or libkrun's per-sandbox microVM. The host is not confined; the
  gateway and supervisors run on the host (or in containers).
- macOS on Apple Silicon is a supported host (Docker Desktop listed; Podman machine sockets found
  automatically; the VM driver on Hypervisor.framework).
- The native App Sandbox driver (a dedicated macOS account per sandbox, a signed App Sandbox
  runner, a root helper with Full Disk Access): alpha, "installed validation covers one physical
  Mac", independent review still to do, 1,000 account IDs for life. For macOS tools (Xcode CLT),
  not for us now.

## 4. Harnesses

Any CLI in an OCI image the person builds (the default image holds no agent). Provider profiles
ship for Claude Code, Codex, Copilot, Cursor, OpenCode-style routes (OpenRouter), Anthropic,
OpenAI, NVIDIA, Bedrock, Vertex. The Claude Code profile takes an API key only, and the providers
page says a subscription user needs a Console key; its own CI uses `claude setup-token` in another
path (CI.md), so a custom profile for `CLAUDE_CODE_OAUTH_TOKEN` as a bearer header is plausible,
unsure. Tutorials run Pi and OpenCode; LangChain's openshell-deepagent and NemoClaw build on it.

## 5. Against ours

- The command policy (anfs-m1y4f): OpenShell never matches command lines. It confines the process
  (files, syscalls) and the network (per binary), and its policy lives on the supervisor's side,
  out of the agent's reach. That answers both round-two limits: no deny list to complete (deny by
  default at the network and filesystem), and inputs the agent cannot write (the gateway's store).
  What it does not do: stop a destructive command inside the sandbox's own writable paths (that is
  what the box is for: only the job's copy is there).
- Agents always in a pmm VM, code shared in: a VM gives the strongest kernel boundary, but pmm's
  volumes are 9p shares written as the host user (kernel AGENTS.md), and a shared live worktree
  means the live clone's `.git` (anfs-i7wc gap 4). Without the egress proxy and placeholder
  credentials (anfs-i7wc slices 1 and 4, anfs-c3tc, none built), a VM is isolation without a
  network or credential policy: the agent inside still has open egress and whatever tokens it
  was given. OpenShell's VM driver has the same caveat for shares (libkrun) and the same answer
  (copy in, copy out).
- Podman containers (pcm): pcm is a service manager (compose, `.env.schema`, hooks), not a sandbox
  runner; a rootless container with `--network none` is OpenShell's Podman driver minus the
  supervisor, Landlock, seccomp mediation and providers. OpenShell's Podman driver is the
  anfs-i7wc slice 1 box, built.
- anfs-i7wc's decided design (box per dispatched run, no secrets inside, egress only through a host
  proxy, placeholder credentials swapped by the proxy, pluggable per provider, job in and out by
  git bundle, container by default and VM by rule) is OpenShell's architecture almost line for
  line. What OpenShell lacks of it: bundles (it copies directories), the subscription path for
  Claude Code (API key profile only), spend counting at the proxy (none seen), anfsd's approvals,
  budgets and inbox.

## 6. Integration shapes

1. anfsd as an OpenShell client: anfsd (Go) talks to a local gateway through sdk-go: creates a
   sandbox from an `anfs-agent` image per run, attaches providers, uploads the job's bundle,
   execs the harness, downloads the result bundle; approvals stay anfsd's; the advisor's
   proposals routed to the person's inbox.
2. The gateway as a pcm container on Linux hosts (Sapphire, node2), the Podman driver against the
   account's socket; on the Mac the gateway on the host with the podman machine, or the VM driver.
3. A pmm image that bakes the gateway and the Podman driver into a Debian VM: OpenShell's boxes
   inside a pmm VM, the VM the outer wall for the whole agent fleet (two layers; slower, simpler
   to reason about on macOS: nothing of OpenShell runs on the Mac host).
4. Interactive sessions: `openshell sandbox connect` (ssh through the gateway) or VS Code Remote;
   possible, outside anfs-i7wc's scope.

## 7. Risks

- Young and fast: 0.1.x, weekly releases, an API that moved repos twice in three months (GHCR to
  Quay, NVIDIA to ai-openshell), 952 open issues. Pin a version; expect upgrade notes.
- A new trusted base: the gateway, supervisor and sandbox runtime become our ring 0 for agent runs;
  they are large Rust code we did not write. Its security review is NVIDIA's and CNCF's.
- TLS inspection: L7 rules and credential injection need the per-sandbox CA in the workload; a
  pinned client (some CLIs) breaks or needs `tls: skip`, which loses injection.
- Docker driver's supervisor uses host networking by default; local gateways make every user admin;
  telemetry on by default. All configurable.
- Terms: Anthropic's for subscription tokens behind a proxy (the same open question as anfs-i7wc).
- macOS: nothing confines the Mac host itself; the person's interactive sessions on the host stay
  as they are unless they move into a box or VM.

## Sources (read 2026-12-22)

- https://github.com/ai-openshell/openshell (README, LICENSE, MAINTAINERS.md, CI.md, providers/, rfc/0019)
- https://docs.nvidia.com/openshell/latest/about/architecture (repo: docs/about/architecture.mdx)
- https://docs.nvidia.com/openshell/latest/about/support-matrix
- https://docs.nvidia.com/openshell/latest/how-it-works/sandboxes/runtimes
- https://docs.nvidia.com/openshell/latest/how-it-works/policies/overview, .../default-policy, .../advisor, .../prover
- https://docs.nvidia.com/openshell/latest/how-it-works/providers/overview
- https://docs.nvidia.com/openshell/latest/security/best-practices
- https://docs.nvidia.com/openshell/latest/how-it-works/workspaces
- https://github.com/ai-openshell/openshell/blob/main/examples/sync-files.md
- https://github.com/ai-openshell/driver-macos-appsandbox (README)
- https://api.github.com/repos/ai-openshell/openshell (and /releases, /contributors, /commits)
- https://blogs.nvidia.com/blog/secure-autonomous-ai-agents-openshell/ (2026-03-23)
- https://rits.shanghai.nyu.edu/ai/nvidia-openshell-puts-ai-agents-in-kernel-enforced-sandboxes/ (secondary, not read in full)
