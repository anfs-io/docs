---
type: item
id: anfs-gu7u9
title: "Fleets: nodes, services, fleet devices and the tailnet in an operations space's repository"
kind: plan
state: draft
unit_id: i1bzyccu4i
tags: [fleet]
name: badger
needs: person
created_at: "2026-12-23T10:29:56+08:00"
generated: {by: claude-code, at: "2026-12-23T10:29:56+08:00"}
---

# Fleets: nodes, services, fleet devices and the tailnet in an operations space's repository

Rewritten 2026-12-30 (second time that day) under oboe (anfs-mh1cm): the fleet is instances, so it
lives in an operations space's repository, not in a source. The text before it, with Q1 a (the
nodes in the organisation's `.anfs`), is in git: its last commit is 887ac65
(`git show 887ac65:records/anfs-gu7u9-fleets-a-fleet-repo-per-owner-the.md`); the one before that
rewrite is 5a6ce22.

## Goal

Every computer that runs anfs is a fleet node of the one organisation that holds it. A fleet is
written down once, in its organisation's operations space's repository: its nodes, the services
they run on the tailnet, the people's fleet devices that reach them, and the facts of its tailnet.
What is above one host is derived from it, never kept by hand: each node's `serve.yml`, the
tailnet's policy, DNS and device tags (a pim deployment), a service's public DNS. The first piece
of work is small: fleet moved to the operations space's repository, and four real fleet nodes
joined (this Mac in roteoh's fleet; BP1, node3 and node2 in rws's), nothing built on them yet.

## What is true now

Read 2026-12-30 (kernel b48d4d7e, anfs 0.52.0 on this Mac).

