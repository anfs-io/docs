---
type: item
id: anfs-xfuc
title: "Always-on agents per host: a resident daemon wakes headless runs; a lead reaches hosts over the bus"
kind: plan
state: draft
unit_id: 4oxn1ouk65
tags: [fleet]
name: mustard
created_at: "2026-12-16T21:56:24+08:00"
generated: {by: claude-code, at: "2026-12-16T21:56:24+08:00"}
---

# Always-on agents per host: a resident daemon wakes headless runs; a lead reaches hosts over the bus

## Spec

The person, 2026-12-16 (prompted by linger, anfs-bfq9): soon agents run on hosts not as a
person's user but simply on, able to change that machine. The options weighed:

1. **A central agent host that reaches out** (ssh over the tailnet; Tailscale SSH scoped by owner
   tag): hosts stay thin, credentials in one place; but the hub is a single point and every host
   trusts its key.
2. **A resident daemon per host that wakes an agent on demand**: anfsd as a **systemd system
   service under a dedicated user** (`anfs-agent`, not the person's or the org's login; no linger
   needed), listening on the bus; a dispatch rule starts a headless run on an event (container
   failed, report filed, a message to the space's lead). Immediate, local, no idle cost; each host
   needs the tooling and credentials. Today's 2 invalid dispatch rules are this, half-built.
3. **Scheduled runs**: systemd timers (catch up on missed runs, journal output) for routine work
   (upgrades, `ppm validate installed`, news gathering): option 2 with a clock as the trigger.
4. **Long-lived interactive sessions** (Claude Code over Remote Control, as sapphire-main and
   Rws-sg-main today): the person's cockpit; tied to one login and kept alive by hand; doesn't
   scale to many hosts or owners.
5. **Cloud agents** (scheduled cloud runs): no host, but no tailnet: GitHub-level work only.

**Recommendation (agreed in principle, 2026-12-16):** "always on" is a small daemon, never an
idle model session. 2 + 3 as the base on every host; 1 only through the bus: a space's lead
(anfs-m2a6) on a central host asks a host's agent by message, not raw ssh; 4 stays the person's
cockpit. Every run under a budget, its result an event on the bus.

Depends on: anfs-6gjf (the daemon, dispatch working), anfs-zm2r (sudo scope for the agent user),
anfs-c3tc (credentials: service account or proxy; deferred), anfs-ceeb (bus accounts per owner),
anfs-m2a6 (leads), anfs-bfq9 (linger, for anything left as a user service). To design: the agent
user and its home, which harness runs headless (Claude Code `-p` / Agent SDK, others), budgets
and kill switches, what a run may change without the person (the approvals policy), and audit.
