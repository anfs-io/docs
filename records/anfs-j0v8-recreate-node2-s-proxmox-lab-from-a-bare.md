---
type: item
id: anfs-j0v8
title: "cim lab: a lab is a cim site on virtual metal, restored from its git repo on a bare amd64 box"
kind: plan
state: dropped
unit_id: bfnmcr3byf
name: decade
created_at: "2026-12-17T21:12:37+08:00"
closed_at: "2026-12-29T10:04:26+08:00"
generated: {by: claude-code, at: "2026-12-17T21:09:03+08:00"}
---

# cim lab: a lab is a cim site on virtual metal, restored from its git repo on a bare amd64 box

The person, 2026-12-17: "We've hand-rolled this lab so far and documented it. What if we wanted
to recreate it in future, starting from just an amd64 machine, as we did today? What would we
need? Is it just shell scripts?" Then, the framing to design around: "The lab should produce
output that is a site and tenants." Going through the lab with cim yields every artifact of a
site (hosts.yml and the rest), and that site is a portable git repo: on a plain amd64 box, clone
it, run `cim lab restore`, and everything comes up.

Was needed from the person: recommendations 1-9 (answered 2026-12-17, below) below (the shape, the site repo, the secrets rule).

## Spec

**Not shell scripts.** A recreate script would be a second copy of what the tools already
declare, and it rots the day a tool changes. The anfs answer: **a lab is a cim site whose metal is
virtual.** The site's repo holds the declarations; cim applies them, and for the metal it asks a
*metal provider*, which in a lab is pmm. The same repo on real metal names another provider
(pikvm, redfish, wol: anfs-3uoq, deferred) and the layers above do not change.

Acceptance:

- When the person runs `cim lab restore <site repo>` on a Debian 13 amd64 box that has anfs and
  the lab stack, cim shall clone the site, take its secrets from the vault, build and test the
  images, bring the machines up through pmm, discover, adopt, enroll and apply every layer, and
  end with `cim lab verify` passing.
- When the site repo is diffed after a restore, nothing shall have changed in it (declared state
  only; everything observed is regenerated elsewhere).
- cim shall contain no qemu or libvirt code: it writes a pmm project and calls pmm's commands
  and `--json`, as pcm calls podman.

### Declared state travels; observed state is regenerated; secrets do neither