- **The fleet tool has shipped** (kernel `packages/fleet` 0.52.0; horn's task 5, rooster's
  rework): `join`, `leave`, `show`, `path`, `cd`, `node list|show|validate`, `config`, `git`; the
  fleet door `install.sh --fleet` or `ppm install anfs/fleet`; tests `packages/fleet/tests/
  fleet.bats` (21 of 21 at rooster's merge, 94ae2cbd).
- **It writes into a source**: `nodes/<node>/node.yml` (host, os, arch, joined) and the adopted
  `machine.yml` beside it, linked back as `~/.config/anfs/machine.yml`, in one of the
  organisation's sources (`--source`, `ANFS_FLEET_SOURCE`, else `.anfs`); `nodes` is a catalog
  kind; a public repository is said and asked first; it never pushes. Under oboe this is the
  wrong home: the first piece of work changes it.
- **No fleet exists**: no source has a `nodes/` folder; `fleet show` here: "this machine is in no
  fleet". Nothing to move.
- **No operations space exists**: roteoh has `technical` (its `infra` is `maxcole/roteoh-infra`),
  rws has `technical` (`rws-io/infra`, cim's site, and `cim-lab`, `docs`).
- **The tailnet today**: tsm joins each host from `~/.config/tailscale/config.yml`, one file shared
  by every host from rjayroach's user repository; what a host serves is its own
  `~/.config/tailscale/serve.yml`, applied by `tsm serve apply` (adds and changes, never removes).
  The tailnet's policy is edited by hand in Tailscale's admin console: nothing records it.
- **pim** (anfs/extensions): blueprints in sources, targets (credentials by reference only),
  deployments `deployments/<name>.yml` in any space's repository, found through `wsm repo list`;
  `pim deployment apply -n` plans, `pim deployment apply` applies the saved plan. Blueprints
  `dns-zone`, `dns-record`, `static-site` on main; `anfs/tailnet` (jar, anfs-boxs0: the policy,
  MagicDNS, nameservers, device tags; Tailscale's own provider) built on its job, the provider's
  fetch the person's.
- **cim**: a site is a directory under `ANFS_CIM_SITES_DIR`; rws's is in rws/technical's `infra`.
- **The updater** (lizard, linden: done): a node's `updates:` are in its `machine.yml`, so in its
  entry once joined.

| Host | Held by (dresser Q11) | Now |
| --- | --- | --- |
| this Mac (`mbp2`, Roberts-MBP-2) | roteoh | macOS, anfs 0.52.0 from the linked sources (a kernel merge is live here); organisations rjayroach, lgat, cnfs, rws, roteoh, anfs; roteoh's `.anfs` is `maxcole/.anfs`; the bus's hub; dsmd's scope `host` |
| the second Mac (`lgat-mac`) | lgat | to be imploded and reinstalled from released formulas (dresser, anfs-74cd8) |
| BP1 (172.31.1.11, `bp1`) | rws | Debian 13 arm64, 0.52.0 from released formulas (Linuxbrew); `rws-io/.anfs` cloned through the person's forwarded agent, so the updater cannot pull it (yoga, anfs-0mi2s) |
| node3 (`node3`) | rws | fresh Debian 13, 0.52.0; rws/technical's lab on it; Rochester to be |
| node2 (`node2`) | rws | a Proxmox node under cim; reinstalled after node3's lab is verified (rws/technical's order); Singapore to be |

bluegrass (anfs-x5367), wingspan (anfs-wbk1o), anfs-2onie and anfs-59reh block rws's lab on BP1
and node3, not a join.

## Decided

What still holds, one line each, newest last.

- **Decided:** (the person, 2026-12-23) a fleet node is in exactly one fleet; it may join several tailnets on behalf of the organisations it hosts.
- **Decided:** (the person, 2026-12-23) one operator a node: on a Mac the person; on rws's nodes whoever manages them, mostly configured remotely (sketch, anfs-twrei, open).
- **Decided:** (the person, 2026-12-23) the fleet's tool joins a node to its fleet; a node is identified by an id within its fleet; host-level identities (its tailnet node and the like) are attributes of its entry.
- **Decided:** (the person, 2026-12-23) joining adopts the node's existing `machine.yml`; it moves into the fleet's records.
- **Decided:** (the person, 2026-12-23) the bootstrap credential: one per node, for its secrets tool (with 1Password a service account's token); the concept first, mechanisms later.
- **Decided:** (the person, 2026-12-23) a cluster's physical nodes (rws's Proxmox nodes under cim) are its fleet's nodes, the fleet lists every one, and cim's site refers to them; a lab's virtual machines (pmm's) are not fleet nodes.
- **Decided:** (the person, 2026-12-23) no overlap with cim: cim builds and runs Proxmox clusters; rws's fleet uses cim for its clusters.
- **Decided:** (the person, 2026-12-23) federation (the buses of two fleets) is decided at the fleet level.
- **Decided:** (the person, 2026-12-23) the person's own packages (rjayroach's `.anfs`) go onto any node of any fleet the person works on; how a person's extensions are found is deferred.
- **Decided:** (the person, 2026-12-23, hilltop anfs-ewjz8) no automatic canary or staggering: a breaking release is upgraded together, by the fleet's manager, a stand-down over the bus first.
- **Decided:** (the person, 2026-12-26, sailor anfs-qopfp) for now, by hand: one key pair for agents, its public key on each host.
- **Decided:** (the person, 2026-12-29, dresser Q11) a fleet node is held by the organisation whose business it serves, never the person who operates it: this Mac roteoh's, the second Mac lgat's.
- **Decided:** (the person, 2026-12-29, dresser Q10, Q13, Q14) a join across fleets is recorded in the joining organisation's records (dvm's record) and moves under the fleets' federation record when fleet builds it; LGAT's Mac runs released formulas only.
- **Decided:** (the person, 2026-12-29) the order: fleet before the phone (marsh, anfs-ouae5), which is a client of the fleet.
- **Decided:** (the person, 2026-12-29, lifeboat anfs-sujq3 Q3) dsmd's scope is a setting in the host's `machine.yml`; dsmd never listens on the network; a store on another host answers through that host's toolkit API (over the tailnet, a token); reads only across hosts.
- **Decided:** (the person, 2026-12-29, seaside anfs-2ie2u Q5-Q7) the SDK's `Store` holds a store's id only; a store not on this host is unresolved (`StoreNotReachable`); at fleet the token's scope decides what resolves; an external value is a GlobalID.
- **Decided:** (the person, 2026-12-29, summit anfs-kb17o's goal) a space works only in the repositories its organisation owns, and owns the documents of that work.
- **Decided:** (the person, 2026-12-30, talc anfs-xd0jk) an organisation's `.anfs` may be private; a published package repository is public and stands alone, named after its publisher (`rws/cim`).
- **Decided:** (the person, 2026-12-30, keel anfs-klmu0) dsmd's core lands with keel.
- **Decided:** (the person, 2026-12-30, oboe anfs-mh1cm) `.anfs` holds the organisation (who it is, how it is organised), a source holds definitions, a space's repository holds instances; the fleet (nodes, services, fleet devices, the tailnet's values) goes in an operations space's repository; a fleet device is `fleet/devices/<person>/<name>.yml` there, `kind:` inside, the person's record staying in `.anfs` (hrm's `people/<handle>/person.yml`); rooster's setting names that repository, fleet learning a space's repository as its home; pim's tailnet deployment is in the same repository, its values written by fleet.
- **Decided:** (the person, 2026-12-30) the layout of the fleet in the operations repository (Spec 1) and what is derived from it, never kept by hand (Spec 6-8); the tailnet's API credential by reference only; auth keys later, a step of their own.

Reversed:

- A `.fleet` repository per owner beside `.anfs` (2026-12-23): reversed by rooster the same day.
- "A fleet's owner is an account; rjayroach owns a fleet" (2026-12-23): reversed by rooster and dresser Q11.
- "In a fleet, a machine is the physical one" (2026-12-23): replaced by fleet node.
- Fleet after the phone (2026-12-28): reversed 2026-12-29.
- The fleet in its organisation's sources, `.anfs` by default, nodes a catalog kind (rooster, 2026-12-23), and Q1 a (2026-12-30, the nodes in the organisation's `.anfs`): reversed by oboe (2026-12-30): an operations space's repository.
- rooster's "no `fleet.yml`" (Claude's choice, never confirmed): replaced by the person's layout (2026-12-30), `fleet/fleet.yml`.

## Spec

