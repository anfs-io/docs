---
type: item
id: anfs-i7wc
title: "The sandbox is the boundary: boxed dispatched runs for every harness"
kind: plan
state: draft
unit_id: 4oxn1ouk65
needs: 
repo_names: [runtime, kernel, anfs, extensions]
tags: [security, opening-night]
name: tuna
created_at: "2026-12-17T17:02:34+08:00"
generated: {by: claude-code/2.1.347, at: "2026-12-17T16:58:31+08:00"}
---

# The sandbox is the boundary: boxed dispatched runs for every harness

## Spec

The person, 2026-12-17: **for dispatched (unattended) runs, the security boundary is a sandbox
anfs controls, identical for every harness** (claude, opencode, pi, antigravity, hermes), not each
harness's tool allow-list: those differ, so a per-harness list "doesn't really work" (today four
of the five can't run dispatched at all: anfs-f03d slice 2). Inside the box the agent may run
fully permissive, as Anthropic advises (skip-permissions only in an isolated container or VM with
egress restricted). On their mind for months, never written down until now. They would rather the
agents **use the subscription than API keys**, which brings in the credential proxy
([anfs-c3tc](anfs-c3tc-agent-credentials-by-proxy-vms-get.md), no longer deferred: it now waits on
this).

The shape:

- The box holds only the job's code; **no secrets** (no ssh agent, gh login, 1Password, cloud
  credentials, no model credential either: a placeholder).
- **Network only to the model API**, through a proxy on the host that holds the credential.
- **Writes only to the job**, and the job leaves the box as a git bundle anfsd checks.
- **Everything leaving goes through anfsd**: verify (now in the box), the person's inbox approval
  for merge and install, pushes by hand; budgets, ceiling, pause and breaker as today.

Acceptance (the whole plan):

- When a rule's run starts, the harness process, its tools and verify: shall run inside the box;
  nothing of the run shall execute on the host.
- Inside the box, `env`, HOME and every mounted path shall hold no credential; the model
  credential shall be a placeholder valid only for this run.
- From the box, any host but the proxy shall be unreachable; through the proxy, only the model
  API's inference paths, with the host's credential.
- The job's commits shall reach the live clone only as a verified bundle anfsd fetched; the box
  shall have no write access to any host directory but the run's spool.
- The same box and proxy shall serve claude, opencode, pi and hermes; a rule shall pick
  `box: container` (default) or `box: vm`.

## Plan

Findings, with sources and the details:
[anfs-i7wc-the-sandbox-is-the-boundary-boxed.research.md](anfs-i7wc-the-sandbox-is-the-boundary-boxed.research.md).

### Today's isolation (from the code)

The run is claude **on the host, as the person**, unconfined; only its Bash children are in Claude
Code's sandbox (Seatbelt / bubblewrap: writes to the job, TMPDIR, access: and the spool; 7 secret
paths `denyRead`; no network). Its file tools are held by permission rules. The env is an
allow-list. `anfs work run` boxes nothing (variables, cd, exec). The gaps that matter most:

1. **verify: runs on the host, unsandboxed**, as the person with full network and HOME, right
   after the run: code the agent just wrote executes outside every sandbox before anyone looks.
2. **The process holding the model login is the agent**: on mbp2 the full claude.ai login (keychain,
   refresh token included), with open network.
3. **Secrets are a block-list**: Bash cannot read 7 known paths; everything else in HOME (cloud
   credentials, password-manager sessions and sockets, other sources and jobs) is readable.
4. **A worktree is not self-contained**: a job's commits write the live clone's `.git`, so "a box
   that holds only the worktree" needs a different job transport (bundles, below).
5. Four of five harnesses can't run dispatched; hermes has no harness at all.

### The subscription

- **Allowed**: the person's own dispatched runs of the unmodified Claude Code CLI on the person's
  subscription with a `claude setup-token` (one year, inference only; the docs' CI use). Today's
  runs already use the subscription, unboxed, through the keychain login.
- **Not**: the subscription behind pi, OpenCode or Hermes, or for anyone else's runs (tenants,
  organization VMs others use): API keys under the Commercial Terms. OpenAI's own advice for
  automation is an API key; Antigravity's terms allow its headless CLI on the person's login, but
  it is a macOS cask: no Linux box, it stays `unavailable`.
