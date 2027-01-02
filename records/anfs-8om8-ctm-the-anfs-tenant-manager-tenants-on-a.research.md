---
type: document
kind: research
created_at: "2026-12-17T20:08:32+08:00"
---

# anfs-8om8 research: ctm, the tenant manager, against Proxmox VE and its tools

For [anfs-8om8](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md). Written 2026-12-17. No
code was changed and nothing was installed or run against a host. The Proxmox docs were read at
9.3.1 (the pages say "Last updated Wed Nov 25 2026"). GitHub figures come from the API on
2026-12-17. A figure marked *unsure* is not from a primary source.

Baseline (our side): [records/kwby7lxkjb-cim-eval.md](kwby7lxkjb-cim-eval.md) (cim vs ctm, 2026-12-15),
[anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md),
[anfs-6t7b](anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md),
[anfs-bb2n](anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md),
[anfs-xd44](anfs-xd44-cim-on-node2-s-lab-the-lab-as-a-cim-site.md),
[anfs-k1ur](anfs-k1ur-rws-production-cluster-what-the-lab-must.md) (item 9, tenancy),
[anfs-7f58](anfs-7f58-kubernetes-on-rws-s-proxmox-cluster-wrap.md),
[anfs-vkaq](anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md) (the `resources/` kind) and
[anfs-mnbg](anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md). Also stack's
cloud-infrastructure-manager 0.5.0 (README, `lib/cim/sh/tofu.sh`, `kinds/`), stack/fnox's
README, stack's AGENTS.md ("Tools shipped by packages") and core's AGENTS.md ("The toolkit API
(anfs rpc)", "Where files go").

## 1. Is there a remote Proxmox CLI?

**Short answer:** yes, but none of them is Proxmox's own CLI for PVE. ctm does not need one. The
HTTPS API with an API token is the remote interface. OpenTofu's provider uses it, and so would
a small curl client in ctm.

| Candidate | What it is | Remote? | Auth | Fit for ctm |
|---|---|---|---|---|
| `pvesh` | Proxmox's shell over the API. "directly invoke API function, without using the REST/HTTPS server. Only root is allowed to do that." | **No**: it runs on a node, as root. Remotely it is `ssh root@node pvesh ...`, which is root on the cluster | root on the node | No. ssh as root to a node is everything, which is the opposite of a tenant boundary |
| The PVE REST API | `https://<node>:8006/api2/json/...`, the whole API | Yes | a ticket, or an API token in the header `Authorization: PVEAPIToken=USER@REALM!TOKENID=UUID` | **Yes**: what everything else is built on. Exception: "endpoints that provide access to the virtual machine or system console ... cannot be accessed via an API token" |
| Proxmox Datacenter Manager (PDM) | Proxmox's multi-cluster manager. 1.0 stable 2025-12-04, 1.2 2026-12-02 (docs 1.2.1). Ships `proxmox-datacenter-manager-client` (remote, `--host user@realm@host`, port 8443, `--output-format json`) and `proxmox-datacenter-manager-admin` (local) | The client is remote **to PDM**, and PDM holds a token on each PVE remote | the client logs in to PDM as a user (`--password-command`). PDM itself reaches PVE with an API token | Not a tenancy layer. Its `pve qemu|lxc` verbs are config, set, start, stop, migrate, remote-migrate and snapshot of **existing** guests. It has no create or clone, no pools or ACLs on PVE, and no quotas. Watch it as RWS's operator view across clusters later |
| `libpve-apiclient-perl` | Proxmox's own Perl API client library (Proxmox wiki, "Proxmox VE API") | Yes | ticket or token | A library, not a CLI. Not our stack |
| **cv4pve-cli** (Corsinvest) | "The whole Proxmox VE API from the command line, what kubectl is to Kubernetes": `api get/set/create/delete <path>`, 300+ aliases, saved contexts, `-o json`, `--dry-run`. Its README: "pvesh ... runs only on a node, as root ... cv4pve-cli runs outside the nodes and uses only the Proxmox VE API: nothing to install on the cluster, no SSH" | **Yes**: the closest thing to a "remote pvesh" | API token per context, saved **in clear text** in `~/.cv4pve/cli/config` | Not for ctm (a .NET binary, a second token store, 2 contributors). It could be an operator's tool for poking the API by hand: watch |
| proxmoxer | Python wrapper for the API. Backends: `https` (requests, tokens), `ssh_paramiko` and `openssh` (pvesh over ssh), `local` | https: yes. The ssh backends are pvesh over ssh | token, password, ssh | A library. It is what Ansible's Proxmox modules use (*unsure*). ctm is bash, so no |
| proxctl (Rust), pmox (Python), pve-cli `pc` | Recent community CLIs over the API with tokens (proxctl has `proxctl api get /nodes`) | Yes | token | Young (proxctl: 8 stars, created 2026-03-23). Ignore |

What this means for ctm's "maybe ssh to the cluster": **no ssh**. Everything ctm does in v1
works through the API:

- pools, users, tokens, ACLs, SDN, VMs and containers through OpenTofu;
- start, stop and status through the API directly.

bpg's own docs say SSH is needed only for snippet uploads, some file uploads, a disk import from
a local path and LXC `idmap`. They also say "SSH is NOT required for creating, modifying, or
deleting VMs and Containers [or] managing storage, networks, pools, users".

Two bpg features must stay off for ctm:

- its SSH block, which needs a node account;
- its root@pam ticket minting over SSH. That one exists for operations "only allowed for
  root@pam": privileged-container features, bind mounts, passthrough. A tenant must never have
  any of those.

cim's vyos kind does use SSH, to upload its cloud-init snippets. That is the operator's side and
stays there.

## 2. OpenTofu providers: bpg/proxmox vs Telmate/proxmox

| | bpg/proxmox | Telmate/proxmox |
|---|---|---|
| Licence | MPL-2.0 | MIT |
| Latest release | v0.126.0, 2026-12-13. 18 releases in the last 90 days | stable v2.9.14, **2023-03-19**. Since then only v3 release candidates (v3.0.2-rc10, 2026-08-30) |
| Activity, last 90 days | 239 commits | 10 commits |
| Contributors (API, anon) | 222 | 175 |
| Stars | 2,354 | 2,971 |
| OpenTofu registry | v0.126.0. Docs say "OpenTofu 1.6+ (supported, not exercised in CI)" | v3.0.2-rc10 |
| API tokens | yes (`api_token`, `PROXMOX_VE_API_TOKEN`); notes privilege-separated tokens need their privileges "granted to the token itself" | yes (`pm_api_token_id`, *unsure* of current docs) |
| Tenancy resources | `pool`, `pool_membership`, `user`, `user_token`, `role`, `acl`, `group`, SDN (`sdn_zone_simple`, `_vlan`, `_qinq`, `_vxlan`, `_evpn`, `sdn_vnet`, `sdn_subnet`, `sdn_applier`, fabrics), firewall (cluster, security groups, ipsets, rules) | `pool` only |
| Guests | `vm` (and `vm2`), `cloned_vm`, `container`, `download_file`, `oci_image`, `cloudinit_bootstrap`, HA, replication | `vm_qemu`, `lxc`, `lxc_guest`, `cloud_init_disk` |
| Already ours | cim pins it (`CIM_PIN_PROXMOX=0.123.1`, `tofu.sh`) and hard-codes it in every root module | no |

**Verdict: bpg.** It is the one maintained at release pace, the only one that covers tenancy
(pools, users, tokens, ACLs, SDN), and it is already cim's pin. Telmate has had no stable release
in 33 months and lacks every tenancy resource. ctm should take cim's pin (one variable, cim's
library) so the two never disagree on the provider. cim's pin (0.123.1) is three minor releases
behind the latest. Moving it is cim's change, tested in the lab.

