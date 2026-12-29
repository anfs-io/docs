---
type: item
id: anfs-x8pq
title: "bus: a 1Password/Touch ID timeout reads as 'no password for this host'"
kind: bug
state: done
unit_id: remote-agents
created_at: "2026-12-16T05:30:14+08:00"
closed_at: "2026-12-16T07:14:35+08:00"
generated: {by: claude-code, at: "2026-12-16T05:30:14+08:00"}
---

# bus: a 1Password/Touch ID timeout reads as 'no password for this host'

## Spec

Seen on Sapphire 2026-12-16 after `anfs bus restart`: the leaf said "no password for this host at the
hub (the secret ANFS_NATS_LEAF_SAPPHIRE: vsm secret add ANFS_NATS_LEAF_SAPPHIRE): not joined" while
the secret was in vsm all along: `fnox get` timed out waiting for Touch ID. core/nats's bus.sh
(`anfs_bus_secret`, ~line 94) maps every `fnox get` failure to "no password", and the hint
`vsm secret add` would make a NEW password that no longer matches the hub's (a link broken for good).

Expected: tell "not found" from "could not read" (fnox's exit/stderr: locked, timed out, no provider):
the latter says "could not read the secret (1Password locked or Touch ID not approved?): unlock and
`anfs bus restart nats`", and never suggests `vsm secret add` unless fnox says the secret is absent.

## Log

### 2026-12-16

- state: ready → done (claude-code): core 54563ce: fnox's not_found is no password; any other failure is 'could not read the secret ... unlock, then anfs bus restart nats' (ANFS_NATS_UNREAD), never vsm secret add
