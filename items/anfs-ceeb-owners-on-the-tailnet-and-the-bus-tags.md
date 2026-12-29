---
type: item
id: anfs-ceeb
title: "Owners on the tailnet and the bus: tags and NATS accounts per owner, a shared agents account"
kind: plan
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-j9p7]
needs: person
tags: [fleet, security]
name: tango
created_at: "2026-12-16T16:09:37+08:00"
generated: {by: claude-code, at: "2026-12-16T16:09:37+08:00"}
---

# Owners on the tailnet and the bus: tags and NATS accounts per owner, a shared agents account

## Spec

The person, 2026-12-16: hosts have owners (the Macs: rjayroach; the Raspberry Pis: RWS; VMs: their
organizations, anfs-j9p7). Each owner's machines talk within their group, and all of them are on
a wider agent bus. A device runs one tailnet at a time (Tailscale's user switching is not
simultaneous; to verify against current docs), so owners are separated inside the layers, not by
joining several networks.

**Decided:** (the person, 2026-12-16) owners on both layers:
1. **Network: one tailnet, a tag per owner** (`tag:rjayroach`, `tag:rws`, `tag:lgat`, `tag:cnfs`;
   tsm tags today with `tag:server`), access rules saying who reaches whom; every owner may reach
   the bus hub's port. If an owner becomes separate in fact (its own admin and billing: RWS),
   its own tailnet, with the hub shared into it (Tailscale device sharing).
2. **Bus: a NATS account per owner** (their traffic isolated by default), each owner's group a
   leaf node bound to its account (a Pi for RWS, an org VM or group), and a **shared `agents`
   account** (or exports/imports) for cross-owner agent traffic: messages to a space's lead,
   events meant for all. A leaf connects with TLS and credentials, over the tailnet or not.

Today: one account, the `anfs` and `reader` users; the leaf's user has unrestricted rights on the
hub (anfs-m2a6's critique). Accounts close that. After the VM batch (anfs-xe2c, anfs-j9p7): the
org VMs are the first tenants that need it. Related: anfs-wliw (one bus), anfs-basy (messages).

## Plan

Research, with sources and what is unsure: [the research](anfs-ceeb-owners-on-the-tailnet-and-the-bus-tags.research.md).
Its two findings that change the spec:

- **One client, one tailnet: confirmed.** "A device is not able to transmit packets on multiple
  tailnets simultaneously" (Tailscale kb/1225). A second `tailscaled` (own socket, state,
  userspace networking) is unofficial and Linux-only; Tailscale's "multiple tailnets" is a sales
  alpha that GitHub identities cannot use and that does not join tailnets.
- **The device-sharing fallback fails for tagged nodes**: "A machine cannot be shared with a tag
  or accessed by tagged machines on another tailnet, as only users can accept machine shares"
  (kb/1084). If RWS ever gets its own tailnet, its tagged Pis cannot reach a hub shared into it;
  the leaf link would then leave the tailnet (TLS and credentials to a reachable address). Until
  then: one tailnet.

Today (2026-12-16): one account (`$G`); the leaf link runs **over the LAN** (mbp2's listener is
172.31.3.10), not the tailnet; every tailnet node is user-owned, none tagged; **Sapphire is not in
the tailnet**. A host's owner is already known: its user source (rjayroach on the Macs, rws on
the Pis, an organization's source in its VM, anfs-j9p7). The design reads it from there.

### Target: the tailnet

Owner tags, plus one role tag for the hub. Hosts get their tags from their owner's source
(`<owner>/packages/tailscale/.../config.yml`, as rjayroach's does today) and join with **an OAuth
client per owner** whose tag is the owner's (it can mint only that owner's nodes).