| What | Where | On restore |
|---|---|---|
| `site.yml` (+ `metal: pmm`), `inventory/hosts.yml` (MACs pinned), `group_vars/` (the IP plan), `cluster.yml`, `network.yml`, `services.yml`, `ssh/authorized_keys` (public) | the site repo | cloned |
| `lab.yml`: what only virtual metal needs (per host: image or `boot: network`, cpus, memory, disks, nested; site networks to pmm kinds: lan nat, storage isolated) | the site repo | cloned; ignored on real metal |
| The pmm project (`pmm.yml`, generated from hosts.yml + lab.yml + group_vars) | `~/.local/state/cim/sites/<site>/lab/` | regenerated at every `up` |
| `discovered.yml`, cim's records and logs, OpenTofu state (lab: local), snapshots, images' builds | cim's and pmm's state | regenerated (images rebuilt from their pinned definitions, or pulled: `pmm image pull`) |
| Tenants | ctm's tenants repo per site (`CTM_TENANTS_DIR`, anfs-8om8 decision 7; tenants span sites) | cloned; `ctm apply` after `cim lab verify` |
| The site key | the vault (fnox's `CIM_SSH_PRIVATE_KEY`, already read by cim) | fetched. Absent: a lab regenerates it (`--new-key`, and `ssh/authorized_keys` changes: a commit); a production site refuses (77) |
| Credentials cim creates: the NAS's admin password and API key, Proxmox API tokens (cim's, ctm's `ctm@pve`) | written to the vault when it is writable (OpenBao, anfs-avta), else cim's data dir | regenerated at every restore: cim rotates the bootstrap credential to the site's |
| Bootstrap credentials: pmm's `pmm` user on the Proxmox image, the TrueNAS image's generated admin password | pmm's state on that host | the metal provider hands them to cim once (adopt), cim replaces them |

The secrets rule in one line: **what identifies the site comes from the vault; what cim creates,
it recreates; what the image ships, cim rotates away at adopt.** None of it is in git.

## Plan

### `cim lab`: the centre

| Command | What |
|---|---|
| `cim lab create <site> [--template pve3]` | a new site directory (`site new`'s skeleton) with `metal: pmm`, a `lab.yml` from the template (three Proxmox nodes, a NAS, a router), MACs allocated (locally administered, stable, written into hosts.yml), the IP plan; `git init`. Declarations only |
| `cim lab restore <url\|dir>` | clone the site into `CIM_SITES_DIR` (or take a directory), secrets from the vault, then `up` |
| `cim lab up [--to <layer>]` | the host's needs (below), then the pmm project generated and `pmm -f <generated> up` (images built with `--test` when missing), then cim's own path: discover, adopt (or install: anfs-3uoq), enroll, host/cluster/network/services apply, verify; a project-wide snapshot named for each layer reached (`enrolled`, `installed`). `--to` stops at a layer |
| `cim lab down` / `destroy` | `pmm down` the project / `pmm remove` its machines (typed name); the repo untouched |
| `cim lab reset <checkpoint>` | every machine back to a layer's snapshot together, and cim's records to that layer (they are observed: rewound with the machines) |
| `cim lab verify` | the proof: `cim verify` (every layer), the provider's check (every lab.yml host running with its pinned MAC and address), and the site repo clean; `--json` one object |
| `cim lab status` | the provider's view beside `cim status` (machines, checkpoints) |

**The host's needs**: `cim lab up` checks them first and says the one command when one is missing
(69/77, as anfs tools do): the stack `stack/stacks/cim-lab` (core/pmm, core/qemu,
core/pmm-network, stack/pmm-installers, stack/cloud-infrastructure-manager, stack/fnox; skill
core/pmm-images), installed by `anfs install stack/cim-lab` (one sudo, pmm-network's), then pmm's
`net_host_problems` (the groups: log in again) and `nested_check` (SVM, kvm_amd nested). cim
runs `anfs install` itself only with the person at a terminal; otherwise it stops saying it.

### The metal provider seam (design once, with anfs-v7oe)

A site's metal is driven through a provider: `site.yml` `metal: <provider>` (a host may override
with `metal:` in hosts.yml; today's `atx: true` becomes `metal: pikvm`). Providers live in cim as
its kinds do, `~/.local/lib/cim/metal/<provider>/`, each an executable with one contract:

| Verb | pmm (the lab) | pikvm / redfish / wol / manual (anfs-3uoq) |
|---|---|---|
| `realize` (make the metal exist) | generate the project, `pmm up --no-start`-like create | no-op (the metal exists) |
| `power on\|off\|reset\|status` | `pmm up\|down\|restart`, `pmm list -a --json` | ATX, BMC, a magic packet, a person |
| `boot-once disk\|network\|media <id>` | lab.yml's boot order, `media:` | PiKVM's MSD, Redfish's boot override |
| `bootstrap <host>` (a first login, for adopt) | pmm's ssh Host entry and its `pmm` user, or the TrueNAS build's password | PiKVM's console, the installer's answer (anfs-8wr6) |
| `checkpoint save\|restore <name>` (optional) | `pmm snapshot create --all`, `pmm reset --all` (G4) | none: real metal has no snapshots |
| `check` | machines match lab.yml | the BMC answers |

**Where pmm-specific code sits**: only in `metal/pmm/` (and `cim lab`'s preflight): it writes a
`pmm.yml` and calls pmm's CLI and `--json`, never pmm's library, as pcm calls podman. pmm stays
site-blind, gains no cim concepts, and needs no catalog kind for projects (cim generates one;
networks stay out of sources, records/shqle1y94k-catalog.md). The provider is the same seam anfs-3uoq's
pikvm/redfish/wol adapters need (anfs-v7oe, anfs-yyys's emulators over pmm), so anfs-v7oe is
written against this contract, not a second one.

### Where the definition lives

- **The site is its own repo**, one per site (it is the portable unit): e.g.
  `rjayroach/rws-site-lab` now, `rws-site-<prod>` later. The `rws` space declares it
  (`rws/spaces/space.yml` `repositories: [{url: ..., path: sites/lab}]`) so the person's machines
  and agents have it at `~/spaces/rws/sites/lab`, and `CIM_SITES_DIR=~/spaces/rws/sites`; on a
  bare box `cim lab restore <url>` clones it without a space.
- **Tenants**: ctm's tenants repo, declared the same way (`sites/lab` beside `tenants/`), per
  anfs-8om8.
- **The host's software**: the stack `stack/stacks/cim-lab` (nothing RWS's in it).
- Not space files: cim writes its site (`device define` edits hosts.yml with `yq -i`, which turns
  wsm's link into a file), so the site must be a real checkout. Not space.yml `machines:`: those
  name catalog machines, and a lab's are a generated project's. Not rws-infra's subdirectory:
  a site must clone on its own.

### The recreate path, once built

| # | Command | Owner | Needs |
|---|---|---|---|
| 0 | BIOS: SVM on; Debian 13 amd64, a user with sudo | person | the box, a USB stick (stack/ventoy) |
| 1 | `wget -qO- https://raw.githubusercontent.com/anfs-io/system/refs/heads/main/install.sh \| bash` | person, then anfs | network |
| 2 | `anfs install stack/cim-lab` | anfs | **sudo once** (pmm-network: libvirt, groups, bridge helper) |
| 3 | log out and in | person | a new login (groups) |
| 4 | vault sign-in (stack/fnox, vsm); `ssh-key new` + `git account add` for GitHub | person | the person's credentials |
| 5 | `cim lab restore git@github.com:rjayroach/rws-site-lab` | cim (calls pmm, ansible, tofu) | network: ISOs (~2 GB), uv, collections; 40-60 min (images 30-40) |
| 6 | `ctm apply` (when ctm lands, anfs-8om8) | ctm | the tenants repo |
| 7 | `cim lab verify` (also the end of 5) | cim | |

Steps 0-4 are once per host; 5-7 are what a rehearsal reruns (`cim lab destroy`, `restore`).

**Hand steps that remain**: the BIOS and Debian (until the host itself is metal of a site), one
sudo, one re-login (only a new login applies groups; `sg`/`newgrp` break rootless podman), the
person's vault and GitHub sign-ins. Gone: copying pmm.yml from a README, `node.sh`, `site new`
flags and hand edits, the "lab bootstrap" key append, `pvecm create/add` and root's keys.

### What makes it verifiable

- Per image: `pmm image build --test` (each image's `test.sh`), run by `up` for a missing build.
- Per layer: `cim verify`; a check cim lacks (quorum and both corosync links: anfs-xd44 h; the
  NAS's shares mounted) is cim's to add, not a script's.
- Checkpoints: project-wide snapshots per layer (`enrolled`, `installed`), all nodes stopped and
  saved together (G4), and `cim lab reset` rewinding cim's records with them. Today's `clean`,
  `pre-cim`, `installed` map onto them.
- The proof: node2's lab converted and restored in place (`destroy`, `restore`), timed; then a
  second Ryzen from step 0. Each run in this item's log.

### Gaps, in tools (to file as items; the person decides)

- **G1 cim: `cim lab`** (create, restore, up, down, destroy, reset, verify, status), `lab.yml`,
  the generated project, the preflight. The centre; after anfs-xd44's 0.6.0.
- **G2 cim: the metal provider seam**, `metal/<provider>` with the contract above, `metal/pmm`
  first, `atx` folded in; anfs-v7oe rewritten against it.
- **G3 cim: adopt through a bootstrap credential, then rotate** (anfs-xd44 b, c): the provider's
  first login puts the site key on root (no `pmm exec` append), the NAS's admin password and API
  key become the site's, no `install_disk` for adoption.
- **G4 pmm: a project's snapshot**: `pmm snapshot create --all <name>`, `pmm reset --all
  <name>` (stop all, layer each, start in `depends_on` order); `--json` for the provider.
- **G5 cim: node names in the hosts layer** (hostname, `/etc/hosts`, `pvecm updatecerts` before
  the cluster layer): retires `node.sh`.
- **G6 cim: the cluster creates and joins** (anfs-xd44 h, in 0.6.0); then stack/proxmox's README
  retires its hand joins (keeps `pvecm status` as the image's smoke test) and points at `cim lab`.
- **G7 cim: secrets contract**: the site key from the vault (exists), created credentials written
  to it (a write path: vsm/fnox now, OpenBao, anfs-avta), production refusing a new key.
- **G8 cim: sites found and made from files**: `CIM_SITES_DIR` default (anfs-xd44 f), a site
  found by its directory, the IP plan in `site new`/`lab create` (anfs-xd44 e).
- **G9 stack: `stacks/cim-lab`** (a task, no code).
- Already filed, landing as declarations in the same repo so the path does not grow: anfs-xd44,
  anfs-fv7k and anfs-ak26 (router), anfs-avta (OpenBao), anfs-k85i (pcm postgres with its NAS
  backup: services.yml or a stack's containers), anfs-8om8 (ctm), anfs-3uoq (zero to hero).

## Recommendations for the person

1. **The shape**: a lab is a cim site whose metal is virtual; `cim lab` is the command; no
   recreate script.
2. **One repo per site** (`rws-site-lab` now), declared in the rws space under `sites/`; tenants
   in ctm's own repo beside it.
3. **Declared state in git, observed state regenerated**, as the table says; the generated pmm
   project is observed.
4. **Secrets**: the site key from the vault; created credentials recreated each restore and
   written to the vault once one is writable; image credentials rotated at adopt.
5. **The metal provider seam** in cim, pmm its first provider, pmm-specific code only in
   `metal/pmm/`; anfs-v7oe uses the same contract.
6. **The host's software is `stack/stacks/cim-lab`**; `cim lab up` checks it and says the command.
7. **File G1-G9**, G3, G5, G6 into anfs-xd44's 0.6.0 scope where they fit.
8. **Convert node2's lab, don't rebuild it**: hosts.yml takes the running MACs, lab.yml today's
   pmm.yml (`project: pve` kept for the first `up`, so pmm adopts the machines), then the
   in-place rehearsal.
9. **Prove it on a second box** from step 0 once G1-G6 land.

## Tasks

- [ ] T001 the person: recommendations 1-9 (needs the person)
- [ ] T002 [P] stack: `stacks/cim-lab/stack.yml`
- [ ] T003 the site repo: `~/lab/cim/lab` into `rws-site-lab` (declarations only), the rws space's
      `repositories:` entry, `CIM_SITES_DIR` on node2
- [ ] T004 cim: the metal provider contract and `metal/pmm` (G2), `lab.yml`'s schema
- [ ] T005 cim: `cim lab` (G1) on top of anfs-xd44's adopt and cluster (G3, G5, G6)
- [ ] T006 [P] pmm: project snapshots (G4)
- [ ] T007 cim: secrets (G7), sites (G8)
- [ ] T008 node2: convert the lab (recommendation 8), rehearse in place, then a second box

## The person's answers (2026-12-17)

Yes to 1, 4 (for now: see how it works in practice), 5, 6, 7, 8 and 9 (node3 is the spare box
for the restore from step 0). **2 and 3 changed: one repo for the organization, not one per site.**
RWS runs several sites (sg, roc, lab1) and its tenants span them, so declared state is one repo,
the rws space's existing `rws-infra` (git@github.com:rjayroach/rws-infra):

```
rws-infra/
  sites/sg/  sites/roc/  sites/lab1/     # each a cim site (CIM_SITES_DIR=<repo>/sites)
  tenants/prod/  tenants/lab/            # ctm's tenants, by environment (CTM_TENANTS_DIR=<repo>/tenants/<env>)
```

A tenant names the sites it runs on (prod: sg, roc; lab: lab1). cim reads only `sites/`, ctm
reads `tenants/` and asks cim for a site (cim never depends on ctm: one repo, two directories).
`cim lab restore <repo> --site lab1` clones the repo and brings up that one site; the rest of
the repo is declarations it leaves alone. Separate repos (per-site access, blast radius) can come
later through branch protection or CODEOWNERS on paths, if outside operators push. Observed
state stays out of the repo, as 3 says.

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-qcs1 (the person, 2026-12-29: rws/technical takes over the PXE, zero-to-hero and lab work); closed here as moved.
