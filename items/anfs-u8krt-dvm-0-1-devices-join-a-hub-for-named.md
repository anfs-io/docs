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
7. Closed (2026-12-21) by the clean cut below: there are no password leaves, so nothing is
   enforced only after a host leaves `ANFS_NATS_LEAVES` (the setting is gone). The permissions
   change itself did not touch 7: a password user had every permission before and after it.
8. Closed (2026-12-21): core e799cff, runtime 89bff5c (see "Proposal 8 closed" below). The hub
   still trusts itself towards the device (`$JS.<device>.API.>` subscribe); a device can no
   longer publish into another device's or the hub's deliveries, replies or inboxes.
9. A leaf's switch to filtered sourcing re-sources its stream; copies older than the 24 h
   duplicate window land again in the hub's stream (the recorders skip them by id).
10. Gap 3 of anfs-zzmqe (foreign events) is not addressed in 0.1.
11. Device events are host-scoped: `io.anfs.device.{invited,joined,approved,revoked}`,
    `device.node.{approved,removed}`, `device.bus.applied`.

## Proposal 8 closed, and the clean cut (2026-12-21)

**Decided:** (the person, 2026-12-21) tighten before any device joins; Sapphire may be cut off
from the bus meanwhile.

**Decided:** (the person, 2026-12-21) a clean cut: shared-password leaves are removed; Sapphire is
off the bus until it rejoins.

Core e799cff (nats, anfsd, dvm 0.51.0-dev.1), runtime 89bff5c (Unreleased). Not pushed.

**A device's permissions on its hub** (core/nats `anfs_bus_device_perms`; `<d>` the device, `<h>`
the hub, `<c>` = `anfsd-recorder-<d>-<space id>`, one per space of its joins), allow lists only:

