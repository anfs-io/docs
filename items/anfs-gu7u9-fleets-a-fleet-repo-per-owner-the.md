---
type: item
id: anfs-gu7u9
title: "Fleets: an organisation's fleet nodes in its sources, joined by fleet, and what anfs runs on each"
kind: plan
state: draft
unit_id: platform
tags: [fleet]
name: badger
needs: person
created_at: "2026-12-23T10:29:56+08:00"
generated: {by: claude-code, at: "2026-12-23T10:29:56+08:00"}
---

# Fleets: an organisation's fleet nodes in its sources, joined by fleet, and what anfs runs on each

Rewritten 2026-12-30 into one current plan (the person), against what shipped in 0.52.0 and this
week's decisions. The text of 2026-12-23 to 2026-12-29 is in git: its last commit is 5a6ce22
(`git show 5a6ce22:items/anfs-gu7u9-fleets-a-fleet-repo-per-owner-the.md`).

## Goal

Every computer that runs anfs is a fleet node of the one organisation that holds it, its entry
in that organisation's records: what it is, which organisations it hosts, what anfs runs on it,
who operates it. From the entries come what is above one host: the bus links and federations,
which host answers for a store, upgrades across nodes, cim's sites, the bootstrap credential. The
first milestone is small: real fleet nodes joined, this Mac in Roteoh's fleet and BP1, node2 and
node3 in rws's, with nothing built on them yet.

## What is true now

Read 2026-12-30 (kernel b48d4d7e, anfs 0.52.0 on this Mac).

