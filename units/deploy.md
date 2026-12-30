---
type: unit
id: deploy
objective: "What the toolkit provisions outside this machine, from blueprints: a target is a place, a deployment a blueprint applied to it, pim the tool"
state: active
---

The "deployment" end of "from dotfiles to deployment": infrastructure made outside this host by
OpenTofu (a DNS zone, a static site, later Proxmox VMs and cloud accounts). Ansible configures
hosts; OpenTofu provisions infrastructure. The tool is `pim`, the Personal Infrastructure
Manager (decided 2026-12-22, anfs-mnbg): it manages the infrastructure it provisions, as pcm
manages containers; the blueprint is its data. Beside cim (which builds a site's cluster: metal,
network, services), cim builds it and pim provisions into it, and into clouds. Two tools.

The design, with each decision and its date, is
[anfs-mnbg](../items/anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md); this page is what
was decided, as it stands.

## The model

| Noun | Is | Lives |
| --- | --- | --- |
| Blueprint | A kind of infrastructure worth naming: its contract and one implementation per provider | `blueprints/<name>/` in a source (a catalog kind, `<org>/<name>`) |
| Implementation | Ordinary OpenTofu for one provider (or a pair: `implementation:` names it) | `blueprints/<name>/<provider>/*.tf` |
| Target | A place (a Cloudflare account, a DigitalOcean team, the Proxmox cluster) and how to reach it: provider, account, credential references | `targets/<name>/` in an organisation's sources (a catalog kind) |
| Deployment | A blueprint applied to a target with values, owned by a space | `deployments/<name>.yml` in a repository of the space (wsm), addressed `<org>/<space path>/<name>` |

```
blueprints/
  static-site/
    blueprint.yml        # the contract: description, categories, inputs, outputs
    cloudflare/main.tf   # an implementation: ordinary OpenTofu
    digitalocean/main.tf
  dns-zone/
    blueprint.yml
    cloudflare/main.tf
  categories.yml         # the source's declared categories
```

- The contract is `blueprint.yml`, beside its implementations: inputs in three tiers
  (required: every implementation accepts it, every deployment gives it; optional: every
  implementation accepts it with a default; an implementation's extras, which tie a deployment to
  that provider), outputs the contract guarantees (an implementation may give more). An input may
  be `sensitive: true`: the deployment gives a vault reference, passed as `TF_VAR_<name>` to the
  one tofu process, never in a file.
- Read from the HCL, never written twice: the providers (`required_providers`), the inputs
  (`variable` blocks) and the outputs (`output` blocks). `pim validate blueprint` (run by the
  `pim-blueprints` skill, and at install) tests each implementation folder against the
  `blueprint.yml` beside it, and the categories against the source's list (did you mean).
- The target picks the implementation: a deployment names the blueprint (`anfs/static-site`)
  and a target; the target's provider is the folder. Moving a site between providers changes the
  target line only.
