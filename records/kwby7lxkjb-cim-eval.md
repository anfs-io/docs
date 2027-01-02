---
type: document
kind: research
id: kwby7lxkjb
title: "cim and ctm: an evaluation (2026-12-15)"
created_at: "2026-12-15T10:12:56+08:00"
---

# cim and ctm: an evaluation (2026-12-15)

Asked by the person, for after the roadmap's current order. Read from stack/cloud-infrastructure-manager
0.4.1 (stack main, 2026-12-15) and this repo's docs; nothing changed or run. cim's design docs
(backplane's `docs/cim.md`, `cim-plan.md`, `cim-hosts.md`, `cim-network.md`, `cim-services.md`)
were not on this machine: the person is finding the repo. Check what follows against them before
deciding anything.

## What cim is

A site's own cloud from its metal to its services, converged in layers over one site directory
(`cim <noun> plan|apply|verify`):

- **devices**: nmap discovery, `define` (into `hosts.yml`, the address from the IP plan),
  `prepare` (a Ventoy image on the backplane, NFS to each PiKVM's virtual USB, a preseed per node,
  ISOs from core's `iso` store), `enroll`.
- **hosts**: Ansible `site.yml`; **cluster**: Ansible `cluster.yml`.
- **network, services**: one OpenTofu root module per entry, of a *kind* (`kinds/<kind>/`):
  `vyos` (a router or a VRRP pair, tenant SNAT/DNAT), `telemetry`, `modules/cloud-vm`. Provider:
  bpg/proxmox only, hard-coded.
- **The gate**: a layer applies only while every entry below is `ok` by its record; else 75, with
  the blocking entries and their NEXT. Records: one line per fact in STATE. Status and NEXT (the
  command to type) everywhere.

About 7.8k lines (bin 573, library 2.6k, commands 1.7k, Ansible 2.0k, kinds 0.9k) and 115 bats
tests with stand-ins; 7 `tofu test` runs. Linux only in practice (`ip`, `/sys/class/net`, GNU
`realpath -m`, `date -d`); `package.yml` declares no `platforms`. cm, chm and csm became cim on
2026-11-29.

## Maturity

| Part | State |
|---|---|
| devices, PiKVM and TrueNAS hosts, media, `host update` | used for real (a real scan of the SG site in the fixtures; paths only real runs produce) |
| host convergence of nodes | not written ("to come: kvm, nas, baseline, proxmox, cluster, storage, api") |
| cluster | asserts only: makes no Proxmox cluster, corosync, qdevice or storage; "ok" means its prerequisites passed |
| network, services | tested against stand-ins only; no sign of a real apply |

## ctm

Named only in cim's own files: "ctm (later) depends on this package for the library", "the API
tokens for cim and ctm", "ctm's tenants". Inferred: ctm manages tenants on a cim site: a tenant's
supernet `10.<index>.0.0/16`, its leg and NAT on the vyos router, telemetry, its own Proxmox token.
cim's library is written to be sourced (`sh/cim.sh`, `cim_*`), but has no stable output contract
per kind, a fixed layer list (no tenant layer), and many globals.

## The main finding: three units model the same nouns

- **cim** already does a host inventory (MAC, address, PiKVM), metal bring-up, and Proxmox VMs as
  OpenTofu kinds.
- **deploy** (`records/mgjj62c0y0-deploy.md`, "pdm", deferred) plans targets (`kind: proxmox`) and deployments as
  OpenTofu with providers: what cim's kinds and generated root module are.
- **metal** (`records/28zokkhuhj-metal.md`, `07-pcs`) plans a host inventory and a bring-up workflow, and never
  mentions cim.

**Recommendation** (to decide with the person, after the design docs are read): one model, three
roles. **cim** the site operator (metal, hosts, cluster, the site's network; metal's bring-up
folds into `cim device`/`media`). **ctm** the tenant operator (a tenant's slice of a site: its
network leg, token, quotas, and what runs in it). **deploy** becomes ctm's deployments, not a
fourth tool: for RWS a target is a tenant on a site; what is deployed is pmm's pushed images and
pcm's containers. RWS's stack is then: anfs builds, cim runs the cloud, ctm runs tenants, LGAT the
first tenant.

## Risks

1. **A multi-member apply runs other than the confirmed plan** (`sh/cmd/layered.sh:247-262`):
   `-target` applies with `-auto-approve`, then a full apply with `-auto-approve`, not the saved
   `tfplan`; a destroy can pass unseen. Not yet hit (nothing applied for real). BACKLOG.
2. The gate trusts records only: no drift check; "ok" can be stale.
3. A host's fingerprint is its `hosts.yml` block alone: a change to roles, group_vars or cim's
   version never marks it `changed`.
4. Status and lists render run directories as a side effect; no lock (two applies race on
   `tfplan` and the records); a `.pyc` committed.

## Behind anfs's conventions (it was left out of this month's passes)

Shows not on `detail.sh` (cli/08); `cim status --json` built by hand; its `--json` tests broken
by cli/09's `{"result":...}`; outside `anfs tool check` (description, 17 undeclared settings, a
62-line help); no `record.sh` lock or claims; no bus events (applied, failed, blocked would be
natural); no `meta.fnox.wrap` (run outside the site directory it has no token); sites are
definitions outside `resolve.sh` (one `CIM_SITES_DIR`), kinds only from the package.

## Suggested order (after chorus)

1. Settle the cim / ctm / deploy / metal boundary; correct `deploy.md` and `metal.md` to know
   cim.
2. cim to anfs's conventions; the apply bug; fingerprints; drift in `verify`
   (`tofu plan -detailed-exitcode`).
3. The node and cluster plays (or `status` saying plainly the cluster is built by hand).
4. ctm's contract with cim (a tenant layer, outputs per kind, a ctm-scoped token), then ctm.

## Done: cim to anfs's conventions, the apply bug, fingerprints (2026-12-15, stack 990fac5, cim 0.5.0)

Scope: what stays true whatever is decided about cim / ctm / deploy / metal (the person,
2026-12-15). Out of it, waiting for the person: the tenant layer, kinds' output contracts, sites
on the lookup library, deploy/metal/ctm, the node and cluster plays.

- **Shows on detail.sh**: site, device, host, cluster, network and service show declare
  `--detail` (Name first, sections, JSON-only keys); `status` takes `--detail text` and its
  `--json` is one object built with yq (empty values null, booleans and numbers typed), not
  strings. `site show`'s outputs are one block per layer, shown only when an entry publishes.
- **--json**: actions are JSON Lines through log.sh's helpers (an item per entry or host:
  applied, failed, verified, destroyed, defined, enrolled...; `next`); plan `--json` is an item
  per entry (`create`, `change`, `destroy`) and a summary with the counts (it was an array that
  cli/09's `{"warning":...}` line broke). `anfs_result` keys typed (`authorized?`, `keys#`,
  `left#`, `index#`). Ansible's and OpenTofu's own output goes to stderr under `--json`.
