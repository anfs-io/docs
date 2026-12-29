---
type: item
id: anfs-74cd8
title: "A bus link across two fleets: LGAT's Mac a leaf of Roteoh's hub, scoped to the organisation lgat"
kind: plan
state: ready
unit_id: remote-agents
tags: [fleet, security]
refs: [anfs-rrwzu, anfs-ceeb, anfs-tbur1, anfs-u8krt, anfs-c0gi, anfs-gu7u9, anfs-5g2cf]
name: dresser
created_at: "2026-12-28T17:07:16+08:00"
generated: {by: claude-code, at: "2026-12-28T17:03:37+08:00"}
---

# A bus link across two fleets: LGAT's Mac a leaf of Roteoh's hub, scoped to the organisation lgat

**Needs the person:** answer Q1-Q17 (the end of this item); then, once the builds are released,
the hand steps on both Macs (section 4). Implode and the tailnet's policy are yours alone (tier 3
and an outside service).

## Spec

The person (2026-12-28; the logs of gravy and tango say the same):

- **This Mac is Roteoh's** (a consultancy). It runs the organisations anfs, cnfs and roteoh;
  anfs and cnfs are built here.
- **The second Mac is LGAT's**: the organisation lgat holds it. The person implodes it and
  installs anfs and its brew packages by hand.
- **Roteoh has LGAT as a customer.** One bus link between the two Macs. LGAT, on its Mac, sees
  only lgat's organisation on Roteoh's Mac, never Roteoh's other organisations or customers
  (LGAT is the only customer for a while). Roteoh's side sees what it needs of LGAT's (Q4).
- **No remote configuration** between them: no Ansible, no ssh-driven setup. Each organisation
  installs and runs its own Mac.
- **Fleet comes later**, when RWS's clusters in Singapore and Rochester are fleeted together.
  This is a step towards that, not a detour.

In the glossaries' words: two fleet nodes in two fleets (roteoh's and lgat's), each a host on
the bus; LGAT's a leaf of Roteoh's hub, through one join. (A machine is pmm's VM; owner and
device are words the glossaries avoid.)

When it is done:

- [ ] An event written in any of lgat's spaces on either Mac is in the other's `ANFS` and spool
      within a minute of both being up.
- [ ] No event of a space of anfs, cnfs, roteoh, rjayroach or rws, and no event of either Mac's
      machine scope, reaches the other Mac.
- [ ] From LGAT's leaf key, every request but its own recorders' consumers gets no answer (dvm's
      `bus.bats`, as today), and none reaches a KV bucket.
- [ ] From Roteoh's hub, no request reaches LGAT's JetStream but the one stream LGAT shares
      (B2's test): the hub cannot read or change the rest of LGAT's stream.
- [ ] From `tag:lgat`, only tcp 7422 on Roteoh's Mac is reachable (the tailnet policy's tests).
- [ ] Either Mac ends the link alone, with one command.
- [ ] Neither Mac runs a command on the other: no ssh, no Ansible, no remote setup.

## Plan

### 1. The picture

```mermaid
flowchart LR
  subgraph R["Roteoh's Mac: host mbp2, a fleet node of roteoh, the hub"]
    RO["organisations: anfs, cnfs, roteoh, rjayroach, rws, lgat (Roteoh's working copy)"]
    subgraph RH["NATS account HOST"]
      RA["ANFS: every space's events"]
      RS["ANFS_SRC_lgat-mac: LGAT's shared events, staged"]
      RK["KV buckets: agm, ppm, wsm, anfsd"]
      RD["anfsd: dispatch, inbox, notify, recorder"]
    end
    subgraph RL["NATS account DEVICE_lgat-mac"]
      RLK["LGAT's public nkey, leaf connections only"]
    end
    RU["ui on 127.0.0.1, served on 443 to the person's devices only"]
  end
  subgraph L["LGAT's Mac: host lgat-mac, a fleet node of lgat, a leaf"]
    LO["organisations: lgat, rjayroach (the person's packages)"]
    subgraph LH["NATS account HOST (B2; today the global account)"]
      LA["ANFS: every space's events here"]
      LK["KV buckets: agm, ppm, wsm, anfsd"]
      LR["anfsd: a recorder per lgat space"]
    end
    subgraph LG["NATS account HUB_mbp2 (B2, to build)"]
      LT["ANFS_TO_mbp2: lgat's spaces only"]
    end
  end
  GH[("lgat-io/.anfs on GitHub: devices/lgat-mac/device.yml, the join")]
  LT ==>|"leaf connection over the tailnet, tcp 7422, LGAT dials"| RLK
  LA -.->|"lgat's spaces"| LT
  LT -.->|"sourced by the hub"| RS
  RS -.->|"filtered again: lgat's spaces"| RA
  RA -.->|"one recorder consumer per lgat space"| LR
  RO -->|"invite, approve, revoke: commits"| GH
  LO -->|"join, leave: commits"| GH
```

