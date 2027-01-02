---
type: item
id: anfs-zm2r
title: "Review sudo for organization users on their own machines (passwordless, scoped, or none)"
kind: idea
state: draft
unit_id: v2w88ouq21
tags: [fleet, security]
name: stool
created_at: "2026-12-16T17:26:13+08:00"
generated: {by: claude-code, at: "2026-12-16T17:26:12+08:00"}
---

# Review sudo for organization users on their own machines (passwordless, scoped, or none)

## Spec

The person, 2026-12-16: review sudo for organization users. In the end it is their machine
(RWS's Raspberry Pis; an organization's VMs, anfs-j9p7), so they may well have full control over
it.

What prompted it: bp1's unattended upgrade (anfs-jw4h) can't run its sudo steps (the user `rws`
needs a password for sudo), so steps like stack/1password's sshd AcceptEnv drop-in wait for a
person; install.sh asks for sudo "only when something is missing" and works without passwordless
sudo by design.

To weigh: full passwordless sudo for the org's user on its own host (simplest; agents can finish
upgrades unattended; an agent in the org's account then has root there) vs. scoped sudoers rules
(apt, systemctl, the sshd drop-in: what anfs actually needs, listed from the packages' `system:`
steps and hooks) vs. none (a person approves each, today's state). Per host kind: the person's
Macs (theirs), an org's physical host (the Pis), an org's VM (disposable: passwordless is cheap);
and with agents inside (the credential proxy, anfs-c3tc, assumes the agent can't read secrets;
root can). Where it's declared (an org source's package, a pmm machine's provisioning, onboarding).
