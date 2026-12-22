---
type: item
id: anfs-g5i69
title: "Evaluate: NVIDIA OpenShell vs our command policy, pmm VMs and pcm boxes (incorporate, lift)"
kind: plan
state: draft
unit: design
needs: person
created: 2026-12-22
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