| | Roteoh's Mac (mbp2) | LGAT's Mac (lgat-mac, its name the person's) |
| --- | --- | --- |
| Fleet | roteoh's (`fleet join roteoh`): Q11 | lgat's (`fleet join lgat`) |
| Organisations | anfs, cnfs, roteoh; rjayroach (the person's packages); lgat (Roteoh's working copy of its customer, Q12); rws (until RWS's fleet) | lgat; rjayroach if the person works there |
| lgat's spaces | lgat (`drz6pywmrr`), lgat/next (`m7d35btpfe`), lgat/orig (`feg4jbuqxm`), lgat/technical (`ckkrexvhio`), lgat/technical/spikes (`7angykwsww`) | the same ids (they are in lgat's sources' `space.yml`) |
| Services | nats (hub, leaf listener on its tailnet address), anfsd, agm's watch, the ui | nats (a leaf), anfsd, agm's watch, the ui if LGAT wants it |
| NATS accounts | `HOST` (its users, `ANFS`, the staging stream, the KV buckets), `DEVICE_lgat-mac`, `NONE` | `HOST`, `HUB_mbp2` (B2) |
| Tailnet | user-owned (a laptop of the person's: tango Q1's Rec) | tagged `tag:lgat` |
| Secrets | the person's backend, as today | lgat's own (sardine's fleet's organisation); nothing of the link is a secret but the leaf's nkey seed, which never leaves it |

### 2. The scoping, concretely

**The rule**: a join across fleets shares one organisation: every space of it that has an id,
on both Macs, and nothing else (Q2). Subjects are `anfs.SPACE_ID.TYPE` (the event spec, section
5): the organisation is not in the subject, so the scope is rendered as the organisation's
space ids, again on every `anfs bus reload nats` (a new lgat space is shared at the next render,
with no new invite).

**What LGAT's Mac gets from Roteoh's, and what stops it seeing more**:

| Layer | LGAT gets | What stops the rest |
| --- | --- | --- |
| Tailnet | tcp 7422 on Roteoh's Mac (the leaf listener) | the policy's one grant for `tag:lgat`; no other grant names it, so 443 (the ui), 22 and the rest are refused; the policy's `tests` block says so (F7) |
| NATS connection | one leaf connection, on its own nkey | the nkey is a user of `DEVICE_lgat-mac`, leaf connections only; the client port 47222 and monitoring 47223 listen on 127.0.0.1 |
| Account | `DEVICE_lgat-mac` imports from `HOST` only its recorders' consumers on `ANFS`, one per lgat space, and their acks | NATS accounts: nothing crosses but what `HOST` exports to that account by name (dvm 0.2; `bus.bats` refused 33 other subjects, the `@subject` trick and every other consumer's acks) |
| Subjects | `anfs.drz6pywmrr.>`, `anfs.m7d35btpfe.>`, `anfs.feg4jbuqxm.>`, `anfs.ckkrexvhio.>`, `anfs.7angykwsww.>` | each consumer's filter is part of the exported subject (`$JS.API.CONSUMER.CREATE.ANFS.anfsd-recorder-lgat-mac-ckkrexvhio.anfs.ckkrexvhio.>`): another filter is refused by the server |
| KV | nothing | no `$KV.` subject and no `KV_` stream's API is exported to a leaf's account (Q5; F5 proves it) |
| Its own events, coming in | lgat's spaces only reach `ANFS` | the staging stream `ANFS_SRC_lgat-mac` and its local filter: a forged delivery stays in staging; the hub stamps `host` from the stream (teacher, anfs-5g2cf) |

**What stops it seeing another customer, or Roteoh's other organisations**: each customer's
leaf is its own account (`DEVICE_x`), and an account's imports are named after its own
consumers and its join's spaces. anfs's, cnfs's, roteoh's and rws's space ids are in no join,
so no export names them; the machine scope (`anfs.machine.>`) is never a join's. A second
customer's account and the first's share nothing, not even the staging stream.

**The other way, what Roteoh's hub gets from LGAT's Mac.** As bus.sh renders it today, the leaf's
remote denies only `anfs.>`, and the leaf gives the hub its whole JetStream API
(`$JS.lgat-mac.API.>`): by that reading the hub's admin can read, purge or delete all of LGAT's
`ANFS`, every space and the machine scope (F1 proves or breaks it). Within one fleet that is the decided trust ("the hub trusts itself towards the leaf",
plaza's proposal 8). Across fleets it breaks the person's rule, so B2 binds the leaf's remote to
an account of LGAT's own, `HUB_mbp2`, holding one stream, `ANFS_TO_mbp2`: LGAT's anfsd fills it
from its `ANFS`, lgat's spaces only, and the hub sources that stream, never `ANFS` (Q3). Each end
then guards itself, and neither trusts the other's configuration.

**The tailnet's tags and grants** (the person's, in the admin console; tsm prints it, B5):

```jsonc
"tagOwners": { "tag:lgat": ["autogroup:admin"] },
"hosts":     { "roteoh-hub": "100.x.y.z" },          // Roteoh's Mac's tailnet address
"grants": [
  // your own devices, user-owned, reach each other
  {"src": ["autogroup:member"], "dst": ["autogroup:self"], "ip": ["*"]},
  // the person reaches LGAT's Mac (it is theirs to run, and optional)
  {"src": ["autogroup:admin"], "dst": ["tag:lgat"], "ip": ["*"]},
  // LGAT's Mac reaches the hub's leaf port, and nothing else
  {"src": ["tag:lgat"], "dst": ["roteoh-hub"], "ip": ["tcp:7422"]}
],
"tests": [
  {"src": "tag:lgat", "accept": ["roteoh-hub:7422"], "deny": ["roteoh-hub:443", "roteoh-hub:22", "roteoh-hub:47222"]}
]
```

A tailnet on Tailscale's default policy (everything to everything) must have it replaced before
LGAT's Mac joins: otherwise LGAT reaches Roteoh's ui, which has no login (cotton: a tailnet
browser gets every action). Roteoh's Mac never needs to reach LGAT's: the leaf dials.

### 3. The link

**Who and which way (Q1)**: Roteoh's Mac is the hub; LGAT's Mac is a leaf of it, through one
join. A consultancy's hub has one join per customer, each its own account. The reverse (Roteoh a
leaf of a customer's hub, gravy's first case) comes when a customer runs a hub of its own (RWS's
clusters).

