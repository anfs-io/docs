---
type: item
id: anfs-8om8
title: "ctm, the anfs tenant manager: tenants on a Proxmox cluster via OpenTofu (proposal)"
kind: plan
state: dropped
unit_id: mgjj62c0y0
name: lotus
created_at: "2026-12-17T20:08:32+08:00"
closed_at: "2026-12-30T10:17:15+08:00"
generated: {by: claude-code, at: "2026-12-17T20:04:09+08:00"}
---

# ctm, the anfs tenant manager: tenants on a Proxmox cluster via OpenTofu (proposal)

## Spec

The person, 2026-12-17 (in substance):

- ctm creates new tenants and provisions resources on their behalf, with OpenTofu behind the
  scenes.
- Tenants never get direct access to Proxmox: it is not designed for multi-tenancy, and it cannot
  properly limit a tenant's resources. ctm is the boundary that enforces tenants, quotas and
  limits.
- A ctm ui, a plugin for the anfs ui ([anfs-6t7b](anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md)),
  lets tenants provision. It calls `ctm`, which calls `tofu`, and which may have to run commands on
  the cluster over ssh or through a CLI that makes remote calls to Proxmox.
- The person asks: **does such a remote Proxmox CLI exist?**

ctm is an aspiration today: no code. It is named in cim's files and settled as a layer in
[records/kwby7lxkjb-cim-eval.md](kwby7lxkjb-cim-eval.md). Its contract with cim is
[anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md). In the hierarchy, anfs builds, cim
runs the site's cloud, ctm runs its tenants, and LGAT is RWS's first tenant.

Acceptance for this proposal: the person answers the recommendations below, and the slices
become items.

## Plan

The research, with sources, tables and the design in full:
[anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.research.md](anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.research.md).

### Verdict

- **Remote CLI.** There is no Proxmox-made remote CLI for PVE. `pvesh` runs on a node as root
  only. PDM's `proxmox-datacenter-manager-client` is remote, but it talks to PDM and only manages
  existing guests: no create or clone, no pools, no quotas. A community CLI, cv4pve-cli, is "the
  whole Proxmox VE API from the command line", run from a workstation with an API token.
- **ctm needs none of them.** The HTTPS API with a privilege-separated token is the remote
  interface: OpenTofu's **bpg/proxmox** provider for what is declared, and a small curl client for
  start and stop. ctm never uses ssh to a node.
- **The provider is bpg.** It released v0.126.0 on 2026-12-13 (18 releases and 239 commits in 90
  days), covers pools, users, tokens, ACLs and SDN, and is already cim's pin. Telmate's last stable
  release was 2023-03, and it has no SDN, ACL or token resources.
- **What Proxmox enforces and what it doesn't.** Proxmox carries the walls: pools (VNets in pools
  since pve-manager 9.2.34), ACLs, privilege-separated tokens with expiry and a token policy, and
  SDN zones. It has **no quota** on CPU, memory, disk or guest count. ctm enforces those, before
  every plan.

### The design in brief

