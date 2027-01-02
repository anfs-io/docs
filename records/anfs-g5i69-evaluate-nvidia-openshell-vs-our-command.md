---
type: item
id: anfs-g5i69
title: "Evaluate: NVIDIA OpenShell vs our command policy, pmm VMs and pcm boxes (incorporate, lift)"
kind: plan
state: draft
unit_id: uotja1xh2r
needs: person
tags: [security]
name: bonfire
created_at: "2026-12-22T22:24:23+08:00"
generated: {by: claude-code, at: "2026-12-22T22:22:31+08:00"}
---

# Evaluate: NVIDIA OpenShell vs our command policy, pmm VMs and pcm boxes (incorporate, lift)


## Spec

The person, 2026-12-22 (relayed by the calling agent): evaluate NVIDIA's "secure shell" for AI
agents, released roughly October-November 2026: what it isolates and how, on which OSes (macOS
matters), with which harnesses, maturity and licence; how it compares to our command policy
(anfs-m1y4f), to agents always in a pmm VM with the code shared in, and to podman containers;
adopt, integrate, lift or pass; what it changes in anfs-ca45b and anfs-zu0n9. Context: the person
now thinks command policy is a leaky bucket and wants real isolation. Focus: incorporate, lift.

## Plan: the evaluation

The research, with mechanisms, numbers and sources:
[anfs-g5i69-evaluate-nvidia-openshell-vs-our-command.research.md](anfs-g5i69-evaluate-nvidia-openshell-vs-our-command.research.md).

### Verdict

The project is OpenShell (ai-openshell/openshell, Apache-2.0, Rust, CNCF since late 2026, v0.1.13,
weekly releases, 162 contributors). It is, almost line for line, the box anfs-i7wc decided on
2026-12-17 and anfs-c3tc wrote down: the agent in a container or microVM with no network, one
channel to a trusted supervisor outside it, egress allowed per host and per calling binary,
credentials as placeholders the supervisor swaps only for allowed endpoints, fail closed. It never
matches command lines, which is why it holds where anfs-m1y4f's audits found the policy cannot.
On macOS it confines nothing on the host: Linux enforcement runs in the podman machine or a
libkrun microVM (the native App Sandbox driver is alpha). Recommendation: do not build anfs-i7wc's
box and proxy ourselves before a spike with OpenShell as anfsd's box; lift its mechanisms either
way; demote the command policy from a security control to a guard rail.

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Process boundary | container or microVM per sandbox, non-root, no caps, seccomp | none built; pmm, pcm exist (anfs-i7wc slices 1, 3) | large | integrate (spike) | shipped, our design |
| Network egress | no NIC; seccomp hands every connect and DNS to the supervisor; per binary, L7 per method and path | Bash sandbox no network; claude's own process open (anfs-i7wc) | large | integrate, lift | the strongest piece |
| Credentials | providers: placeholder in, real value added per endpoint and binary | anfs-c3tc (deferred), anfs-i7wc proxy (not built) | large | integrate, lift | same design, built |
| Filesystem | Landlock lists, protected baseline | Claude Code's Bash sandbox, 7 denyRead paths | medium | lift | allow-list, not block-list |
| Policy source | supervisor's store, outside the box; global policy replaces | four YAML layers the agent can write (anfs-m1y4f round 2) | large | lift | inputs out of the agent's reach |
| Policy changes | advisor: agent proposes, human approves; prover vs a boundary | machine ceiling, approvals in the inbox (anfs-m1y4f, anfsd) | medium | lift | proposals to our inbox; ceiling proved |
| Command policy | none | anfs-m1y4f | n/a | keep as guard rail | not a security control |
| Code in and out | upload/download copies; bind mounts opt-in, warned | bundles decided (anfs-i7wc Q7); pmm 9p volumes | small | ours | bundles are better |
| macOS host | not confined; Linux VM underneath; App Sandbox driver alpha | person's sessions on the host | n/a | watch | the alpha driver |
| Subscription for Claude Code | API key profile only | decided: setup token via proxy (anfs-i7wc Q1) | small | spike | a custom profile, unsure |
| Spend, approvals, inbox | none seen | anfsd (anfs-f03d) | n/a | ours | stays anfsd's |
| Multi-user, k8s, OIDC | workspaces, Helm, Cedar | organisations (anfs-2a522) | n/a | ignore now | not our scale |

