---
type: item
id: anfs-w6lbp
title: "pim's first build: the tool, the blueprints and targets kinds, dns-zone, dns-record, static-site"
kind: plan
state: ready
unit_id: mgjj62c0y0
name: judo
created_at: "2026-12-22T16:45:13+08:00"
generated: {by: claude-code, at: "2026-12-22T16:44:03+08:00"}
---

# pim's first build: the tool, the blueprints and targets kinds, dns-zone, dns-record, static-site

The first version of `pim`, the Personal Infrastructure Manager, as designed in
[anfs-mnbg](anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md) (its Decided: lines are the
spec; a later one replaces an earlier one), and the unit's model in [deploy](mgjj62c0y0-deploy.md).
Built on the naming cut's branches (2l8z9), on a branch `pim` in kernel and extensions.

## Spec

1. The kinds, in the kernel. `blueprints/` (`blueprints/<name>/blueprint.yml`) and `targets/`
   are catalog kinds: resolved by `<org>/<name>` across an organisation's sources, layered by
   source priority, "defined twice is refused", listed in `anfs source list`'s provides and
   counted in `source show`, a word each (`anfs_kind`), declared to resource.sh. The kernel names
   no tool for them (they are a stack tool's) and never names extensions or pim.
2. The tool `pim`, a package in extensions (`anfs tool new pim --source stack`, held to `anfs
   tool check`):
   - `pim blueprint list|show|check`: the contract (`blueprint.yml`: description, categories,
     inputs, outputs) and its implementations, one folder per provider. `check`: providers from
     the implementation's `required_providers`, inputs from `variable` blocks, outputs from
     `output` blocks; each implementation has every contract input (an optional one with a
     default) and every output; categories on the source's declared list (did you mean).
   - `pim target list|show`: an organisation's targets (provider, account, credential names;
     never a value).
   - `pim deployment list|show`: `deployments/<name>.yml` in the spaces' repositories, found
     through wsm, addressed `<org>/<space path>/<name>`.
   - `pim plan [<deployment>...]`: resolve the blueprint and the target, pick the implementation
     by the target's provider (`implementation:` overrides), order by `<deployment>.<output>`
     references, generate the root module (the provider block from the target, a `module` with a
     local `source` path, the outputs), write `terraform.tfvars.json`, record the blueprint's
     commit; resolve the target's credentials through the fnox seam into the one tofu process;
     `tofu init`, `tofu validate`, and `tofu plan -out` when the credentials resolve. Without
     them: generated and validated, and said plainly that it stopped before planning.
   - `pim apply`: the saved plan as it is, refused when the blueprint's commit moved.
   - (Scope, 2026-12-22, anfs-rdnl3's critical review: no `pim deploy`, no `build:` key, no
     `ship:` or shippers; no planning placeholders: a deployment whose reference has no outputs
     yet is `waiting`, its root module written and validated, nothing planned.)
   - OpenTofu declared as the package's software (through mise, pinned, as cim's); state and runs
     under `~/.local/state/pim/<org>/<space path>/<name>/` (the folder rule); a run lock.
3. Blueprints in extensions: `dns-zone` (cloudflare), `dns-record` (cloudflare),
   `static-site` with `cloudflare/` (Workers with static assets) and `digitalocean/` (App Platform
   static site). static-site's contract: required `hostname`, `assets`; outputs `url`, `origin`.
   The source's categories list.
4. The skill `pim-blueprints` in extensions' skills/: writing a blueprint, its contract, an
   implementation, and `pim blueprint check`.
5. Targets as test fixtures only, and the worked example below.

## Done when

- `pim blueprint check` passes on the shipped blueprints and fails, naming the cause, on a missing
  input, an optional input without a default, a missing output, an unknown category (with did you
  mean) and a contract with no implementation.
- `pim plan` on the two-deployment example generates the root module and tfvars for each, in
  dependency order (`site` before `www`), `site.origin` wired into `www`'s inputs once `site` is
  applied (until then `www` waits).