## 3. The boundary: what Proxmox can enforce, and what it cannot

### What carries tenancy in Proxmox VE 9.3

- **Pools.** "A resource pool is a set of virtual machines, containers, storage devices and SDN
  VNets". Permissions set on `/pool/{poolid}` "are inherited by all pool members". VNets in pools
  are new: "All nodes of the cluster need to run pve-manager 9.2.34 or newer". A VNet member can
  allow untagged traffic, a VLAN tag, or both ("Propagate"). "Unlike guests, a VNet can be in
  several pools."
- **ACL paths**: `/vms/{vmid}`, `/storage/{storeid}`, `/pool/{poolname}`, `/sdn/...`,
  `/nodes/{node}`. Deeper paths replace inherited ones, and `NoAccess` cancels.
- **Privileges** that matter here:
  - `VM.Allocate` (create or remove), `VM.Clone`, `VM.Config.*`, `VM.PowerMgmt`;
  - `Datastore.AllocateSpace` (allocate space on a datastore);
  - `SDN.Use` ("access SDN vnets and local network bridges"), `SDN.Allocate`;
  - `Pool.Allocate`, `Pool.Audit`.
- **API tokens with privilege separation.**
  - "Its effective permissions are calculated by intersecting user and token permissions. This
    is the default for newly created tokens." And: "privilege separated tokens can never have
    permissions on any given path that their associated user does not have."
  - Tokens take an expiry, and the secret is shown once.
  - A cluster-wide **token policy** (`pvesh set /cluster/options --token-policy
    max-lifetime=...`) can require expiry, cap lifetime and require privilege separation.
    `--regenerate` rotates a secret in place.
