---
type: item
id: anfs-ewjz8
title: "Fleet upgrades: a release on the bus, staggered across nodes, each node's state in the fleet ui"
kind: plan
state: ready
unit_id: vyc5p2ov6a
blocked_by_ids: [anfs-c1d9b]
created_at: "2026-12-23T22:50:32+08:00"
generated: {by: claude-code, at: "2026-12-23T22:50:32+08:00"}
needs: person
tags: [fleet]
name: hilltop
---

# Fleet upgrades: a release on the bus, staggered across nodes, each node's state in the fleet ui


After anfs-c1d9b (core's machine care). Raised by the person (2026-12-23): fleet nodes, linked over
Tailscale, learn of a release on the bus and upgrade when they have a moment, pausing new work,
finishing what runs, with telemetry.

## Proposal (Claude's)

- The hub tells the nodes: vrm's `release.frozen` (already emitted on the releasing machine's
  bus) reaches every node through anfsd's link (hub and leaves, over the tailnet: built, never run
  across two real machines; Sapphire is its first test). A fleet-only node has no bus: it checks
  the tap on its timer instead (anfs-c1d9b).
- Each node runs core's sequence in its own window, by its own policy, set in its entry in the
  organisation's source (anfs-e1qgw).
- A staggered rollout: one node first (the canary), the rest after it reports healthy; a failure
  stops the rollout and says where.
- The fleet ui: each node's version, its last upgrade, its state (waiting for its window,
  draining, upgrading, healthy, rolled back), from the events.
- Related: anfs-gu7u9 (federation), anfs-e1qgw (the fleet in the organisation's sources).

**Decided:** (the person, 2026-12-23) no automatic canary or staggering ("not too clever"); the
breaking change is what matters:

- A release says whether it is breaking: vrm marks it (at `vrm cut`, e.g. `--breaking`, kept in
  the release's record, its notes and `release.frozen`'s data).
- A release that is not breaking: each node by its own policy (anfs-c1d9b: told, installed only
  when the person says).
- A breaking release: no node upgrades alone. A node asked to says the fleet's release is
  breaking and its nodes upgrade together, and asks "are you sure?" (`-y` for a deliberate one).
- The fleet's manager (the person) organises it, by hand: a fleet command sends a stand-down to
  every node over the bus (each finishes the work running, then pauses: anfs-c1d9b's drain), the
  fleet ui shows who has stood down, then a second command sends the upgrade to all at once, and
  each node resumes after its health check (only a pause the stand-down made).
- The nodes are told of a breaking release when it appears, with what breaks (the notes).

## Log

### 2026-12-23

- state: draft → ready (claude-code)

**Needs the person:** (raised 2026-12-25, kept in view by the person: "I need to be in a different headspace") the fleet's update policy: the person: "follow Tailscale". Tailscale has two kinds: the policy file, central and binding, and device settings, a tailnet default each device may change unless the admin locks it. Proposed: the fleet's update policy binding on every member (check, install, quiet hours, the breaking stand-down), a member's machine.yml update settings ignored and shown "set by the fleet", a host in no fleet keeps its own, an install by hand still allowed within the policy. A yes reverses anfs-x3638's "each host's settings are its own" for members.