### Ideas to lift

1. The supervisor outside, the runtime inside: the box holds nothing that decides. Lands in
   anfs-ca45b as ring 0's shape for agent runs.
2. Egress tied to the calling executable from `/proc`, not argv. anfs-i7wc's proxy.
3. Placeholder credentials resolved at the proxy per endpoint and binary, fail closed on a
   misdirected one. anfs-c3tc, anfs-i7wc.
4. Fail closed at start: the agent does not run until the boundary is confirmed. anfsd.
5. The advisor loop: a blocked agent proposes one narrow rule, the person approves in the inbox.
   anfsd's inbox (anfs-yaem).
6. A boundary check: a policy proved to stay within a ceiling (the machine's). anfs-m1y4f's
   "the machine sets the ceiling".

### Our distinct ground, and where we are behind

Ours: git bundles as the only way out (no live `.git` in the box), anfsd's budgets, breaker and
approvals, the subscription path, spaces and organisations as code. Behind: everything that
confines a run; today a dispatched claude runs on the host as the person.

### Risks

0.x and fast-moving (two repo moves in three months); a large new trusted base we did not write;
TLS inspection breaks pinned clients; local gateways treat every user as admin; telemetry on by
default; the subscription behind a proxy (anfs-i7wc's open terms question); the Mac host itself
stays unconfined.

### What it changes in anfs-ca45b and anfs-zu0n9

- anfs-ca45b: its point 5 holds, and gets sharper: the box is the security boundary, and what
  crosses in (mounts, sockets, credentials) is decided outside it. Ring 0 for agent runs becomes
  anfsd plus the box's supervisor (ours or OpenShell's); the command policy moves out of ring 0.
  Open question 2 (the core under its own user on macOS) matters less if the agent is the one
  moved into a box.
- anfs-zu0n9: from "enforce the merged command policy in each harness" to "every run in a box;
  harness permission settings are convenience". The policy's enforceable parts become box
  configuration: paths, egress hosts per binary, credentials per endpoint.

**Needs the person:**

1. Treat the command policy (anfs-m1y4f) as a guard rail, not a security control: keep the branch's
   tested default for the person's host sessions, stop auditing it for completeness, and put
   security in the box. Recommendation: yes.
2. Before building anfs-i7wc slice 1 ourselves, a spike (no merge): OpenShell pinned to v0.1.13,
   Podman driver on Sapphire and on the Mac's podman machine, one dispatched claude run driven
   from anfsd through sdk-go, the job in and out as bundles via upload/download. Options: (a) the
   spike; (b) build our own box as planned; (c) both, compared. Recommendation: (a), then decide.
3. In the spike, try Claude Code's subscription through a custom provider profile
   (`CLAUDE_CODE_OAUTH_TOKEN` as a bearer placeholder); if it fails, the API key path for spikes
   only. Recommendation: yes.
4. Where OpenShell runs: (a) gateway on the host (Linux: pcm container; Mac: host binary with the
   podman machine); (b) inside a pmm VM image that bakes the gateway, so nothing of it runs on
   the Mac host; (c) the MicroVM driver. Recommendation: (a) on Linux, (b) on the Mac.
5. "Agents always in a pmm VM": keep it as the outer wall, but not as the whole answer; a VM
   without the egress proxy and placeholder credentials still has open network and whatever
   tokens it holds, and a 9p share of the live clone undoes the bundle decision. Recommendation:
   yes, the VM with a box or proxy inside, code by bundle.
6. Lift ideas 1 to 6 into anfs-ca45b, anfs-i7wc, anfs-c3tc and anfs-zu0n9 whatever the spike
   decides. Recommendation: yes.
7. Rescope anfs-zu0n9 as written above. Recommendation: yes, after the spike.

### Follow-ups proposed (not filed)

- plan, agents: spike OpenShell as anfsd's box (recommendations 2 to 4).
- plan, design: anfs-ca45b's ring 0 for agent runs rewritten around a box and its supervisor.
- idea, machine-images: a pmm image with the OpenShell gateway and Podman driver.

### Follow

For anfs-pu32: "follow OpenShell: the box we designed in anfs-i7wc, shipped; watch 0.2 and API
stability, the macOS App Sandbox driver, subscription support for Claude Code, and its first
independent security review." Proposed, not written there.

### Sources (read 2026-12-22)

- https://github.com/ai-openshell/openshell (README, LICENSE, MAINTAINERS.md, providers/claude-code.yaml)
- https://docs.nvidia.com/openshell/latest/about/architecture
- https://docs.nvidia.com/openshell/latest/about/support-matrix
- https://docs.nvidia.com/openshell/latest/how-it-works/sandboxes/runtimes
- https://docs.nvidia.com/openshell/latest/how-it-works/policies/advisor
- https://docs.nvidia.com/openshell/latest/how-it-works/providers/overview
- https://github.com/ai-openshell/driver-macos-appsandbox
- https://blogs.nvidia.com/blog/secure-autonomous-ai-agents-openshell/
- The rest in the research attachment.

**Decided:** (the person, 2026-12-22) yes to all seven recommendations. The spike runs OpenShell in
podman on the Mac first; if that does not work, on a pmm Debian VM on this Mac; if that does not
work, on the RPi or node2.

## Spike (2026-12-22)

**Where it ran: option 1, podman on this Mac**, but not by OpenShell's own macOS route. Its Mac
install (Homebrew: the gateway on the host, the Podman driver against the podman machine) cannot
work at v0.1.13: the release ships no compute driver for any platform (they moved to
ai-openshell/desktop, which has no releases; only a v0.1.14-pre.2 deb carries one). So the Linux
gateway runs **inside the podman machine**, as a pcm container, with the Podman driver built from
desktop against exactly v0.1.13. Nothing of OpenShell is on the Mac host: no binary, no service.

What it is: `containers/openshell` in the extensions repo, branch `openshell-spike`, worktree
`~/work/openshell-spike` (commit aaa5d02, not pushed): the gateway and CLI from the v0.1.13
release (checksum-checked), `openshell-driver-podman` built from desktop `d56d7f0` with its
OpenShell crates moved to v0.1.13's commit `18fae6bd` (`cargo update --precise`; it compiles
unchanged), supervisor and sandbox images `quay.io/ai-openshell/{supervisor,sandbox}:0.1.13`; an
agent image (Debian 13, git, Claude Code 2.1.353 at `/usr/local/bin/claude`, user `agent`); the
spike's policy, two provider profiles and `spike/job.sh`. `pcm validate` passes; the bats file
`containers/openshell/tests/resource.bats` passes (5 tests). The gateway is up now (`pcm ps
openshell`, healthy); no sandboxes left.

