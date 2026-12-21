---
type: item
id: anfs-u8krt
title: "dvm 0.1: devices join a hub for named spaces: invite, join, approve, with git and public keys only"
kind: plan
state: draft
unit: agents
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T10:27:13+08:00"}
---
# dvm 0.1: devices join a hub for named spaces: invite, join, approve, with git and public keys only

The person and Claude, 2026-12-21. **dvm** (device manager, core) owns `devices/`; people stay
hrm's (anfs-ox8dn). From the integration tiers (anfs-pz4sy) and the JumpCloud evaluation
(anfs-6kaf3, whose eight recommendations stay open unless listed here).

## Decided

**Decided:** (the person, 2026-12-21)

1. A device is `devices/<name>/device.yml`, one folder per definition as the standard has it
   (anfs-tq2dn).
2. The commands are `anfs device invite|join|approve|revoke`: `anfs <resource> <verb>`, with dvm
   doing the work underneath.
3. **Identity on the device, spaces on each join.** The device holds what it is (owner, OS, its
   Tailscale node, its SSH host key fingerprint, its bus public key); each of its `joins:` names
   a hub and the spaces shared through it, with its own state. The inviter is the hub for that
   join. A machine can be a leaf in some joins and a hub in others (Sapphire shares `anfs` with
   this Mac and `cnfs` with a third machine).
4. **The record lives in the source of the spaces it shares**, one record per organisation, as a
   person in two organisations has a record in each. Each organisation sees only its own joins.
5. One source per join in 0.1.
6. **Git is the channel and only public keys move.** No secret travels and no new listener is
   needed: the join is a commit to the organisation's source, the approval another.
7. **Bus leaves switch from shared passwords to per-device key pairs** (NATS nkeys): the device
   makes its own pair and keeps the private half; the hub stores only public keys. A step toward
   anfs-ceeb's accounts.
8. **The bus is filtered by space** (anfs-zzmqe's gap 2) as part of 0.1: a join's spaces become its
   permissions, only `anfs.<space id>.>` for the spaces named; nothing passes through by accident.
9. Sapphire is the first device, then node2 and bp1: each is already on the tailnet and the bus,
   so joining records what exists and moves its leaf to its own key.

```yaml
# devices/third/device.yml, in cnfs's source
owner: someone                 # an hrm handle, or the organisation for its own hosts
os: linux
identities:
  tailscale: <node id>
  ssh: <host key fingerprint>
  bus: <nkey public key>
joins:
  - hub: sapphire
    spaces: [cnfs]
    state: active              # invited, joined, active, revoked
```

## The flow

1. **Invite, on the hub:** `anfs device invite third --owner someone --spaces cnfs` writes the
   record with the join `invited` and prints one line for the device: `anfs device join <code>`
   (the code names the source, the device and a one-time nonce; it is not a credential).
2. **Join, on the device:** `anfs device join <code>` gathers its facts (OS; its Tailscale node
   through tsm; its SSH host key fingerprint; the first posture checks), makes its bus key pair,
   writes the public facts into its record with the join `joined`, commits and pushes.
3. **Approve, on the hub** (or from the inbox and the ui): `anfs device approve third` checks the
   record and posture, sets `active`, approves the node on the tailnet through tsm, adds the
   public key with the join's space permissions to the hub's NATS config and reloads. Each step
   is an event.
4. **Revoke:** `anfs device revoke third` (one join, or all): its key and permissions leave the
   hub's config, the node leaves the tailnet.

Assumed in 0.1: the device is already on the tailnet and can push to the organisation's source
(true of Sapphire, node2, bp1, and of a person at tier 4 or above). A device new to the tailnet is
tsm's step first; `anfs join <invite>` for a new laptop (tailnet, sources, hooks) comes later.

## Layering

Core: dvm, the records, the events, the nats changes (nkey users, space permissions per join),
the recorder's space filter (runtime). Stack: tsm's adapter for the tailnet steps (node facts,
approval, removal). Core names no provider.

## Open, not decided

1. anfs-6kaf3's recommendations: the field list beyond the sketch, posture checks failing as
   a warning first or a refusal from the start (Claude: a refusal), the first checks, what gates
   what, the never-list.
2. Offboarding across hrm and dvm (`anfs leave`, dvm reacting to `person.revoked`, or both).
