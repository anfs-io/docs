---
type: item
id: anfs-mnbg
title: "Catalog vocabulary (e): the blueprints/ kind and its tool (design only)"
kind: plan
state: draft
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-xau0]
name: carton
created_at: "2026-12-17T17:44:42+08:00"
generated: {by: claude-code, at: "2026-12-17T17:41:17+08:00"}
---

# Catalog vocabulary (e): the blueprints/ kind and its tool (design only)

## Spec

Design only: the `blueprints/` kind (once `resources/`, renamed 2026-12-22 by anfs-l2q6l; things made outside this host by OpenTofu/Terraform or Pulumi: Proxmox VMs, cloud, DNS), its layout and its owning tool (anfs-vkaq, Needs the person 3), reconciled with the deploy unit's `targets/` and `deployments/` and cim's tofu; no code.

**Decided:** the vocabulary (the person, 2026-12-22):
- Ansible configures hosts; OpenTofu (Terraform) provisions infrastructure. A blueprint is what
  infrastructure is provisioned with: the reusable recipe, a kind in a source's catalog
  (`blueprints/<name>/`).
- A target is a place (a Cloudflare account, the Proxmox cluster, a cloud account) and how to reach
  it; a deployment is a blueprint applied to a target with values, owned by an organisation. One
  blueprint, many deployments: "provision across all the targets".
- cim is its own workhorse: it builds the cluster (metal, network, services). The provisioning tool
  provisions into what cim built, and into clouds. Two tools.
- `pdm` is not the name ("too on the nose with D for deployment"). Proposed: `bpm`, the blueprint
  manager, as each tool is named for its kind (ppm, pcm, pmm, psm, wsm, dsm). Open.
- Apply: by hand first, to test; the end state is agents running it (agent-native), under the
  policy (anfs-m1y4f), production changes as approvals.
- State: deferred. Where state is kept is for an organisation, a space (a department) or a project
  to decide: a policy key (anfs-m1y4f) when it is taken up.

Proposed (Claude, 2026-12-22, not decided): blueprints are our own thin compositions of the official
providers, as pcm's compose files are ordinary compose with `x-pcm`; a published module is used
inside a blueprint only where it carries real weight (a Kubernetes cluster, an AWS VPC). Small
blueprints that depend on each other, not one that does everything: `cloudflare-zone` (once, the
zone that www, docs and get share) and `static-site` (once per site, takes the zone).

The first case: anfs's own sites on Cloudflare: anfs.io (the marketing site) and docs.anfs.io
(Starlight, anfs-9s6kb): two builds, two deployments of one `static-site` blueprint; then
get.anfs.io (anfs-ernu, a Worker).

**Decided:** (the person, 2026-12-22)
- The tool is named for what it manages, not for its manifest: it manages the infrastructure it
  provisions, as pcm manages containers from compose files and wsm manages spaces from space.yml.
  The blueprint is its data. Not `bpm`. Its name: an infrastructure manager; `pim`, Personal
  Infrastructure Manager, is the working candidate (the person: "just spitballing"). `pim` was the
  old image builder's name before pmm took it over (units/machine-images); the name is free. Beside
  cim (cloud-infrastructure-manager, which builds the cluster) the two read as a pair: cim builds
  it, pim provisions into it. Open: the name, finally.
- Blueprints are our own thin compositions of the official providers; a published module only
  inside one, where it carries real weight; a collection of small blueprints that depend on each
  other (`cloudflare-zone`, `static-site`), not one that does everything.
- A skill for writing blueprints, as `pcm-containers` and `pmm-images` are for theirs: `<tool>-blueprints`
  (`pim-blueprints` if the name holds).
- Cloudflare static sites on Workers with static assets, not Pages: where Cloudflare is going
  ("skate to where the puck is going"); get.anfs.io is a Worker already. No eval.

**Decided:** the tool is `pim`, the Personal Infrastructure Manager; the skill `pim-blueprints`
(the person, 2026-12-22). The first build: `pim` with `cloudflare-zone` and `static-site`, anfs's
sites its first deployments (the person agreed; the Cloudflare API token is theirs to make).

## The layout (discussion, 2026-12-22)

Claude's first proposal (in the session): blueprints are catalog resources (`blueprints/<name>/`:
blueprint.yml, main.tf, .env.schema); targets (`targets/<name>.yml`: provider, account, credential
names) and deployments (`deployments/<name>.yml` at the org's level, `spaces/<path>/deployments/`
for a space's: blueprint, target, inputs) in the organisation's `.anfs`; dependencies through
outputs (`<deployment>.<output>`); cim's habits (state and run logs per deployment, a run lock, a
saved plan applied as it is); pim builds nothing and publishes no images. Open: questions 1–5.