The fleet as it is to be. Each part names whether it is built and which piece of work builds it.

1. **Where the fleet is** (decided; built in the first piece, Q1, Q2). One repository of the
   organisation's operations space (Q1), found through wsm, holds:

   ```
   fleet/fleet.yml                       the fleet: its tailnet, the bus hub, defaults for its
                                         nodes, a small hand-written block of tailnet rules
                                         that do not derive
   fleet/nodes/<id>/node.yml             host, os, arch, joined; later its tailnet join
                                         (today's config.yml, per node over fleet.yml's defaults)
   fleet/nodes/<id>/machine.yml          the adopted machine.yml, anfs's format
   fleet/services/<id>/service.yml       a pcm container's address, its node, its name on the
                                         tailnet, its port, access (nodes and people)
   fleet/devices/<person>/<name>.yml     kind, its tailnet node, grants per node, a token by
                                         reference, revoked
   deployments/tailnet.yml               pim's deployment of anfs/tailnet, its values rendered
                                         by fleet (Spec 7)
   deployments/<service>-dns.yml         pim's dns-record deployment for a public service (Spec 8)
   ```

   References only, never a secret's value. A node in two repositories is an error. A host that
   has not installed the operations space has no view of the fleet and is told so.
2. **`fleet join <org>[/<node>]`** (built for a source; the first piece moves it): run on the
   node by its operator; needs the operations space installed (`wsm install <org>/operations`),
   writes `fleet/nodes/<id>/`, moves `machine.yml` there and links it back; `--commit`; never
   pushes. A rebuilt node: its entry wins. `fleet leave` undoes the link, the entry stays.
3. **The entry** (`node.yml`): written now `host`, `os`, `arch`, `joined`. Later: `operator:`,
   `tailnet:` (the node's join: hostname, tags, ssh, routes, over `fleet.yml`'s defaults),
   `identities:` (its tailnet node id, ssh host key, the bus key's public half: dvm's, millpond
   anfs-m5qb3), `secrets:` (the secrets tool and where the bootstrap credential is kept), `bus:`,
   `stacks:`. The adopted `machine.yml` carries the host's organisations, sources, `updates:` and
   dsmd's scope.
4. **A service** (later; Q8, Q9): a container pcm runs on a node, named once by its address
   (`anfs/glitchtip`: its definition in a source), reached on the tailnet by name and port, its
   access the nodes and people that may reach it. fleet records it; pcm on the node runs it. It is
   what a node's `serve.yml` and the policy's grants derive from.
