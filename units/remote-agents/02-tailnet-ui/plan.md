---
status: decided 2026-12-14 with the person (review.md: the design, and one open point: how the phone reaches the aggregating host)
objective: One view of every anfs host, reachable from the phone over the tailnet, with no dashboard listening on a LAN; and how anfs and herdr's machine model fit together
---

# 02 — A unified anfs UI across the tailnet (review)

The person, 2026-12-14: herdr shows many machines as one (desktop and iPhone, over Tailscale);
anfs's UI runs per host on localhost, and exposing it on the LAN is a security problem. Emulate
herdr. Facts on herdr: the research of 2026-12-14 (summarised in "herdr's model" below).

## Decided (2026-12-14, the person)

1. **Every host's anfs UI stays on localhost.** Nothing is bound on a LAN.
2. **Hosts are reached over the tailnet with Tailscale SSH.** One aggregating host gathers the
   others with `ssh host anfs connect`. The machine list comes from `tailscale status --json`,
   by tag (`tag:anfs`).
3. **No herdr integration.** Both of the person's ideas below (anfs enrolling hosts into herdr,
   and anfs riding on `hc connect`) are dropped.
4. **No tsnet, and no peer network of anfs's own.** A hosted cloud.anfs.io, doing what herdr's
   cloud does, is a later roadmap note.

The design: `review.md`. It covers what `anfs connect` exposes, the aggregating host, the
machine list, host ids, the event stream, what tsm must provide, and the plans in order. Still
open for the person: how the phone reaches the aggregating host's UI (`tailscale serve`,
recommended, or an ssh port forward), and review.md's other decisions. Those include what
tagging does to the laptops, and the open-source `tailscaled` on Macs for Tailscale SSH.

## herdr's model (hc 0.1.23, open source; researched 2026-12-14)

- Nothing listens on the network: each core is on a Unix socket in a 0700 directory.
- Machines are added by hand (`hc machine add <ssh host>`); reaching one is `ssh host hc connect`,
  JSON-RPC over the pipe (OpenRPC schema: `hc schema`). ssh does auth and encryption.
- The local core merges remote terminals and events (`box/t3`), keyed by each core's permanent id.
- The phone dials each machine over ssh directly (its own key, or Tailscale SSH); no relay.
- Unreleased on main (Dec 5-12): "herd", an iroh QUIC peer network with admin-signed membership,
  invites, cloud.herdr.dev login and relays; members appear as machines (`net:<id>`). The reason:
  ssh keys and per-machine lists don't scale.

## The recommendation to examine

Every host's UI stays on localhost. One host is published with `tailscale serve` (tailnet-only
HTTPS, the caller's identity in `Tailscale-User-Login`, checked against an allowlist; ACLs decide
who reaches it). It aggregates the others over ssh (`ssh host anfs connect`, stdio JSON, as hc);
the machine list from `tailscale status --json` by tag (`tag:anfs`). From herdr: a stable host id,
an ordered event stream (heartbeat, missed, resnapshot), `anfs schema`, and a plain statement that
reaching the API is the account's power on that host.

## The person's ideas to weigh (2026-12-14)

1. **anfs joins herdr:** with `anfs connect` on every host, anfs could auto-join its hosts to a
   herdr cluster (e.g. `hc machine add` for each tagged tailnet host, or later herd invites).
2. **The other way round:** anfs rides on herdr's transport: `hc connect` carries anfs too (hc's
   `machine.exec`, `file.*`, `doc.get/set` with `on:`), so anfs needs no transport of its own.

## To answer

- What anfs's UI and anfsd expose today (the toolkit API, the listener, events), and what `anfs
  connect` would be.
- Options, each with security, effort, dependencies, and what the phone needs: own ssh fan-out;
  `tailscale serve` + aggregator; tsnet; riding on hc (idea 2); anfs enrolling hosts into herdr
  (idea 1); herd as membership later. Combinations (e.g. anfs's own protocol, and anfs also
  keeping herdr's machine list in step).
- Coupling: herdr is a stack package, optional; core must not depend on it. What can be core, what
  stack/herdr's glue.
- How tsm fits (tags, serve, ACLs), and the machine identity (one id shared by anfs and herdr?).
- A recommendation and the decisions for the person; then plans.