```jsonc
// tailnet policy (sketch): one tailnet, a tag per owner
"tagOwners": {
  "tag:rjayroach": ["autogroup:admin"],
  "tag:rws":       ["autogroup:admin"],
  "tag:lgat":      ["autogroup:admin", "tag:rjayroach"],   // a Mac's pmm tags the VMs it makes
  "tag:cnfs":      ["autogroup:admin", "tag:rjayroach"],
  "tag:bus-hub":   ["autogroup:admin"]                     // a role: whichever host is the hub
},
"hosts": { "hub": "100.122.210.120" },                    // mbp2 today; for the tests block
"grants": [
  // the person: everything (their user's devices and the hosts tagged as theirs)
  {"src": ["autogroup:admin", "tag:rjayroach"], "dst": ["*"], "ip": ["*"]},
  // each owner within itself
  {"src": ["tag:rws"],  "dst": ["tag:rws"],  "ip": ["*"]},
  {"src": ["tag:lgat"], "dst": ["tag:lgat"], "ip": ["*"]},
  {"src": ["tag:cnfs"], "dst": ["tag:cnfs"], "ip": ["*"]},
  // every owner reaches the bus hub's leaf port, nothing else of it
  {"src": ["tag:rws", "tag:lgat", "tag:cnfs"], "dst": ["tag:bus-hub"], "ip": ["tcp:7422"]}
],
"ssh": [ {"action": "check", "src": ["autogroup:admin"], "dst": ["autogroup:tagged"], "users": ["autogroup:nonroot"]} ],
"tests": [
  {"src": "tag:rws",  "accept": ["hub:7422"], "deny": ["hub:22", "hub:47222"]},
  {"src": "tag:lgat", "accept": ["hub:7422"], "deny": ["hub:22"]}
]
```

`tag:server` (rjayroach's config today) goes: a role tag says nothing about owners. A new owner is
one `tagOwners` line, one grant and one `tests` entry.

### Target: the bus

**Today's star, once per account.** One hub (mbp2 today), each host its own JetStream domain and
its own `ANFS` (unchanged). On the hub:

| Account | Users (hub) | JetStream on the hub | Leaves bound to it |
| --- | --- | --- | --- |
| `rjayroach` | `anfsd`, `admin`, `reader`, layer users (moved from `$G`) | `ANFS` (sources its leaves: sapphire), `INBOX` | sapphire |
| `rws` | `anfsd-rws`, `admin-rws` | `ANFS` (sources bp1, bp2), `INBOX` | bp1, bp2 |
| `lgat` | `anfsd-lgat`, `admin-lgat` | `ANFS` (sources lgat-solana, lgat-rails), `INBOX` | its VMs |
| `cnfs` | `anfsd-cnfs`, `admin-cnfs` | `ANFS` (sources cnfs-rails), `INBOX` | its VMs |
| `agents` | `anfsd-agents`, `admin-agents` | `AGENTS` (`anfs.agents.from.>`: every cross-owner message, the record) | none |
| `SYS` | `sys` (the person) | none | none (never shared over a leaf) |

Exports and imports, on the hub only (`<o>` each owner):

```
# agents: a publish path per owner, attested by the export's accounts list; delivery per owner
agents.exports:
  {service: "anfs.agents.from.<o>.>",     accounts: [<o>]}          # <o> may publish only as itself
  {stream:  "anfs.agents.from.*.<o>.>",   accounts: [<o>]}          # to <o>
  {stream:  "anfs.agents.from.*.all.>",   accounts: [rjayroach, rws, lgat, cnfs]}   # to everyone
<o>.imports:
  {service: {account: agents, subject: "anfs.agents.from.<o>.>"}}                # publish, PubAck back
  {stream:  {account: agents, subject: "anfs.agents.from.*.<o>.>"},  prefix: in}  # into INBOX
  {stream:  {account: agents, subject: "anfs.agents.from.*.all.>"},  prefix: in}
```

- **Subjects**: a cross-owner message (anfs-basy's `message.sent`, or an event meant for all) is
  published as `anfs.agents.from.<from owner>.<to owner|all>.<scope>.anfs.message.sent`, the same
  CloudEvent as the body. The sender's owner token is enforced by the hub (only `<o>` imports
  `anfs.agents.from.<o>.>`): the bus's first attested identity, which anfs-m2a6's critique (H6) found
  missing. A JetStream publish: the ack comes back from `AGENTS` through the service import.
  Messages within one owner stay on `anfs.<scope>.anfs.message.sent` (anfs-basy, unchanged).
- **Delivery**: `AGENTS` stores it; the stream export copies it into each recipient account as
  `in.agents.from.…`, where that account's `INBOX` (subjects `in.>`) stores it on the hub until
  the owner's hosts record it. A leaf's recorder consumes `INBOX` as it consumes the hub's `ANFS`
  today (its durable, through `$JS.<hub>.API`), so nothing reads across accounts.
- **Leaves**: the hub's `leafnodes.authorization.users` gain `account: <owner>`; nothing else of a
  leaf's config changes (its `$G` is bound to the hub's owner account). Per account, the server
  maps `$JS.<domain>.API` only within the bound pair (research 3.3): from `rws`, the hub reaches
  bp1's stream and never Sapphire's. This closes anfs-m2a6's finding for every other owner; a
  leaf stays unrestricted inside its own owner's account (as trusted as the owner).