The person's feedback (2026-12-22): an agency machine runs many organisations (a hundred), so
anything keyed by a bare name on the machine collides: cim's `~/.config/cim/sites/<site>/`, and its
state and data, the same.

Proposed from it (Claude, not decided):
- A rule for every tool: nothing on a machine is keyed by a bare name; a tool's config, state, data
  and cache are `<tool>/<org>/<name>` (option C carried down to the folders). pim from the start
  (`~/.local/state/pim/<org>/<deployment>/`); cim brought in line (its own item).
- A cim site is an organisation's resource: its definition in the organisation's `.anfs`
  (`sites/<name>/`, or a repo the organisation lists as a source), not loose in `~/.config`.
- Credentials per target, never machine-wide: a target names its credentials; pim reads them for
  that target from that organisation's vault when it runs; two organisations' `CLOUDFLARE_API_TOKEN`
  never meet in one environment. A requirement on fnox and vsm, which wrap a command with one set of
  names per machine today.

**Decided:** the layout (the person, 2026-12-22):
1. Blueprints are catalog resources, as containers are (`blueprints/<name>/`); any source can ship
   them; the common ones are anfs/extensions'.
2. A blueprint is `blueprint.yml` (what it is, the provider it needs, what it provides) and its
   `.tf`: no `.env.schema`. Its inputs are OpenTofu `variable` blocks (types, defaults, validation
   already); credentials are the target's, not the blueprint's.
3. Blueprints are per provider, named for both (`cloudflare-zone`, `cloudflare-static-site`, later
   `digitalocean-static-site`; the catalog flat), with a contract per kind: `provides: static-site`,
   and every blueprint that provides it takes the same inputs (`hostname`, `assets`) and gives the
   same outputs (`url`); moving a site between providers changes one line of its deployment. No
   provider-neutral blueprints (the lowest common denominator).
4. Targets are an organisation's accounts: `targets/<name>.yml` in its `.anfs` (provider, account,
   credential names).
