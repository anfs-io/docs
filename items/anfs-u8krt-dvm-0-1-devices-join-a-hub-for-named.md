---
type: item
id: anfs-u8krt
title: "dvm 0.1: devices join a hub for named spaces: invite, join, approve, with git and public keys only"
kind: plan
state: draft
unit: agents
needs: person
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
2. The commands are `anfs device list|show|invite|join|approve|revoke`: `anfs <resource> <verb>`, with dvm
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

## Deferred

**Decided:** (the person, 2026-12-21) deferred past 0.1: anfs-6kaf3's recommendations (fields beyond
the sketch, posture's failure mode, the first checks, what gates what, the never-list), and
offboarding across hrm and dvm. 0.1 is dvm up and running.

## 0.1 delivered (2026-12-21)

Core 4a32529, runtime 39306e2, stack 68d7738 (all on main, not pushed).

- **core/dvm 0.50.0** (lockstep): `anfs device list|show|invite|join|approve|revoke`, `dvm lint`,
  `dvm help tailnet`; the definition type `devices/`; the `dvm` skill; README; AGENTS.md "dvm:
  devices" and the bus section's joins paragraph; docs/concepts and reference rows.
- **core/nats**: `bus.sh` renders from `dvm __bus`: a device with an active join is an nkey user
  (leaf connections only) whose permissions are its joins' spaces and the recorder's consumers of
  them; a device gets an nkey remote per joined hub; link.env gains `ANFS_NATS_SOURCE_SPACES`
  and `ANFS_NATS_HUBS`; `ANFS_NATS_JOINS=off` and no dvm both render as before, byte for byte.
- **core/anfsd**: `anfs bus reload nats` (render, SIGHUP; a restart when the leaf listener's
  shape changes, which NATS cannot reload; anfsd restarted when link.env changed).
- **runtime**: the hub sources a joined leaf filtered to its spaces (a subject transform per
  space); a device runs a recorder per joined hub and space (`anfsd-recorder-<host>-<space id>`,
  inbox prefix `_INBOX.<host>`). Unreleased (CHANGELOG).
- **stack/tailscale 0.7.0**: `~/.local/lib/dvm.d/tailscale/tailnet` (facts from `tailscale
  status --json`; approve and remove through Tailscale's API with `TS_API_KEY`, from the
  environment or fnox; 69 without it). Never `tailscale up/set/serve`.
- **Proved without real hosts**: `packages/dvm/tests/dvm.bats` (11: the flow between temp-HOME
  hosts over bare git remotes), `packages/dvm/tests/bus.bats` (real nats-server 2.15.1 on
  loopback: alpha hub of bravo for acme/ops, bravo hub of charlie for globex/lab, so a leaf in
  one join and a hub in another; a space not shared does not pass, by sourcing and by consumer
  requests refused; revoke drops the link; a password leaf survives the hub's restart;
  `ANFS_NATS_JOINS=off`), nats.bats (2 new), anfsd bus.bats (1 new), runtime `TestJoinSpaces`,
  stack `tailnet.bats` (3). `go test ./...` and `go vet ./...` pass; layering.sh passes for
  core and runtime with no new allow lines.

Found on the way: NATS 2.15 refuses `nkey` and `permissions` in `leafnodes.authorization`, so the
device users live in the main `authorization.users` (leaf connections only, local users
STANDARD only), and moving the leaf users there cannot be reloaded: the hub's first device
restarts its NATS once (reload does it). Narrow leaf permissions also need the leaf's own
`$JS.<leaf>.API.>` for the hub's sourcing.

## Proposals (choices made in 0.1, for the person)

1. The invitation code is `<source>/<device>/<32 hex nonce>`; only `sha256:` of the nonce is in
   the record, removed at join.
2. A device's name is its bus host name (`ANFS_HOST`); join refuses another host's invitation.
3. Posture is a `posture:` block of facts (`checked`, `disk_encrypted`, `os_version`) gathered at
   join; approve shows it; nothing gates on it (`DVM_POSTURE=off` skips it).
4. The tailnet adapter is found at `~/.local/lib/dvm.d/<package>/tailnet` (the `.d` standard);
   `DVM_TAILNET` overrides, `off` takes none; exit 69 is a warning, not a failure.
5. Revoke removes the tailnet node only when no join of the device is active in any record the
   hub can read (`DVM_NODE_REMOVE=last|never`, `--keep-node`).