| | |
| --- | --- |
| publish, per space | `$JS.<h>.API.CONSUMER.CREATE.ANFS.<c>.anfs.<space id>.>`, `$JS.<h>.API.CONSUMER.MSG.NEXT.ANFS.<c>`, `$JS.<h>.API.CONSUMER.INFO.ANFS.<c>`, `$JS.ACK.ANFS.<c>.>` |
| publish | `$JSC.R.<d>.>` (the replies to the hub's API requests of its stream: the hub renders `feature_flags { js_api_reply_v2: true }` with its first device, which names them `$JSC.R.<domain>.<account>.<stream>.<consumer>.<id>`), `$JS.S.<d>.>` (its source's deliveries and heartbeats: runtime's deliver prefix) |
| subscribe | `$JS.<d>.API.>` (the hub's requests of its stream), `$JS.FC.ANFS.JS_SRC_*.*` and `$JS.FC.<d>.>` (its source's flow-control replies, v1 and v2 forms), `_INBOX.<d>.>` (its recorder's inboxes) |
| connection | LEAFNODE only; the hub's local users STANDARD only, so a hub without devices takes no leaf |

Nothing else: no `$JS.API`, no `$JS.<h>.API` but its own consumers', no other device's or the
hub's `$JS.S`, `$JSC.R` or `_INBOX`, no `$JS.<other>.API`, no space's subject at all. No deny
list was needed: every grant is an allow, and NATS's own JetStream denies on a leaf with a domain
stay. The leaf's system account has no traffic to grant (`$LDS.` loop detection is exempt from
permissions).

**Found on the way, and fixed:**

- A leaf may name another subject for a message than the one checked: a `$JS.ACK...@<subject>`
  reply makes the hub hand the message on as `<subject>` (how JetStream deliveries cross leaf
  nodes). Proved: a device allowed `anfs.<its space>.>` wrote `anfs.<another space>.forged` into
  the hub's ANFS. So a device now has no space's subject (its events reach the hub by the
  sourcing; its remote denies `anfs.>` anyway), and:
- **runtime stages each device** (`ANFS_SRC_<device>`, no subjects, delivered under
  `$JS.S.<device>`, kept for the duplicate window) and the hub's `ANFS` sources each staging
  stream locally, filtered to the device's spaces. A source's own filter is the device's to
  apply, so a forged delivery could carry any space; the second, local filter is the one that
  counts. Proved: a forged delivery with a correct consumer and sequence lands in the staging
  stream, not in `ANFS`.

**Proved** (dvm's bus.bats, real nats-server 2.15.1 on loopback; `packages/dvm/tests/rawleaf.py`
is a leaf that obeys no permissions of its own, on the device's key, so each refusal is the
hub's): alpha the hub of bravo (acme/ops) and echo (acme/web). Refused, the link cut: bravo's
delivery subject and any `$JS.S` not echo's, `_INBOX.alpha|bravo|<any>`, `$JSC.R.bravo|alpha|<v1>`,
`$JS.FC` publishes, `$JS.API.STREAM.LIST|DELETE`, `$JS.alpha.API.STREAM.INFO|DELETE|CREATE`,
bravo's consumer create and fetch, echo's own consumer name with another space's filter, an
unfiltered consumer, a consumer delete, `$JS.bravo.API.*`, the subjects of acme/ops, acme's root,
the host scope and echo's own space, the `@<subject>` trick; subscriptions to those (literal
refused, wildcards given nothing). Taken: echo's deliveries, replies, acks, consumer info; its
recorder creates, fetches and acks its consumer; alpha holds bravo's and echo's shared spaces
only, bravo still sourced after the attacks. The two-hub test (bravo a leaf of alpha and the hub
of charlie) passes; revoking the last device leaves no leaf user and no feature flag.
nats.bats 17, dvm.bats 11, anfsd bus.bats 24, dvm bus.bats 2, layering.bats 8; runtime `go test
./...` and `go vet ./...`; layering.sh for core (12 stale allow lines removed: the leaf secrets'
fnox, vsm, 1Password) and runtime, no new allow lines.

**The clean cut**: core/nats reads no `ANFS_NATS_LEAVES`, `ANFS_NATS_LEAF_URL`,
`ANFS_NATS_HUB_NAME` or `ANFS_NATS_JOINS` (a warning each), asks fnox for no leaf secret, renders
no password leaf user or remote, and has no byte-identical fallback; a leaf is a host with an
active join. runtime sources no stream whole and has no whole-stream leaf recorder
(`anfsd-recorder-<host>`, RunHub). `anfs bus status`: a link row per device (its staging stream's
lag) and per hub joined. `anfs bus reload nats` restarts NATS when the feature flags change (the
first device, the last). Tests and docs moved with it (AGENTS.md, nats and dvm READMEs, the dvm
skill, runtime's README and CHANGELOG).

## Proposals (choices made closing proposal 8, for the person)

12. Closed (2026-12-21): core 892f882, runtime 4550fab (see "Proposal 12 closed" below).
    nats-server 2.15 checks no permission on a leaf's `$JS.ACK.>`, so a device's key could ack,
    nak, term or `+NXT` any consumer in the hub's account; each device is now its own NATS
    account on the hub, and the hub's acks and JetStream API are not in it.
13. The hub stages each device in `ANFS_SRC_<device>` (runtime), kept for the duplicate window:
    the hub stores a device's shared events twice for up to 24 h, and a re-sourced `ANFS` never
    gets an event older than its window again (eases proposal 9).
14. A device has no space's subject on the hub, though the brief allowed "its own spaces'
    events": the `@<subject>` trick turned it into a write into any space.
15. Superseded by proposal 12's close: devices render `js_ack_fc_v2` (proposal 21) and the hub
    imports `$JS.FC.<device>.>` from each device's account; no flow-control permission is left.
    Before: the flow-control replies were granted as `$JS.FC.ANFS.JS_SRC_*.*` (v1, then the
    form, naming no device: a device might receive other devices' empty flow-control replies)
    and `$JS.FC.<d>.>` (v2). Narrowing v1 needed `js_ack_fc_v2` on every device, which changes
    every local consumer's ack subjects there (the ui's nats-pure, the reader's permissions).
16. Versions: nats, anfsd and dvm at 0.51.0-dev.1, the form vrm bump gives; anfsd needs the
    next lockstep release with runtime 89bff5c (both ends) before any device joins.
17. This item is written on the docs store's main with `git commit --only`; `dsm lint` is clean
    apart from the known anfs-l9vlw warning.

## Proposal 12 closed: each device its own NATS account on the hub (dvm 0.2, 2026-12-21)

**Decided:** (the person, 2026-12-21) devices get their own NATS accounts on the hub (dvm 0.2),
before any device rejoins.

Core 892f882 (nats, dvm, anfsd's `anfs bus`; versions stay 0.51.0-dev.1), runtime 4550fab (no
code change: comments, README, CHANGELOG, the join test on accounts). Not pushed.

**The account layout** (core/nats `anfs_bus_device_names`, rendered on a hub; `<d>` the device,
`<h>` the hub, `<c>` = `anfsd-recorder-<d>-<space id>`, one per space of its joins):

| account | holds | exports | imports |
| --- | --- | --- | --- |
| `HOST` (a hub's own; `jetstream: enabled`) | anfsd, admin, reader, the layers' users (STANDARD only); `ANFS`, the staging streams, every consumer | to `DEVICE_<d>` only, per space: `$JS.API.CONSUMER.CREATE.ANFS.<c>.anfs.<space id>.>`, `$JS.API.CONSUMER.MSG.NEXT.ANFS.<c>` (a stream of replies), `$JS.API.CONSUMER.INFO.ANFS.<c>`, `$JS.ACK.ANFS.<c>.>` (and `$JS.ACK.<h>.*.ANFS.<c>.>` when the hub is itself a device) | from `DEVICE_<d>`: service `$JS.<d>.API.>`, stream `$JS.S.<d>.>`, service `$JS.FC.<d>.>` |
| `DEVICE_<d>` (one per device with an active join; no JetStream) | the device's nkey, LEAFNODE only | to `HOST`: service `$JS.<d>.API.>` (the hub's sourcing of its stream), stream `$JS.S.<d>.>` (its source's deliveries), service `$JS.FC.<d>.>` (their flow control) | what `HOST` exports to it; `$JS.API.INFO` from `NONE` |
| `NONE` (with the first device) | nothing | service `$ANFS.NONE`, which nothing answers | |

The device asks for its consumers as `$JS.<h>.API...`; NATS maps that to `$JS.API...` in its
account before the imports match. A hub with no devices renders `HOST` only; a host that is no
hub has no accounts (NATS's `$G`), so an alone host's config is as before. A device's own NATS:
a remote per hub, binding `HOST` when it is a hub too, and `feature_flags { js_ack_fc_v2: true
}`. The device's nkey user has no permissions any more (the account is the boundary), and the
hub renders no `js_api_reply_v2`.

**Proved** (dvm's bus.bats on real nats-server 2.15.1, loopback; rawleaf.py on echo's key):
alpha's own recorder (`anfsd-recorder`, two delivered, unacked) and bravo's consumer (one
delivered, unacked): echo's ack, nak, term, `+NXT` with `_INBOX.echo.gap` (v1 and v2 forms) and
`MSG.NEXT` of both change neither consumer's state and deliver nothing to echo; an admin
subscriber to `>` in `HOST` sees none of them. Of 33 other subjects echo sends (bravo's and the
hub's deliveries, inboxes, `$JSC.R`, `$JS.FC`, `$JS.API` and `$JS.<h>.API` stream and consumer
calls, bravo's consumer, its own consumer's delete, `$JS.bravo.API`, four spaces' subjects, the
`@<subject>` trick) none reaches `HOST`, while its own deliveries, consumer info and acks do;
its wildcard subscriptions get nothing; its key on the client port: Authorization Violation; the
hub's JetStream API (INFO, STREAM.INFO, DELETE, NAMES) gets no answer. Its recorder creates,
fetches and acks its consumer; another space's filter is refused by the server. A forged
delivery still lands in `ANFS_SRC_echo`, not `ANFS` (accounts do not stop a device forging its
own deliveries, so the staging and local filter stay). The two-hub case passes (bravo a leaf of
alpha binding `HOST`, the hub of charlie). A host made a hub keeps its stream and consumers
(the store moved), and back. A negative control (a device given `$JS.ACK.ANFS.>`) fails the
test with the hub's events at echo's inbox. nats.bats 19, dvm.bats 11, dvm bus.bats 3, anfsd
bus.bats 24, layering.bats 8; runtime `go test ./...` and `go vet ./...`; layering.sh for core
and runtime, no new allow lines; the temp-HOME check of `chorus check`, `chorus brief`, the
Claude hook (pre-edit, session-start), `chorus show anfs-hgiui` and `chorus lint` on the merged
core.

**Found on the way:** NATS's reload (SIGHUP) does not re-check leaf connections: a leaf stays on
the account it was bound to after its account or user is gone. So `anfs bus reload nats`
restarts NATS whenever the accounts change (a device approved or revoked, a join's spaces), not
only at the first and last device. Before this change a revoke of a device that was not the last
only sent SIGHUP: its leaf may have stayed connected with its old permissions until NATS
restarted (no real device was joined).

## Proposals (choices made closing proposal 12, for the person)

18. **Config-file accounts, not operator/JWT mode.** core renders them into server.conf from
    `dvm __bus` as it rendered users, with nothing new to run or keep (no nsc, no resolver, no
    operator or account keys to hold); JWT would add a signing key per account and a resolver
    for no gain here: a hub's accounts are its own, made from its own records.
19. **A hub's users are always in `HOST`**, devices or not, so the layout changes only when a
    host becomes a hub or stops being one (not at each first and last device). NATS's `$G`
    cannot export, so the hub's own account must be a named one; JetStream keeps each account's
    store in its own directory, so core/nats moves `jetstream/$G` to `jetstream/HOST` (and back)
    with NATS stopped (`anfs_bus_nats_load`: the install, `anfs bus start|restart|reload nats`;
    stopped and waited for up to 30 s; NATS keeps no account name in a stream's files: proved).
    Streams in both: nothing moved, a warning, NATS loaded on server.conf's.
20. **`NONE`**, an account with no users exporting `$ANFS.NONE`: a device account imports
    `$JS.API.INFO` from it, which keeps NATS from adding JetStream's default `$JS.API.>` import
    to the system account, whose "JetStream not enabled for account" answers raced `HOST`'s.
21. **`js_ack_fc_v2` on every host with a join**: a device's source delivers with flow control,
    whose v1 replies (`$JS.FC.ANFS.<consumer>.*`) name no device, so two devices' would collide
    in `HOST`'s imports (the sourcing stalled without them: proved). The flag also gives the
    device's own consumers v2 acks (`$JS.ACK.<domain>.<hash>.ANFS...`): reader and the layers
    may now ack that form too (`$JS.ACK.*.*.ANFS.>`).
22. **A device's user has no permissions**: inside its account there is nothing but its own
    traffic and the imports; the account is the boundary.
23. **Restart on any account change** (found on the way, above): approve, revoke and a join's
    spaces restart the hub's NATS; its clients and leaves reconnect.
24. Versions stay 0.51.0-dev.1 (nats, dvm, anfsd): the form `vrm bump` gives a change not yet
    pushed. anfsd needs no new code for this; the next lockstep release still carries runtime
    89bff5c and 4550fab.
25. This record is written on the docs store's main with `git commit --only`; `dsm lint` is clean
    apart from the known anfs-l9vlw warning.

## Runbook: Sapphire, node2, bp1 (not run: the person's)

**Needs the person:** run these on the hosts (nothing here was run on a real host), and answer the
proposals above.

Headline: **Sapphire, node2 and bp1 are off the bus from the moment their hub renders the new
config; they rejoin with their own keys after the next anfsd release. Proposal 12 is closed
(each device its own NATS account), so nothing else waits.**

0. **Push** core e799cff and 892f882, runtime 89bff5c and 4550fab (not pushed), then the next
   lockstep release, so every host gets nats 0.51 and the new anfsd together. **mbp2 is a hub,
   so its first render with the new nats puts its users in the account `HOST` and moves its
   JetStream store from `jetstream/$G` to `jetstream/HOST`, with NATS stopped and restarted**
   (the install or `anfs bus reload nats` does it; streams and consumers kept; anfsd and the ui
   reconnect). Check after: `anfs bus status` (jetstream: `ANFS` with its messages) and `ls
   ~/.local/state/nats/jetstream` (`HOST` only). If it says streams are in both, stop and ask.
   Until mbp2 re-renders, the live bus is as it was: the change takes effect on a host only at
   its next `anfs bus reload nats` or `restart nats`.
1. **Clear the old leaf state, once per host** (the one step; mbp2 and each of Sapphire, node2,
   bp1, after the release is installed there):
   `sed -i.bak -E '/^ANFS_NATS_(LEAVES|LEAF_URL|HUB_NAME|JOINS)=/d' ~/.config/nats/nats.local.env && anfs bus reload nats`
   On mbp2 this drops the password users (the hosts are off the bus, as decided); on a leaf it
   drops the password remote (the host is alone). On mbp2 then remove the stale durables, one
   per old leaf: `anfs bus nats -- consumer rm ANFS anfsd-recorder-<host> -f`. The secrets
   `ANFS_NATS_LEAF_<HOST>` are unused from here: retire them when you like.
2. **Rejoin each host** (proposal 12 is closed): `ppm install core/dvm` on both ends; on mbp2
   `anfs device invite <host> --owner <your hrm handle> --spaces <spaces>`; on the host (Sapphire's
   git through sapphire-main, never appwork: `--no-push` and push through sapphire-main if its
   checkout pushes elsewhere) `anfs device join <code>`; on mbp2 `anfs src update anfs-dev && anfs
   device approve <host>` (its reload restarts mbp2's NATS: the device's account; each approve
   and revoke does); on the host `anfs src update anfs-dev && anfs bus reload nats` (it restarts
   the host's NATS once: `js_ack_fc_v2`; a host that is also a hub, Sapphire for `cnfs`, moves
   its store into `HOST` as mbp2 did). Check on both: `anfs bus status` (the link rows), that a
   new event of the host's in a shared space reaches mbp2's `anfs events ls`, and on mbp2 that
   the host's leaf is in its own account: `curl -s 127.0.0.1:47223/leafz | yq -p json '.leafs[]
   | [.name, .account]'` (`anfs-<host>`, `DEVICE_<host>`).
3. A hub on another host (Sapphire for `cnfs`): `ANFS_NATS_HUB=true` and `ANFS_NATS_LEAF_LISTEN`
   there, then invite from it (the cnfs source is cnfs's agents' to commit to).
4. **Rollback**: none to the shared passwords (the clean cut); `anfs device revoke <device>` takes
   a join back.

**Decided:** (the person, 2026-12-21) Sapphire does not rejoin this Mac: it is a separate production machine (anfs-c5s5e); devices are tested in VMs on this Mac against a test hub.