- **anfs tool check**: description quoted; every internal `CIM_*` under cim.env's Internal
  heading; `device define --help` within 60 lines; `platforms: [linux]`; the committed `.pyc`
  removed and `__pycache__/` ignored. Every row ok but `claims` (below; core 3fc21a7 makes it a `skip`: cim takes only the lock).
- **Lock**: one run at a time changes a site, `$SITE_STATE/run.lock` through record.sh
  (`anfs_record_lock`; 10 s of tries, then 75 naming the holder's pid; a dead holder's is taken;
  a child of the holder passes). Every command that writes (plan, apply, verify, destroy, host
  update, device discover/define/prepare/enroll/remove, media add/rm/apply) takes it; status,
  lists and shows take none.
- **Events** (events.sh, `ANFS_EVENTS=off` for none): `io.anfs.site.applied` (an entry's apply
  passed; `fingerprint`), `site.failed` (`step: apply`), `site.blocked` (the gate's refusal;
  `below`, `blocked_by`), subject `<site>/<layer>[/<entry>]`, data `site layer entry version`;
  into the space around the site's directory, else the host's log. Registered in
  `events/REGISTRY.md` since (anfs-io/events 52d7319, v1.2.0, untagged).
- **fnox**: `meta.fnox.wrap.cim: [CIM_PROXMOX_API_TOKEN, CIM_SSH_PRIVATE_KEY]`.
- **The apply bug** (BACKLOG): an entry of several members now applies exactly the confirmed
  plan. Chosen over confirming per member, because it keeps the one-member-at-a-time rollout
  (the backup first, ssh waited for between members) with one confirmation, and never applies
  anything nobody saw:
  1. the person confirms the entry's whole saved plan (`tfplan`), as before; its changes are read
     with `tofu show -json` (`cim_tofu_changes`: `<actions> <address>` per resource change);
  2. per member, in `members:` order, a plan `-target`ed at that member is saved
     (`tfplan.step`) and its changes compared with what is left of the confirmed plan's; one it
     holds that the confirmed plan did not (the state moved since: a destroy, a replace) stops
     the apply there, nothing of that step applied, the plans removed, the entry `failed`, and
     the message names the changes and `cim network plan <entry>`;
  3. otherwise that saved step is applied (never `-auto-approve`), its changes taken off what is
     left, and the member's address waited for on ssh before the next;
  4. last, the rest (whatever no member holds), held to the same rule.
  The members before a refused step stay applied: that is what the rollout already did when a
  member failed. Confirming per member was ruled out: N prompts for one change, and with `-y`
  or no terminal it is the same as no confirmation.