5. **A fleet device** (later; Q7, Q9): a person's phone, tablet or computer that reaches the
   fleet's services over its tailnet without being a fleet node, filed under the person's handle
   (the person themselves in `.anfs`, hrm's `people/<handle>/person.yml`): its `kind:`, its tailnet
   node, its grants per node, the toolkit API token it holds by reference (lifeboat's, seaside's
   scope), `revoked:`. The phone (marsh) is the first.
6. **Each node's `serve.yml`** (later, derived; Q8): rendered from the services on that node, one
   entry per service (its port or path to the container's local target), and applied on the node
   by `tsm serve apply`. Never written by hand.
7. **The tailnet through pim** (later, derived; Q8): `fleet tailnet render` writes the values of
   `deployments/tailnet.yml` (blueprint `anfs/tailnet`, jar): the policy (fleet.yml's hand-written
   rules, plus the grants and tag owners derived from the nodes, services and fleet devices), DNS
   (MagicDNS, nameservers) and each node's tags by its tailnet node id. The values are committed and
   reviewed in the diff; `pim deployment apply -n` plans, the apply is the person's (tier 3). The
   target names the tailnet; its API credential (an OAuth client) by reference only. Auth keys
   (`tailscale_tailnet_key`) are a later step of their own, with encrypted state (sushi,
   anfs-f1fr3).
8. **A service's public DNS** (later, derived; Q8): a public service gets a `dns-record`
   deployment in the same `deployments/`, rendered by fleet, planned and applied by pim.
9. **cim's site refers to fleet nodes** (decided, not built): a site's Proxmox nodes named by their
   fleet node ids (`rws/node2`), read through `fleet node show --json`. cim is rws's (summit):
   rws/technical builds the reference; whether its site moves into rws's operations space is
   rws/technical's.
10. **dsmd and remote stores** (decided, not built across hosts): a store held on another node
    answers through that node's toolkit API under a token whose scope is the join's; the fleet says
    which node holds a store id (after keel); seaside's locator resolves through it.
11. **The updater across nodes** (each host's built): each node runs core's updater by its own
    `updates:`, in its entry. Pulling a private repository unattended needs the node's credential
    (yoga): under oboe two repositories on each node, `.anfs` and the operations repository.
12. **Later, after the parts above** (the fleet design, `items/anfs-k61py-*.fleet.md`, its
    repository part replaced by rooster and now oboe): identities at join; the fleet's defaults as
    a layer below the node in the machine's cascade (a core setting fleet fills; core naming no
    fleet); `secrets:`; `bus:` and the hub (holly); `stacks:` per node, a node rebuilt from its
    entry; federation.

## Related items

| Item | Where it stands | For badger |
| --- | --- | --- |
| oboe (anfs-mh1cm) | draft; all six decided | the rule this rewrite follows; its 4 (the `.anfs` audit) and 5 (the docs, the terms) are its own |
| talc (anfs-xd0jk) | draft, needs the person | publishers apart: `.anfs` private, packages public; its distribution questions are its own |
| bellows (anfs-30gku) | draft, blocked by badger | the security review of the fleet's home: mostly answered by oboe (its log); what is left is reviewed after the joins |
| jar (anfs-boxs0) | built on its job; the provider's fetch the person's | the `anfs/tailnet` blueprint: Spec 7's deployment |
| sushi (anfs-f1fr3), porthole (anfs-sq1fu) | draft | pim's encrypted state (before the tailnet's first real plan), blueprint contract tests |
| rooster (anfs-e1qgw) | built and merged (94ae2cbd), shipped; ready | Q5: close it; its source setting becomes the repository setting here (Q2) |
| horn (anfs-k61py) | draft; its task 5 (the fleet tool, the formula) merged | the fleet design's later parts |
| onyx (anfs-qu9s8) | ready | tsm in core, the serves from the CLI and the ui: Spec 6 renders what it applies; a removal on apply is needed (Q8) |
| tango (anfs-ceeb) | draft, needs the person | tags and NATS accounts per organisation: part of the derived policy (Spec 7) |
| lizard (anfs-x3638), linden (anfs-3zpg1) | done | the updater each node runs |
| village (anfs-9w6ck) | draft, blocked by flicker (anfs-ts6zw) | likely fixed by c9ec5f8b: Q6 |
| hilltop (anfs-ewjz8) | ready, needs the person, kept in view | the fleet's update policy, after |
| sailor (anfs-qopfp) | draft, needs the person; by hand for now | agents' key on each node, after |
| yoga (anfs-0mi2s), starling (anfs-bjxsp) | draft, need the person | BP1's credential, now for two repositories: blocks unattended pulls, not a join (Q4) |
| dresser (anfs-74cd8) | ready | LGAT's Mac joins lgat's fleet there, under the same change (lgat's operations space) |
| summit (anfs-kb17o) | draft, needs the person, kept in view | rws's repositories are rws's: rws/technical creates rws's operations space and agrees the joins |
| lifeboat (anfs-sujq3), keel (anfs-klmu0), seaside (anfs-2ie2u) | draft | Spec 10, after keel |
| millpond (anfs-m5qb3) | draft, blocked by anfs-udzpy | dvm's `devices/` (hosts, the bus's leaves): not a fleet device; its identities overlap Spec 3 |
| marsh (anfs-ouae5) | draft (the phone epic) | the first fleet device; after fleet |
| holly (anfs-1ny19), drawer (anfs-5khaa), mayfly (anfs-nxnc8), cotton (anfs-c0gi) | draft | the hub, version skew, work over the bus, zero-touch joining: after |
| sketch (anfs-twrei), sardine (anfs-ftkl4) | draft, need the person | remote configuration (who runs pcm and tsm on a node), secrets per node |
| vsm's items (hunter, sorrel, azure, juice, gong, stapler) | tagged fleet, waiting | the secrets tool per node (Spec 3); none blocks the joins |
| bluegrass (anfs-x5367), wingspan (anfs-wbk1o), anfs-2onie, anfs-59reh | draft | not fleet's; rws's lab on BP1 and node3 |
| sundial (anfs-d95zx), whisper (anfs-z16l3) | draft, blocked by shrike (anfs-g3v89) | clean installs; node2 joins after its reinstall either way |
| skiing (anfs-m62lr) | draft, blocked by badger | waits |

The other items tagged fleet (`wim list --tags fleet`) are their units' own and wait on the fleet
as a whole; none blocks the joins.

## The first piece of work: fleet in the operations repository, and the joins

fleet changed to keep its fleet in an operations space's repository (Q2), the operations spaces
made for roteoh and rws (Q1), then four hosts joined: this Mac as `roteoh/mbp2`, then `rws/bp1`,
`rws/node3` and `rws/node2` last. Nothing else on them: no service, no fleet device, no tailnet
render, no bus link, no federation, no update policy, no remote stores (Q9). LGAT's Mac joins
lgat's fleet in dresser, by the same steps.

```mermaid
flowchart TB
  subgraph RO["roteoh/operations: maxcole/roteoh-operations (Q1)"]
    MBP["fleet/nodes/mbp2: this Mac, operator the person"]
  end
  subgraph RW["rws/operations: rws-io/operations (Q1)"]
    BP1["fleet/nodes/bp1: the backplane, Debian 13 arm64"]
    N3["fleet/nodes/node3: Proxmox, Rochester to be"]
    N2["fleet/nodes/node2: Proxmox, Singapore to be"]
  end
  CIM["cim's site in rws/technical's infra (rws's)"]
  CIM -.-> N2
  CIM -.-> N3
```

The operations spaces, and whose each step is:

| Organisation | The space | Its repository | Who makes it |
| --- | --- | --- | --- |
| roteoh | `roteoh/operations`, in roteoh's `.anfs` (`maxcole/.anfs`): `wsm create -i roteoh/operations --commit`, then `wsm install roteoh/operations` | `maxcole/roteoh-operations`, private (roteoh's repositories' naming) | the person: the GitHub repository (an outside service) and the `wsm` commands (the end-to-end test of space creation); the push |
| rws | `rws/operations`, in `rws-io/.anfs`, the same commands | `rws-io/operations`, private | rws/technical, at the person's go (an rws-io write is never this space's: summit); the GitHub repository and the push the person's |

