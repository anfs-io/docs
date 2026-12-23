---
type: item
id: anfs-ewjz8
title: "Fleet upgrades: a release on the bus, staggered across nodes, each node's state in the fleet ui"
kind: plan
state: draft
unit: machines
after: [anfs-c1d9b]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T22:50:32+08:00"}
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

**Needs the person:**

1. A staggered rollout with a canary, or every node in its own window independently?
