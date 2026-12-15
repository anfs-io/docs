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
- **deploy** (`units/deploy.md`, "pdm", deferred) plans targets (`kind: proxmox`) and deployments as
  OpenTofu with providers: what cim's kinds and generated root module are.
- **metal** (`units/metal.md`, `07-pcs`) plans a host inventory and a bring-up workflow, and never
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