- **Limits**: the plan's usage windows are shared with the person's interactive use; "ordinary,
  individual usage" is a soft ceiling: concurrency stays low.
- **The proxy** (in anfsd): the box gets `ANTHROPIC_BASE_URL` (a relay to the proxy) and a per-run
  placeholder token; the proxy swaps it for the setup token and forwards only `/v1/messages*` to
  `api.anthropic.com`, dropping any other credential. The token never enters a box, the allowed
  host can't be used to reach another account, each run is logged and metered. Compared with the
  token in the box (documented, simplest, but stealable for a year and needing direct egress), the
  proxy wins; the token-in-box is the fallback. Honest caveat: the terms bar developers from
  "intermediating" claude.ai tokens; that is aimed at third-party apps, and a proxy for the
  person's own token and own Claude Code is in my reading a secret store, but it isn't spelled out.

### Two box shapes

| | (a) container (pcm, rootless podman) | (b) VM (pmm, debian-13 image) |
|---|---|---|
| Isolation | namespaces, shared kernel (on macOS the podman VM's) | own kernel; strongest |
| Start | ~1-2 s cached (estimate) | ~20 s from a snapshot (19 s measured on Sapphire; mbp2 unmeasured) |
| For | most jobs: a fix in core or stack, bats, Go tests, docs | Docker/podman in the box (Kamal tests into app-host, pcm suites), systemd, KVM (Sapphire only: no nested virtualization on the M1), untrusted input |
| Proxy reach | Linux: the proxy's Unix socket mounted, `--network none`; macOS: an internal podman network plus a relay container anfs owns | qemu `restrict=on` + one `guestfwd` to the proxy (anfs-c3tc step 1) |
| Job in / out | git bundles in, a bundle of the job's branch out, verified by anfsd | the same, over ssh |
| mbp2 (M1, podman machine 4 GiB) | ~2 boxes at once; concurrency is 1 | one VM at a time, 2-4 GiB outside the podman machine |
| Sapphire (Ryzen) | native podman, sub-second | KVM, several VMs, the only host for KVM jobs |

One proxy serves both. **Default: container; a rule picks the VM** (`box: container | vm |
{vm: <image>}` on a role or rule); a host that can't give the box makes the rule `unavailable`.

### Slices

0. **Spike** (no merge): claude 2.1.347 in a podman container on mbp2 with a setup token:
   (a) the token in env; (b) a placeholder plus `ANTHROPIC_BASE_URL` to a stub proxy over a Unix
   socket (Linux) and through the relay (macOS): what headers arrive, whether the swap works;
   `--dangerously-skip-permissions` as non-root; `CLAUDE_CODE_DISABLE_NONESSENTIAL_TRAFFIC=1`.
   Decides base-URL proxy versus the CA path versus token-in-box.
1. **The container box for claude** (runtime, core, anfs-dev): the `anfs-agent` image; anfsd's
   proxy (Anthropic route, per-run placeholders, path allow-list, per-run log); `anfs work` makes
   bundles and takes the job's branch back from one; anfsd runs claude and verify: in the box;
   `box:` in space.yml, opt-in; on mbp2, then Sapphire. One real dispatched fix end to end.
2. **Default and every harness**: `box: container` the default for every dispatched run; `tools:`
   an optional narrowing; opencode, pi and a new hermes harness `available` with API keys through
   the proxy's other routes; claude's per-tool sandbox settings kept only for unboxed hosts until
   none are left.
3. **The VM box**: `agent-vm` from debian-13 (Docker in it, or `app-host` named by the rule),
   pmm's `restrict=on` + `guestfwd`, the same bundles; Sapphire first.
4. **Spend at the proxy**: usage read from responses, a per-run and daily cap there; anfsd's
   `dispatch.json` fed from it. A per-rule egress allow-list (package registries) if jobs need one.
5. **anfs-c3tc's organization VMs** reuse the proxy (GitHub PAT injection, the LGAT pilot).

### Risks

- The base-URL OAuth swap may not work as assumed (slice 0); the CA path or token-in-box remain.
- The terms' "intermediate" sentence (above); the plan's usage windows shared with the person.
- Image drift: tests in the box must see the same toolkit as the host; the image is built from
  the host's sources and rebuilt when they move.
- macOS: the relay's reach to host loopback through gvproxy is unverified; the podman machine's
  4 GiB limits parallel boxes.
- What the box doesn't stop: a run can still spend its budget, write bad code into its own branch
  (the person reviews the merge), and send what it reads to the model (the person's own account).

### Out of scope

Interactive sessions (the person's cockpit); pushes (by hand); GitHub credentials in a box (none
in slices 1-3; anfs-c3tc); macOS-guest boxes for Antigravity; gVisor and Firecracker; LiteLLM.

## Tasks

- [x] T001 audit today's isolation, the subscription and the terms, the two shapes (research)
- [ ] T002 the person's answers (below)
- [ ] T003 slice 0 spike
- [ ] T004 slice 1 container box for claude
- [ ] T005 slices 2-5

**Was needed from the person (decided below):** answer these (each with a recommendation):

1. Model credential in a box: a `claude setup-token` held on the host (1Password via fnox) and
   injected by anfsd's proxy, or the token in the box's environment? *Recommended: the proxy;
   the token in the box only if slice 0 shows the swap fails, and then with egress pinned to
   api.anthropic.com.*
2. Whose account: your subscription for your own dispatched runs; a Console API key with a spend
   cap for any run done for someone else (tenants, shared organization VMs) and for opencode, pi
   and hermes. *Recommended: yes.*
3. Default box: container for every dispatched run, the VM by rule (`box: vm`); no unboxed
   dispatched runs once slice 2 lands, `job: none` probes included. *Recommended: yes.*
4. Inside the box fully permissive (`--dangerously-skip-permissions`, harness defaults), `tools:`
   kept as an optional narrowing; verify: moves into the box. *Recommended: yes.*
5. Network: the proxy only, model inference only, nothing else in slice 1; registries per rule
   later if a job needs them. *Recommended: yes.*
6. Where the proxy lives: inside anfsd (knows each run and its budget), or a separate pcm
   container. *Recommended: inside anfsd.*
7. The job's transport: git bundles in and out (the live clone's `.git` is never writable from a
   box; `anfs work` grows a bundle mode), or a bind-mounted worktree. *Recommended: bundles.*
8. One `anfs-agent` image with the four Linux harnesses, Antigravity staying host-only and
   `unavailable` for dispatch. *Recommended: yes.*

**Decided:** the person, 2026-12-17: all eight recommendations accepted, with these notes.
- Every provider's terms are respected: a subscription is used only where its provider allows
  it for unattended runs (Anthropic's for unmodified Claude Code, the person's own runs); every
  other case an API key. The person has only a Claude subscription today; others (Codex/ChatGPT,
  Google for Antigravity) may be tried for a month later.
- **The proxy is pluggable** (answers the person's "generic or how?"): anfsd's proxy is generic
  (a per-run placeholder swapped for the real credential, forward only to an allow-list of
  endpoints, spend counted); what differs per provider is a plugin the harness's package
  declares (`stack/<harness>`, `meta:` beside `meta.agent`, found with `ppm list --meta`): the
  base-URL variable the harness honours, the upstream and its allowed paths, the auth header,
  token refresh (OAuth refresh for subscription logins), and which credential kinds the
  provider's terms allow for unattended runs. Slice 1 ships the Anthropic plugin only.
- Q7 (bundles) explained to the person and accepted: the box never sees the live repo's `.git`
  (its hooks and config run code on the host later); anfsd hands in a bundle of the starting
  commit and takes back only the job branch's new commits, checked, then fetched.
- Q8: the box image is not `ppm install @ai` (herdr and the interactive extras are for a
  person): it is the harness packages, git, the skills the space declares, and the job's own
  toolchain (the space's packages: open question for slice 2: one image per toolchain, layered
  with `from:`, or installed at box start).
- Boxes are for dispatched (background) runs only; the person's interactive sessions in a space
  are unchanged.