- Two providers in one site (DigitalOcean hosting, Cloudflare DNS) are two deployments wired
  by outputs (a `dns-record` deployment takes the site's `origin`); static-site guarantees
  `origin` beside `url`. One deployment with two targets is the escape hatch, not the pattern.
- Inputs are the tfvars: none written by hand. pim writes `terraform.tfvars.json` in the
  deployment's run folder (references such as `site.origin` and relative paths resolved), and a
  generated root module passes them to the blueprint's module, read in place by its local path;
  the provider is configured there, from the target, never in a blueprint.
- Dependencies as Terraform's: a deployment's outputs are another's inputs; each deployment
  has its own state; pim orders them and wires the outputs (Terragrunt's part, from our YAML;
  Terragrunt is not used. Checkpoint: if this re-implements too much of it, reconsider). No
  planning placeholders: a deployment whose dependency has no outputs yet waits (scope, 2026-12-22,
  anfs-rdnl3); no `pim deploy`, `build:` or shippers for now.
- Credentials are the target's: `credentials: {NAME: <vault reference>}` in the target
  (references are safe in git); pim has fnox resolve exactly that target's references into the
  one tofu process's environment. Nothing machine-wide, never another organisation's run.
- Plan, then apply that plan: `pim deployment apply -n` saves a plan, `pim deployment apply`
  applies it as saved, refused when the blueprint's commit moved since. State and run logs per deployment, a run lock.
- The folder rule: what belongs to an organisation is `<tool>/<org>/<name>`: pim's state is
  `~/.local/state/anfs/tools/pim/<org>/<space path>/<name>/`.
- Blueprints are our own thin compositions of the official providers; a published module only
  inside one, where it carries real weight. Small blueprints that depend on each other.
- Cloudflare static sites on Workers with static assets, not Pages.
- Apply by hand first; the end state is agents running it under the policy (anfs-m1y4f),
  production changes as approvals. Where state is kept is a policy key, deferred.

Dropped from the older `pdm` model: provider executables (`pdm.d/<package>/<kind>`), image
publication (pim builds and publishes nothing), `deployments/` as a source's catalog kind, a
deployment's own `main.tf`, and `.env.schema` for targets and blueprints.

## Commands (the first build)

| Command | Does |
| --- | --- |
| `pim list\|show\|validate` | the blueprints (pim's first kind: `pim blueprint list` is the same) in the catalog, each row its implementations; one's contract; the contract checked against each implementation |
| `pim target list\|show` | the targets: provider, account, the credential names (never a value) |
| `pim deployment list\|show` | the deployments in the spaces' repositories |
| `pim deployment apply -n [<deployment>...]` | the plan, in dependency order: the root module and tfvars generated, `tofu init`, `validate`, and `plan -out` when the target's credentials resolve; one whose reference has no outputs yet waits (refused) |
| `pim deployment apply [<deployment>...]` | the saved plan, as saved |

**Decided:** (the person, 2026-12-29) cim (anfs/cloud-infrastructure-manager, in anfs/extensions) is owned by rws/technical: its agents make every change to cim and merge cim-only changes after its Linux bench passes; anfs/technical's agents step off it; changes outside the package (kernel, the shared containers, images and stacks) come to anfs/technical. It stays in anfs/extensions; whether it comes back at fleet is decided then. No backward compatibility in cim's commands (nothing is in production).

## Open Questions

- The first build's questions (targets' shape, DigitalOcean from git, account ids as a
  target's inputs, the reference syntax, the resolver's protocol): open in anfs-w6lbp.
- fnox and vsm's part: resolving one target's references for one process (the seam in pim is
  ready; the resolver is theirs).
- State: local per deployment in the first build; remote state and its encryption (anfs-2ee4)
  a policy key when taken up.
- The older plans (anfs-nrjj, anfs-cajq, anfs-2hxg: the pdm model): dropped or reshaped for
  VMs on Proxmox; the person's call.

## Out of Scope

- Building or publishing images (pmm's), configuring hosts (Ansible, roles/), the cluster (cim).
- Pulumi.

## Input from consumers

- r-20261022-7 (BACKLOG.md, from cnfs, 2026-10-22, at the person's request): production
  provisioning with the same interface as `pcm provision` (same args, same KEY=VALUE per
  service); one app definition (Dockerfile plus a small declaration) across footprints;
  pcm-style scriptable commands; secrets from the space via fnox (see r-20261022-4 in
  `units/setup.md`); wildcard DNS/TLS for tenant subdomains; per-tenant migration and backup as
  part of a release.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-g0fl](../items/anfs-g0fl-identity-provider-evaluation-and-the.md) plan, ready: Identity provider evaluation and the console's auth (OIDC login, sessions, tenants, audit)
- [anfs-3q9b4](../items/anfs-3q9b4-other-hosts-a-clean-install-on-the-new.md) plan, ready: Other hosts: a clean install on the new layout, then anfs organization migrate goes
- [anfs-w6lbp](../items/anfs-w6lbp-pim-s-first-build-the-tool-the.md) plan, ready: pim's first build: the tool, the blueprints and targets kinds, dns-zone, dns-record, static-site
- [anfs-ilpsg](../items/anfs-ilpsg-pim-targets-in-an-operations-repository.md) plan, ready: pim: targets in an operations repository, and static rows for targets and deployments
- [anfs-zbxir](../items/anfs-zbxir-dns-zone-zone-settings-https-hsts-tls.md) plan, ready: dns-zone: zone settings (HTTPS, HSTS, TLS) and DNSSEC with its DS record
- [anfs-8ryaj](../items/anfs-8ryaj-a-redirect-blueprint-www-anfs-io-to-the.md) plan, ready: A redirect blueprint: www.anfs.io to the apex
- [anfs-sui8l](../items/anfs-sui8l-the-website-s-content-shipped-on-merge.md) plan, ready: The website's content shipped on merge, and static-site's assets from another space
- [anfs-7f58](../items/anfs-7f58-kubernetes-on-rws-s-proxmox-cluster-wrap.md) idea, draft: Kubernetes on RWS's Proxmox cluster: wrap it (as anfs does) or use Helm and kubectl as they are
- [anfs-mnbg](../items/anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md) plan, draft: Catalog vocabulary (e): the blueprints/ kind and its tool (design only)
- [anfs-zzez3](../items/anfs-zzez3-reminder-the-home-folder-cleanup-and.md) task, draft: Reminder: the home folder cleanup and ~/apex (from the untracked-projects audit, 2026-12-22)
- [anfs-rdnl3](../items/anfs-rdnl3-milestone-a-newcomer-deploys-a-website.md) plan, draft: Epic: a newcomer deploys a website from the ui (docs, org pages, pim, one Deploy button)
- [anfs-10ax8](../items/anfs-10ax8-pim-pinned-blueprints-and-providers-the.md) plan, draft: pim: pinned blueprints and providers; the orchestrator and its Terragrunt tripwire
- [anfs-2a522](../items/anfs-2a522-pim-each-organisation-s-tofu-runs.md) plan, draft: pim: each organisation's tofu runs isolated (a container or user per organisation)
- [anfs-3eotf](../items/anfs-3eotf-pim-drift-checks-destroy-orphaned-state.md) plan, draft: pim: drift checks, destroy, orphaned state, import
- [anfs-bgaos](../items/anfs-bgaos-pim-the-first-build-s-open-questions.md) plan, draft: pim: the first build's open questions (targets' shape, references, account ids, exits, resolver)
- [anfs-cbi9n](../items/anfs-cbi9n-pim-release-as-the-repo-s-task-content.md) plan, draft: pim: release as the repo's task, content by CI, assets out of the static-site contract
- [anfs-e2d76](../items/anfs-e2d76-pim-ci-calls-pim-for-infrastructure.md) plan, draft: pim: CI calls pim for infrastructure, later, on a runner of ours in an isolated VM
- [anfs-f1fr3](../items/anfs-f1fr3-pim-encrypted-remote-state-a-key-per.md) plan, draft: pim: encrypted remote state, a key per organisation (before the first real saved plan)
- [anfs-hhfll](../items/anfs-hhfll-pim-approvals-bound-to-the-plan-s-hash.md) plan, draft: pim: approvals bound to the plan's hash, with expiry; destroy and replace always the person's
- [anfs-sq1fu](../items/anfs-sq1fu-pim-contract-tests-for-blueprints-tofu.md) plan, draft: pim: contract tests for blueprints (tofu test, mock providers, a suite per contract)
- [anfs-edgwk](../items/anfs-edgwk-retire-the-relocation-rename-sh-source.md) idea, draft: Retire the relocation: rename.sh, source update's flat move, the keepers' __relocate
- [anfs-jqplb](../items/anfs-jqplb-pim-pim-bats-12-s-summary-line-fails.md) bug, draft: pim: pim.bats 12's summary line fails; validate by address fails from inside the clone
- [anfs-p6yf](../items/anfs-p6yf-router-a-debian-13-router-kind-in-cim.md) plan, done: Router: a Debian 13 router kind in cim instead of VyOS (alternatives evaluated)
- [anfs-ro9hp](../items/anfs-ro9hp-the-debian-router-as-a-network-entry.md) task, done: The Debian router as a network entry gets no node_exporter or journal-upload from cim
- [anfs-sqx7g](../items/anfs-sqx7g-cim-pcm-telemetry-s-verify-does-not.md) idea, done: cim: pcm-telemetry's verify does not expect node_* from a router's members (lan_agents)
- [anfs-3n6zd](../items/anfs-3n6zd-snapshots-to-the-nas-from-the-site-host.md) task, done: Snapshots to the NAS from the site host: a truenas share for it, the hosts layer's NFS mount
- [anfs-2bqah](../items/anfs-2bqah-cim-s-local-storage-plan-line-is-in-hash.md) bug, done: cim's local-storage plan line is in hash-seed order (Ansible's difference): its test flakes
- [anfs-ng4d3](../items/anfs-ng4d3-pcm-dnsmasq-the-site-s-dns-from-stack-s.md) plan, done: pcm-dnsmasq: the site's DNS from stack's dnsmasq container, names from the inventory
- [anfs-nwwkm](../items/anfs-nwwkm-cim-after-a-reboot-the-site-agent-s.md) bug, done: cim after a reboot: the site agent's socket is gone and ssh falls back to site.pub, then hangs
- [anfs-3pzz2](../items/anfs-3pzz2-cim-openbao-verify-an-automounted-nfs.md) bug, done: cim openbao verify: an automounted NFS path reads as autofs (findmnt's first line)
- [anfs-jc8v3](../items/anfs-jc8v3-cim-node2-s-grafana-on-the-socket-behind.md) task, done: cim: node2's Grafana on the socket behind serve (anfs-cbis5 slice c)
- [anfs-4uh9n](../items/anfs-4uh9n-cim-anfs-tool-check-fails-on-main.md) bug, done: cim: anfs tool check fails on main (undocumented settings, help too long and wide)
- [anfs-hjbae](../items/anfs-hjbae-cim-list-show-and-status-rewrite-run.md) bug, done: cim list, show and status rewrite run directories without the site lock, racing apply
- [anfs-s8v6a](../items/anfs-s8v6a-cim-plan-writes-records-applies.md) bug, done: cim plan writes: records applies, discovers, and keeps its logs and run directories in the state
- [anfs-boxs0](../items/anfs-boxs0-pim-the-anfs-tailnet-blueprint-tailscale.md) task, done: pim: the anfs/tailnet blueprint (Tailscale's policy, DNS, device tags)
- [anfs-cifms](../items/anfs-cifms-pim-import-what-exists-the-anfs-io-zone.md) plan, done: pim: import what exists (the anfs.io zone and its records), never create it
- [anfs-vnej2](../items/anfs-vnej2-pim-a-deployment-s-state-in-r2-anfs-tofu.md) plan, done: pim: a deployment's state in R2 (anfs-tofu-state), the backend set on the target
- [anfs-w1k16](../items/anfs-w1k16-pim-a-resolver-for-anfs-s-1password.md) task, done: pim: a resolver for anfs's 1Password references, so a plan gets past validated
- [anfs-2hxg](../items/anfs-2hxg-deployments.md) plan, dropped: Deployments over OpenTofu
- [anfs-cajq](../items/anfs-cajq-proxmox-publish.md) plan, dropped: The proxmox provider
- [anfs-nrjj](../items/anfs-nrjj-targets.md) plan, dropped: Targets, the tool, the provider contract
- [anfs-4wig](../items/anfs-4wig-ctm-s-contract-with-cim-what-a-tenant.md) plan, dropped: ctm's contract with cim: what a tenant operator gets from a site's cloud
- [anfs-6t7b](../items/anfs-6t7b-a-ctm-plugin-for-the-anfs-ui-a-tenant.md) idea, dropped: A ctm plugin for the anfs ui: a tenant operator's pages
- [anfs-bb2n](../items/anfs-bb2n-a-cim-plugin-for-the-anfs-ui-the-first.md) idea, dropped: A cim plugin for the anfs ui, the first operator ui: a site's cloud, metal to services
- [anfs-xd44](../items/anfs-xd44-cim-on-node2-s-lab-the-lab-as-a-cim-site.md) plan, dropped: cim on node2's lab: the lab as a cim site, the cluster layer adopting rws-lab
- [anfs-8om8](../items/anfs-8om8-ctm-the-anfs-tenant-manager-tenants-on-a.md) plan, dropped: ctm, the anfs tenant manager: tenants on a Proxmox cluster via OpenTofu (proposal)
- [anfs-80xr](../items/anfs-80xr-ctm-slice-5-verify-and-drift-live-pool.md) plan, dropped: ctm slice 5: verify and drift (live pool use against quota and declarations)
- [anfs-en8v](../items/anfs-en8v-cim-the-nas-s-s3-service-and-the.md) plan, dropped: cim: the NAS's S3 service and the operator's buckets (cim's and ctm's tofu state)
- [anfs-i2m5](../items/anfs-i2m5-ctm-slice-6-the-ui-plugin-a-poc-meta-rpc.md) plan, dropped: ctm slice 6: the ui plugin, a POC (meta.rpc, operator's ui, --tenant)
- [anfs-maim](../items/anfs-maim-ctm-slice-2-the-skeleton-anfs-tool-new.md) plan, dropped: ctm slice 2: the skeleton (anfs tool new ctm), tenants directory, site resolution
- [anfs-sk5k](../items/anfs-sk5k-ctm-tenant-buckets-s3-on-the-nas-many.md) plan, dropped: ctm: tenant buckets (S3 on the NAS: many per tenant, keys, within quota)
- [anfs-ty6n](../items/anfs-ty6n-ctm-slice-4-vms-behind-the-quota-vm-new.md) plan, dropped: ctm slice 4: VMs behind the quota (vm new/list/show/rm, plan/apply, power)
- [anfs-vkl9](../items/anfs-vkl9-cim-network-leg-add-rm-list-router-legs.md) task, dropped: cim network leg add|rm|list: router legs as cim's own interface (ctm calls it)
- [anfs-xwuo](../items/anfs-xwuo-ctm-slice-3-a-tenant-on-the-cluster-pool.md) plan, dropped: ctm slice 3: a tenant on the cluster (pool, user, token, ACLs, VNet, VMID block)
- [anfs-ak26](../items/anfs-ak26-cim-kinds-router-vyos-s-schema-templates.md) task, dropped: cim kinds/router: vyos's schema, templates, firewall, tests; a lab run on rws-lab
- [anfs-llj7](../items/anfs-llj7-cim-router-kind-wireguard-and-dnsmasq.md) task, dropped: cim router kind: WireGuard and dnsmasq inputs
- [anfs-mwl6](../items/anfs-mwl6-evpn-zones-with-the-router-as-the-nodes.md) idea, dropped: EVPN zones with the router as the nodes' BGP peer (ctm's later EVPN)
- [anfs-ux9b](../items/anfs-ux9b-cim-remove-kinds-vyos-after-the-router.md) idea, dropped: cim: remove kinds/vyos after the router kind's lab run
- [anfs-vg36](../items/anfs-vg36-ctm-s-tenant-console-its-own-app-not-an.md) plan, dropped: ctm's tenant console: its own app, not an anfs ui plugin; a shared Roda base (proposal)
- [anfs-k85i](../items/anfs-k85i-pcm-postgres-in-production-backups-to.md) plan, dropped: pcm postgres in production: backups to the NAS (schedule, restore drill, what cim declares)
- [anfs-1wpy](../items/anfs-1wpy-ctm-console-later-ctm-verifies-the.md) idea, dropped: ctm console later: ctm verifies the forwarded token, other sites over ssh, own VM
- [anfs-hky9](../items/anfs-hky9-ctm-console-skeleton-from-the-base-pcm.md) plan, dropped: ctm console skeleton: FROM the base, pcm resource, theme, read-only pages on a fake ctm
- [anfs-il4q](../items/anfs-il4q-ctm-rpc-the-tenant-socket-verb-list.md) plan, dropped: ctm rpc: the tenant socket, verb list, tenant/actor checks, audit events
- [anfs-ru5z](../items/anfs-ru5z-ctm-console-writes-plan-confirm-apply.md) plan, dropped: ctm console writes: plan, confirm, apply, quota shown; two tenants and isolation drills
- [anfs-5l2i](../items/anfs-5l2i-tenant-telemetry-a-ctm-resource-kind-on.md) idea, dropped: tenant telemetry: a ctm resource kind on its own instance
- [anfs-gw0g](../items/anfs-gw0g-cim-telemetry-kind-fixes-node-exporter.md) plan, dropped: cim telemetry: kind fixes, node_exporter and journal-upload, PVE webhook, TrueNAS
- [anfs-sizg](../items/anfs-sizg-telemetry-on-the-lab-pve1-3-and-node2.md) task, dropped: telemetry on the lab: pve1-3 and node2 into node2's telemetry, proven
- [anfs-e4a89](../items/anfs-e4a89-cim-a-nas-adopted-as-a-service-truenas.md) task, dropped: cim: a NAS adopted as a service (truenas) is an unknown device in cim device list
- [anfs-gmomz](../items/anfs-gmomz-cim-s-linux-bench-has-no-pip-or.md) task, dropped: cim's Linux bench has no pip or ensurepip: the tests that need Ansible always skip there
- [anfs-omde1](../items/anfs-omde1-cim-anfs-tool-check-fails-on-site-new.md) bug, dropped: cim: anfs tool validate fails on site new and device define --help (too long, too wide)
- [anfs-trf70](../items/anfs-trf70-cim-the-vyos-kind-s-disks-default-to.md) bug, dropped: cim: the vyos kind's disks default to local-lvm; a ZFS node has local-zfs, and replication needs ZFS
- [anfs-vmjje](../items/anfs-vmjje-cim-a-guest-a-network-or-service-apply.md) idea, dropped: cim: a guest a network or service apply makes is replicated only at the next cim cluster apply
- [anfs-9zcl5](../items/anfs-9zcl5-pcm-telemetry-on-a-site-host-that-is-not.md) task, dropped: pcm-telemetry on a site host that is not the backplane: nothing installs pcm for its account
- [anfs-gdchr](../items/anfs-gdchr-cim-no-layer-gives-storage-local-the.md) task, dropped: cim: no layer gives storage local the snippets and import content the kinds need
- [anfs-vuxkp](../items/anfs-vuxkp-cim-a-cim-upgrade-alone-marks-every-host.md) bug, dropped: cim: a cim upgrade alone marks every host changed, blocking the cluster layer
- [anfs-gibtt](../items/anfs-gibtt-cim-resolvers-pve1-and-pve3-s-dns.md) bug, dropped: cim resolvers: pve1 and pve3's DNS drifted after a restart; node_exporter not running
- [anfs-fmeta](../items/anfs-fmeta-cim-pcm-service-kinds-a-new-definition.md) bug, dropped: cim pcm service kinds: a new resource version (compose, files) plans no change, never recreated
- [anfs-g30mt](../items/anfs-g30mt-cim-network-apply-say-the-telemetry.md) task, dropped: cim network apply: say the telemetry needs re-applying when the LAN's node_exporter agents change
- [anfs-xxi1y](../items/anfs-xxi1y-cim-host-apply-counts-a-restart-handler.md) bug, dropped: cim host apply counts a restart handler and a retrying journal-upload as changes
- [anfs-m8dwu](../items/anfs-m8dwu-a-site-host-s-reboot-brings-the-lab-back.md) task, dropped: A site host's reboot brings the lab back: pmm machines, pcm stacks and OpenBao start in order
- [anfs-nnl3u](../items/anfs-nnl3u-cim-cluster-verify-fails-on-one-past.md) bug, dropped: cim cluster verify fails on one past replication failure, not only a current one
- [anfs-3fgrt](../items/anfs-3fgrt-cim-writes-a-site-s-readme-md-what-is.md) idea, dropped: cim writes a site's README.md: what is deployed, in prose and Mermaid, from the site's assets
- [anfs-c7p4c](../items/anfs-c7p4c-cim-writes-ip-unprivileged-port-start-in.md) bug, dropped: cim writes ip_unprivileged_port_start in two sysctl files: one owner
- [anfs-hor0l](../items/anfs-hor0l-authentik-as-a-cim-service-pcm-authentik.md) task, dropped: authentik as a cim service (pcm-authentik), so cim manages it and the site's DNS names it
<!-- /dsm:items -->
