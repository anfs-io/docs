---
type: item
id: anfs-w6lbp
title: "pim's first build: the tool, the blueprints and targets kinds, dns-zone, dns-record, static-site"
kind: plan
state: ready
unit: deploy
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T16:44:03+08:00"}
---

# pim's first build: the tool, the blueprints and targets kinds, dns-zone, dns-record, static-site

The first version of `pim`, the Personal Infrastructure Manager, as designed in
[anfs-mnbg](anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md) (its **Decided:** lines are the
spec; a later one replaces an earlier one), and the unit's model in [deploy](../units/deploy.md).
Built on the naming cut's branches (2l8z9), on a branch `pim` in kernel and extensions.

## Spec

1. **The kinds, in the kernel.** `blueprints/` (`blueprints/<name>/blueprint.yml`) and `targets/`
   are catalog kinds: resolved by `<org>/<name>` across an organisation's sources, layered by
   source priority, "defined twice is refused", listed in `anfs source list`'s provides and
   counted in `source show`, a word each (`anfs_kind`), declared to resource.sh. The kernel names
   no tool for them (they are a stack tool's) and never names extensions or pim.
2. **The tool `pim`**, a package in extensions (`anfs tool new pim --source stack`, held to `anfs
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
   - OpenTofu declared as the package's software (through mise, pinned, as cim's); state and runs
     under `~/.local/state/pim/<org>/<space path>/<name>/` (the folder rule); a run lock.
3. **Blueprints** in extensions: `dns-zone` (cloudflare), `dns-record` (cloudflare),
   `static-site` with `cloudflare/` (Workers with static assets) and `digitalocean/` (App Platform
   static site). static-site's contract: required `hostname`, `assets`; outputs `url`, `origin`.
   The source's categories list.
4. **The skill `pim-blueprints`** in extensions' skills/: writing a blueprint, its contract, an
   implementation, and `pim blueprint check`.
5. **Targets as test fixtures only**, and the worked example below.

## Done when

- `pim blueprint check` passes on the shipped blueprints and fails, naming the cause, on a missing
  input, an optional input without a default, a missing output, an unknown category (with did you
  mean) and a contract with no implementation.
- `pim plan` on the two-deployment example generates the root module and tfvars for each, in
  dependency order (`site` before `dns`), `site.origin` wired into `dns`'s inputs.
- `tofu init` and `tofu validate` pass for every implementation.
- bats suites green in kernel and extensions (temp HOME, `timeout`, `</dev/null`).
- The generated root module and tfvars are shown here.

## The worked example

<!-- filled in by the build -->

## Open

<!-- filled in by the build -->