- **Fingerprints** (BACKLOG): a host's is its hosts.yml entry, the group_vars of `all`, its
  role, its os (and `storage_network` for a node or nas), as `<name>.yml`, `.yaml` or a
  directory, its host_vars, cim's version and a hash of cim's plays and roles. Upgrading cim
  therefore marks every host `changed` once (its NEXT `cim host plan`). The cluster's stays its
  members' entries (`cim_host_entry_fp`), so existing cluster records stay ok.
- **Also fixed**: `device define` on a hosts.yml that starts with comments (the skeleton's)
  failed both in the baseline and after: yq 4.52's `line` counts from after a file's leading
  comment block, so the line it edited was off by the comment's length; now corrected from where
  `all:` really is (`cim_hosts_line_offset`). `device define` exited 141 (an awk `exit` under
  pipefail).
- **Tests**: `tests/linux/` is a pcm project (`compose.yml` with `name: cim-tests`, a
  `Containerfile`: Debian trixie, bats, yq 4.52.4 and OpenTofu 1.13.9 pinned by sha256; the
  stack checkout and core's sources mounted read-only; `run` = bats then each kind's `tofu test`,
  `run check` = anfs tool check). New tests: the members' refusal, the lock, events, the host
  fingerprint (role group_vars, all.yml, another group's, cim's version). The tofu stand-in now
  saves plans (`-out`, `-target`), `show -json`s them and applies saved files.
  - Baseline (main 5aa601f, Linux container): 115 tests, 98 ok (3 skipped: no cim venv), 17
    failed (22 25 26 28 38 39 40 41 44 46 57 59 63 69 70 87 94: cli/09's `result` shape, the
    hosts.yml line bug, SIGPIPE, plan --json); kinds' tofu test 2/2, 5/5.
  - After: 118 tests, 118 ok (the same 3 skipped); tofu test 2/2, 5/5. `podman compose run --rm
    cim` on the same file runs it too.

Behaviour changes for cim's users: show output is `Name: value` (no padding), lists as sections;
`--json` of shows is the declared object, of actions JSON Lines, of plan items and a summary;
`site key --json`/`site agent --json` are `{"result":...}` with typed values; a second
concurrent run is 75; the first run after upgrading cim (or editing group_vars) marks hosts
`changed`; a multi-member apply that meets an unconfirmed change stops and fails the entry.