- **The fleet tool has shipped**: kernel `packages/fleet` 0.52.0 (horn's task 5, rooster's
  rework), in 0.51.0 and 0.52.0. Commands: `join`, `leave`, `show`, `path`, `cd`, `node list|show|
  validate`, `config`, `git`. The fleet door: `install.sh --fleet`, or `ppm install anfs/fleet`
  (it brews `anfs-io/tap/anfs-fleet` on `anfs-core`). Its tests: `packages/fleet/tests/fleet.bats`,
  21 (21 of 21 at rooster's merge, 94ae2cbd; not run for this rewrite).
- **What join does**: it writes `nodes/<node>/node.yml` (host, os, arch, joined) in one of the
  organisation's sources, moves `~/.config/anfs/machine.yml` beside it and links it back, so
  `anfs organization`, `anfs source` and `anfs updates set` write the entry from then on. The
  source: the one holding the entry already, else `--source`, else `ANFS_FLEET_SOURCE`, else the
  default source (`anfs`, the organisation's `.anfs`). A public repository is said and asked first
  (GitHub's API, unauthenticated); under talc (anfs-xd0jk) a public `.anfs` is a step not yet
  taken, so the warning is a guard, not the expected case. It never pushes (`anfs source push`). `nodes` is a kind:
  `anfs catalog list nodes` counts them.
- **The fleet's pages**: anfs/fleet's ui plugin (`packages/fleet/ui`: Nodes, a node, the phone)
  in the one dashboard, the Fleet collection (`meta.ui`). The old container,
  `containers/fleet-ui`, is on hold (anfs-0ha10, 2026-12-23: kept, not developed, not removed).
  village (anfs-9w6ck) says it broke on the regenerated SDK; c9ec5f8b (2026-12-24, after village
  was filed) moved both to typed results ("the fleet plugin's tests pass again"); village is still
  open (Q5).
- **Not built**: `fleet move`, identities, tailnets, the secrets backend's reference, the
  fleet-wide defaults, federation, stacks per node (the fleet design's Later, below).
- **No fleet exists**: no source of any organisation on this Mac has a `nodes/` folder;
  `fleet show` here says "this machine is in no fleet".
- **The updater** (lizard, anfs-x3638; linden, anfs-3zpg1; both done): `anfs upgrade`, its
  settings in `machine.yml`'s `updates:` (`anfs updates show|set`), a timer in every install.
  A joined node's update settings are therefore in its entry.

| Host | Held by (dresser Q11) | Now |
| --- | --- | --- |
| this Mac (`mbp2`, Roberts-MBP-2) | roteoh | macOS, anfs 0.52.0 from the linked sources; organisations rjayroach, lgat, cnfs, rws, roteoh, anfs; roteoh's `.anfs` is `maxcole/.anfs`; the bus's hub; dsmd's scope `host` (lifeboat Q3) |
| the second Mac (`lgat-mac`) | lgat | to be imploded and reinstalled from released formulas (dresser, anfs-74cd8, its hand steps) |
| BP1 (172.31.1.11, `bp1`) | rws | Debian 13 arm64, fresh 0.52.0 (2026-12-29, Linuxbrew); rws/anfs (`rws-io/.anfs`, private) cloned through the person's forwarded agent, so the updater cannot pull it (yoga, anfs-0mi2s) |
| node2 (`node2`) | rws | a Proxmox node of rws's lab under cim; the baseline until node3's lab is verified, then reinstalled (rws/technical's order, 2026-12-29); Singapore to be |
| node3 (`node3`) | rws | fresh Debian 13, 0.52.0; rws/technical's lab on it (bracelet), Rochester to be; wbk1o and bluegrass (anfs-x5367) found there and on BP1 |

The 0.52 package root's bugs found on BP1 and node3: blossom (anfs-u2r9o, done), bluegrass
(anfs-x5367: `stm install anfs/cim-lab` cannot reach anfs/system), wingspan (anfs-wbk1o: pmm
finds no installer in the package root), anfs-2onie (the anfs-core formula rewrites VERSION),
anfs-59reh (BP1's setup messages). None blocks a `fleet join`; bluegrass and wingspan block rws's
lab on those hosts.

## Decided

What still holds, one line each, newest last within each source.

- **Decided:** (the person, 2026-12-23) a fleet node is in exactly one fleet; it may join several tailnets on behalf of the organisations it hosts.
- **Decided:** (the person, 2026-12-23) one operator a node: on a Mac the person; on rws's nodes whoever manages them, mostly configured remotely (how: sketch, anfs-twrei, open).
- **Decided:** (the person, 2026-12-23) the fleet's tool joins a node to its fleet; a node is identified by an id within its fleet; host-level identities (its tailnet node and the like) are attributes of its entry.
- **Decided:** (the person, 2026-12-23) joining adopts the node's existing `machine.yml`; it moves into the fleet's records.
- **Decided:** (the person, 2026-12-23) the bootstrap credential: one per node, for its secrets backend (with 1Password a service account's token); the concept first, mechanisms later.
- **Decided:** (the person, 2026-12-23) a member of a fleet is a fleet node; a cluster's physical nodes (rws's Proxmox boxes under cim) are its fleet's nodes, the fleet lists every one, and cim's site refers to them; a lab's nodes (pmm's virtual machines) are not fleet nodes.
- **Decided:** (the person, 2026-12-23) no overlap with cim: cim builds and runs Proxmox clusters; rws's fleet uses cim for its clusters.
- **Decided:** (the person, 2026-12-23) federation (the buses of two fleets) is decided at the fleet level.
- **Decided:** (the person, 2026-12-23) the person's own packages (rjayroach's `.anfs`: nvim and the rest) go onto any node of any fleet the person works on; how a person's extensions are found is deferred.
- **Decided:** (the person, 2026-12-23, rooster anfs-e1qgw) the fleet lives in its organisation's sources, the default source `.anfs` unless a setting names another; nodes are a kind; private sources are a pattern of organisations, not a fleet feature; `fleet join` warns before writing into a public repository (since talc a guard: `.anfs` may be private); a node's write access to its organisation's source is accepted.
- **Decided:** (the person, 2026-12-23, hilltop anfs-ewjz8) no automatic canary or staggering: a release says whether it is breaking; a breaking one is upgraded together, by the fleet's manager, a stand-down over the bus first, then the upgrade to all.
- **Decided:** (the person, 2026-12-26, sailor anfs-qopfp) for now, by hand: one key pair for agents, its public key on each host; sailor's packages wait for this work.
- **Decided:** (the person, 2026-12-29, dresser Q11) a fleet node is held by the organisation whose business it serves, never the person who operates it: this Mac roteoh's, the second Mac lgat's; rjayroach holds packages, not these Macs.
- **Decided:** (the person, 2026-12-29, dresser Q10, Q13, Q14) a join across fleets is recorded in the joining organisation's default source (dvm's record, no new one) and moves under the fleets' federation record when fleet builds it; LGAT's Mac runs released formulas only.
- **Decided:** (the person, 2026-12-29) the order: fleet before the phone (marsh, anfs-ouae5), which is a client of the fleet.
- **Decided:** (the person, 2026-12-29, lifeboat anfs-sujq3 Q3) dsmd's scope is a setting in the host's `machine.yml` (`host`, `organisation` or `space`, default `organisation`); this Mac sets `host`. Lifeboat's spec: dsmd never listens on the network; a store on another host answers through that host's toolkit API (over the tailnet, a token), forwarded to its dsmd; reads only across hosts.
- **Decided:** (the person, 2026-12-29, seaside anfs-2ie2u Q5-Q7) the SDK's `Store` model holds a store's id only, never its directory or host; a store not on this host reads as unresolved, `find!` raises `StoreNotReachable`; at fleet the token's scope decides what resolves; an external value is a GlobalID (`gid://<store_id>/<Kind>/<record_id>`).
- **Decided:** (the person, 2026-12-29, summit anfs-kb17o's goal) a space works only in the repositories its organisation owns, and owns the documents of that work; cim moves to an rws repository. Its scope, enforcement and timing are summit's, kept in view (2026-12-30).
- **Decided:** (the person, 2026-12-30, talc anfs-xd0jk) an organisation's `.anfs` holds its operation (spaces and their repositories, policies, its fleet) and may be private; a published package repository is public and stands alone, named after its publisher (`rws/cim`), never needing the publisher's `.anfs`. How a host subscribes and where that is configured are talc's open questions.
- **Decided:** (the person, 2026-12-30, keel anfs-klmu0) dsmd's core lands with keel; its optimisation is independent.

Reversed:

- A `.fleet` repository per owner beside `.anfs`, with its own clone (2026-12-23): reversed by rooster (2026-12-23): the organisation's sources.
- "A fleet's owner is an account, not necessarily an anfs organisation; rjayroach owns a fleet" and "owners now: rjayroach (the laptops) and rws" (2026-12-23): reversed by rooster (the organisation is the fleet's name) and dresser Q11 (2026-12-29: each Mac held by the organisation it serves). The consumers' glossary avoids "owner".
- "In a fleet, a machine is the physical one" (2026-12-23): replaced the same day by fleet node; a machine is pmm's virtual machine (both glossaries).
- Fleet after the phone (2026-12-28): reversed 2026-12-29 (fleet first).

Claude's choices in rooster's build, never confirmed by the person (Q4): which source join writes,
set by a fleet setting rather than in `organization.yml` (its ground: a private source's name
kept out of a public file, which talc removes, and core's format naming no fleet, which stands);
the public check through GitHub's API; join needing the organisation on the host first; no
`fleet.yml` (the organisation is the fleet's name); no `fleet implode`.

## Spec

What the fleet is, as it stands. Each part names whether it is built, and the item that builds it.

1. **Where the nodes are** (built; Q1 may change the default). A fleet is the nodes of one
   organisation, `nodes/<node>/node.yml` with the adopted `machine.yml` beside it, in one of that
   organisation's sources: a node in two sources is an error. A host that cannot read the source
   has a partial view and is told so. Under talc the organisation's `.anfs` and its
   `organization.yml` are private, so a separate fleet source (Q1 b) can be declared there for
   every node; `machine.yml` alone (`anfs source create <org>/<label> <repo>`) remains for a host's
   own.
2. **The entry**: `node.yml` holds references, never a secret's value. Written now: `host`, `os`,
   `arch`, `joined`. Reserved (the fleet design's): `operator:`, `role:`, `identities:` (dvm's
   tailnet node, ssh host key, bus key's public half), `secrets:` (the backend and where the
   bootstrap credential is kept), `tailnets:`, `bus:`, `stacks:`. The adopted `machine.yml` keeps
   anfs's format and carries the host's organisations, sources, `updates:` and dsmd's scope.
3. **`fleet join <org>[/<node>]`** (built): run on the node, by its operator; `--source`, `-n`,
   `--commit`; the push is `anfs source push`. A rebuilt node: its entry wins. A new host whose
   fleet's source is private clones it first (`anfs source create`, `anfs source pull`), then
   joins and finds its entry.
4. **The bootstrap credential** (concept decided, nothing built): the one secret a node holds
   before its secrets backend; its entry names the backend and where the credential is kept, never
   the value. Putting it there is the operator's. Reading its organisation's private `.anfs` (and
   the fleet's source, if Q1 is b) is the first thing it needs: on rws's nodes, rws's GitHub App's installation token (starling,
   anfs-bjxsp; yoga, anfs-0mi2s), a read-only deploy key meanwhile. Pushing a new entry is a
   write: the operator's hand at join (Q3).
5. **The operator** (decided: one a node): `operator:` in the entry. Agents reach a node over ssh
   with their own key (sailor, by hand now), later over the bus to its anfs (mayfly, anfs-nxnc8);
   configuration of rws's nodes from afar is sketch's (anfs-twrei). Acting on another host stays a
   go each time (tier 3) until the person narrows it.
6. **cim's site refers to fleet nodes** (decided, not built): a site's Proxmox nodes named by
   their fleet node ids (`rws/node2`), read through `fleet node show --json` (a toolkit API read).
   cim is rws's (summit), so the reference is rws/technical's to build; anfs offers the read.
7. **Federation at the fleet level** (decided, not built): two fleets' bus link and tailnet. The
   first, dresser's (LGAT's Mac a leaf of Roteoh's hub, one space and its children shared), is
   dvm's join record now; the fleets' federation record takes it later. With no `fleet.yml`, where
   a fleet-wide fact lives (its hub, its tailnet, its federations, defaults for its nodes) is open:
   decided when the first one is built (holly, anfs-1ny19: the hub on an always-on node).
8. **dsmd and remote stores** (decided, not built across hosts): each host's dsmd serves its own
   stores; a store held on another fleet node answers through that node's toolkit API under a
   token whose scope is the join's. The fleet says which node holds a store id (from the entries'
   organisations and spaces; how is the item's, after keel); seaside's locator resolves a
   GlobalID through it, `StoreNotReachable` when the node cannot be reached.
9. **The updater across nodes** (each host's built; the fleet's not): each node runs core's
   updater by its own `updates:`, now in its entry. Breaking releases upgrade together (hilltop,
   decided); whether the fleet's update policy binds every node is hilltop's question, kept in
   view. Pulling a private source unattended needs the node's credential (yoga).
10. **Later, in order** (the fleet design, `items/anfs-k61py-*.fleet.md`, its repository part
    replaced by rooster): `fleet move` (nodes between sources, with history); identities from the
    tailnet adapter at join, dvm reading them (with millpond, anfs-m5qb3: its `devices/` record and
    a node's entry describe one computer twice); the fleet's defaults as a layer below the node in
    the machine's cascade (a core setting fleet fills, core naming no fleet); `secrets:`,
    `tailnets:`, `bus:`; `stacks:` per node, a node rebuilt from its entry; federation.

## Related items

| Item | Where it stands | For badger |
| --- | --- | --- |
| rooster (anfs-e1qgw) | built and merged (94ae2cbd), shipped; state still ready, blocked by horn | done: Q4 |
| horn (anfs-k61py) | draft; its task 5 (the fleet tool, the anfs-fleet formula) merged | done for fleet; the rest is horn's |
| lizard (anfs-x3638), linden (anfs-3zpg1) | done | the updater each node runs |
| village (anfs-9w6ck) | draft, blocked by flicker (anfs-ts6zw) | likely fixed by c9ec5f8b: Q5 |
| hilltop (anfs-ewjz8) | ready, needs the person (kept in view) | its own item after; its policy question stays there |
| sailor (anfs-qopfp) | draft, needs the person; by hand for now | its own item after, built in fleet's context |
| yoga (anfs-0mi2s) | draft, needs the person, blocked by starling (anfs-bjxsp) | BP1's credential: blocks BP1's unattended pull, not its join |
| dresser (anfs-74cd8) | ready; waits for a release with teacher and B1-B4 | its own; its step "fleet join roteoh" is this milestone's first join; LGAT's Mac joins there |
| lifeboat (anfs-sujq3), keel (anfs-klmu0) | draft; lifeboat closes with keel | Spec 8 after keel |
| seaside (anfs-2ie2u) | draft | Spec 8: the locator through the fleet |
| summit (anfs-kb17o) | draft, needs the person, kept in view | rws's source and cim are rws's: the milestone's rws steps are rws/technical's to agree |
| bluegrass (anfs-x5367), wingspan (anfs-wbk1o), anfs-2onie, anfs-59reh | draft | not fleet's; block rws's lab on BP1 and node3 |
| blossom (anfs-u2r9o) | done | — |
| holly (anfs-1ny19), drawer (anfs-5khaa), mayfly (anfs-nxnc8), cotton (anfs-c0gi) | draft | their own items after the milestone (the hub, version skew, work over the bus, zero-touch joining) |
| sketch (anfs-twrei), sardine (anfs-ftkl4), starling (anfs-bjxsp) | draft, need the person | their own: remote configuration, secrets per node, the GitHub App |
| millpond (anfs-m5qb3) | draft, blocked by anfs-udzpy | its own; overlaps Spec 10's identities |
| vsm's items (hunter anfs-3ycw0, sorrel anfs-qxvzc, azure anfs-wlms, juice anfs-zp6a, gong anfs-zq6a, stapler anfs-xx79) | tagged fleet, waiting for it | the secrets backend per node (Spec 4); none blocks the milestone |
| sundial (anfs-d95zx), whisper (anfs-z16l3) | draft, blocked by shrike (anfs-g3v89) | clean installs; node2's join waits for its reinstall either way |
| skiing (anfs-m62lr) | draft, blocked by badger | waits |

The other items tagged fleet (`wim list --tags fleet`, 72 in all) are their units' own and wait on
the fleet as a whole; none blocks the milestone.

## The first milestone: real fleet nodes joined

Four hosts join two fleets, with the shipped `fleet` and no new code: this Mac as `roteoh/mbp2`,
then `rws/bp1`, `rws/node3` and `rws/node2`. Nothing else changes on them: no bus link, no
federation, no update policy, no remote stores. LGAT's Mac joins lgat's fleet in dresser.

```mermaid
flowchart TB
  subgraph RO["roteoh's fleet: the nodes in a source of roteoh's (Q1)"]
    MBP["mbp2: this Mac, operator the person"]
  end
  subgraph RW["rws's fleet: the nodes in a source of rws's (Q1)"]
    BP1["bp1: the backplane, Debian 13 arm64"]
    N3["node3: Proxmox, Rochester to be"]
    N2["node2: Proxmox, Singapore to be"]
  end
  subgraph LG["lgat's fleet: in dresser"]
    LM["lgat-mac: the second Mac"]
  end
  CIM["cim's site in rws-io/infra: names node2 and node3 (later, rws's)"]
  CIM -.-> N2
  CIM -.-> N3
```

What each needs, and whose each step is:

| Host | Needs | Whose |
| --- | --- | --- |
| this Mac | Q1's source for roteoh (a: `maxcole/.anfs` made private first, talc's step; b: a private repository made on GitHub, `anfs source create roteoh/fleet <repo>`, `anfs source pull`); `fleet join roteoh/mbp2 [--source <label>] -n`, then without `-n` and with `--commit`; `anfs source push` | the person: the repository (an outside service), the join (it turns this Mac's live `machine.yml` into a link: tier 3, its own go), the push |
| BP1 | rws/technical's agreement (summit); Q1's source for rws (a: `rws-io/.anfs`, private already); `ppm install anfs/fleet` if absent; `fleet join rws/bp1 [--source <label>] --commit`; the push | the person on BP1 (another host), pushing through their forwarded agent as BP1's clone was made; rws/technical agrees and records it on its board |
| node3 | the same; after rws/technical's current lab work on it | the person on node3, at rws/technical's say |
| node2 | the same; after its reinstall (node3's lab verified first: rws/technical's order) | the person on node2, at rws/technical's say |

From this Mac, with the sources pulled, `fleet node ls roteoh` and `fleet node ls rws` read every
entry: the checks need no other host.

## Needs the person

**Needs the person:** Q1 to Q6 below; then the hand steps of the milestone (its Plan, steps 3 to
6), each asked at its point.

1. **Where a fleet's nodes are stored** (the frontier). Who holds a fleet is settled (one
   organisation: rooster, dresser Q11); where its nodes are written is not. Both options below are
   built (rooster); talc (2026-12-30) lets every `.anfs` be private (each organisation's step on
   GitHub), so privacy from the public no longer separates them. A third, a level above organisations, reverses rooster and dresser Q11,
   needs code rooster removed and leaves no organisation owning it (summit): not argued further.
   The facts: this Mac, roteoh's node, hosts anfs, cnfs, rws, lgat and roteoh, and a node's entry
   (its adopted `machine.yml`) names every organisation it hosts and the sources it pulls; BP1,
   node2 and node3 are rws's and host rws; LGAT's Mac is lgat's, and Roteoh writes into
   `lgat-io/.anfs` (dresser Q10: the join's record); BP1 cannot yet pull `rws-io/.anfs` unattended
   (yoga); a GitHub deploy key serves one repository; summit: a space works only in its
   organisation's repositories.

   a) **The organisation's `.anfs`** (rooster's default).
   - For: talc names the fleet as part of what `.anfs` holds (its operation).
   - For: one repository. Every host of the organisation clones `.anfs` already (its default
     source, `organization.yml` linked), so join adds nothing to clone, push or grant; BP1's one
     credential (yoga) covers its entry too.
   - For: the default, nothing set on any host; summit holds (the organisation's own repository).
   - Against: whoever may write `.anfs` may write a node's entry, and the entry's `machine.yml` says
     which sources that host pulls: every space's agents of the organisation, and any other
     organisation given write for its joins (Roteoh on `lgat-io/.anfs`).
   - Against: every host that works for the organisation clones its nodes, its fleet or not (this
     Mac would hold lgat's and rws's entries).
   - Against: until talc's step is taken on GitHub (each `.anfs` made private, its organisation's
     step), the entries are public; join asks first.

   b) **A private source of its own, `fleet`** (`<org>/.fleet`, through `--source` or
   `ANFS_FLEET_SOURCE`).
   - For: only the fleet's operators read and write the entries; another organisation that writes
     `.anfs` for a join (Roteoh on lgat's) cannot change what a node pulls.
   - For: a host working for the organisation but outside its fleet does not clone its nodes.
   - For: summit holds too (the same organisation's repository).
   - Against: two repositories an organisation: two to clone, push and grant on every node, a
     second deploy key or the App's installation widened (yoga), and a source created on a new host
     before its join.
   - Against: under talc `.anfs` is private already, so most installs (one organisation, one operator:
     lifeboat's default) gain nothing for the second repository.

   Rec: a, the organisation's `.anfs`, with b set for an organisation whose `.anfs` another
   organisation writes (lgat, decided in dresser). Reason: talc puts the fleet there and the one
   credential matters on BP1; the write risk exists only where another organisation writes
   `.anfs`, and the setting already handles that. For the milestone: roteoh's and rws's nodes in
   their `.anfs`, each made private first.
2. **The node ids**: a node's id is its host's bus name where it has one (`ANFS_HOST`), not the
   short host name join defaults to: `roteoh/mbp2`, `rws/bp1`, `rws/node2`, `rws/node3`; the ids
   stay when node2 and node3 become Singapore and Rochester (a site's name is cim's). Rec: yes.
3. **rws's nodes join by the person's hand**: the person runs `fleet join` on BP1, node3 and node2
   (another host each: a go each) and pushes the entry with their forwarded agent, once, at join;
   the nodes' unattended pulls are yoga's credential (the App, or a read-only deploy key
   meanwhile); rws/technical agrees first and sets the timing (node2 last). Rec: yes.
4. **Close rooster as done**: built and merged at 94ae2cbd, shipped in 0.51.0 and 0.52.0, its Spec
   1-8 done; its Claude's choices confirmed (join's source order and `ANFS_FLEET_SOURCE` as the
   setting, so core's format names no fleet; the public check kept as a guard under talc; join
   needing the organisation first; no `fleet.yml`; no `fleet implode`); `fleet move` its own item.
   Where a host's subscriptions and settings are configured is talc's open question, and may move
   the setting later. Rec: yes.
5. **The fleet's pages**: close village once the fleet plugin's own test passes on main
   (`bin/plugin-test`, c9ec5f8b says it does), and remove `containers/fleet-ui` (on hold since
   anfs-0ha10; its pages are the plugin's) in a kernel item of its own. Rec: yes.
6. **The milestone joins and nothing more**: no bus link among rws's nodes, no federation, no
   update policy, no remote stores; each comes after it, in Spec order, as its own item. Rec: yes.

## Plan

For the milestone. The agents' steps are this space's (the fleet package is kernel's); the joins,
the repositories and the pushes are the person's; rws's source is rws's.

1. **The check on main** (an agent): in a temp HOME, `timeout 300 /opt/homebrew/bin/bats
   packages/fleet/tests </dev/null` (21 tests; among them "join --source private (or
   ANFS_FLEET_SOURCE): a private repository, nothing asked", "a second machine: its own entry in the
   same fleet; node list has both, this one marked", "a rebuilt node: its entry wins, in its source;
   a differing local machine.yml is kept aside, asked first", "leave: machine.yml a file again, with
   the entry's content; the entry stays", "anfs implode with the fleet joined: the machine as before
   anfs, the pushed entry kept") and `anfs tool validate packages/fleet`; the results logged here.
   With Q5: the fleet plugin's `bin/plugin-test`.
2. **Q1's answer in the docs** (an agent, kernel branch): a: fleet's README says the nodes live
   in the organisation's private `.anfs` (talc), and when to set a source of their own; b: it and
   the developers' glossary's fleet say a private source named `fleet`. Nothing else changes.
3. **The note to rws/technical** (the coordinator): `agm message send --to rws/technical --kind
   note`: rws's nodes join rws's fleet, in rws's source; its agreement and its timing. rws/technical
   records it on its board.
4. **This Mac** (the person): roteoh's `.anfs` private (talc; a) or the `fleet` source made (b),
   then `fleet join roteoh/mbp2 -n` (b: `--source fleet`), the join with `--commit`, `anfs source push`. Check: `fleet show` names roteoh/mbp2;
   `anfs organization ls` and `anfs updates show` give what they gave before.
5. **BP1** (the person, at rws/technical's say): the same with `rws/bp1`, after `ppm install
   anfs/fleet` if `fleet --version` fails; the push through the forwarded agent.
6. **node3, then node2** (the person, at rws/technical's say; node2 after its reinstall).
7. **The record** (an agent): from this Mac, `anfs source pull`, then `fleet node ls
   roteoh --json`, `fleet node ls rws --json` and `fleet node validate` for each, logged here with
   each join's commit.

Done when: `fleet node ls roteoh` lists mbp2 and `fleet node ls rws` lists bp1, node2 and node3,
each in its fleet's source and pushed; `fleet node validate` passes on both; `anfs catalog list
nodes` counts four; on each host `anfs organization ls` and `anfs updates show` are as before the
join.

Undo: on any node, `fleet leave` (its `machine.yml` a file again, the entry's content); its entry
removed by a commit in the fleet's source (`git revert` of the join's commit), pushed by the
person. A private repository made for Q1 is deleted only by the person (tier 3). Nothing else on
any host changes.

## Log

### 2026-12-30

- Q1 (the person, 2026-12-30, oboe anfs-mh1cm): the fleet goes in an operations space's repository, reversing Q1 a (nodes in the owner's .anfs).
- Q1 reopened (the person, 2026-12-30): the repository scope rule (oboe, anfs-mh1cm): .anfs the organisation, sources definitions, a space's repository instances; nodes, services, fleet devices and the tailnet's values are instances, so the fleet goes in an operations space's repository. Q1 and the device layout are asked again under it.
- Q1 a (the person, 2026-12-30): a fleet's nodes ship in the owner's .anfs, to keep it simple while in development; the case against (the access boundary, a node hosting several organisations) is reviewed after fleet as a security item of its own, before the first public release.
- The publisher rule (anfs-xd0jk, decided 2026-12-30): .anfs holds an organisation's operation and may be private; published package repositories are public and stand alone, named after their publisher. Read this item against it.
- Read against talc (the coordinator, 2026-12-30): Q1 laid out as a case, a against b, with the
  facts each rests on; Rec now a (the organisation's private `.anfs`), b where another organisation
  writes it. Q4 reworded (two of rooster's choices lose their public-`.anfs` ground); Q2, Q3, Q5, Q6
  unchanged (Q3 needs a second grant only if b).
- Rewritten into one current plan (the person, 2026-12-30): the shipped fleet 0.52.0, rooster,
  horn, this week's decisions (lifeboat, seaside, keel, summit), the hosts now, the related items
  and a first milestone; the old text's last commit is 5a6ce22. Title from ".fleet repo per
  owner" to the organisation's sources. needs: person (Q1-Q6).

### 2026-12-29

- The order (the person, 2026-12-29): fleet (badger, anfs-gu7u9) before the phone (marsh, anfs-ouae5); the phone is a client of the fleet (a token's scope on a bus link, stores on other hosts), so it comes after, the cherry on top. Reverses 2026-12-28's marsh-then-fleet.

### 2026-12-28

- Roadmap (the person, 2026-12-28): fleet comes after three milestones: Quire settled (pasture, anfs-s38n0), the anfs ui at Backlog.md's quality (dill, anfs-l3ntf), the phone (marsh, anfs-ouae5). Meanwhile Roteoh's Mac and LGAT's Mac get one scoped bus link (the link plan), a step towards fleet with RWS's clusters.