- `tofu init` and `tofu validate` pass for every implementation.
- bats suites green in kernel and extensions (temp HOME, `timeout`, `</dev/null`).
- The generated root module and tfvars are shown here.

## The worked example

Built 2026-12-22 on branch `pim` (kernel and extensions, from 2l8z9). lgat's marketing site on
DigitalOcean's App Platform and its Cloudflare DNS record, two deployments in the space
`lgat/next`, wired by `site.origin` (the fixtures in extensions'
`packages/pim/tests/fixtures/`: the targets `lgat/digitalocean` and `lgat/cloudflare`, test-only):

```yaml
# deployments/site.yml
blueprint: anfs/static-site
target: lgat/digitalocean
inputs:
  hostname: www.lgat.io
  assets: ../site/dist
  repository: https://github.com/lgat-io/site.git   # App Platform builds from git: DO's extras
  source_dir: dist
```

```yaml
# deployments/www.yml
blueprint: anfs/dns-record
target: lgat/cloudflare
inputs:
  zone_id: "fedcba9876543210fedcba9876543210"
  name: www
  type: CNAME
  content: site.origin
  proxied: true
```

`pim plan`, no resolver (the default today):

```
  lgat/next/site  validated  digitalocean: root module and tfvars written, tofu init and validate passed; stopped before planning: DIGITALOCEAN_TOKEN did not resolve (no resolver: fnox cannot resolve a target's references for one process yet (PIM_RESOLVER))
  lgat/next/www   waiting    cloudflare: root module and tfvars written, tofu init and validate passed; waiting for lgat/next/site.origin (apply it, then pim plan lgat/next/www)
Planned 0, stopped before planning 1, waiting 1, failed 0 in 5s
pim: warning: stopped before planning 1: their targets' credentials did not resolve (the root module and tfvars are written and validated; nothing was planned)
pim: warning: 1 waiting: a deployment they refer to has no outputs yet (apply it, then plan them)
exit 75
```

`~/.local/state/pim/lgat/next/site/main.tf`:

```hcl
# Written by pim plan for lgat/next/site: not edited by hand (the next plan writes it again).
# blueprint anfs/static-site (anfs/extensions, commit 5b3e153), implementation digitalocean; target lgat/digitalocean

terraform {
  required_providers {
    digitalocean = {
      source  = "digitalocean/digitalocean"
      version = "~> 2.0"
    }
  }
}

# from the target lgat/digitalocean (its config:); its credentials reach tofu as the environment
provider "digitalocean" {
}

variable "assets" {}

variable "hostname" {}

variable "repository" {}

variable "source_dir" {}

module "static-site" {
  source = "../../../../../share/anfs/sources/anfs/extensions/blueprints/static-site/digitalocean"
  assets = var.assets
  hostname = var.hostname
  repository = var.repository
  source_dir = var.source_dir
}

output "live_url" {
  value = module.static-site.live_url
}

output "origin" {
  value = module.static-site.origin
}

output "url" {
  value = module.static-site.url
}
```

`site/terraform.tfvars.json`:

```json
{
  "hostname": "www.lgat.io",
  "assets": "<the test HOME>/repo/site/dist",
  "repository": "https://github.com/lgat-io/site.git",
  "source_dir": "dist"
}
```

`~/.local/state/pim/lgat/next/www/main.tf`:

```hcl
# Written by pim plan for lgat/next/www: not edited by hand (the next plan writes it again).
# blueprint anfs/dns-record (anfs/extensions, commit 5b3e153), implementation cloudflare; target lgat/cloudflare

terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }
}

# from the target lgat/cloudflare (its config:); its credentials reach tofu as the environment
provider "cloudflare" {
}

variable "content" {}

variable "name" {}

variable "proxied" {}

variable "type" {}

variable "zone_id" {}

module "dns-record" {
  source = "../../../../../share/anfs/sources/anfs/extensions/blueprints/dns-record/cloudflare"
  content = var.content
  name = var.name
  proxied = var.proxied
  type = var.type
  zone_id = var.zone_id
}

output "hostname" {
  value = module.dns-record.hostname
}

output "id" {
  value = module.dns-record.id
}
```