**How it's made, commands first** (the person's rule: the CLI, then its ui; `anfs device` is
dvm's command until millpond, anfs-m5qb3, renames it):

| Where | Command | What it does |
| --- | --- | --- |
| Roteoh's Mac | `anfs device invite lgat-mac --owner lgat --organization lgat` (B1) | writes `devices/lgat-mac/device.yml` in lgat's default source, the join `invited`, commits and pushes; prints the line for LGAT: `anfs device join lgat/lgat-mac/NONCE` |
| LGAT's Mac | `anfs device join lgat/lgat-mac/NONCE` | pulls, gathers its facts, makes its nkey (the private half stays in its state), writes the public half, `joined`, commits and pushes |
| Roteoh's Mac | `anfs source pull lgat && anfs device approve lgat-mac` | checks the record, sets `active`, renders `DEVICE_lgat-mac` and restarts its NATS |
| LGAT's Mac | `anfs source pull lgat && anfs bus reload nats` | renders `HUB_mbp2` and the remote (B2); dials the hub |
| both | `anfs bus status`; `wsm event ls` | the link rows ok; an event in lgat/technical from the other Mac |

The invite's line travels by hand (the same person is at both Macs); git carries the rest. The
ui (the fleet collection's Joins tile reads `anfs.bus.status` already) comes after the CLI.

**What's exchanged**:

| What | How it crosses | Acted on by the other Mac |
| --- | --- | --- |
| Events of lgat's spaces, both ways | up: the hub sources `ANFS_TO_mbp2`; down: LGAT's recorders consume the hub's `ANFS`, one consumer per space | recorded and shown (spool, ui, `wsm event ls`) |
| Coordinator messages (`message.sent` to a space's coordinator) | as events of the space | today never: anfsd acts only on its own host's events (`cloudevent.Foreign`); B4 (Q6) |
| Approvals: asked (`approval.requested`, `message.sent` kind approval) and answered (`message.answered`) | as events of the space | seen on both; an answer from the other Mac counts only by B4 (Q6) |
| Notifications | none cross: each Mac notifies of its own host's events | unchanged |
| KV reads | none (Q5) | each Mac's buckets are its own |
| The join's record | git, lgat's default source (Q10) | each Mac pulls before it acts |

**How it's revoked (Q7)**:

- **Roteoh ends it**: `anfs device revoke lgat-mac` on Roteoh's Mac: the join `revoked` (a
  commit), `DEVICE_lgat-mac` gone, NATS restarted, so the leaf connection drops at once.
- **LGAT ends it**: `anfs device leave mbp2` on LGAT's Mac (B3): `HUB_mbp2` and the remote gone,
  NATS reloaded, the join `left` (a commit). Roteoh's next render drops its account; until then
  nothing dials it.
- **The tailnet**: the person removes the grant (or the node) in the console.
- What crossed stays with the Mac that received it (its spool and `ANFS`): revoking stops the
  flow, it erases nothing.

### 4. By hand

**First, on Roteoh's Mac** (the person's: live config):

