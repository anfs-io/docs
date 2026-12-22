---
type: unit
id: deploy
objective: "What the toolkit builds can be put somewhere other than this machine — a target is a place, a deployment is what runs there, and a new target type is one file"
state: paused
v1_status: "deferred (the person, 2026-12-14); the tool's name (pdm a placeholder) to settle before plan 01"
---

The "deployment" end of "from dotfiles to deployment". pmm and pcm build artifacts and run them
on this host. Nothing puts them anywhere else: `pmm image export` writes a local file and that
is where the toolkit stops. This unit adds the tool between the artifacts and the places.

Working name: **`pdm`**. Decide the name before plan 01 starts; nothing else depends on it.

Depends on: `machine-images` unit complete (`pmm image list --json`, `pmm image export`).

## The model

(2026-12-17, [anfs-vkaq](../items/anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md); renamed 2026-12-22, anfs-l2q6l: things made outside this host by OpenTofu or Pulumi are the
`blueprints/` kind; `targets/` and `deployments/` below are to be reconciled with it, in
anfs-mnbg, the slice for the kind and its tool.)

| Noun | Is | Lives |
| --- | --- | --- |
| Target | A place, its type and how to authenticate. Data only | `targets/<name>/target.yml` in a source |
| Provider | What knows how to talk to one type of target | an executable a package ships, `~/.local/lib/pdm.d/<package>/<kind>` (stack AGENTS.md: a tool's extensions, as vsm's backends) |
| Publication | An image's build, present on a target under a remote id | pdm's state |
| Deployment | What runs on a target: OpenTofu code plus what it needs from the toolkit | `deployments/<name>/` in a source |

```
targets/pve-lab/
  target.yml        kind: proxmox, endpoint, node, storage, bridge
  .env.schema       PVE_API_TOKEN
deployments/web/
  deployment.yml    target: pve-lab, images: {base: debian-13}, depends: [lab-network]
  main.tf           ordinary OpenTofu; takes var.target and var.images
  .env.schema
```

## Decisions

- **A tool of its own, not a pmm command.** Building is local and cached by content; deploying
  needs credentials, remote state and a different failure model. A cloud's image store (an AMI, a
  Proxmox template) is a target, so publishing there cannot belong to pmm or to pcm. **A registry
  is not a target** (changed 2026-12-14, ../items/anfs-zbtf-push.md): pushing to and pulling from an OCI
  registry is pmm's and pcm's (`pmm image push|pull`, `pcm push|pull`), as docker pushes, and a
  provider's `publish` takes a registry ref or an export as its input.
- **Targets and deployments are two kinds.** A place and what you put there change at different
  rates and have different owners: pcs will write targets for the hosts it stands up; a person
  writes the deployment. A Cloudflare target with DNS deployments and no image at all is the
  case that shows they are not the same thing.
- **OpenTofu for deployments, wrapped as pcm wraps compose.** The `.tf` files are valid OpenTofu
  that expect variables pdm supplies, which makes them part of the ecosystem the way a
  `compose.yml` with `x-pcm` is. pdm does not reimplement what tofu does.
- **Publishing an image is not tofu's.** Uploading and converting a multi-gigabyte disk is
  imperative and slow; it is the provider's `publish` verb, and tofu only ever sees the id.