5. Deployments live in a repository of the space that owns them (a department's own repo; with no
   delegated space, a repo of the organisation's default space): a blueprint that is generally
   available, a target the organisation has, and the values for this one. Address
   `<org>/<space path>/<name>`; pim finds them through the space's repositories (wsm).
6. Dependencies as Terraform's: a deployment's outputs are another's inputs; each deployment has
   its own state, so pim wires them (as Terragrunt's `dependency` blocks) and applies in order.
7. `pim plan` saves a plan, `pim apply` applies that plan, as OpenTofu does; state and run logs per
   deployment under `~/.local/state/pim/<org>/...`, a run lock.
8. pim builds no artifacts and publishes no images; the old model's provider programs are dropped
   (revisited for VMs).

Open: the rule for every tool (nothing keyed by a bare name: cim brought in line) and credentials
per target from the organisation's vault, never machine-wide (fnox and vsm's part).

**Decided:** (the person, 2026-12-22)
- The folder rule, for every tool: what belongs to an organisation is keyed `<tool>/<org>/<name>`
  in config, state, data and cache; what belongs to the machine (its event log, the toolkit API's
  tokens, a run lock) is not. anfs itself is mostly there (`sources/<org>/<source>`, ppm's
  `installed/<org>/`, `stacks/<org>/`); cim is brought in line, its sites an organisation's
  resource (its own item); the rest of kernel and extensions checked against the rule.
- Credentials per target, read from that organisation's vault when pim runs, never machine-wide
  (fnox's and vsm's part; the Cloudflare case needs it first).
- `blueprints/` stays flat, the provider in the name (`cloudflare-static-site`), because an address
  is two parts (`<org>/<name>`, anfs-t0r8s); `blueprint.yml`'s `provider:` groups them (`pim
  blueprint list --provider cloudflare`, the ui's filter).
- What goes in the catalog: what anfs resolves by address across sources. Targets are a catalog
  kind (`targets/<name>.yml`, as `spaces/` and `machines/` are in an organisation's `.anfs`):
  deployments name them, and they get layering and "defined twice is refused". Deployments are not:
  they live in a space's repositories (not sources), found through the spaces (wsm), addressed
  `<org>/<space path>/<name>`. The person: wary of overloading the catalog for findability alone.

**Decided:** (the person, 2026-12-22)
- `blueprints/` is flat; a blueprint declares what finds it, in `blueprint.yml`: `provider:`
  (cloudflare), `provides:` (static-site, the contract), `categories:` (as package.yml's), with the
  `description:`. The list standard's filters do the rest: `pim blueprint list --provider=cloudflare`,
  `--provides=static-site`, `--source=<org>/<source>` (which repo, so which team, owns it). As the
  Terraform Registry's address keeps the provider a part of its own
  (`terraform-aws-modules/vpc/aws`, `hashicorp/consul/aws` and `/azurerm`), not a folder.
- Machine identity: `machine.yml` holds `machine: {id: <generated once at install>, name: <the
  tailnet name>}`; everything that leaves the machine (the bus, events' `host` attribute, telemetry,
  collected logs) carries the id, the name beside it; what collects keys by the id and shows the
  name. The same split as spaces' (anfs-hsgz6): names for people, ids as plumbing.
- anfs is one user per machine (Homebrew's prefix is one user's): a stated convention, and said in
  the docs for newcomers (the architecture overview, installing; anfs-6j6jt).

Checkpoint for the first build: pim does Terragrunt's part (ordering by dependencies, outputs into
inputs, placeholders for planning) itself, from our YAML; Terragrunt is not used. If the first build
re-implements too much of it, reconsider.

**Decided:** what a blueprint declares, and what is read from its OpenTofu (the person,
2026-12-22): replaces `provider:` above.
- Read, never written twice: the providers (from `required_providers`), the inputs (`variable`
  blocks) and outputs (`output` blocks). A blueprint using two providers lists both by itself.
- Declared: `provides:` names a contract, `categories:`, `description:`.
- A contract is what every blueprint that provides it must have, whatever the provider: the
  minimum (static-site: `hostname`, `assets` in; `url` out). An implementation may have more
  (Cloudflare's `zone_id`). Contracts and the categories are defined per source in
  `blueprints/contracts.yml` (resolved across sources by address; no new catalog kind).
- `pim blueprint check` (run by the `pim-blueprints` skill, and at install): `provides:` names a
  contract that exists, the blueprint's HCL has at least its inputs and outputs, every category is
  on the list ("did you mean ..." for each). The contract catches drift between implementations
  (a `hostname` renamed `domain` in one fails the check) rather than making it.

**Decided:** the blueprint's shape, the person's (2026-12-22); replaces the flat per-provider names
and `contracts.yml` above:
```
blueprints/
  static-site/
    blueprint.yml        # the contract: description, categories, inputs, outputs
    cloudflare/main.tf   # an implementation: ordinary OpenTofu
    digitalocean/main.tf
  dns-zone/
    blueprint.yml
    cloudflare/main.tf
```
- A blueprint is a kind of infrastructure worth naming; its `blueprint.yml` is the contract,
  beside its implementations, one folder each (the package shape: a folder per resource, its yml
  inside). No drift between files: `pim blueprint check` tests each implementation folder against
  the `blueprint.yml` beside it (its HCL has every input, the optional ones with a default, and
  every output).
- Inputs in three tiers: required (every implementation accepts it, every deployment gives it);
  optional (every implementation accepts it with a default; portable); an implementation's extras
  (not in the contract; a deployment that sets one is tied to that provider). Outputs: what the
  contract lists is guaranteed; an implementation may give more.
- The address stays two parts, `anfs/static-site`. A deployment names the blueprint and a target;
  the target's provider picks the implementation folder: moving a site between providers changes
  the target line only. `implementation:` names one explicitly where the provider cannot choose
  (one spanning two providers, `digitalocean-cloudflare-dns/`).
- Listing: `pim blueprint list` (the kinds of infrastructure, each row its implementations),
  `--provider=cloudflare` (the implementation folders that exist), `--category=`.
- Later, if it matters: another source adding an implementation to a blueprint it does not own
  (today: contribute it, or define its own `<org>/static-site`).

**Decided:** (the person, 2026-12-22)
- Two providers in one site (DigitalOcean hosting, Cloudflare DNS): two deployments wired by
  outputs (a `dns-record` deployment takes the site's `origin`); one deployment with two targets
  is the escape hatch, not the pattern. The static-site contract guarantees `origin` beside `url`.
- tfvars: none written by hand; a deployment's `inputs:` are its tfvars: pim writes
  `terraform.tfvars.json` in the deployment's run folder, references (`site.origin`) and relative
  paths resolved, and the generated root module passes them to the blueprint's module (read in
  place by its local path; the blueprint's commit recorded in the saved plan, apply refused if it
  moved). Providers are configured in the generated root module, from the target, never in a
  blueprint. Environments (staging, production) are separate deployments, each its own state.
- Secret inputs: the contract marks an input `sensitive: true`; the deployment gives a vault
  reference; pim passes it as `TF_VAR_<name>` to the one tofu process; never in a file (state and
  saved plans still hold it: state encryption, anfs-2ee4).
- Credentials are the target's: `credentials: {NAME: <vault reference>}` in the target file
  (references are safe in git); pim has fnox resolve exactly that target's references into the one
  tofu process's environment; no fnox.toml in a deployment, nothing machine-wide, never shared
  with another organisation's run. fnox and vsm's new part: resolve these references for one
  process.