- **The leaf's remote** keeps `deny_imports`/`deny_exports: ["anfs.>"]` (the hub sources, the
  recorder records) and gains `urls:` (a list, for moving the listener without a gap).
- **TLS** on the leaf listener once any host not the person's joins (bp1 first): a certificate
  for the hub's MagicDNS name from `tailscale cert`, renewed by a timer, `anfs bus reload nats`.

**Credentials per owner**:

| Credential | Where the plaintext is | Where the hub has it | Issued by | Rotated |
| --- | --- | --- | --- | --- |
| Leaf password, one per host (`ANFS_NATS_LEAF_<HOST>`) | the owner's 1Password vault, read by `fnox get` on the leaf (as today) | a bcrypt hash in the hub owner's source or vault (`ANFS_NATS_LEAF_HASH_<HOST>`): the hub never reads another owner's vault | `vsm secret add` on an owner's host; `anfs bus leaf hash <host>` prints the hash to hand to the hub | a second user `<host>-r<n>` for the overlap: the hub accepts both, the leaf moves, the old one is removed; yearly, or at once on a leak |
| Hub-local users (`anfsd-<o>`, `admin-<o>`, `reader`) | the hub's `~/.local/state/nats/users/` (as today) | same | core/nats, made once | `anfs bus rotate <user>` (new file, render, reload) |
| Tailscale join | the owner's vault (`op://<owner vault>/tailscale-oauth`), `fnox.toml` beside the owner's config.yml | n/a | an OAuth client per owner, tagged with the owner's tag | OAuth clients do not expire; revoke and replace in the admin console |
| A VM's join | nowhere at rest | n/a | the host mints a one-hour, single-use, pre-authorized key tagged `tag:<org>` (`tsm key mint`) and passes it to pmm's first boot | per VM, never reused |

Static accounts in the rendered `server.conf`, not JWT: one person administers every owner today.
JWT (`nats auth`/nsc, an operator, a resolver) when an owner gets its own admin (Needs the person 5).

### What changes where

**core/nats** (`bus.sh`, `nats.env`):
- `ANFS_NATS_ACCOUNTS=off|on` (default off: server.conf byte-identical to today's; a bats test
  holds it). On: the `accounts {}` block above, `system_account: SYS`, users moved from `$G`
  into the hub owner's account (the owner: this host's user source), `jetstream: enabled` per
  account.
- The hub's leaves by owner: `ANFS_NATS_LEAVES="sapphire rws:bp1 rws:bp2 lgat:lgat-solana"`
  (a bare name is the hub owner's); each leaf user gets `account:`; its password from
  `ANFS_NATS_LEAF_HASH_<HOST>` (bcrypt), else today's secret (so nothing breaks before the
  hashes exist).