- **Providers are executables on a verb contract**, as pcm's edges are. A new target type is a
  file a package stows (`~/.local/lib/pdm.d/<package>/<kind>`, one directory link, the layout
  vsm's backends use). This is the extension seam for AWS, GCP and the rest; only `proxmox`
  ships in this unit. A provider's package is also the home of that cloud's CLI and SDK, and
  declares the secrets its provider reads (`meta.fnox.wrap`), as every package does.
- **pdm reads artifacts through the owning tool's `--json`**, never its files:
  `pmm image list --json`, later `pcm image list --json`.
- **Local stays pmm's and pcm's.** They are conceptually the local target, but overlays,
  snapshots and 9p shares have no remote equivalent. pdm does not wrap them.

## Open Questions

- **Architecture.** Proxmox is amd64. An amd64 image built on Apple silicon is TCG emulation,
  which is slow enough to matter. Either images for PVE are built on a Linux amd64 host (the
  backplane), or pdm can ask a remote pmm to build. Settle in plan 02; it also decides how the
  `metal` unit builds.
- **Where tofu state lives by default.** Plan 03 proposes `$PDM_STATE_HOME/tofu/<deployment>/`
  with a backend block in the deployment winning. Local state on one laptop is a weak default
  for anything shared.
- **Does pcs deploy through pdm?** Configuring a PVE host is also "put something on a place".
  Left to the `metal` unit.
- **pcm's `cloudflare-tunnel` edge** reaches Cloudflare outside tofu. Keep in view; no change now.

## Out of Scope

- Providers other than `proxmox`.
- Container images and registries (after pcm's image spec lands).
- Running tofu for anything not declared as a deployment; a general IaC front end.
- Network installs and hardware (`metal` unit).

## Plans

1. `01-targets` — the `targets/` kind, the tool's skeleton, the provider contract
2. `02-proxmox-publish` — the `proxmox` provider; `pdm publish debian-13 --to pve-lab`
3. `03-deployments` — the `deployments/` kind; `plan`, `up`, `down` over OpenTofu

## Completion Criteria

- `pdm publish debian-13 --to pve-lab` leaves a template on a real PVE host; running it again
  with an unchanged build does nothing; after a rebuild it publishes the new build.
- `pdm up web` creates a VM from that template on that host through OpenTofu; `pdm down web`
  removes it; `pdm list --json` reports each deployment's state.
- A fixture provider stowed by a test package is found, validated and called, with pdm unchanged.
- `anfs install <source>` installs a source's targets and deployments in dependency order
  (`PDM_INSTALL=validate` for the round trips), and `anfs implode` leaves nothing of pdm's.
- CLAUDE.md documents both kinds, the contract and the `--json` keys.

## Input from consumers

- r-20261022-7 (BACKLOG.md, from cnfs, 2026-10-22, at the person's request): production
  provisioning with the same interface as `pcm provision` (same args, same KEY=VALUE per
  service); one app definition (Dockerfile plus a small declaration) across footprints;
  pcm-style scriptable commands; secrets from the space via fnox (see r-20261022-4 in
  `units/setup.md`); wildcard DNS/TLS for tenant subdomains; per-tenant migration and backup as
  part of a release.

## Items

<!-- dsm:items: generated by dsm units sync; edits here are lost -->
- [anfs-nrjj](../items/anfs-nrjj-targets.md) plan, ready: Targets, the tool, the provider contract
- [anfs-cajq](../items/anfs-cajq-proxmox-publish.md) plan, ready: The proxmox provider
- [anfs-2hxg](../items/anfs-2hxg-deployments.md) plan, ready: Deployments over OpenTofu
- [anfs-80xr](../items/anfs-80xr-ctm-slice-5-verify-and-drift-live-pool.md) plan, ready: ctm slice 5: verify and drift (live pool use against quota and declarations)
- [anfs-ak26](../items/anfs-ak26-cim-kinds-router-vyos-s-schema-templates.md) task, ready: cim kinds/router: vyos's schema, templates, firewall, tests; a lab run on rws-lab
- [anfs-g0fl](../items/anfs-g0fl-identity-provider-evaluation-and-the.md) plan, ready: Identity provider evaluation and the console's auth (OIDC login, sessions, tenants, audit)
- [anfs-gw0g](../items/anfs-gw0g-cim-telemetry-kind-fixes-node-exporter.md) plan, ready: cim telemetry: kind fixes, node_exporter and journal-upload, PVE webhook, TrueNAS
- [anfs-hky9](../items/anfs-hky9-ctm-console-skeleton-from-the-base-pcm.md) plan, ready: ctm console skeleton: FROM the base, pcm resource, theme, read-only pages on a fake ctm
- [anfs-il4q](../items/anfs-il4q-ctm-rpc-the-tenant-socket-verb-list.md) plan, ready: ctm rpc: the tenant socket, verb list, tenant/actor checks, audit events
- [anfs-k85i](../items/anfs-k85i-pcm-postgres-in-production-backups-to.md) plan, ready: pcm postgres in production: backups to the NAS (schedule, restore drill, what cim declares)
- [anfs-maim](../items/anfs-maim-ctm-slice-2-the-skeleton-anfs-tool-new.md) plan, ready: ctm slice 2: the skeleton (anfs tool new ctm), tenants directory, site resolution
- [anfs-p6yf](../items/anfs-p6yf-router-a-debian-13-router-kind-in-cim.md) plan, ready: Router: a Debian 13 router kind in cim instead of VyOS (alternatives evaluated)
- [anfs-ru5z](../items/anfs-ru5z-ctm-console-writes-plan-confirm-apply.md) plan, ready: ctm console writes: plan, confirm, apply, quota shown; two tenants and isolation drills
- [anfs-sizg](../items/anfs-sizg-telemetry-on-the-lab-pve1-3-and-node2.md) task, ready: telemetry on the lab: pve1-3 and node2 into node2's telemetry, proven
- [anfs-ty6n](../items/anfs-ty6n-ctm-slice-4-vms-behind-the-quota-vm-new.md) plan, ready: ctm slice 4: VMs behind the quota (vm new/list/show/rm, plan/apply, power)
- [anfs-vkl9](../items/anfs-vkl9-cim-network-leg-add-rm-list-router-legs.md) task, ready: cim network leg add|rm|list: router legs as cim's own interface (ctm calls it)
- [anfs-xd44](../items/anfs-xd44-cim-on-node2-s-lab-the-lab-as-a-cim-site.md) plan, ready: cim on node2's lab: the lab as a cim site, the cluster layer adopting rws-lab
- [anfs-xwuo](../items/anfs-xwuo-ctm-slice-3-a-tenant-on-the-cluster-pool.md) plan, ready: ctm slice 3: a tenant on the cluster (pool, user, token, ACLs, VNet, VMID block)
- [anfs-fmeta](../items/anfs-fmeta-cim-pcm-service-kinds-a-new-definition.md) bug, ready: cim pcm service kinds: a new resource version (compose, files) plans no change, never recreated
- [anfs-g30mt](../items/anfs-g30mt-cim-network-apply-say-the-telemetry.md) task, ready: cim network apply: say the telemetry needs re-applying when the LAN's node_exporter agents change
- [anfs-gibtt](../items/anfs-gibtt-cim-resolvers-pve1-and-pve3-s-dns.md) bug, ready: cim resolvers: pve1 and pve3's DNS drifted after a restart; node_exporter not running
- [anfs-vuxkp](../items/anfs-vuxkp-cim-a-cim-upgrade-alone-marks-every-host.md) bug, ready: cim: a cim upgrade alone marks every host changed, blocking the cluster layer
- [anfs-xxi1y](../items/anfs-xxi1y-cim-host-apply-counts-a-restart-handler.md) bug, ready: cim host apply counts a restart handler and a retrying journal-upload as changes
- [anfs-3pzz2](../items/anfs-3pzz2-cim-openbao-verify-an-automounted-nfs.md) bug, ready: cim openbao verify: an automounted NFS path reads as autofs (findmnt's first line)
- [anfs-nwwkm](../items/anfs-nwwkm-cim-after-a-reboot-the-site-agent-s.md) bug, ready: cim after a reboot: the site agent's socket is gone and ssh falls back to site.pub, then hangs
- [anfs-3q9b4](../items/anfs-3q9b4-other-hosts-a-clean-install-on-the-new.md) plan, ready: Other hosts: a clean install on the new layout, then anfs organization migrate goes
- [anfs-1wpy](../items/anfs-1wpy-ctm-console-later-ctm-verifies-the.md) idea, draft: ctm console later: ctm verifies the forwarded token, other sites over ssh, own VM
- [anfs-4wig](../items/anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md) plan, draft: ctm's contract with cim: what a tenant operator gets from a site's cloud
- [anfs-5l2i](../items/anfs-5l2i-tenant-telemetry-a-ctm-resource-kind-on.md) idea, draft: tenant telemetry: a ctm resource kind on its own instance
- [anfs-6t7b](../items/anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md) idea, draft: A ctm plugin for the anfs ui: a tenant operator's pages
- [anfs-7f58](../items/anfs-7f58-kubernetes-on-rws-s-proxmox-cluster-wrap.md) idea, draft: Kubernetes on RWS's Proxmox cluster: wrap it (as anfs does) or use Helm and kubectl as they are
- [anfs-8om8](../items/anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md) plan, draft: ctm, the anfs tenant manager: tenants on a Proxmox cluster via OpenTofu (proposal)
- [anfs-9zcl5](../items/anfs-9zcl5-pcm-telemetry-on-a-site-host-that-is-not.md) task, draft: pcm-telemetry on a site host that is not the backplane: nothing installs pcm for its account
- [anfs-bb2n](../items/anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md) idea, draft: A cim plugin for the anfs ui, the first operator ui: a site's cloud, metal to services
- [anfs-e4a89](../items/anfs-e4a89-cim-a-nas-adopted-as-a-service-truenas.md) task, draft: cim: a NAS adopted as a service (truenas) is an unknown device in cim device list
- [anfs-en8v](../items/anfs-en8v-cim-the-nas-s-s3-service-and-the.md) plan, draft: cim: the NAS's S3 service and the operator's buckets (cim's and ctm's tofu state)
- [anfs-gmomz](../items/anfs-gmomz-cim-s-linux-bench-has-no-pip-or.md) task, draft: cim's Linux bench has no pip or ensurepip: the tests that need Ansible always skip there
- [anfs-llj7](../items/anfs-llj7-cim-router-kind-wireguard-and-dnsmasq.md) task, draft: cim router kind: WireGuard and dnsmasq inputs
- [anfs-mnbg](../items/anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md) plan, draft: Catalog vocabulary (e): the blueprints/ kind and its tool (design only)
- [anfs-mwl6](../items/anfs-mwl6-evpn-zones-with-the-router-as-the-nodes.md) idea, draft: EVPN zones with the router as the nodes' BGP peer (ctm's later EVPN)
- [anfs-omde1](../items/anfs-omde1-cim-anfs-tool-check-fails-on-site-new.md) bug, draft: cim: anfs tool check fails on site new and device define --help (too long, too wide)
- [anfs-sk5k](../items/anfs-sk5k-ctm-tenant-buckets-s3-on-the-nas-many.md) plan, draft: ctm: tenant buckets (S3 on the NAS: many per tenant, keys, within quota)
- [anfs-trf70](../items/anfs-trf70-cim-the-vyos-kind-s-disks-default-to.md) bug, draft: cim: the vyos kind's disks default to local-lvm; a ZFS node has local-zfs, and replication needs ZFS
- [anfs-ux9b](../items/anfs-ux9b-cim-remove-kinds-vyos-after-the-router.md) idea, draft: cim: remove kinds/vyos after the router kind's lab run
- [anfs-vmjje](../items/anfs-vmjje-cim-a-guest-a-network-or-service-apply.md) idea, draft: cim: a guest a network or service apply makes is replicated only at the next cim cluster apply
- [anfs-3fgrt](../items/anfs-3fgrt-cim-writes-a-site-s-readme-md-what-is.md) idea, draft: cim writes a site's README.md: what is deployed, in prose and Mermaid, from the site's assets
- [anfs-c7p4c](../items/anfs-c7p4c-cim-writes-ip-unprivileged-port-start-in.md) bug, draft: cim writes ip_unprivileged_port_start in two sysctl files: one owner
- [anfs-gdchr](../items/anfs-gdchr-cim-no-layer-gives-storage-local-the.md) task, draft: cim: no layer gives storage local the snippets and import content the kinds need
- [anfs-hor0l](../items/anfs-hor0l-authentik-as-a-cim-service-pcm-authentik.md) task, draft: authentik as a cim service (pcm-authentik), so cim manages it and the site's DNS names it
- [anfs-m8dwu](../items/anfs-m8dwu-a-site-host-s-reboot-brings-the-lab-back.md) task, draft: A site host's reboot brings the lab back: pmm machines, pcm stacks and OpenBao start in order
- [anfs-nnl3u](../items/anfs-nnl3u-cim-cluster-verify-fails-on-one-past.md) bug, draft: cim cluster verify fails on one past replication failure, not only a current one
- [anfs-zzez3](../items/anfs-zzez3-reminder-the-home-folder-cleanup-and.md) task, draft: Reminder: the home folder cleanup and ~/apex (from the untracked-projects audit, 2026-12-22)
- [anfs-ro9hp](../items/anfs-ro9hp-the-debian-router-as-a-network-entry.md) task, done: The Debian router as a network entry gets no node_exporter or journal-upload from cim
- [anfs-2bqah](../items/anfs-2bqah-cim-s-local-storage-plan-line-is-in-hash.md) bug, done: cim's local-storage plan line is in hash-seed order (Ansible's difference): its test flakes
- [anfs-3n6zd](../items/anfs-3n6zd-snapshots-to-the-nas-from-the-site-host.md) task, done: Snapshots to the NAS from the site host: a truenas share for it, the hosts layer's NFS mount
- [anfs-ng4d3](../items/anfs-ng4d3-pcm-dnsmasq-the-site-s-dns-from-stack-s.md) plan, done: pcm-dnsmasq: the site's DNS from stack's dnsmasq container, names from the inventory
- [anfs-sqx7g](../items/anfs-sqx7g-cim-pcm-telemetry-s-verify-does-not.md) idea, done: cim: pcm-telemetry's verify does not expect node_* from a router's members (lan_agents)
- [anfs-4uh9n](../items/anfs-4uh9n-cim-anfs-tool-check-fails-on-main.md) bug, done: cim: anfs tool check fails on main (undocumented settings, help too long and wide)
- [anfs-jc8v3](../items/anfs-jc8v3-cim-node2-s-grafana-on-the-socket-behind.md) task, done: cim: node2's Grafana on the socket behind serve (anfs-cbis5 slice c)
- [anfs-i2m5](../items/anfs-i2m5-ctm-slice-6-the-ui-plugin-a-poc-meta-rpc.md) plan, dropped: ctm slice 6: the ui plugin, a POC (meta.rpc, operator's ui, --tenant)
- [anfs-vg36](../items/anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.md) plan, dropped: ctm's tenant console: its own app, not an anfs ui plugin; a shared Roda base (proposal)
<!-- /dsm:items -->