| Step | Result | Evidence |
|---|---|---|
| Gateway + Podman driver in the podman machine | works | `Connected to Podman cgroup_version=v2 rootless=true`; `openshell status`: 0.1.13, Connected |
| A sandbox from our own image | works, Ready in ~3 s | workload `network=none`, supervisor beside it; uid 1000, CapEff 0, NoNewPrivs 1, seccomp filters 6 |
| Landlock | enforced (`hard_requirement`) | `/`, `/etc`, `/usr` not writable or listable; the machine's kernel (6.16, Fedora CoreOS) has Landlock |
| Egress denied by default | works | only `lo` in the box; `curl https://example.com` and `api.anthropic.com` refused (exit 7); DNS answers synthetic 198.18.x only |
| Credential by proxy (a dummy bearer, profile bound to postman-echo.com `/headers`, curl only) | works | in the box `SPIKE_TOKEN` is a 54-char `openshell:` placeholder, not the value; the echo server got the real value (sha256 matched); `/get` on the same host 403 `policy_denied`; httpbin.org refused; bash's `/dev/tcp` to the allowed host refused (binary not curl) |
| Claude Code inside, custom profile `claude-code-oauth` (`CLAUDE_CODE_OAUTH_TOKEN` as `Authorization: Bearer`, api.anthropic.com, `/usr/local/bin/claude` only) | works up to the token | with a dummy token Anthropic answers `401 OAuth access token is invalid` (claude's settings, policy_limits and `/v1/messages` all ALLOWED in the OCSF log); TLS inspection is transparent to claude (OpenShell sets `NODE_EXTRA_CA_CERTS`, `SSL_CERT_FILE`); curl with the same placeholder to api.anthropic.com refused |
| The job in and out as git bundles | works, 5 s end to end | `job.sh <repo> script`: a bundle of HEAD uploaded, cloned in the box, one commit, `git bundle create base..job` downloaded, `git bundle verify` okay, fetched to `job/<name>`; the box never had the repo's `.git` |
| A real Claude run on the subscription | **not run: needs the person's setup token** | below |
| Gateway restart | sandboxes survive | once the credential key is persisted (below) |

What it took (the failures, each fixed in the resource):

1. No driver in v0.1.13: built from source (~10 min of Rust in the podman machine, two jobs and
   a 1.8 GiB cap so the live services there are not starved; a 4.6 GB build-cache image,
   `localhost/openshell-driver-build:spike`, stays for rebuilds).
2. SELinux in the machine denies a container the podman socket: `security_opt: label=disable`
   (declared under `x-pcm.privileges`), with `network_mode: host` (the supervisors dial the
   gateway on the machine's loopback).
3. The driver's control socket cannot be chmod-ed on the Mac's virtiofs share (EINVAL): sockets on
   a tmpfs (`XDG_STATE_HOME`).
4. The driver extracts the sandbox binary and hands podman its path as a bind source: the data dir
   must have the same absolute path in the gateway container and the machine (as dockge does).
5. That tmpfs also held the credential key-encryption key by default, so a gateway restart made
   every stored credential unreadable and failed both sandboxes (`encrypted with a different
   key-encryption key`): `key_encryption_key_path` now with the database.
6. Upload and download need `ssh` in the CLI's container (`openssh-client`); uploads land only
   under the workdir (`/sandbox`), not `/tmp`.
7. pcm: `pcm build` does not set `PCM_PODMAN_SOCKET` (only `up`, `run`, `validate` do), so a
   resource that mounts the socket fails validation on build; set by hand for the spike. A pcm
   bug, not yet reported.
8. OpenShell's profile lint wants `header_name` even for `auth_style: bearer`.

**The macOS story.** On the Mac OpenShell confines nothing of the host, as the evaluation said;
what it does confine, it confines inside the podman machine's Linux kernel, and that works:
Landlock, seccomp, `network=none` and the supervisor's proxy all hold there. Its documented Mac
route (host gateway, Homebrew) is the wrong shape for us anyway: the gateway, its database and
every stored credential would live on the Mac as the person. In the machine instead, the Mac holds
only pcm's resource and its data dir (`~/.local/share/pcm/volumes/openshell`: the gateway
database, PKI, the credential key, `xfer/`); the images (~1 GB, plus the build cache) are in the
machine. The cost: the 4 GiB machine is shared with the live services (a sandbox pair idles at
~25 MB, the gateway ~60 MB), and the gateway is unauthenticated on the machine's loopback, so any
container on the machine's host network could call it (mTLS is the fix before real use). This is
recommendation 4's option (a) moved into the podman machine, not option (b) (a pmm VM), and it
was enough: option 2 was not needed.

Not done: the sdk-go sketch for anfsd (the CLI in the container did everything; sdk-go is
next); policy advisor, prover, mTLS; Sapphire.

What waits on the person, one step: a real subscription run. On the Mac, `claude setup-token`
(a browser login; it prints a one-year, inference-only token), then, typing the token at the
prompt, never on a command line:

```sh
read -rs T && printf %s "$T" | podman exec -i openshell_gateway_1 sh -c \
  'read -r CLAUDE_CODE_OAUTH_TOKEN; export CLAUDE_CODE_OAUTH_TOKEN
   openshell provider create --name claude --type claude-code-oauth --credential CLAUDE_CODE_OAUTH_TOKEN'; unset T
PCM_CONTAINERS_HOME=~/work/openshell-spike/containers \
  ~/work/openshell-spike/containers/openshell/spike/job.sh <a scratch repo> claude
```

The token then lives only in the gateway's encrypted store; the box gets a placeholder. The run's
result (a commit on `job/<name>`, or the error) settles recommendation 3.

## Log

### 2026-12-27

- Its unmerged branch (aaa5d02) moved from work/ to ~/.local/share/anfs/jobs/g5i69/extensions (navy's cleanup, 2026-12-27): kept for this item, not merged.