| Area | Proposal |
|---|---|
| Boundary | Tenants never hold a Proxmox login or token. Per tenant: a pool `t-<name>`, a user and a privilege-separated token with an expiry, ACLs only on its pool, its VNet and its storage, a VMID block and a /24 from the site's tenant supernet |
| Quotas | guests, vCPUs, memory, provisioned disk and networks. Summed over the declared resources before `tofu plan` (refused over quota), checked against the live pool by `verify`. Hard storage limits (a storage per tenant) and a hookscript backstop come later, from cim |
| Credentials | cim's cluster layer makes `ctm@pve` (a narrow admin role) and its token. ctm mints tenant tokens. All of them live in vsm/fnox, never with tenants, and ctm never holds cim's token |
| State | one tofu state per tenant entry, keyed `ctm/<site>/<tenant>/<entry>`. Local in the lab, `pg` in production. OpenTofu state encryption from the start. A per-tenant lock |
| cim / ctm | cim: the cluster, storage, the tenants' SDN zone (VXLAN in v1), the router and its tenant legs (read from `ctm tenant list --json`), the templates pool. ctm: everything inside a tenant. ctm sources cim's library (site, pins, the tofu runner) |
| Model | `<tenants dir>/<site>/<tenant>/tenant.yml` (the operator's: index, quota, members) and `resources.yml` (written by ctm's commands: entries of a kind, like cim's `network.yml`) |
| v1 kinds | `network` (a VNet and a /24), `vm` (a clone of a template, cloud-init through the API's fields, no snippet). `container` (unprivileged only) comes later |
| Commands | `ctm status`, `ctm tenant new\|list\|show\|set\|rm\|plan\|apply\|verify`, `ctm quota show`, `ctm template list`, `ctm network new\|list\|show\|rm`, `ctm vm new\|list\|show\|rm\|start\|stop\|reboot`, `ctm plan\|apply [-y]\|verify`: cim's grammar, STATUS and NEXT, the confirmed-plan rule |
| ui | `anfs rpc` with `meta.rpc` (reads: status and the lists and shows; writes: plan, apply, vm and network verbs; `tenant new/set/rm` terminal-only). Applies streamed. v1 is the operator's ui, acting `--tenant <t>` |
| Testing | bats with stand-ins, `tofu test` per kind, then node2's lab (anfs-whxu, anfs-xd44) from `pmm snapshot`, with isolation drills run under each tenant's token |

### Found on the way

- **Secrets under `anfs rpc`.** fnox gives a tool its secrets through a shell function, and rpc
  runs the binary directly. So any tool run from the ui (cim's anfs-bb2n, ctm's anfs-6t7b) gets no
  `meta.fnox.wrap` secrets. This is a toolkit-api gap (recommendation 8).
- **Caller identity.** rpc knows its grant, not the caller. A tenant's own login in the ui needs
  the ui to know the caller (anfs-4ojg option 2, Tailscale identity) and rpc to pass it on.

### Slices (v1, in order)

1. **The contract** ([anfs-4wig](anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md), written from
   this item). cim's side: `ctm@pve`, its role and token, the tenants' VXLAN zone, the templates
   pool, the router's tenant legs, outputs per kind.
2. **ctm's skeleton** (`anfs tool new ctm --source stack`). Tenant and site resolution through
   cim's library (with the small cim change that parameterizes its tofu runner), `tenant
   new|list|show`, `quota show`, offline: declarations, validation, the quota arithmetic. Bats.
3. **A tenant on the cluster.** `tenant plan|apply|verify`: the pool, user, token, ACLs, VNet and
   subnet (bpg). The lab run and the isolation drills.
4. **VMs.** `vm new|list|show|rm`, `plan|apply` behind the quota, `start|stop|reboot` through the
   API. A guest from a published template boots on the tenant's network and gets out through the
   router.
5. **Verify and drift.** Live pool use against the quota and the declarations, STATUS and NEXT,
   events (`io.anfs.tenant.applied|failed|refused`), `anfs tool validate` clean.
6. **The ui.** `meta.rpc` and the plugin
   ([anfs-6t7b](anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md)), after
   [anfs-bb2n](anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md) and the rpc secrets fix.

Later: unprivileged containers, a storage per tenant with a hard quota, EVPN with a VRF per
tenant, backups per tenant (PBS namespaces, *unsure*), tenants' own logins, Kubernetes
([anfs-7f58](anfs-7f58-kubernetes-on-rws-s-proxmox-cluster-wrap.md)), the kinds moved to
`blueprints/` ([anfs-mnbg](anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md)).

Was needed from the person: the numbered recommendations (answered below, 2026-12-17). "Yes to all" is a valid answer.

1. **The remote interface.** ctm uses only the Proxmox API with tokens: tofu for what is declared,
   a curl client for power actions. No ssh to nodes, no pvesh, no third-party CLI.
   Recommendation: yes. Watch cv4pve-cli as a hand tool for operators, and PDM as RWS's view
   across clusters.
2. **The provider.** bpg/proxmox, at cim's pin (one place, moved through a lab run).
   Recommendation: yes. Not Telmate.
3. **The tenancy primitives.** Per tenant: a pool, a user with a privilege-separated, expiring
   token, ACLs only on its own paths, a VNet in a cim-owned VXLAN zone, a VMID block and a /24.
   Or one shared ctm token with no per-tenant tokens (simpler, but a quota bug can cross tenants).
   Recommendation: per-tenant tokens.
4. **Quotas.** ctm enforces guests, vCPUs, memory, disk and networks at plan time over the declared
   resources, and verifies them against the live pool. Hard storage limits and a hookscript
   backstop come later, through cim. Recommendation: yes.
5. **Credentials and the contract.** cim's cluster layer makes `ctm@pve`, its narrow role and its
   token (anfs-k1ur item 6), and anfs-4wig is written from section 4.1 of the research.
   Recommendation: yes.
6. **State.** One state per tenant entry, local in the lab and `pg` in production, OpenTofu state
   encryption on, a per-tenant lock. Recommendation: yes.
7. **Declarations.** A tenants directory per site (git): `tenant.yml` is the operator's,
   `resources.yml` is written by ctm's commands. Or tenants inside cim's site directory.
   Recommendation: a separate directory, `CTM_TENANTS_DIR`.
8. **Secrets under rpc.** File an item (toolkit-api): `anfs rpc` runs a tool through `fnox exec`
   with the tool's declared wraps. Or each tool fetches its own secrets. Recommendation: rpc does
   it, once for every tool.
9. **The ui's identity.** v1 is the operator's ui (rpc as the host user, `--tenant`). Tenants'
   own logins wait for anfs-4ojg and anfs-n9lr, and for rpc passing the caller (`as`).
   Recommendation: yes. LGAT is operated by the person for now.
10. **Router legs.** cim's vyos kind reads the tenants' legs from `ctm tenant list --json` at plan
    time. Or the operator adds each leg to `network.yml` by hand. Recommendation: cim reads
    ctm's list.
11. **Where ctm runs.** On the site's host beside cim (Linux, `depends:
    [cloud-infrastructure-manager]`). Recommendation: yes.
12. **The slices.** File slices 1-6 as items in deploy, in this order, `after:` anfs-xd44's cim
    site for slices 3 onward. Recommendation: yes.

### Follow-ups proposed (not filed)

- task, toolkit-api: `anfs rpc` applies `meta.fnox.wrap` to the tool it runs (recommendation 8).
- idea, toolkit-api: `anfs rpc` carries the ui's authenticated caller (`as` → `ANFS_RPC_AS`).
- plans, deploy: slices 1-6 above (slice 1 is anfs-4wig itself).
- task, deploy: cim's cluster layer makes the `ctm@pve` account and the tenants' zone (in
  anfs-xd44's wake).

### Follow

For anfs-pu32: "follow Proxmox pool quotas: whether PVE gains per-pool CPU/memory limits (would
move ctm's checks into Proxmox); follow PDM: whether it gains guest creation or tenancy".
Proposed, not written there.

## The person's proposal (2026-12-17): pvesh over ssh, wrapped like podman

"Leverage ssh to run pvesh on the cluster and consider that a local tool that cim/ctm can wrap the
same way pcm wraps podman or pmm qemu." Answered in the conversation, to be confirmed:

- Yes to the shape: one adapter (`pve <get|create|set|delete> <path> [args]`, JSON out, pvesh's
  own vocabulary, so Proxmox's API docs are its docs) that cim and ctm call, as pcm calls podman;
  tofu stays for what is declared.
- Two transports under it: **ssh + pvesh** (pvesh runs as root and bypasses the API's
  permissions: right for cim, the operator, and for bootstrap, e.g. making ctm's own user and
  tokens), and **https + token** (the same paths against `/api2/json` with ctm's
  privilege-separated token: right for ctm, so a tenant's action is bounded by Proxmox's ACLs as
  well as ctm's quota, and audited per token).
- If ctm uses ssh too: a dedicated user whose authorized_keys has a forced command (a wrapper that
  allowlists pvesh paths, via sudo), never a plain root key.

## The person's answers (2026-12-17)

1. Agreed with the recommendation: the API with tokens (the pvesh-over-ssh shape stays a
   possibility for cim, not ctm).
2. The **latest** bpg/proxmox, not cim's current pin (move cim's pin with it, through a lab run).
3. Agreed: per-tenant tokens. 4. Agreed. 5. Agreed.
6. Agreed, but **not Postgres in production** (too big a dependency for this): tofu state in
   **buckets on the NAS** (S3 on TrueNAS; OpenTofu's s3 backend with its native lockfile, no
   DynamoDB). Which S3 server on TrueNAS is to be checked (its apps catalog: Garage, MinIO's
   community status, SeaweedFS).
7. **Tenants may span sites**: tenant declarations are never in a site's directory; ctm's own
   tenants directory, a tenant's placements naming sites.
8. The person asks for a more robust secrets solution (HashiCorp's: Vault); see the conversation's
   answer and a follow-up evaluation.
9. Keep it simple: the ctm ui plugin is a POC for now.
10. **cim must not depend on ctm** (ctm depends on cim: the layering). Router legs therefore come
    to cim through cim's own interface, which ctm calls: not cim reading ctm's list.
11. Agreed. 12. Agreed: file the slices.

Follow-up answers (2026-12-17):
- 8: an evaluation of OpenBao (and alternatives) as the machine-secrets store started.
- 10: **yes**: cim gets `cim network leg add|rm|list <router> <name> <subnet>` (its own interface,
  its own records); ctm calls it when a tenant's network is made or removed. cim never reads ctm.
- Buckets: the S3 service on the NAS is cim's (the operator's: cim provisions it, and the buckets
  for cim's and ctm's own tofu state). **Tenants make their own buckets, many, as on AWS**,
  through ctm: a `bucket` resource kind (create, list, delete, keys per bucket or per tenant,
  inside the tenant's quota), not one bucket per tenant.
- 6, revised by the person (2026-12-17): **Postgres in production** after all, since authentik
  (the identity provider, anfs-vg36) needs it anyway: the shared pcm `postgres` promoted to
  production, backed up to the NAS. Three databases, each with its own role (pcm's
  `x-pcm.depends_on: {postgres: {database: ...}}`): `authentik`, `cim` (cim's tofu state), `ctm`
  (ctm's tofu state, one schema per tenant; OpenTofu's `pg` backend, advisory locks, state
  encryption on). The NAS keeps tenants' buckets (anfs-sk5k) and the backups. OpenBao does
  **not** use Postgres (its own Raft store: secrets apart from what they unlock).

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws's store: rws-ohnw (ctm is RWS's, the person 2026-12-30, rws-ohnw Q1; note 6ff3b07a)