- A leaf: `ANFS_NATS_LEAF_URL` takes several URLs (`urls:`); optional `ANFS_NATS_LEAF_TLS=on`.
- `link.env` gains `ANFS_NATS_ACCOUNT` and, on a hub, `ANFS_NATS_SOURCES_<OWNER>` per account.
- `anfs bus nats --account <o>` (that account's admin); `anfs bus leaf hash <host>`; `anfs bus
  status` link rows show the account.

**core/anfsd** (the runtime; anfs-io/runtime):
- On a hub with accounts: one connection per account (`anfsd-<o>`), each ensuring that account's
  `ANFS` (sources from `ANFS_NATS_SOURCES_<O>`) and `INBOX`; `agents`'s `AGENTS`.
- The recorder: a second durable on the hub's `INBOX` (`anfsd-recorder-inbox-<host>`), writing
  the event into `.bus.jsonl` and noting the attested sender owner (the subject's `<from>` token)
  beside the envelope's claims.
- The shipper or `anfs msg send` (anfs-basy step 1): a message whose `to` is another owner's host
  is published on `anfs.agents.from.<me>.<owner>.…` (owner of a host: from the hub's leaf list, which
  `link.env` carries); `anfs msg ls` shows `delivered` when the ack came from `AGENTS`.
- `anfs bus status`: rows per account (`ANFS`, `INBOX`, `AGENTS`).

**stack/tailscale (tsm)**:
- `tsm prereqs` prints the owner policy above (tags from config.yml), not only `tag:server`.
- `tsm key mint --tag tag:<org> [--ttl 1h]`: a single-use pre-authorized key from the owner's
  OAuth client (Tailscale API), for pmm to pass to a VM's first boot; never written to disk.
- `tsm join` warns when config.yml's tags differ from the node's (a node joined by hand, as
  every node today), and says how to retag without rejoining (admin console or API).
- Each owner source ships `packages/tailscale` with its tag and `fnox.toml` (rjayroach's changes
  `tag:server` to `tag:rjayroach`; rws gets one; an organization's VM image joins with a minted
  key, anfs-j9p7).

### Migration (no downtime on mbp2↔Sapphire)

"No downtime": no event lost or doubled in either host's log, the link back within 60 s, Sapphire
unchanged. Each step its own merge and its own check; F1-F10 first.

1. **Tests first**: F1-F10 on scratch servers (no live config touched).
2. **core/nats with accounts off** released: server.conf identical (bats), nothing changes.
3. **The hub's cutover** (the one restart, mbp2): `anfs bus status` all ok, link 0 behind; note
   the last event id on each host. `anfs bus stop` (Sapphire keeps writing into its own `ANFS`;
   mbp2's shipper keeps its cursors). Move `jetstream/$G` to `jetstream/rjayroach` (F3 says
   whether that carries the streams; else the shipper refills a new `ANFS` from the files: reset
   its cursors). `ANFS_NATS_ACCOUNTS=on`; `anfs bus start`. Sapphire's leaf reconnects with the
   same user and secret, now bound to `rjayroach`; the hub's source resumes from its sequence.
   Check: link up, 0 behind, recorder 0 pending, the events of the stopped minutes present once
   on both. Rollback: stop, move the directory back, accounts off, start.
4. **`agents`, `INBOX` per account, the recorder's second durable** (runtime release): additive,
   a reload.
5. **The tailnet** (the person: the policy; Sapphire joins): tags in the policy (with `tests`);
   retag mbp2 and Sapphire in the console (no rejoin, same 100.x); Sapphire's remote gets `urls:
   [tailnet, LAN]`; mbp2's listener moves to its tailnet address; Sapphire reconnects on the
   first URL; the LAN URL removed a week later.
6. **The first other owner**: bp1 (anfs-jw4h) joins as `tag:rws` with RWS's OAuth client; its
   leaf password in RWS's vault, the hash on the hub; `ANFS_NATS_LEAVES+=" rws:bp1"`; TLS on.
7. **The organizations' VMs** (anfs-j9p7): `tag:lgat`/`tag:cnfs` with a minted key; a leaf each.

### Falsifying tests (the two Macs, scratch servers)

Every test runs the pinned `nats-server`/`nats` from `~/.local/share/nats/<version>/` with a
config in a scratch directory, client ports 57222+, leaf port 17422 on mbp2's LAN address (Sapphire
is not on the tailnet), stopped and deleted after. The live bus (47222, 7422) is never touched.

| # | Assumption | How | Breaks it if |
| --- | --- | --- | --- |
| F1 | A leaf bound to account `rws` is isolated | mbp2 scratch hub: accounts `rjayroach`, `rws`; leaf user `s1` with `account: rws`. Sapphire scratch leaf (`$G`, domain `s1`). Sapphire: `nats pub anfs.x hi`; mbp2: `nats sub '>'` as a `rjayroach` user and as an `rws` user | `rjayroach` sees it, or `rws` does not |
| F2 | Per-account domain sourcing | mbp2: as `anfsd-rws`, `stream add ANFS --source` with external API `$JS.s1.API`; Sapphire: publish 100 into its own `ANFS` | the hub's `rws` `ANFS` does not reach 100; or the same from a `rjayroach` user succeeds |
| F3 | `$G`'s store moves to a named account | scratch: stream with 1000 msgs and a durable in `$G`; stop; add accounts; `mv jetstream/\$G jetstream/rjayroach`; start | stream, messages or the durable's ack floor are not there |
| F4 | A JetStream publish across a service import returns its ack, over the leaf | hub: `agents` exports service `anfs.agents.from.rws.>` to `rws`, `AGENTS` stream; Sapphire leaf (bound to `rws`): `nats req anfs.agents.from.rws.lgat.x '{}'` | no PubAck (no responders, timeout) |
| F5 | Only the owner may publish as itself | same: `nats req anfs.agents.from.lgat.rws.x '{}'` from the `rws` leaf | it is stored in `AGENTS` |
| F6 | Delivery copies into the recipient's `INBOX` and nobody else's | after F4: `stream info INBOX` in `lgat` (1), in `rjayroach` (0); an `all` message: 1 in each | counts differ |
| F7 | A leaf cannot reach another account's JetStream | Sapphire leaf (`rws`): `nats --js-domain mbp2s stream info ANFS` lists `rws`'s, never `rjayroach`'s; `$SYS` requests denied | it sees `rjayroach`'s stream or `$SYS` |
| F8 | bcrypt leaf passwords | hub: leaf user with `nats server passwd`'s hash; leaf with the plaintext | the leaf does not connect |
| F9 | `urls` failover moves the link without a gap | leaf `urls: [<unused>:17423, <lan>:17422]`; then swap the hub's listener; count reconnect time; events published at 10/s throughout | reconnect over 30 s, or an event missing in the hub's sourced stream |
| F10 | The cutover rehearsal | scratch hub+leaf **without** accounts, sourcing as today, 10 events/s with ids; do step 3 on the scratch hub; compare id sets on both | an id missing or doubled, or the link down over 60 s |
| F11 | The policy says what it means | the person: the policy with its `tests` block saved in the admin console (refused if a test fails) | the console refuses it (a test fails) |
| F12 | A tagged node reaches only the hub's leaf port | after step 5 and bp1's join: from bp1 `nc -z <hub> 7422` (ok), `nc -z <hub> 22`, `nc -z <sapphire> 22` (refused) | any of the refused succeeds |

If F3 breaks: the cutover refills from the files (step 3's fallback), still no event lost. If F4
breaks: senders publish into their own account's `OUTBOX` stream and the hub republishes into
`agents` (one more stream per account; acks are then local). If F1, F2 or F7 break: stop, the
account design is wrong.

**Needs the person:**
1. **Tag the Macs** `tag:rjayroach` (console "Edit tags": same node and address, key expiry off),
   or keep them user-owned and named by your user in the grants. Recommended: tag Sapphire (it
   hosts the VMs, a server in practice) and keep mbp2 user-owned (a laptop that leaves the house
   keeps its key expiry); the grants name both `autogroup:admin` and `tag:rjayroach`, so either
   works.
2. **Where the hub lives.** mbp2 is a laptop (anfs-m2a6 critique C2.3: lid shut, no bus).
   Recommended: keep mbp2 through this migration, then move the hub to Sapphire (always on, hosts
   the VMs) as its own step; `tag:bus-hub` moves with it.
3. **The hub holds bcrypt hashes, never another owner's plaintext** (recommended), or the hub's
   1Password reads every owner's vault (today's model, one secret on both ends).
4. **What the person sees of other owners.** Recommended: nothing of their `ANFS` by default (the
   ui shows your account and `AGENTS`, the cross-owner record); `anfs bus nats --account <o>` to
   look; an explicit export later if a ui page needs it.
5. **Static accounts now, JWT when an owner has its own admin** (recommended), or JWT now.
6. **TLS on the leaf listener** from bp1's join (recommended; `tailscale cert`, cheap), or never
   while every link is on the tailnet.
7. **If RWS gets its own tailnet**, device sharing will not serve its tagged Pis. Recommended: one
   tailnet until then, and at that point the leaf link leaves the tailnet (TLS, a reachable
   address), with JWT (5) for RWS's own users.
8. **Sapphire joins the tailnet** (it is not in it today) as step 5. Recommended: yes, with tsm and
   your OAuth client; the LAN link stays until the tailnet one has run a week.
9. **The go for F1-F10** on the two Macs: scratch servers only, alternate ports, nothing of the
   live bus or the tailnet changed. Recommended: yes, before any code.

## Log

### 2026-12-28

- The person's plan (2026-12-28): the second Mac is imploded and installed by hand as LGAT's machine (the organisation LGAT owns it); this Mac is Roteoh's, running the organisations anfs, cnfs and roteoh (where anfs and cnfs are built). Roteoh, the consultant, has LGAT as its customer: a bus link or account between the two machines, LGAT seeing only LGAT's organisation on Roteoh's machine, not Roteoh's other customers. No remote configuration between them (no Ansible on the Macs). Fleet comes later, when RWS's clusters in Singapore and Rochester are fleeted together.

### 2026-12-16

- (claude-code) Designed: research in the attachment (Tailscale kb 1225, 1278, 1509, 1084, 1068,
  1324, 1337, 1223; NATS docs and nats-server v2.15.1 source). Two findings change the spec: one
  client cannot be in two tailnets (confirmed), and device sharing cannot be reached by tagged
  nodes, so a separate RWS tailnet would need the leaf link off the tailnet. Found on mbp2: the
  leaf link is on the LAN (172.31.3.10), Sapphire is not in the tailnet, no node is tagged
  although rjayroach's config.yml says `tag:server`. Once the hub has a second account, `$G` loses
  JetStream, so the hub's own stream must move (F3). No code, no config, no tailnet change.
- 2026-12-16: the cross-owner prefix is now `anfs.agents.from.>` (was `agents.from.>`), keeping
  `agents.>` free for Synadia's NATS Agent Protocol (anfs-3cvx, decided).

### 2026-12-24

- (claude-code) Re-scoped after anfs-u8krt (anfs-ip65w's research, recommendation 4, taken by the
  person): its leaf half (accounts per leaf, bcrypt leaf passwords, F8) is superseded by dvm's
  leaf accounts on nkeys. What stays here: owner accounts, the shared `agents` account, TLS on
  the leaf listener, and the tailnet's owner tags. Part of the milestone anfs-djez2.
