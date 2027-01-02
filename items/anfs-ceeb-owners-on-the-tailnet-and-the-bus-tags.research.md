---
type: document
kind: research
created_at: "2026-12-16T18:03:58+08:00"
---

# anfs-ceeb research: Tailscale and NATS for owners

Attachment of [anfs-ceeb](anfs-ceeb-owners-on-the-tailnet-and-the-bus-tags.md). Written
2026-12-16 by claude-code. Sources: the primary docs named in each section, read on 2026-12-16
(with their "last validated" dates), and nats-server's own source at **v2.15.1** (the version
core/nats pins) where the docs were thin. "Unsure" marks a claim not settled by a primary source;
each has a falsifying test in the item (F1-F12).

## 0. What is there today (read-only, mbp2, 2026-12-16)

- **The bus**: mbp2 is the hub (`nats.local.env`: `ANFS_NATS_HUB=true`,
  `ANFS_NATS_LEAF_LISTEN=172.31.3.10`, `ANFS_NATS_LEAVES=sapphire`). **The leaf link runs over the
  LAN, not the tailnet** (the comment says "over the LAN for now"). `anfs bus status`: link
  sapphire up, 0 behind; stream ANFS 2745 messages.
- **One account**: core/nats's `bus.sh` renders a top-level `authorization { users: [anfsd, admin,
  reader, <layers>] }` (all in the global account `$G`) and `leafnodes { authorization { users:
  [{user: <host>, password}] } }` with no `account:`, so the leaf binds to `$G`, unrestricted
  (anfs-m2a6 critique, H6/C2). The leaf's remote denies `anfs.>` both ways; the hub's `ANFS`
  sources each leaf's through `$JS.<leaf>.API` (runtime `bus.SourcesOf`); a leaf's recorder
  consumes the hub's `ANFS` via `$JS.<hub>.API`. No TLS on the leaf link.
- **The tailnet** (`tsm status`): every node is user-owned (`rjayroach@`), none tagged, although
  rjayroach's `packages/tailscale/config.yml` declares `tags: [tag:server]` (so those nodes joined
  before, or not through, tsm). **Sapphire is not in the tailnet's peer list**; `rpi1` is, offline
  118 days. bp1 has no Tailscale (anfs-jw4h).
- **Owners** already exist as each host's *user source*: rjayroach on the Macs, rws on the Pis
  (anfs-jw4h), an organization's source in its VM (anfs-j9p7: "an organization VM carries core,
  stack and its organization's source only"). The design takes the owner from there: no new
  setting.

## 1. Can one client be in two tailnets at once?

**No, not with Tailscale's client.**

- Fast user switching (kb/1225, validated 2025-12-04): "A device is not able to transmit packets
  on multiple tailnets simultaneously." "A Tailscale client device lets only one active account
  log in at a time." Switching is a reconnect, not a second link.
- **Several `tailscaled`** (kb/1278 "tailscaled daemon"): the docs say nothing on more than one per
  host. Community gists run a second daemon with its own `--socket`, `--statedir`/`--state`,
  `--port` and `--tun=userspace-networking` (or a network namespace); unofficial, Linux-only in
  practice, with reported failures (peers unable to reach the second instance). On macOS the GUI
  variants are "not technically tailscaled" and "any tailscaled behavior that involves changing
  flags to tailscaled is not always available on the macOS GUI variants": not for the Macs.
- **Multiple tailnets** (the organization feature, kb/1509, blog 2025-10-29): private alpha behind
  a sales contract; the extra tailnets must share the domain and identity provider; **a GitHub
  organization identity cannot use it**; it organizes tailnets, it does not join them. Not usable
  here (the tailnet's identity is GitHub's, by the node owner `rjayroach@`; unsure, the admin
  console says).
- `tsnet` (a program embedding its own Tailscale node) is a further way to be in a second tailnet
  per process; out of scope (nats-server would need it built in).

So decision 1 stands: owners are separated inside one tailnet (tags, grants) and inside the bus
(accounts), not by joining several networks.

## 2. Tags, grants and device sharing

**Tags** (kb/1068):
- Defined in `tagOwners`; owners may be users, groups, or other tags ("a tag can only be applied
  from another tag if the original tag directly owns it").
- A device may have several tags; its identity is their **union**.
- "Applying a tag to a device removes any user-based authentication": tag or user, never both.
  Key expiry is off for a tagged node (from when it is authenticated with the tag).
- An OAuth client (or auth key) may assign tags that exactly match its own, or tags its tags own
  in `tagOwners`. So **an OAuth client per owner, carrying that owner's tag, can mint only that
  owner's nodes**.
- Re-tagging an existing node: admin console "Edit tags", the API (device tags endpoint), or
  `tailscale login --advertise-tags` (a re-auth). The console and API keep the node, its key and
  its 100.x address (no rejoin).

**Grants** (kb/1324, validated 2026-07-24; kb/1337 policy syntax, validated 2026-04-08):
- A grant is `{src, dst, ip and/or app, optional via, srcPosture}`; deny by default; grants and
  legacy `acls` may coexist. `ip` entries are `proto:port` (`tcp:443`, `udp:53`) or `*`.
- Selectors: users, `group:`, `tag:`, `autogroup:` roles, IPs, `hosts` aliases.
  `autogroup:self` "only applies to user-owned devices. It does not apply to tagged devices", so
  "an owner reaches its own" is one grant per owner tag (`tag:rws` → `tag:rws`), not `self`.
  `autogroup:tagged` is every tagged device.
- The policy's `tests` block (`src`, optional `proto`, `accept`, `deny` as `host:port`) is checked
  when the policy is saved: a policy that breaks a test is refused. Unsure whether `tests` take a
  tag as a destination host (`tag:bus-hub:7422`) or only hosts and IPs; F11 uses `hosts` aliases
  to be safe.

**Device sharing** (kb/1084, validated 2026-01-05): **the fallback in decision 1 does not work for
headless owners.**
- "A machine cannot be shared with a tag or accessed by tagged machines on another tailnet, as
  only users can accept machine shares." A share goes to one user (or a reusable invite link, up
  to 1000 uses), and is visible only to that user's devices.
- "Sharing strips tags, groups, and subnet information"; the sharer's policy governs connections
  in (grant `src` the invitee's email or `autogroup:shared`).
- A shared machine is quarantined: it accepts connections, it cannot start them (both directions
  needs both machines shared). Reached only by its full `<host>.<tailnet>.ts.net` name.
- So if RWS had its own tailnet with **tagged** Pis, a hub shared into it is unreachable from
  them. What remains: (a) RWS's bus host user-owned in its tailnet (key expiry every 180 days, a
  human re-auth: bad for a Pi); (b) the leaf link off the tailnet, TLS and credentials over a
  reachable address (NATS leaf links support TLS and WebSocket `wss://` remotes); (c) a second
  tailscaled on a Linux hub (unofficial, above); (d) a hub per tailnet, joined by (b).
