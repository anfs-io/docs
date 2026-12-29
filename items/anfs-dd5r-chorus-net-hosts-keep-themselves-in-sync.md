---
type: item
id: anfs-dd5r
title: "anfs-net: hosts keep themselves in sync when a package moves"
kind: idea
state: draft
unit_id: remote-agents
tags: [fleet]
name: field
created_at: "2026-12-16T02:11:07+08:00"
generated: {by: claude-code, at: "2026-12-16T02:11:06+08:00"}
---

# anfs-net: hosts keep themselves in sync when a package moves

## Spec

**The person's idea, 2026-12-16** (the term **chorus-net**: the hosts on one bus). Not designed.

When a source's main moves (a push: `source.updated`, or a release: a pin changes), an event goes
to every host on the chorus-net, and each host's agent (its coordinator, or anfsd itself) brings
the host up to its sources: `anfs src update`, then `ppm upgrade` of what changed, then whatever
needs a restart (`anfs bus restart` after core/nats or core/anfsd moves). The "one command to bring
a machine up to its sources" item is the piece each host runs.

Thoughts to design with:
- **Who publishes:** the host that pushed (a post-push hook, or `anfs src push`), or the hub
  watching GitHub. A push from one host is the natural trigger; the event carries source, branch,
  the new commit and the packages whose versions changed.
- **Pull, not push:** each host decides; the event only says "there's something new". anfsd
  dispatch rules already map events to roles (`dispatch:` in space.yml), so this is a rule plus a
  deterministic runner; an LLM agent only when something fails (a conflict, a failing hook).
- **Safety:** the anfs-ox8c guard (never drop unpushed commits) is what makes an unattended
  `src update` safe; upgrades go through approvals (`approvals: install: person|auto`), the person
  choosing `auto` per host; a host busy (agents running, a lease held) defers; the bus is
  upgraded last and one host at a time (the hub last).
- **Report back:** each host publishes `host.synced` (or `failed` with the step), so the hub (and
  the ui's hosts view, anfs-zj4i) shows which hosts are behind.