- **Delegation without `Permissions.Modify`.** To set an ACL on `/pool/...` a caller needs
  `Pool.Allocate`, on `/sdn/...` `SDN.Allocate`, on `/vms/...` `VM.Allocate`. Without
  `Permissions.Modify`, a caller "can only delegate subsets of their own privileges on the given
  path". So ctm's own account can grant tenant tokens their rights without being able to grant
  anything it lacks itself.
- **SDN zones**, "restricted to specific nodes and assigned permissions, in order to restrict
  users to a certain zone and its contained VNets":
  - **Simple** zones are an isolated bridge **local to each node** ("VM traffic is only local on
    each node"). Useless for a tenant spread over nodes. They do have a dedicated VRF option
    (overlapping subnets).
  - **VLAN** and **QinQ** need the switch.
  - **VXLAN** is L2 over UDP between the nodes, MTU 1450. cim's vyos kind already defaults
    `tenant_mtu` to 1450.
  - **EVPN** is VXLAN with BGP, one VRF per zone: real L3 separation, more moving parts.
- **Firewall**: guests in different zones are kept apart by the nftables-based firewall (the SDN
  chapter's "Firewall").
- **VMIDs**: `next-id: lower=,upper=` is datacenter-wide only (datacenter.cfg). Per-tenant ranges
  are ctm's to allocate.

### What Proxmox cannot enforce

- **No quotas on a pool**: no limit on CPU, memory, disk or guest count, per pool or per user. This
  is unchanged since a developer's answer on pve-user in 2017 ("currently not implemented"). A
  community thread of 2026-02-07 says "There is (at the moment) no way to configure restrictions
  just based on some logic in PVE ... pools are not a resource group yet". A 2026 feature request
  ("resource pool quotas and scoped self-service VM provisioning") is open with no staff answer.
  The workarounds people use:
  - pre-start hookscripts that sum a pool's allocations (root on the node; snippets storage);
  - a storage per tenant with a ZFS dataset quota, or a Ceph pool quota, for disk only;
  - "an orchestration layer on the PVE API ... keeping tenants away from PVE RBAC", which is ctm.
- **Disk** quota is enforceable only by giving a tenant its own storage, with the limit set
  below Proxmox (ZFS `quota`, Ceph `ceph osd pool set-quota max_bytes`; *unsure* of how bpg's
  `storage_rbd` takes a separate Ceph pool). Creating a storage needs `Datastore.Allocate` on
  `/storage`, which is the cluster's, so it is cim's work.
- **Console**: tokens cannot open a guest's console, so a tenant's console through ctm needs a
  user ticket (later, if ever).
- **SDN changes are cluster-wide**: a new VNet is live only after the SDN apply (bpg's
  `sdn_applier`), which reloads the network config on every node. *Unsure*: the exact privilege
  and path the apply needs; test it in the lab. So VNets are made at `tenant new` and
  `network new` (rare), never in a VM's apply.

So ctm is the boundary. Tenants never get a Proxmox login or token. ctm checks quotas before it
plans. Proxmox's own RBAC is the second wall: the token ctm uses for a tenant can touch only that
tenant's pool, VNet and storage, so a bug in ctm's quota code cannot reach another tenant.

## 4. The design

### 4.1 Who owns what (cim vs ctm), against anfs-4wig

| | cim (the site operator) | ctm (the tenant manager) |
|---|---|---|
| Proxmox | the cluster, storage, the SDN **zone** for tenants, the router (vyos), templates' pool, the token policy | per tenant: the pool, a PVE user and its privilege-separated token, ACLs on the tenant's paths, the VNet and subnet, guests |
| Credentials | the site's token (`CIM_PROXMOX_API_TOKEN`), ssh to nodes | `CTM_PROXMOX_API_TOKEN` (the `ctm@pve` account cim makes), the tenants' tokens it mints. **Never** ssh, never cim's token |
| Network | the zone, the router's legs, SNAT, the exposed block's DNAT | a VNet and a /24 per tenant network, from the site's tenant supernet |
| State | `~/.local/state/cim/sites/<site>/` | `~/.local/state/ctm/sites/<site>/tenants/<tenant>/` |
| Declarations | the site directory (`CIM_SITES_DIR`) | the tenants directory per site (`CTM_TENANTS_DIR/<site>/<tenant>/`) |

**What cim gives ctm** (the contract anfs-4wig writes):

1. A PVE user `ctm@pve` and role `CTMAdmin`, made in cim's cluster layer. The cluster play's
   header already lists "API tokens". The role holds `Pool.Allocate` (to make pools and set ACLs
   on `/pool/t-*`), `VM.Allocate`, `VM.Clone`, `VM.Config.*`, `VM.PowerMgmt`, `VM.Audit`,
   `Datastore.AllocateSpace` and `Datastore.Audit` on the tenant storages, and `SDN.Allocate` and
   `SDN.Use` on the tenants' zone. It also needs `User.Modify` and `Realm.AllocateUser` on the
   `pve` realm to make tenant users. *Unsure*: that exact set, and the privilege for creating
   another user's token. The lab settles it. cim also gives the user's privilege-separated
   token, stored by vsm.
2. The tenants' SDN zone (VXLAN in v1), its nodes, its MTU, and the site's tenant supernet
   (`10.<site index>.0.0/16`, cim's `--index`).
3. A `templates` pool. pmm and anfs-cajq publish templates into it, and ctm's account gets
   `VM.Clone` and `VM.Audit` on it.
4. The router's tenant legs. cim's vyos kind takes `legs` (each "a tenant network"). Recommended:
   cim reads them from `ctm tenant list --json` at plan time, the anfs pattern of one tool reading
   another's `--json`, never its files. The alternative is the operator adding each leg to
   `network.yml` by hand.
5. Its outputs per kind (cim-eval's open "outputs per kind"): the API endpoint, the router's VIP
   and its exposed block.

### 4.2 The tenant model

A tenant has:

- a name (`lgat`) and an index (0-255). The index picks its **VMID block** (proposed `10000 +
  index × 100`, so 100 guests) and its **network** (`10.<site>.<index>.0/24` for its first
  network; more /24s for more networks);
- a **pool** `t-<name>`;
- a **user** `t-<name>@pve` and a **token** `t-<name>@pve!ctm`, privilege-separated, with an
  expiry under the site's token policy;
- **ACLs** on the tenant's paths only: `/pool/t-<name>` (a `CTMTenant` role: allocate, clone,
  config, power, audit), the templates pool (clone, audit), the tenant's VNet (through the pool,
  PVE 9.2.34+), its storage (`Datastore.AllocateSpace`);
- a **quota**;
- **members**: the identities that may act as it (the ui, 4.5).

Its declaration lives in the tenants directory, one directory per tenant:

```yaml
# <tenants dir>/<site>/lgat/tenant.yml: the operator's (quota, index, members)
name: lgat
index: 1
quota: {guests: 10, cores: 16, memory: 32G, disk: 500G, networks: 2}
members: [ops@lgat.example]          # who may act as the tenant in the ui (4.5)
```

```yaml
# <tenants dir>/<site>/lgat/resources.yml: what the tenant has, written by ctm's commands
app:  {kind: network}                                 # a VNet and a /24
web:  {kind: vm, template: debian-13, cores: 2, memory: 4G, disk: 40G, network: app}
db:   {kind: vm, template: debian-13, cores: 4, memory: 8G, disk: 100G, network: app}
```

The person declares `tenant.yml`. ctm's explicit commands (`ctm vm new`, `ctm network new`) write
`resources.yml`, which the XDG rule allows: "by an explicit set/add command". Both are git, like
cim's sites.

### 4.3 Quotas

- **Counted**: guests (VMs plus containers), vCPUs (cores × sockets), memory (configured maximum),
  disk (provisioned GiB, summed over disks), networks.
- **When**: before `tofu plan`. ctm sums `resources.yml` as it would be after the change, and a
  sum over the quota refuses the plan, naming the resource and the numbers. The exit code is to
  be settled against anfs's table. The refusal is an event (`io.anfs.tenant.refused`).
- **Verified**: `ctm verify` reads the pool's members (`GET /pools/t-<name>`, their `maxcpu`,
  `maxmem`, `maxdisk`) and compares them with the quota and with `resources.yml`. Drift, such as
  a guest added from Proxmox's GUI by an operator, is `failed`, with its NEXT.
- **Overcommit** is the site's business (cim, the operator), not the tenant's quota.
- **Hard limits later**: a storage per tenant with its quota below Proxmox (cim), and a pre-start
  hookscript as a backstop (cim, root on the nodes). Both are watch items, not v1.

### 4.4 Commands (sketch, cim's grammar)

```
ctm status [--json]                         # every tenant: STATUS, quota used, NEXT
ctm tenant new <t> --index N [--quota ...]   # the operator: tenant.yml, then plan
ctm tenant list|show <t>|set <t> <key>=<v>|rm <t>
ctm tenant plan|apply|verify [<t>...]        # pool, user, token, ACLs
ctm quota show [<t>]                         # used vs allowed
ctm template list                            # what a tenant may clone (the templates pool)
ctm network new|list|show|rm <name>          # a VNet and its /24
ctm vm new <name> --template T [--cores --memory --disk --network]
ctm vm list|show|rm <name>
ctm vm start|stop|reboot <name>              # the API directly, no tofu
ctm plan|apply [-y]|verify [ENTRY...]        # the tenant's resources, behind the quota
```

- The tenant a command works on: `--tenant`, else the tenant directory you are in, else
  `CTM_TENANT` (`ctm tenant use`), else the only tenant. The site is resolved the same way, by
  cim's library.
- **Plan, then apply, as cim**: the confirmed-plan rule (apply only the saved plan whose
  fingerprint matches; a destroy shown before it runs). STATUS `pending|ok|changed|failed|
  invalid`, a NEXT everywhere, JSON Lines for actions, `--json` shows through detail.sh.
- **One state per tenant entry.** The tofu backend keys are `ctm/<site>/<tenant>/<entry>`.
  - Local in the lab, under `~/.local/state/ctm/sites/<site>/tenants/<tenant>/tofu/<entry>/`.
  - `pg` for production, through pcm's shared postgres; the pg backend locks.
  - Either way, a per-tenant `record.sh` lock, so two tenants apply at once and one tenant
    applies once at a time.
  - **OpenTofu state encryption** on from the start (`TF_ENCRYPTION`, `pbkdf2` with a
    passphrase from vsm/fnox). The state holds the tenant's token secret and cloud-init values.
- **Kinds** ship in ctm's package (`~/.local/lib/ctm/kinds/{network,vm,container}`), reusing
  cim's `kinds/modules/cloud-vm` shape (a clone with cloud-init through the API's own fields, no
  snippet). They move to the `resources/` kind when anfs-mnbg lands, and ctm's needs are an input
  to that design.