1. The tailnet's policy as in section 2, saved with its `tests` (the console refuses it if a test
   fails).
2. `nats.local.env`: `ANFS_NATS_LEAF_LISTEN` to this Mac's tailnet address (`tailscale ip -4`;
   today the LAN's 172.31.3.10), the stale `ANFS_NATS_LEAVES=sapphire` line removed; `anfs bus
   reload nats`.
3. `ppm install anfs/dvm`; `fleet join roteoh --commit` (Q11).
4. The release with teacher and B1-B4 pushed and published (push is yours: Q14).

**On LGAT's Mac, in order** (14 steps):

1. `anfs implode --all` (tier 3: everything of anfs on that Mac goes; it is a test Mac, nothing
   to keep).
2. The Xcode Command Line Tools and Homebrew.
3. `brew tap anfs-io/tap && brew install anfs-io/tap/fleet anfs-io/tap/anfs`, then `anfs setup`
   (the release of step 4 above, never a checkout: Q14; the tap's fleet formula is `fleet` as
   released in 0.51.0, which fleet's README already calls `anfs-fleet`).
4. `ANFS_HOST=lgat-mac` in `~/.config/anfs/anfs.local.env` (a host name no other host on either
   fleet has: it is the JetStream domain).
5. `gh auth login` as an account that may push to lgat-io (LGAT's GitHub identity).
6. `anfs organization create lgat lgat-io` (and `anfs organization create rjayroach` if you
   want your packages there).
7. `fleet join lgat --commit`, then `anfs source push lgat`.
8. `wsm install lgat/` (lgat's spaces, with their ids).
9. `stm install bus` and `ppm install anfs/dvm`.
10. Tailscale (as on this Mac: tsm's README, Platform notes); `~/.config/tailscale/config.yml`
    with `hostname: lgat-mac` and `tags: [tag:lgat]`; a single-use, pre-approved auth key
    tagged `tag:lgat` made in the console; `tsm join`.
11. `ANFS_NATS_JOIN_URLS=mbp2=nats-leaf://roberts-macbook-pro.beardie-kardashev.ts.net:7422` in
    `~/.config/anfs/tools/nats/nats.local.env` (the hub's bus name, mbp2, is not its tailnet
    name).
12. Check the tailnet: `nc -z roberts-macbook-pro.beardie-kardashev.ts.net 7422` succeeds, `443`
    and `22` are refused.
13. On Roteoh's Mac `anfs device invite ...` (section 3); here `anfs device join` with its line;
    after Roteoh's approve, `anfs source pull lgat && anfs bus reload nats`.