What each host needs:

| Host | Needs | Whose |
| --- | --- | --- |
| this Mac | roteoh's operations space installed; the changed fleet (live here at its merge: linked sources); `fleet join roteoh/mbp2 -n`, then with `--commit`; the push | the person: the join turns this Mac's live `machine.yml` into a link (tier 3, its own go) |
| BP1 | rws/technical's say; the release carrying the changed fleet (BP1 runs released formulas); `wsm install rws/operations` (the clone through the forwarded agent); `fleet join rws/bp1 --commit`; the push | the person on BP1 (another host) |
| node3 | the same, after rws/technical's lab work on it | the person, at rws/technical's say |
| node2 | the same, after its reinstall | the person, at rws/technical's say |

From this Mac, with both operations spaces installed and pulled, `fleet node ls roteoh` and
`fleet node ls rws` read every entry: the checks need no other host.

## The later parts

Each its own item once the joins are done, in Q9's order. What they build is Spec 4-8.

1. **The tailnet through pim** (Spec 7; jar's blueprint). `fleet.yml`'s `tailnet:` (the tailnet's
   id, the pim target's name, the hand-written rules); `fleet tailnet render` writing
   `deployments/tailnet.yml`; first today's policy adopted whole into the hand-written block (the
   blueprint's `overwrite_existing_policy` once), so the first plan changes nothing and every later
   change is a reviewed diff; each node's tailnet join from `node.yml` over `fleet.yml`'s defaults,
   replacing the one `config.yml` shared from rjayroach's user repository. Encrypted state (sushi)
   before the first real saved plan; the provider's fetch, the OAuth client and the apply the
   person's.
2. **Services** (Spec 4, 6). `fleet/services/<id>/service.yml`, `fleet service ls|show|validate`;
   each node's `serve.yml` rendered and applied there by `tsm serve apply`, which must also remove
   a serve the file no longer declares (onyx's); the services' access rendered into the tailnet's
   policy (the part above).
3. **Fleet devices** (Spec 5). `fleet/devices/<person>/<name>.yml`, `fleet device ls|show|revoke`;
   their grants rendered into the policy, their tokens by reference (the toolkit API's, lifeboat);
   a revoked one's grants gone at the next render and apply. The phone (marsh) the first.
4. **A service's public DNS** (Spec 8). A `dns-record` deployment rendered for a public service,
   planned and applied by pim.

## Needs the person

**Decided:** (the person, 2026-12-30, "yes to all") Q1 a: an `operations` space with a private repository per organisation (the person creates roteoh's, `wsm create -i roteoh/operations`; rws/technical rws's at the person's go); Q2: fleet's home through wsm (`ANFS_FLEET_REPOSITORY`), `fleet/nodes/`, nodes no longer a catalog kind, `fleet pull`, fleet.yml validated only; Q3: node ids are bus names (roteoh/mbp2, rws/bp1, rws/node3, rws/node2); Q4: the person joins rws's nodes by hand, yoga's credential covers two repositories; Q5: close rooster; Q6: close village, remove containers/fleet-ui; Q7: fleet device and fleet service new, fleet and fleet node reworded, operations space flagged for oboe's glossary step; Q8: serve.yml committed per node and linked, tsm serve apply learns to remove, a service a port or path on its node for now, the tailnet's render and public DNS through pim, the apply the person's; Q9: the change and the joins first, then the tailnet (today's policy adopted first), services, fleet devices, public DNS.

**Needs the person:** the first piece's hand steps (Q1 to Q9 answered, above)
(its Plan, steps 2, 5 to 7), each asked at its point.

1. **The operations space: its name, where it lives, who makes it** (the frontier). a) a space
   `operations` in each organisation's `.anfs`, with one private repository of its own
   (`maxcole/roteoh-operations`, `rws-io/operations`), `fleet/` and `deployments/` at its top, no
   document store of its own (its work is the technical space's items); roteoh's by the person, rws's
   by rws/technical at the person's go; b) no new space: the technical space's `infra` repository
   (rws's holds cim's site already), so every agent of the technical space writes the nodes'
   entries. Rec: a, named `operations` (oboe's word; `ops` if the person prefers it short).
2. **fleet's change to a space's repository** (kernel `packages/fleet`). Its home the operations
   space's repository, found through `wsm repo list` as pim finds its deployments: by default
   `<org>/operations`'s, rooster's setting renamed `ANFS_FLEET_REPOSITORY` (`--repository` for
   `--source`) naming another; the layout `fleet/fleet.yml`, `fleet/nodes/<id>/`; `nodes` no longer
   a catalog kind (`fleet node ls` counts); join needing the space installed; fleet's own pull
   (`fleet pull`: wsm never pulls); `fleet.yml` read and validated, nothing derived yet; the
   public check kept. Rec: yes.
3. **The node ids** (the old Q2): a node's id is its host's bus name where it has one
   (`ANFS_HOST`), not join's default short host name: `roteoh/mbp2`, `rws/bp1`, `rws/node2`,
   `rws/node3`; the ids stay when node2 and node3 become Singapore and Rochester (cim's names).
   Rec: yes.
4. **rws's nodes join by the person's hand** (the old Q3): the person runs `fleet join` on BP1,
   node3 and node2 (another host each: a go each) and pushes the entry through their forwarded
   agent, once, at join; rws/technical agrees first and sets the timing (node2 last). Under oboe
   each node now reads two private repositories (`.anfs`, `operations`): yoga's credential covers
   both (the GitHub App on both, or a read-only deploy key each meanwhile). Rec: yes.
5. **Close rooster as done** (the old Q4): built, merged at 94ae2cbd, shipped in 0.51.0 and
   0.52.0. Kept from its choices: the public check (a guard), join needing the organisation first,
   no `fleet implode`. Replaced today, built under Q2 here: the source setting (now the
   repository's), "no `fleet.yml`". `fleet move` is no longer needed (nothing to move). Rec: yes.
6. **The fleet's pages** (the old Q5): close village once the fleet plugin's `bin/plugin-test`
   passes on main (c9ec5f8b says it does), and remove `containers/fleet-ui` (on hold since
   anfs-0ha10) in a kernel item of its own; the plugin reads through fleet's commands, so Q2's
   change reaches it unchanged. Rec: yes.
7. **The words** (`domain-modeling`). New, developers': **fleet device**, "A person's phone,
   tablet or computer that reaches a fleet's services over its tailnet without being one of its
   fleet nodes; filed under the person in the operations space's repository" (Avoid: endpoint,
   user device; leaf's Avoid: device stays, a host is never one); **fleet service**, "A container a
   fleet node runs for the fleet, reached on its tailnet by name and port by the nodes and people
   its access names", apart from core's service (anfsd, a background program). Reworded: fleet and
   fleet node, "in its organisation's operations space's repository" for "in its sources".
   Flagged for oboe's step 5: **operations space** trips the avoided "operation" (the term is
   action) in `dsm validate`; settled as a term, the check stops flagging it. Rec: yes, all five.
8. **The derivations** (Spec 6-8). a) each node's `serve.yml` rendered into
   `fleet/nodes/<id>/serve.yml`, committed and linked as `~/.config/tailscale/serve.yml` on the
   node (as `machine.yml` is), applied by `tsm serve apply`, which learns to remove what the file
   drops; b) a service's name on the tailnet a port or path on its node's name (what tsm serves
   today), a name of its own (Tailscale Services) later; c) `fleet tailnet render` and the public
   DNS as Spec 7 and 8, rendered values committed, the apply the person's. Rec: yes to a, b, c.
9. **The first piece, then the order of the later parts** (the old Q6 widened): the first piece
   is the change and the joins and nothing more; then the tailnet through pim (today's policy
   adopted first, so later changes are reviewed diffs; jar is being built now), services, fleet
   devices, public DNS, each its own item; the bus, federation, the update policy and remote stores
   after, in Spec order. Rec: yes.

## Plan

For the first piece. The agents' steps are this space's (fleet is kernel's); the repositories,
the `wsm` commands for roteoh, the joins and the pushes are the person's; rws's space is
rws/technical's.

1. **The check on main** (an agent): in a temp HOME, `timeout 300 /opt/homebrew/bin/bats
   packages/fleet/tests </dev/null` (21) and `anfs tool validate packages/fleet`; the results
   logged here, the baseline for step 3.
2. **The operations spaces** (Q1 a). roteoh: the person creates `maxcole/roteoh-operations`
   (private), runs `wsm create -i roteoh/operations --commit` (its `repositories:` the new one) and
   `wsm install roteoh/operations`, and pushes `maxcole/.anfs`. rws: the coordinator sends
   `agm message send --to rws/technical --kind note` (rws's operations space, rws's nodes into it,
   its agreement and timing); rws/technical makes `rws/operations` at the person's go, the person
   creates `rws-io/operations`. Check: `wsm show roteoh/operations` lists the repository, cloned;
   `wsm repo list` shows it.
3. **fleet changed** (an agent, a kernel job, `packages/fleet`, Q2): the home, the setting, the
   layout, the kind removed from `package.yml`, `fleet pull`, `fleet.yml` read and validated;
   the README and the developers' glossary's fleet and fleet node (with Q7). Tests in
   `packages/fleet/tests/fleet.bats` (a fake wsm on PATH, checked as the one found), new or
   rewritten:
   - "join: the entry in the operations space's repository, fleet/nodes/<node>, machine.yml linked back"
   - "join with the operations space not installed: names wsm install, writes nothing"
   - "ANFS_FLEET_REPOSITORY (or --repository): another space's repository, the entry there"
   - "a node in two repositories is an error: node list and join name both"
   - "join into a public repository: said and asked first; -y joins"
   - "a rebuilt node: its entry wins; a differing local machine.yml kept aside, asked first"
   - "a second machine: its own entry in the same fleet; node list has both, this one marked"
   - "fleet.yml: read and validated (tailnet, hub, defaults, rules); none is no error"
   - "leave: machine.yml a file again, with the entry's content; the entry stays"
   - "anfs implode with the fleet joined: the machine as before anfs, the pushed entry kept"
   The package's whole `bats packages/fleet/tests`, `anfs tool validate packages/fleet`,
   `tests/ownership.sh`, `tests/layering.sh`, `tests/calls.sh`; merged ff-only (live on this Mac,
   which is not joined: nothing of the person's changes). It reaches BP1, node3 and node2 in the
   next release (the person's).
4. **The record of the change** (an agent): rooster closed (Q5), the change and its commits
   logged here.
5. **This Mac** (the person; tier 3): `fleet join roteoh/mbp2 -n`, then `fleet join roteoh/mbp2
   --commit`, the push of `maxcole/roteoh-operations`. Check: `fleet show` names roteoh/mbp2;
   `anfs organization ls` and `anfs updates show` give what they gave before.
6. **BP1** (the person, at rws/technical's say, after the release): `wsm install rws/operations`,
   `ppm install anfs/fleet` if `fleet --version` is older, then the join as on this Mac with
   `rws/bp1`; the push through the forwarded agent.
7. **node3, then node2** (the person, at rws/technical's say; node2 after its reinstall).
8. **The record** (an agent): from this Mac, `fleet pull` for each fleet, then `fleet node ls
   roteoh --json`, `fleet node ls rws --json` and `fleet node validate` for each, logged here with
   each join's commit.

Done when: fleet.bats passes with the tests above; `fleet node ls roteoh` lists mbp2 and `fleet
node ls rws` lists bp1, node3 and node2, each entry under `fleet/nodes/` of its organisation's
operations repository and pushed; `fleet node validate` passes on both; on each host `anfs
organization ls` and `anfs updates show` are as before its join.

Undo: fleet's change by `git revert` of its merge in kernel (no fleet existed before it); on any
node `fleet leave` (its `machine.yml` a file again, the entry's content), its entry removed by a
`git revert` of the join's commit in the operations repository, pushed by the person; a space by
`wsm remove <org>/operations` (the link) and a commit removing it from its `.anfs`. A GitHub
repository made for Q1 is deleted only by the person (tier 3). Nothing else on any host changes.

**Decided:** (the person, 2026-12-30) every installation is a fleet from its first setup: a fleet of one (the first `anfs setup` makes the organisation's fleet with this machine its first member, and the person's entry, spider anfs-0v0i6); nothing on a machine is configured by hand outside its fleet (secrets in the organisation's store, sardine anfs-ftkl4; each organisation's GitHub App, mesa anfs-zud2s; the machine's packages from its entry); growing is `fleet join`, never a migration: no file moves or is rewritten when a second member joins. A machine belongs to one fleet, its owner's; other organisations' work on it is hosted spaces, each with its own App (two machines, two owners). "Anyone with ambition wants to become a fleet of more than one."

**Decided:** (the person, 2026-12-31) Q10: fleet is built for Sapphire's walkthrough now the demo moved, as an epic, in order: 1. install from main (`install.sh --dev`: brew only for what anfs runs on, no anfs formula or tap, the kernel cloned at main and its tools linked from the clone, setup run from it); 2. a fleet of one at setup; 3. a second machine joining an existing fleet with its bus link. Built here with fakes; Sapphire pulls the sources after each push, no tag or release until it all works (then a pre-release, tested on the new Mac). The later parts (tailnet through pim, services, fleet devices, DNS) wait until these work on Sapphire.

## Log

### 2026-12-30

- Step 5 (this Mac's join) is unblocked: wombat (anfs-imyze) is built and merged (kernel f7c8e1d3, 7b82f5b0): fleet finds its home through wsm repo find fleet; <org>/operations and ANFS_FLEET_REPOSITORY are gone. roteoh-operations is flagged instances: true (roteoh's .anfs 456c431, not pushed) and holds no fleet/ yet, so the first join names it. The person's commands, as they now are: the private repository maxcole/roteoh-operations on GitHub, then wsm repo cd roteoh/operations roteoh-operations and git push -u origin main; anfs source push roteoh/anfs; fleet join roteoh/mbp2 --repository roteoh/operations/roteoh-operations -n, then the same with --commit (tier 3: this Mac's machine.yml becomes a link); wsm repo push roteoh/operations/roteoh-operations. Check: fleet show names roteoh/mbp2; wsm repo list --instances shows roteoh-operations holding fleet. Later nodes of roteoh need no --repository (wsm finds it); rws's the same in rws/operations once flagged.
- step 5 (this Mac's join) waits on anfs-imyze: the person (2026-12-30) rejects the <org>/operations convention and ANFS_FLEET_REPOSITORY; a repository says what it holds (holds: in space.yml), fleet finds its holder through wsm.
- Step 4: rooster (anfs-e1qgw) closed per Q5; village (anfs-9w6ck) closed per Q6, its plugin-test passing on main; removing containers/fleet-ui filed as anfs-2ugea. Step 2 for roteoh is in place already: wsm show roteoh/operations lists roteoh/operations/roteoh-operations (maxcole/roteoh-operations), cloned, clean, pushed. rws's (the note to rws/technical) waits for the person's go.
- The developers' glossary (Q7, docs 91e0ee0): fleet device and fleet service new (fleet service apart from core's service), fleet and fleet node reworded to the operations space's repository. operations space is left for oboe's step 5 (anfs-mh1cm): the term, and dsm validate's flag on the avoided operation, are its.
- Step 3, fleet changed (kernel 2d32fb55, merged ff-only onto 5380b8c3; job badger-change, removed): the fleet in an operations space's repository found through wsm (default <org>/operations, --repository and ANFS_FLEET_REPOSITORY for rooster's --source and ANFS_FLEET_SOURCE), fleet/fleet.yml and fleet/nodes/<node>/; join needs the space installed (wsm install; undefined: wsm create -i), the node id defaults to ANFS_HOST (Q3); fleet pull (anfs_repo_update); fleet node validate (the entries, fleet.yml's tailnet, hub, defaults, rules). The kind left package.yml's catalog: nodes is a state kind of the register (the grammar rule needs every noun a kind's, as cxm's contexts), no catalog kind. Two choices of the agent's: the --json key source is kept for the repository's id (the ui's typed SDK reads it; the rename is anfs-31oex, after the SDK's rebuild), and the wsm call is an optional call in .calls-allow under anfs-1jel4 (fleet's layer may not depend on wsm's). The README, the plugin's labels (Repository), the consumers' sources page (a fleet's nodes no longer a private source's content). Tests: bats packages/fleet/tests 23 of 23 (the Plan's ten by name, plus pull), anfs tool validate packages/fleet exit 0 (the main's grammar fail gone), tests/ownership.sh, layering.sh, calls.sh exit 0, containers/ui/bin/plugin-test packages/fleet/ui 4 runs 0 failures. Live after: fleet show says this machine is in no fleet; fleet show roteoh names roteoh/operations/roteoh-operations, 0 nodes; fleet join roteoh/mbp2 -n plans the entry there.
- anfs's operations (the person, 2026-12-30): no space of its own; anfs/technical's `infra` (anfs-io/infra) stands in as anfs's operations repository, nothing moved or renamed. It holds `cloudflare/` only: the anfs.io zone in OpenTofu (`tofu/zone.tf`, state in R2 `anfs-tofu-state`, applied by hand through fnox) and the get.anfs.io Worker (wrangler). No `fleet/`, no `deployments/`: pim has no deployment or target on this Mac (`pim deployment list`, `pim target list` empty), so the zone is plain tofu, not a pim deployment yet; the website's deploy is not in it either (anfs/marketing's website: Cloudflare beside the zone, anfs-mu2l, not deployed). fleet would find it as `ANFS_FLEET_REPOSITORY=anfs/technical/infra` (Q2's setting naming another space's repository).
- roteoh's operations space (Plan step 2, roteoh's half; the person's go 2026-12-30, an agent): `wsm create roteoh/operations --answers '{"dsm":{"store":"parent"}}' --commit` (282efd1 in maxcole/.anfs: dsm's parent store, as Q1 a says, no store of its own; agm's and psm's defaults, which write nothing), then its repository `git@github.com:maxcole/roteoh-operations` added to `repositories:` (6cf2779: wsm create asks for none). The GitHub repository is not made (gh not logged in here): its clone made empty, `git init -b main` with origin set, a README and its `.anfs/id` (07e8fa5, bf1a39d); `wsm install roteoh/operations` took it as present (cloned when missing). `wsm show roteoh/operations`: ok, roteoh-operations `no upstream`. Waits on the person: the private repository maxcole/roteoh-operations on GitHub (empty), then `wsm repo cd roteoh/operations roteoh-operations` and `git push -u origin main` (wsm repo push never sets an upstream: a clone made before its remote has no wsm command for its first push), then `anfs source push roteoh/anfs` (2 commits).
- Step 1, the check on main (kernel 4eaca47b, a temp HOME): bats packages/fleet/tests 21 of 21 ok; anfs tool validate packages/fleet exit 1, one fail: grammar, no CLI_NOUN (its first kind's noun: node), the rest ok or skip. The baseline for step 3.
- Rewritten under oboe (the coordinator, 2026-12-30): the fleet in an operations space's repository (the person's layout: fleet.yml, nodes, services, fleet devices; serve.yml, the tailnet through pim and public DNS derived); Spec, related items, the first piece of work (fleet changed to a space's repository, the operations spaces for roteoh and rws, the four joins), the later parts and the Plan rewritten; a fresh batch Q1-Q9 (old Q2-Q6 restated as Q3-Q6, Q9). Title from "an organisation's fleet nodes in its sources". The text before is 887ac65.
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