- **ctm sources cim's library** (README, "The library, for another tool (ctm)"): `cim_site_*`,
  the pins (`CIM_PIN_TOFU`, `CIM_PIN_PROXMOX`), `cim_tofu_*` once their run directory and token
  variable are parameters. That is a small change in cim, made in slice 1.
  `depends: [cloud-infrastructure-manager]`, `platforms: [linux]`. It runs on the site's host
  beside cim, which is on the API's network.

### 4.5 The ui and identity

- The ui calls ctm through `anfs rpc`. stack's ctm package declares `meta: {rpc: {tool: ctm,
  read: [status, "tenant list", "tenant show", "vm list", "vm show", "network list", "quota
  show", "template list"], write: [plan, apply, verify, "vm new", "vm rm", "vm start", "vm stop",
  "network new", "network rm"]}}`.
  - `tenant new`, `tenant set` and `tenant rm` stay out of `meta.rpc` in v1: they are the
    operator's, at a terminal.
  - Applies run with `stream: true`, since the 60-second timeout does not apply to a stream. The
    ui shows the plan, then applies it with `yes: true` while it is fresh, as cim's (anfs-bb2n).
- **A gap found here: secrets under rpc.** `anfs rpc` runs `$ANFS_BIN_DIR/<tool>` as an argv. fnox
  gives a tool its secrets through a **shell function** (stack/fnox's README: "each new shell
  wraps the commands listed there"; a missing one: "`type pi` is not a function"). So a tool run
  by rpc gets none of `meta.fnox.wrap`'s secrets: cim from anfs-bb2n's ui would have no
  `CIM_PROXMOX_API_TOKEN`, and ctm none either. Either rpc runs a declared tool through `fnox
  exec` with its wrap list (one place, every tool), or each tool fetches its own. The first is
  recommended, as a toolkit-api item.
- **Tenant identity.** `anfs rpc` knows its grant (read or write), not the human. In v1 the ctm
  plugin is the **operator's** ui: it acts with `--tenant <t>`, and LGAT's operator is the person.
  Tenants' own logins come later and need two things:
  - the ui knowing the caller: `Tailscale-User-Login` through `tailscale serve`, anfs-n9lr and
    anfs-4ojg's option 2;
  - rpc passing it on (e.g. `{"run":[...],"as":"<login>"}` → `ANFS_RPC_AS`), which ctm checks
    against `tenant.yml`'s `members`.
  
  Until then a tenant's own people do not reach the ui. External tenants (beyond LGAT) need a
  real login (OIDC) in front: a later question.

### 4.6 Testing on the lab

The lab is node2: pve1-3 as `rws-lab` (pve-9 from anfs-6do3), `mgmt` 10.40.0.0/24, `ring`
10.41.0.0/24, 7 GB a node ([anfs-whxu](anfs-whxu-survey-dev-service-vm-images-that-don-t.md),
stage 1). It becomes a cim site in [anfs-xd44](anfs-xd44-cim-on-node2-s-lab-the-lab-as-a-cim-site.md).

1. **Unit**: bats with stand-ins for tofu and curl (cim's pattern, `tests/linux/` bench), the
   quota arithmetic, resolution, `anfs tool validate`; `tofu test` per kind with a mock provider.
2. **Lab, per slice, from a `pmm snapshot`**:
   1. cim makes `ctm@pve`, the zone and the templates pool.
   2. `ctm tenant new lgat` and `ctm tenant new acme`.
   3. `ctm vm new web` boots on the tenant's VNet and reaches out through the router.
   4. A quota refusal.
3. **Isolation drills** (the boundary's tests, run with each tenant's token):
   - `GET /pools/t-acme` with lgat's token is 403;
   - a NIC on acme's VNet is refused;
   - a clone into another tenant's VMID or pool is refused;
   - a token past its expiry is refused;
   - lgat's guests cannot reach acme's (the router's firewall).
4. Small guests (512 MB, 1 core) fit the lab's nested nodes.

## 5. Risks

- **The admin account is the crown jewel.** `ctm@pve` can make users and pools. It is narrower
  than cim's, but a leak still affects every tenant. Mitigations: an expiry and the token policy,
  the admin token used only by `tenant` commands, and daily work on tenant tokens.
- **The SDN apply is cluster-wide.** A bad VNet can disturb every tenant's network. VNets change
  rarely, and the lab tests each one.
- **Quota by declaration** trusts that nothing but ctm creates in a tenant's pool. Tenants have no
  Proxmox access, so only operators could, and `verify` catches it.
- **The VXLAN zone** relies on the router and the firewall for tenant-to-tenant separation at L3.
  EVPN, with a VRF per zone, is stronger. It is a later slice, when RWS has more than one real
  tenant.
- **bpg's pace** (18 releases in 90 days) means a pin that ages fast, with occasional breaking
  changes (the PVE 9.0 privilege renames its docs warn of). It is pinned in one place and moved
  through a lab run.
- **Unsure until the lab**: the exact `CTMAdmin` and `CTMTenant` privilege sets, the SDN apply's
  privilege, creating another user's token, VNet pool membership through bpg.

## 6. Verdicts on the outside tools

| Tool | Verdict | Why |
|---|---|---|
| PVE API with tokens | **integrate** | ctm's only interface to the cluster, through tofu and a curl client |
| bpg/proxmox | **adopt** | cim's pin already. The only provider with tenancy resources |
| Telmate/proxmox | ignore | no stable release since 2023-03, no SDN, ACL or token resources |
| pvesh | ignore (for ctm) | local and root only. cim may use it on nodes over its own ssh |
| PDM | watch | an operator's multi-cluster view for RWS later. Not a tenant layer: no create, no quotas |
| cv4pve-cli | watch | the "remote pvesh" the person asked about. A hand tool for operators, not a dependency |
| proxmoxer, proxctl, pmox, pc | ignore | libraries or young CLIs, not our stack |
| Commercial portals (multiportal.io, Pegaprox: named in the forum, not read) | ignore | ctm is this layer, ours |

## Sources (read 2026-12-17)

- Proxmox VE 9.3.1, User Management (tokens, token policy, privileges, paths, pools):
  https://pve.proxmox.com/pve-docs/chapter-pveum.html
- Proxmox VE 9.3.1, pvesh: https://pve.proxmox.com/pve-docs/chapter-pvesh.html
- Proxmox VE, SDN (zones, VRF, firewall): https://pve.proxmox.com/pve-docs/chapter-pvesdn.html
- Proxmox VE, datacenter.cfg (`next-id`): https://pve.proxmox.com/pve-docs/datacenter.cfg.5.html
- Proxmox VE API (clients list): https://pve.proxmox.com/wiki/Proxmox_VE_API
- PDM 1.2.1 docs: https://pdm.proxmox.com/docs/ (command-syntax.html, remotes.html,
  roadmap.html, views.html)
- Forum, per-pool quotas (2026-02): https://forum.proxmox.com/threads/how-do-you-enforce-per-pool-tenant-resource-quotas-for-cpu-ram-disk-in-proxmox.180395/
- Forum, feature request for pool quotas: https://forum.proxmox.com/threads/feature-request-resource-pool-quotas-and-scoped-self-service-vm-provisioning.183166/
- pve-user, "VM Quotas" (2017): https://pve.proxmox.com/pipermail/pve-user/2017-September/012298.html
- bpg/terraform-provider-proxmox: https://github.com/bpg/terraform-provider-proxmox (docs/index.md,
  docs/resources/), GitHub API
- Telmate/terraform-provider-proxmox: https://github.com/Telmate/terraform-provider-proxmox
  (README, docs/resources/), GitHub API
- OpenTofu registry API: https://api.opentofu.org/registry/docs/providers/bpg/proxmox/index.json,
  .../telmate/proxmox/index.json
- OpenTofu state encryption: https://opentofu.org/docs/language/state/encryption/
- cv4pve-cli: https://github.com/Corsinvest/cv4pve-cli (README), GitHub API
- proxmoxer: https://github.com/proxmoxer/proxmoxer (README.rst), GitHub API
- proxctl: https://github.com/rvben/proxctl (GitHub API); pve-cli `pc`: https://forum.proxmox.com/threads/pve-cli-pc-%E2%80%94-a-remote-first-cli-for-proxmox-ve-and-datacenter-manager.184651/ (title only)