- **Funnel** (kb/1223, validated 2026-01-20) could publish the hub's leaf port as TLS on 443, 8443
  or 10000 (a `wss://` leaf), but it is beta, bandwidth-limited, and "on macOS, you must use an
  open source variant of the Tailscale app": not with mbp2's GUI app. Recorded, not proposed.

## 3. NATS: accounts, leaf nodes, JetStream, auth

### 3.1 Accounts, exports, imports (static config)

- An account "is an isolated tenant with its own subject space. Two accounts on the same server
  never see each other's traffic" (docs.nats.io, securing NATS: accounts). Users belong to one
  account (`accounts { A { users: [...] } }`); user names are server-wide.
- Exports/imports (docs.nats.io learn/security/cross-account; nats-server `opts.go`):
  - `exports: [{stream: "<subject>", accounts: [B]}]` (no `accounts`: public); `{service:
    "<subject>", accounts: [...]}` for request/reply.
  - `imports: [{stream: {account: A, subject: "<subject>"}, prefix: "p"}]` or `to: "<subject>"`
    (not both: "Stream import can not have a 'prefix' and a 'to' property"); `{service: {account:
    A, subject: ...}, to: ...}`.
  - "A stream export has nothing to do with JetStream streams" and flows **one way**; replies
    (request/reply, so **a JetStream publish's ack**) need a **service** export/import. Hence the
    design publishes cross-owner messages through a *service* import so the sender gets the ack
    (unsure that a JetStream PubAck routes back through a service import across a leaf: F4).
- **JetStream with accounts**: once an `accounts` block names any account besides `$G` and the
  system account, JetStream is opt-in per account (`jetstream: enabled` or limits); "an account
  without the jetstream field gets `JetStream not enabled for account (10039)`", and "a stream
  created in `$G` does not move into a tenant account". In the source (`jetstream.go`): only when
  `globalAccountOnly()` does `$G` get default limits; `$G` is a reserved name, so it cannot be
  given `jetstream` in the `accounts` block. **Consequence: the day the hub gets a second account,
  its own `ANFS` (today in `$G`) must move to a named account.** The store keeps a directory per
  account under `jetstream/`; whether moving `jetstream/$G` to `jetstream/<account>` while the
  server is stopped carries the streams and consumers over is unsure (F3). The fallback is that
  the files keep everything: a new `ANFS` refilled by the shipper from the JSONL files (the stream
  is a 90-day window).

### 3.2 Leaf nodes bound to accounts

From nats-server v2.15.1 `auth.go` (`isLeafNodeAuthorized`, `registerLeafWithAccount`) and
`opts.go` (`parseLeafAuthorization`, `parseLeafUsers`):
- `leafnodes { authorization { users: [{user, password, account}] } }`: each leaf user may name an
  `account` (else `$G`), and the leaf connection is bound to it. **No `permissions` in that list**
  (parseLeafUsers knows `user`, `password`, `account`, `proxy_required`): so wliw's note is right
  for that form.
- With **no** `authorization` block in `leafnodes`, a leaf authenticates like a client against
  the server's users (`isClientAuthorized`): it joins that user's account **with that user's
  permissions**, reversed for the leaf direction (`leafnode.go`: "the perms ... inside the hub
  need to be reversed since data is flowing in the opposite direction"). So a per-leaf
  restriction is possible, at the cost of every client user (reader, admin) also being able to
  present itself on the leaf port (still limited by its own permissions).
- A password may be a **bcrypt hash** (`comparePasswords`: `$2a$`..), so the hub need not hold
  the plaintext (natscli `nats server passwd` makes one).
- A leaf's `remotes` entry: `url` or `urls` (a list: failover), `account` (the leaf's local
  account bound to the link; default `$G`), `credentials` (a JWT `.creds` file) or the user in the
  URL, `tls`, `deny_imports`/`deny_exports`; one leaf may have several remotes (one per account it
  links). A remote's URL may be `ws://`/`wss://` (WebSocket).
- "Point both ends at the same account" (leafnode docs): subjects cross only within the bound
  pair of accounts; nothing of the hub's other accounts reaches the leaf.
- The leaf side needs no accounts of its own: its `$G` bound to the hub's account `rws` is
  enough. Only the hub's config changes for a leaf to change owner.

### 3.3 JetStream domains across leaf links, per account

- "A domain is a name that isolates one JetStream system from another across a leaf link";
  "Without distinct domains, a leaf's JetStream and its hub's JetStream collide." Each anfs host
  already has its own domain.
- In the source (`leafnode.go`), for each non-system account bound over a leaf connection with a
  domain set, the server adds the mapping `$JS.<domain>.API.>` → `$JS.API.>` **in that account**,
  and denies the plain `$JS.API.>` across the link. So the domain-qualified API (today's sourcing
  and recorder) keeps working per account pair, and only within it: from the hub's account `rws`,
  `$JS.bp1.API` reaches bp1's `$G` (bound to `rws`), never another owner's.
- The system account is not shared over the leaf links (anfs does not, and must not: sharing it
  extends the hub's JetStream instead of isolating domains).
- Cross-account JetStream (a consumer in one account on a stream in another) needs two or three
  exports (the consumer API, the delivery subject, flow control) and a JS prefix other than
  `$JS` (Synadia's ngs-xacct guide; ADR-19 for the source/mirror `external.deliver` prefix). The
  design avoids it: every stream an owner reads is in the owner's own account; cross-owner data is
  *copied* into it by an import, never read across accounts.

### 3.4 Decentralized JWT (nsc / `nats auth`) vs static config

- JWT mode: an operator signs accounts, accounts (or their scoped signing keys) sign users; the
  server trusts the operator and resolves account JWTs (a resolver); `.creds` files hold a user
  JWT and its seed; revocation is a list in the account JWT, effective after `nats auth account
  push`; scoped signing keys template a user's permissions; credential expiry is per issued JWT.
- Its payoff: an account's admin issues and revokes its users without the server's config
  changing. Its cost: operator and account keys to keep (one offline), a resolver, pushes,
  and an operator-mode server takes no `accounts {}` block (a cutover per server).
- **Fit for anfs now**: one person administers every owner, one hub, a handful of leaves. Static
  accounts in the rendered `server.conf` (core/nats already renders it from settings), leaf
  passwords as bcrypt hashes on the hub, plaintext only in the owner's vault, are enough. JWT
  becomes right when an owner administers its own users (RWS with its own admin and billing: the
  same trigger as its own tailnet).

## 4. What it means for this star

| Question | Answer |
| --- | --- |
| Separate owners on the network | one tailnet, a tag per owner, grants per owner tag; every owner tag may reach only the hub's leaf port |
| Separate owners on the bus | an account per owner on the hub, each leaf bound to its owner's account; a leaf host keeps `$G` locally |
| Cross-owner traffic | an `agents` account on the hub: a service import per owner to publish (attested by the export's `accounts:` restriction), a stream import per owner to receive, copied into the owner's own stream |
| Where streams live | each host's `ANFS` in its own domain (unchanged); on the hub, each owner account's `ANFS` sources that owner's leaves (today's star, once per account); `AGENTS` (the cross-owner record) in `agents`; an `INBOX` per owner account on the hub |
| Credentials | a leaf user per host, bound to its owner's account; plaintext in the owner's 1Password vault (fnox, as today); the hub holds a bcrypt hash; rotation by a second user name for the overlap |
| JWT | not now; when an owner gets its own admin |
| Two tailnets | not on one client; device shares are unreachable from tagged nodes, so a separate tailnet means the leaf link leaves the tailnet (TLS) |

## Sources

- Tailscale: [fast user switching](https://tailscale.com/kb/1225/fast-user-switching),
  [tailscaled](https://tailscale.com/kb/1278/tailscaled),
  [multiple tailnets](https://tailscale.com/kb/1509/multiple-tailnets),
  [sharing](https://tailscale.com/kb/1084/sharing), [tags](https://tailscale.com/kb/1068/tags),
  [grants](https://tailscale.com/kb/1324/grants),
  [policy syntax](https://tailscale.com/kb/1337/policy-syntax),
  [Funnel](https://tailscale.com/kb/1223/funnel).
- NATS: [accounts](https://docs.nats.io/running-a-nats-service/configuration/securing_nats/accounts),
  [cross-account](https://docs.nats.io/learn/security/cross-account),
  [leaf nodes](https://docs.nats.io/running-a-nats-service/configuration/leafnodes),
  [JetStream on leaf nodes](https://docs.nats.io/running-a-nats-service/configuration/leafnodes/jetstream_leafnodes),
  [JWT](https://docs.nats.io/running-a-nats-service/configuration/securing_nats/jwt),
  [ngs-xacct guide](https://github.com/ConnectEverything/ngs-xacct-guide),
  nats-server v2.15.1 `server/{opts,auth,leafnode,jetstream,server}.go`.