`www/terraform.tfvars.json` (`content` left out until `site` is applied: no placeholder):

```json
{
  "zone_id": "fedcba9876543210fedcba9876543210",
  "name": "www",
  "type": "CNAME",
  "proxied": true
}
```

With a resolver (the tests' fake), `site` is `planned` (a saved plan); after `pim apply site`,
`pim plan www` passes `site`'s `origin` from its `outputs.json`. The full chain (plan, apply,
the output into the next plan, apply) is proven on the tests' lab blueprints (OpenTofu's built-in
provider, no account); nothing real was applied.

## Built

- kernel 1b6f709, 331470e: `ANFS_CATALOG_KINDS` (blueprints, targets), `anfs_kind_marker`, the
  kinds' words, `anfs source list|show` provides and counts; columns.yml's words; AGENTS.md and
  core/docs' tables.
- extensions 8e546a9: `packages/pim` (the tool, its library `lib/pim/`, pim.env, README, bats),
  `blueprints/` (categories.yml, dns-zone, dns-record, static-site with cloudflare and
  digitalocean), `skills/pim-blueprints`.
- Tests: kernel resolve.bats 31 (2 new), source.bats's kinds test widened; extensions pim.bats
  17, all passing (tofu init and validate for all four implementations against the registry).

Not done: events (`io.anfs.*` for an apply, as cim's), `pim destroy`, remote state, a real
resolver (fnox's part), a real apply against Cloudflare or DigitalOcean (the person's tokens),
install-time `pim blueprint check`, and the ui. `anfs tool check pim` is clean but for `columns`,
which reads the installed columns.yml until this kernel branch is installed (clean against the
branch's).

## Open

Questions that came up in the build (not decided here):

1. Targets' shape: anfs-mnbg's words are `targets/<name>.yml`; the resource standard's part 1 is
   a folder per resource, and core's resolver finds folders with a marker. Built as
   `targets/<name>/target.yml`. Keep, or teach the resolver file resources?
2. DigitalOcean's App Platform builds static sites from git, not from a local directory: the
   digitalocean implementation takes `repository` (an extra with no default), `branch`,
   `source_dir`, and accepts `assets` without reading it, so a static-site deployment does not move
   between providers by its target line alone. Options: keep (App Platform from git); Spaces plus
   its CDN (uploads the directory, but no index documents, and a custom domain's certificate needs
   DO's DNS); or pim pushing `assets` to a branch App Platform builds. Or widen the contract
   (`assets` as a directory or a repository).
3. Account ids a provider needs as a resource argument (Cloudflare's `account_id`): built as a
   target's `inputs:` (values for every deployment whose implementation has the variable). Is a
   target's `inputs:` the shape, or does the contract name it?
4. A reference is a whole string value `<deployment>.<output>` naming a deployment of the space;
   any other string is a value. A literal that happens to match (a deployment named `www` and a
   value `www.example`) would be read as one. An explicit form (`{from: site.origin}`) instead?
5. The resolver seam: `PIM_RESOLVER`, a command given one reference that prints its value. fnox
   and vsm's part (resolve one target's references for one process) would replace it; the
   protocol (value on stdout vs an exec wrapper that never gives pim the value) is theirs to set.
6. `pim plan`'s exit: 75 when a deployment stopped before planning or waits, 1 on a failure, 0
   only when all planned. Right for agents?
7. Waiting instead of placeholders (the scope change): a first `pim plan` of a wired pair plans
   only the first; the second needs `pim apply` of the first, then its own plan and apply. A
   one-shot `pim apply` that re-plans a waiting dependent after its dependency applies, and shows
   that plan before applying it, would be the next step, if wanted; affected by any further
   hardening of "apply only what was planned".
8. The older plans in this unit (anfs-nrjj, anfs-cajq, anfs-2hxg: the `pdm` model): dropped or
   reshaped for Proxmox VMs.


**Decided:** (the person, 2026-12-24) Q8: yes, the pdm unit is dropped (anfs-2hxg, anfs-cajq, anfs-nrjj), superseded by pim.
