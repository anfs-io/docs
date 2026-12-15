---
status: draft 2026-12-15 (asked by the person); waits for the person's approval; after the push and the other Mac's repair
objective: Two Macs, one bus: an event on either host (first: a filed report) reaches the other within seconds, and the person is notified; the thin first slice of M8, before the rest of chorus
---

# 03 — One bus across two Macs

## Why (the person, 2026-12-15)

An agent on the other Mac (the LGAT Solana spike) filed a bug report with `anfs report`. It went to
a file on that Mac (`ANFS_REPORT_TO` is not github there, and the agent has no GitHub access), so
nobody saw it. "The multi host chorus plan is going to come in very handy very soon." This plan
moves the smallest useful part of M8 ahead of the rest of chorus (ROADMAP step 7).

**Done when:** an agent on Mac B runs `anfs report ...`; within seconds Mac A shows an OS
notification naming the report, its host and how to read it, and `anfs events ls` on Mac A lists
the event with Mac B as its host. Either Mac can be the one that files. The link survives one
host sleeping or rebooting (it catches up from JetStream), and works with only the tailnet.

## What exists

- Every tool writes events to the per-space log files; `anfs report` writes `report.filed`
  (agents/01). anfsd ships the files to the host's NATS JetStream (stream `ANFS`), once per event id.
- The `chorus` stack (decision 20) installs core/nats, core/anfsd, core/ui and stack/chorus on a
  host. The other Mac runs the bus; this Mac does not yet.
- The design: `notes/multi-machine.md` (layer 3, messages: NATS leaf nodes over the tailnet;
  JetStream KV for claims and leases later). Tailscale worked by hand (the tailnet demo).

## Scope

1. **Leaf nodes in core/nats** (nats.env): a host is a hub (`ANFS_NATS_HUB=true`: a leafnode
   listener on its tailnet address only, never 0.0.0.0) or joins one (`ANFS_NATS_LEAF_URL=
   nats-leaf://<hub's tailnet name>:7422`). The leaf's credentials: one NATS user per joining host,
   its password in 1Password through vsm/fnox (never in a file in a repo); `anfs bus` shows the
   link (up, hub, last seen).
2. **One stream, many hosts**: each host keeps its own `ANFS` stream (it works offline); the hub
   gathers the others' with JetStream sourcing (`ANFS` on the hub sources each leaf's stream over
   the leaf connection's JetStream domain), so the hub holds every host's events and a leaf can
   read the hub's. Decide in the build: sourcing into the hub only (star), or each host sourcing
   every other (mesh of two). Event ids are unique, so nothing is doubled.
3. **The host on every event**: an extension attribute (`anfshost`: the host's short name, from
   `ANFS_HOST` else `hostname -s`), set by the emitter; anfs-io/events gains it (spec 1.3.0, a
   conformance example); `anfs events ls` shows a HOST column when events from more than one host
   are present.
4. **The first reaction: notify** (chorus's notifications, decisions 15/18, starting here): a
   durable consumer `chorus-notify` on the person's host turns `report.filed` (and, cheaply,
   `report.closed`, `site.failed`) from any host into an OS notification (`osascript` on macOS,
   `notify-send` on Linux), with the next command. It ships in stack/chorus (the agent layer),
   needs the bus, so it comes with the chorus stack; which hosts notify is a setting.
5. **Reading a report filed elsewhere**: `anfs report show <id>` on Mac A finds a file report filed on
   Mac B through the event's payload (the report's body is in the event, or the event says where
   it is and `anfs report show --host`), so nothing needs ssh. Decide in the build; the person's
   question is only "can I read it from here".

Not in this plan: the harness layer, dispatch and the inbox across hosts (chorus/03-05), claims
and leases (KV), herdr, tsm (Tailscale stays by hand), Linux hosts (works the same; tested later in
the VM phase).

## Prerequisites

1. The push; the other Mac repaired (`ppm install -r` of the outdated packages, `anfs install chorus`).
2. `anfs install chorus` on this Mac.
3. Both Macs on the tailnet with stable names (by hand, as in the demo).
4. **Needs the person:** which Mac is the hub (the one that's on most); the leaf passwords created
   in 1Password (vsm makes the item; the person approves).

## Tests

- bats: nats.env rendering for hub and leaf, the host extension, the notify consumer with a
  stubbed notifier, `events ls`' HOST column.
- Two NATS servers on one machine (hub and leaf on loopback ports, temp HOMEs): an event published
  on the leaf appears in the hub's stream and is notified; the leaf offline, then back: it catches
  up. No tailnet needed for this.
- Live, with the person: the two Macs over the tailnet; the done-when above.

## Open (for the person)

1. Hub: this Mac or the other one? Recommended: whichever stays on; a third always-on host later.
2. Notify on which events, beyond `report.filed`? Recommended: `report.*`, `site.failed`, and later
   chorus's approvals.