6. The bus key's private half is `~/.local/state/dvm/bus.nk` (0600), one per device across
   organisations.
7. **Never stranded**: a host in the hub's `ANFS_NATS_LEAVES` keeps its password user beside its
   device user until the person takes it out of the list; only then is the space filter fully
   enforced for it.
8. The hub trusts itself towards the leaf (`$JS.<leaf>.API.>` subscribe). Residual: `$JS.S.>`
   publish lets a leaf send into the hub's source deliveries if it guesses their subjects.
9. A leaf's switch to filtered sourcing re-sources its stream; copies older than the 24 h
   duplicate window land again in the hub's stream (the recorders skip them by id).
10. Gap 3 of anfs-zzmqe (foreign events) is not addressed in 0.1.
11. Device events are host-scoped: `io.anfs.device.{invited,joined,approved,revoked}`,
    `device.node.{approved,removed}`, `device.bus.applied`.

## Runbook: Sapphire, node2, bp1 (not run: the person's)

**Needs the person:** run these on the hosts (nothing here was run on a real host), and answer the
proposals above.

Headline: **new anfsd first on both ends, then invite → join → approve on mbp2, reload on the
device, and only then take it out of `ANFS_NATS_LEAVES`; `ANFS_NATS_JOINS=off` undoes it.**

0. **anfsd with the runtime change on mbp2 and on the device** (the next lockstep release, or a
   build from runtime main as `ANFSD_BIN`), then `anfs bus restart anfsd`. An old anfsd on the
   device would ask for the unfiltered `anfsd-recorder-<host>`, which the device user refuses; an
   old hub would source the device unfiltered.
1. **Install** on mbp2 and the device: `ppm install core/dvm`; on mbp2 also stack/tailscale
   0.7.0 (`ppm install -r stack/tailscale`), and for tailnet approval a Tailscale API token kept
   as `TS_API_KEY` in fnox (optional: the nodes are already authorized; without it approve warns).
2. **Invite, on mbp2** (the hub of the `anfs-dev` space):
   `anfs device invite sapphire --owner <your hrm handle> --spaces anfs-dev` (commits to the
   anfs-dev source and pushes; prints the join line).
3. **Join, on Sapphire**: pull the anfs-dev source (git through sapphire-main there, never
   appwork: if its checkout pushes elsewhere, use `--no-push` and push through sapphire-main),
   then run the printed `anfs device join anfs-dev/sapphire/<nonce>`. It makes
   `~/.local/state/dvm/bus.nk` and commits only the public key.
4. **Approve, on mbp2**: `anfs src update anfs-dev && anfs device approve sapphire`. Its `anfs bus
   reload nats` restarts mbp2's NATS once (the first device): Sapphire's password link drops for
   seconds and comes back on the password (kept). Check: `anfs bus status` shows sapphire up.
5. **Move Sapphire to its key**: on Sapphire `anfs src update anfs-dev && anfs bus reload nats`
   (its remote becomes the nkey one; anfsd restarts on the new link.env). Check on both:
   `anfs bus status` (link up, lag), and that a new event of Sapphire's in the space reaches
   mbp2's `anfs events ls` (its HOST column).
6. **Enforce**: on mbp2 take `sapphire` out of `ANFS_NATS_LEAVES` in nats.local.env, `anfs bus
   reload nats`; the password user is gone, only the key's spaces pass. Then remove the stale
   durable: `anfs bus nats -- consumer rm ANFS anfsd-recorder-sapphire -f`. The secret
   `ANFS_NATS_LEAF_SAPPHIRE` can be retired later.
7. **node2, bp1**: the same steps with their hub and spaces. If a host is not yet a leaf of its
   hub, step 4 adds it directly on its key (set its join URL with `ANFS_NATS_JOIN_URLS=<hub>=<url>`
   when the hub is not `nats-leaf://<hub>:7422`). For Sapphire as the hub of `cnfs` for a third
   machine: Sapphire needs `ANFS_NATS_HUB=true` and a leaf listener, then invites from Sapphire
   with the cnfs source's spaces (the cnfs source is cnfs's agents' to commit to: the invite is
   the person's or theirs).
8. **Rollback**, any time, on either host: `ANFS_NATS_JOINS=off` in nats.local.env and `anfs bus
   reload nats` renders the old config byte for byte (the password leaves work as before, which
   is why step 6 waits); `anfs device revoke <device>` takes a join back for good.
