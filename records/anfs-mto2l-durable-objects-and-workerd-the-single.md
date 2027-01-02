---
type: item
id: anfs-mto2l
title: "Durable Objects and workerd: the single-owner pattern for anfsd, the product only at the edge"
kind: idea
state: draft
unit_id: 4oxn1ouk65
needs: person
tags: [performance, deferred]
name: hollow
created_at: "2026-12-26T23:11:56+08:00"
generated: {by: claude-code, at: "2026-12-26T23:11:52+08:00"}
---

# Durable Objects and workerd: the single-owner pattern for anfsd, the product only at the edge

Cloudflare's Durable Objects (and workerd, its open-source runtime, which runs them on one host
only) against anfs: what to borrow and where the product itself would fit. Kept in view: nothing is
built until the person takes it up.

## What a Durable Object is

One instance per id, single-threaded, with its own strongly consistent storage (SQLite), alarms
for timers, and WebSockets that can sleep between messages; every request for an id goes to the one
place it lives. Self-hosted workerd keeps the model, not the global placement.

## What anfs already has in that shape

| anfs today | The Durable Object version |
|---|---|
| One coordinator per space (`agm session show/release`) | one instance per space id: never two holders |
| One dsm index per store (`~/.cache/dsm/<store id>.sqlite3`, one writer) | per-id SQLite, its only writer |
| Approvals that expire; waits on a usage limit; a wake on an `after:` item done (anfs-y4jla's top items) | alarms, and an instance that sleeps until an event |
| The ui's live views of sessions and runs | WebSockets that sleep between messages |

## Recommendations

1. **Borrow the pattern inside anfsd, on nats:** one owner per id (space, store, run, approval), its
   own state, its own timers, every write through it. JetStream key-value (compare-and-swap per
   key) and durable consumers give the parts locally. Measure first: where single-writer ownership
   would remove locks, retries or rescans (the coordinator's hold, the index's rebuilds, waits'
   polling). Rec: yes, when anfsd's waits and approvals are next worked on.
2. **The product only at the edge**, where one point of truth must be reachable with no host up:
   - a webhook inbox for the GitHub Apps (anfs-bjxsp): one object per organisation keeps GitHub's
     events until anfsd fetches them over the tailnet; the strongest case;
   - a remote emergency stop and spend caps (anfs-y4jla): one flag per organisation every fleet
     host checks;
   - coordination across sites, only if nats over the tailnet ever falls short.
   Rec: evaluate with the webhook inbox, when the GitHub Apps exist.
3. **Not in the core:** a JS/TS runtime and a Cloudflare dependency (or workerd without placement)
   don't fit a local-first Ruby and bash toolkit. Rec: yes.

**Needs the person:** kept in view (kiv, 2026-12-26): taken up when anfsd's waits or the GitHub
Apps' webhooks are worked on.