14. Check: `anfs bus status` (the link row ok); `wsm event ls` shows an event Roteoh's Mac wrote
    in lgat/technical; none of anfs's, cnfs's or roteoh's spaces (`anfs bus nats -- stream info
    ANFS` counts lgat's subjects only from mbp2).

cotton (anfs-c0gi) automates steps 9-13 later; until then this list is the script.

### 5. What exists, what's built here, what's left for fleet

**Exists** (v0.51.0, released): dvm's invite, join, approve and revoke on git with public keys
only; each leaf its own NATS account on the hub; the bus filtered by space per join; the staging
stream and its second filter; a recorder per joined space on the leaf; `fleet join`, `fleet show`,
`fleet node ls`; tsm's tagged join. On main, not pushed: haven's KV bucket per owner (anfs-1e99h:
nothing of it crosses a link).

**Built here**, each with its test, in order:

| | What | Where | Size |
| --- | --- | --- | --- |
| teacher (anfs-5g2cf) | the hub stamps `host` from the staging stream an event came by, and refuses a line naming another host: today a leaf's event with no `host` starts the hub's runs | runtime | S (its own item, first) |
| B1 | a join scoped to an organisation: `--organization` on invite, `organization:` in the join, `dvm __bus` expanding it to the organisation's space ids at each render; a join across fleets marked as such (the leaf's fleet's organisation is not the hub's) | dvm, nats | S |
| B2 | the leaf guards itself across fleets: `HOST` and `HUB_HUBNAME` on the leaf, `ANFS_TO_HUBNAME` filled from `ANFS` by the join's spaces, the remote bound to it, anfsd's recorders a user of it; the hub sources `ANFS_TO_HUBNAME`. A join within one fleet stays as today | nats, runtime | L |
| B3 | `anfs device leave HUB`: the leaf ends a join alone | dvm, nats | S |
| B4 | a joined host's `message.sent` to a coordinator here, and its `message.answered` to an approval asked here, are acted on when the space's policy names the writer's organisation (Q6), attested by teacher's stamp | runtime, agm | M |
| B5 | `tsm help prereqs` prints the policy of section 2 for a fleet's tags, with its tests (no API writes) | tsm | S |
| B6 | the nats and dvm READMEs, How the parts talk, the glossaries once the words are settled | kernel docs | S |

**Left for fleet** (badger, anfs-gu7u9; the fleet design's "Later", items 3, 5 and 7):

- The federation's record: `federations:` in each fleet's file, naming the other fleet and its
  joins; this link's dvm record moves under it (Q13).
- Identities in the node's entry (`identities:`), dvm reading them from there.
- A hub on an always-on fleet node, moved without re-joins (holly, anfs-1ny19); laptops make poor
  hubs.
- A tailnet per fleet with the hub's node shared into it, or Headscale (anfs-nqfrx), when lgat or
  RWS has its own admin; JWT accounts with it (tango Q5).
- RWS: Singapore's and Rochester's clusters in rws's fleet, a hub per site and joins within the
  fleet (trusted, as today), Ansible for their configuration (sketch, anfs-twrei, kept in view);
  federations from rws's fleet to lgat's (LGAT is RWS's first tenant) and to roteoh's.
- Fleet version skew between hubs and leaves (drawer, anfs-5khaa): the two Macs run different
  releases from day one (Roteoh's from source, LGAT's from Homebrew).
- Work on another fleet node over the bus, never ssh (mayfly, anfs-nxnc8, proposal 2): B4 is its
  first case, inside a shared organisation.
- The secrets backend and bootstrap credential per fleet node (sardine, anfs-ftkl4).

### 6. Effort and risks

**Effort**: about five agent days of builds (teacher and B1, B3, B5, B6 half a day each; B4 one
to one and a half; B2 two, its falsifying tests first), a push and a release (yours), then an
hour or two of hand steps on the two Macs.

**Risks**:

- **B2 may not work as drawn.** Sourcing across a leaf connection bound to a non-global account
  with its own domain is unproven here. F2 first: if it breaks, LGAT's anfsd publishes copies
  into `ANFS_TO_mbp2` instead of sourcing (one more writer, the same boundary).
- **Teacher is open today**: without it a leaf's event can start the hub's paid runs. It comes
  before any join across fleets.
- **The ui**: Roteoh's ui is served to the tailnet with no login. The policy must be in place
  before LGAT's Mac joins the tailnet (step 1 before LGAT's step 10).
- **Commercial use**: Tailscale's Personal plan is non-commercial (gravy); a consultancy and its
  customer on it is not (Q9).
- **Both are laptops**: Roteoh's lid shut is no hub. The leaf catches up when it reconnects (the
  sourcing resumes, the recorders' durables hold); past the staging stream's duplicate window
  copies may land again (the recorders skip them by id).
- **Disk**: a staging stream per leaf reserves its size out of `ANFS_NATS_MAX_FILE` (2 GiB; 1.0
  GiB reserved today); since anfs-ytxbm (on main, not released) a staging stream is
  `ANFSD_STAGING_MAX_BYTES` (16 MiB), so many customers fit, and `anfs bus status` says how many
  more. `ANFS_TO_HUBNAME` on the leaf is sized the same way.
- **Version skew** (drawer): the two Macs on different releases; a breaking bus change cuts the
  link until both upgrade.
- **An organisation's publisher user** (`ANFS_BUS_LAYERS`) still publishes into any scope (tofu,
  anfs-1pu8y): not a link risk (nothing crosses but joined spaces), a local one on each Mac.
- **The record's home**: lgat's default source takes Roteoh's commits (Q10); a consultant losing
  push access stops invite, approve and revoke, never the running link.

### Falsifying tests

On real nats-server processes on loopback in temp HOMEs (dvm's `bus.bats` and `rawleaf.py`
style), never the live bus:

| # | Assumption | Breaks it if |
| --- | --- | --- |
| F1 | today's gap: from the hub's admin, `stream info` and `stream get` on the leaf's domain reach a space not joined | they get nothing (then B2 is smaller than drawn) |
| F2 | B2: the hub sources `ANFS_TO_HUBNAME` across the bound account, and only the joined spaces arrive | the sourcing stalls, or a space not joined or the machine scope arrives |
| F3 | B2: from the hub (a raw hub that obeys nothing), every JetStream request on the leaf's domain but `ANFS_TO_HUBNAME`'s sourcing is refused | any other answers |
| F4 | B1: a space added to lgat after the approve is shared at the next reload on both ends, with no new invite; a cnfs space never | it is not shared, or cnfs's is |
| F5 | no KV: from the leaf's key, `$KV.wsm.>` and `$JS.API.STREAM.INFO.KV_wsm` get no answer | one answers |
| F6 | B3: `leave` on the leaf drops the link with no step on the hub, and the record says `left` | the hub still sources it, or needs a revoke |
| F7 | the tailnet policy (the person's): its `tests` block saved in the console | the console refuses it |
| F8 | B4: a `message.sent` from the leaf into an lgat space wakes the hub's coordinator only when the space's policy names lgat; one stamped with another host is refused | it wakes without the policy, or the forged one wakes it |

### The items this draws on

| Item | What it becomes (Q16) |
| --- | --- |
| gravy (anfs-rrwzu) | kept, narrowed to its second case (a hosted monitoring service); its first case (a consultancy on a client's bus) absorbed here, reversed: the customer is a leaf of the consultancy's hub |
| tango (anfs-ceeb) | absorbed: its tailnet tags (here per fleet's organisation) and its TLS question (Q15); its `agents` account dropped (messages travel in the shared organisation's spaces); its owner accounts already superseded by dvm's accounts per leaf |
| ginger (anfs-tbur1) | absorbed: the link scoped by organisation, its accounts and its isolation are this plan; "federation" goes to the word session |
| plaza (anfs-u8krt) | kept: the base this builds on (invite, join, approve, revoke, accounts per leaf); its runbook stays its own |
| cotton (anfs-c0gi) | kept: zero-touch joining automates section 4's hand steps later |

Also read: badger (anfs-gu7u9) for where it leads; haven (anfs-1e99h: KV per owner, nothing of
it crosses); mayfly (anfs-nxnc8: work over the bus to the other host's anfs, B4); sketch
(anfs-twrei, kept in view: nothing here uses Ansible or ssh); sardine (anfs-ftkl4: no secret
crosses the link); turbine (anfs-n9lr: the ui stays on localhost, and no `ssh host anfs connect`
between the two fleets).

## Questions

Each worded so yes takes the Rec.

**Decided:** (the person, 2026-12-28) Q1 yes, Q3 yes, Q4 yes, Q5 yes. Q2 no, and instead (the person): a join shares **one space and its child spaces**, any space of the organisation, the root space only when the whole organisation is meant. The scope is rendered as the space ids of that subtree on every render, so a new child under it is shared at the next render and a sibling never is; never the machine scope; the subjects unchanged. The join's scope is a space, not an organisation (`space:`, the word to the session with Q17's). Q6-Q9 yes (acting on another host's events only when the space opts in and the hub stamped the writer's host; either end ends it alone, what crossed stays; one tailnet, `tag:lgat` granted the leaf port only, the default policy replaced first; the Personal plan while it is test data). Q10-Q13 yes (the person, 2026-12-29): the join's record in lgat-io/.anfs, Roteoh's push access accepted; each Mac held by the organisation it serves, reversing badger's rule for this Mac; lgat stays here as Roteoh's working copy, rws until its fleet; no new record, `federations:` at fleet. And (the person): the link ships as the CLI first; the person sets it up and tears it down from both Macs by the commands; the ui plugin is built only after that and a review of the use cases and the security, with a glossary section on sharing and a user guide. Q14-Q17 yes (the person, 2026-12-29): LGAT's Mac on released formulas only, the link waiting for that release; no TLS while on the tailnet, TLS when a link leaves it (reverses tango's Q6 Rec); the five items as the table says; the words (federation, customer, the join's `space:` scope, leave, the hub's account) to silver's session. All seventeen answered.

1. **Direction**: the consultancy's host is the hub and each customer's a leaf of it (one join,
   one account per customer); the reverse when a customer runs its own hub. Rec: yes.
2. **Scope**: a join across fleets shares an organisation (every space of it with an id,
   re-rendered as spaces come and go), never a list of spaces or the machine scope; the
   organisation stays out of the subject (no spec change). Rec: yes.
3. **Each end guards itself across fleets**: within a fleet a leaf trusts its hub (as decided);
   across fleets the leaf binds its remote to an account of its own holding only the shared
   organisation's events, so the hub cannot read or change the rest of its stream. Built before
   LGAT's Mac joins. Rec: yes.
4. **What Roteoh's side sees of LGAT's**: the events of lgat's spaces as written on LGAT's Mac
   (runs, reports, messages, approvals asked) and nothing else: not LGAT's machine scope, its KV
   buckets, its other organisations or its ui. Rec: yes.
5. **No KV crosses a link**: each host's buckets are its own; what another host needs travels as
   events. Rec: yes.
6. **Acting on another host's events**: a message to a coordinator here, or an answer to an
   approval asked here, written on a joined host, is acted on only when the space's `space.yml`
   (in the organisation's source) names the writer's organisation for that act, and the hub has
   stamped the writer's host from the stream it came by. Today nothing of another host is acted
   on. Rec: yes.
7. **Either end ends it alone** (revoke on the hub, leave on the leaf), and what crossed stays
   with the host that received it. Rec: yes.
8. **The tailnet**: one tailnet for now (yours), a tag per fleet's organisation on its tagged
   nodes (`tag:lgat`), a customer's node granted the hub's leaf port and nothing else; your
   laptops stay user-owned; a tailnet per fleet later, with the hub's node shared into it.
   Rec: yes.
9. **Commercial use**: the Personal plan while both Macs are yours and the data is test data; a
   paid plan or Headscale before a customer's real data crosses. Rec: yes.
10. **The record's home**: the join's record in the customer's default source (lgat-io/.anfs, as
    dvm decided), written by both; the consultancy's push access to it accepted. Rec: yes.
11. **Who holds a fleet node**: the organisation whose business it serves (roteoh here, lgat
    there), never the person who operates it; rjayroach holds packages, not these Macs. This
    reverses badger's "rjayroach owns the laptops" for this Mac. Rec: yes.
12. **lgat on Roteoh's Mac**: it stays, Roteoh's working copy of its customer (the same sources,
    spaces and ids), and is exactly what the join shares; rws stays until RWS's fleet. Rec: yes.
13. **The first federation**: recorded as dvm's join now, with no new record; it moves under
    each fleet's `federations:` when fleet builds them. Rec: yes.
14. **LGAT's Mac runs released formulas only** (never a checkout), so the link waits for a
    release with teacher and B1-B4. Rec: yes.
15. **No TLS on the leaf listener while every link is on the tailnet** (WireGuard encrypts, the
    nkey authenticates the leaf); with fleet, when a link leaves the tailnet. This reverses
    tango's Q6 Rec (TLS from the first other leaf). Rec: yes.
16. **The five items** as the table above says: gravy kept (narrowed), tango absorbed (its
    `agents` account dropped), ginger absorbed, plaza kept, cotton kept. Rec: yes.
17. **The words go to silver's (anfs-t11yo) word session, nothing settled here**: federation (a
    link between two fleets; ginger's word), customer (an organisation a consultancy works for;
    tenant stays a product's), a join's `organization:` scope, leave (the leaf's end of a join),
    and the leaf's account for a hub (`HUB_HUBNAME`). Rec: yes.

## Log

### 2026-12-29

- state: draft → ready (claude-code)
