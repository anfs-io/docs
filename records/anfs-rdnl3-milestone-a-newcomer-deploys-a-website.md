---
type: item
id: anfs-rdnl3
title: "Epic: a newcomer deploys a website from the ui (docs, org pages, pim, one Deploy button)"
kind: plan
state: draft
unit_id: mgjj62c0y0
needs: person
name: garlic
created_at: "2026-12-22T16:51:40+08:00"
generated: {by: claude-code, at: "2026-12-22T16:51:32+08:00"}
---

# Epic: a newcomer deploys a website from the ui (docs, org pages, pim, one Deploy button)

The person, 2026-12-22: the cherry on top, and the first infrastructure anfs puts into the world.

## The journey

1. A newcomer opens the ui's Help: the Starlight build of core/docs, served at `/help` (anfs-9s6kb).
2. They find the guide "Deploy a static site"; its button is an action link,
   `/~/deployments/new?blueprint=anfs/static-site`, resolved to their current organisation
   (`/anfs/deployments/new?...`). In the ui's copy of the docs, an island may list the blueprints
   available, from a read-only ui endpoint (optional polish; the public docs show a static list).
3. They land in their organisation's pages (anfs-ky0g6), pim's pages given by pim's ui plugin (as
   dsm's): deployments, targets, blueprints, a new-deployment form prefilled from the link.
4. Deploy: the build, then the plan shown (what will be made: a Worker, a DNS record), then Apply,
   which applies that saved plan. Never a blind apply; the same screen an agent's deployment puts in
   the inbox later.
5. The site is live (docs.anfs.io, anfs.io), and the ui's own Help is the same copy.

**Decided:** (the person, 2026-12-22) this is the milestone the ui work points at.

## How a repository says how it ships (proposed, Claude, 2026-12-22)

The person: the ui must call one command without knowing how a project is built or shipped (npm,
Kamal, a pipeline). The deployment file in the repo says it all:
```yaml
# website repo: deployments/docs.yml
build: npm run docs:build:public        # run in the repo, its mise toolchain
blueprint: anfs/static-site
target: anfs/cloudflare
inputs: {hostname: docs.anfs.io, assets: ./docs-site/dist-public}
```
```yaml
# a Rails app: deployments/production.yml
ship: kamal                             # a shipper, not a blueprint: onto existing hosts
needs: [lgat/app-hosts]                 # the hosts a blueprint deployment provisioned
```
- `pim deploy <deployment>`: the declared build, the plan, the approval, the apply (or the
  shipper's run). The ui's Deploy, an agent's job and CI call exactly that, and know nothing else.
- A deployment ships through a blueprint (pim's OpenTofu, the default) or a shipper (Kamal first;
  an extension point, as providers were in the old model). Infrastructure and the app's release are
  two deployments wired together.
- It refines anfs-mnbg's "pim builds no artifacts": pim implements no build, but a deployment may
  declare its build command, and `pim deploy` runs it first.

## Prerequisites, in order

1. The naming cut's cutover (anfs-2l8z9).
2. Help from the Starlight build, the `~` redirect, the newcomer and admin split (anfs-9s6kb's ui).
3. The organisation-first ui (anfs-ky0g6).
4. `anfs organization new` and its form (anfs-fdmwe).
5. pim's first build (in progress), then `pim deploy` and the build step.
6. pim's ui plugin.
7. The person's Cloudflare token in the vault; credentials per target through fnox.
8. The anfs.io zone on Cloudflare.

## Open

1. The build declared in the deployment file, and `pim deploy` as the one command?
2. Shippers as pim's extension point (Kamal first)?

## Critical review

Claude (an independent review, 2026-12-22, not decided), asked by the person: "this feels a lot
like CI/CD; have we reinvented the wheel?" Read: anfs-mnbg's decisions, records/mgjj62c0y0-deploy.md (mid
rewrite), cim's README, core/docs' overview and concepts, anfs-w6lbp, and the website repo's
`.github/workflows/build.yml`. Tool facts are as of 2026-12; sources at the end.

In one line: the provisioning half (blueprints, contracts, targets, per-org credentials, saved
plans) is sound and has strong precedent; the release half (`build:`, `ship:`, shipper plugins)
is CI/CD and Waypoint by another name, and should not be built as proposed.

### 1. Where the design matches established practice

1. Contract plus per-provider implementations, the target choosing one: Crossplane's XRD (the
   contract) and Compositions (the implementations, chosen by selector; v2, 2025); Humanitec's
   resource types and resource definitions matched by context; Score's resource types with
   per-platform provisioners. The three input tiers answer the known failure of this pattern (a
   lowest-common-denominator contract) better than most of them.
2. Thin compositions of official providers, a published module only where it carries weight:
   the common advice from Gruntwork and Cloud Posse after years of over-wrapped modules.
3. One state per deployment, outputs wired into inputs, applied in order: Terragrunt's
   `dependency` blocks (stacks GA in 0.78, 2025; 1.0 on 2026-03-30), Spacelift's stack
   dependencies, HCP Terraform's run triggers with `tfe_outputs`, Pulumi's StackReference,
   Terramate's output sharing.
4. Deployment YAML compiled to tfvars and a generated root module: Atmos (Cloud Posse) does
   exactly this (YAML stacks, `!terraform.output` for wiring, generated backend and varfiles),
   as do Terragrunt's `generate` blocks and Terramate's code generation. Atmos is the closest
   existing tool and is not on the list compared so far.
5. Saved plan, apply that plan, refused when the commit moved: Atlantis (a new commit discards
   the plan), HCP Terraform and Spacelift runs. Standard.
6. Credentials per target resolved into one process: `op run`, `doppler run`, `infisical run`,
   Pulumi ESC environments, Spacelift contexts. fnox with vault references is the same pattern.
7. A Deploy button in the docs opening a prefilled form: Backstage software templates, HCP
   Terraform no-code modules, HCP Waypoint templates, Port's self-service actions.
8. Environments as separate deployments with separate state: Terragrunt's and Atmos's default.

### 2. Where it reinvents something that exists

1. The orchestrator (dependency order, output fetching, placeholders for planning, locks,
   parallel runs, destroy in reverse order, partial failure). This is Terragrunt's or Atmos's
   whole job, and "placeholders for planning" is Terragrunt's `mock_outputs`, its most
   complained-about feature. Adopt either and pim keeps its real value (the catalog, contracts,
   targets, the folder rule, per-org credentials, the ui) and generates their input instead of
   running tofu itself; lost: one fewer binary, and pim's own YAML would bend to theirs (Atmos)
   or pim would write HCL (Terragrunt). For two deployments the own runner is a topological sort
   and `tofu output -json`; keep it, but drop placeholders (plan a dependent only after its
   dependency is applied, as Spacelift and HCP run triggers do) and keep the anfs-mnbg
   checkpoint with a concrete tripwire: the first need for parallelism, mocks or ordered destroy
   moves execution to generated Terragrunt units.
2. The run layer (history, locks, approvals, drift checks, policy): Atlantis, Spacelift, env0,
   HCP Terraform, and self-hosted Terrakube or OTF. None fits: Atlantis is PR-centric on a git
   host, Spacelift and env0 are SaaS (self-hosted editions are enterprise-priced), HCP Terraform
   is SaaS and has no OpenTofu, Terrakube is a Java service to run for one person. Building a
   small one over the anfs inbox is justified, but borrow their rules (item 4 below) rather than
   rediscovering them.
3. Secrets: not reinvented; fnox plus OpenBao is the SOPS/1Password/Infisical pattern. Doppler
   or Infisical would add a service and give nothing the vault does not.
4. Builds and releases (`build:`, `ship:`, shippers as an extension point): reinvented; section 3.
5. Not reinvented, and nothing to adopt: the catalog-addressed blueprint across an
   organisation's sources, one machine serving many organisations' accounts. HCP Waypoint and
   Humanitec do the catalog as SaaS; Crossplane needs a Kubernetes control plane per tenant.

### 3. `build:` + `ship:` + `pim deploy`: is it CI/CD by another name?

Yes. A command that builds, plans, waits for approval and applies or releases is a pipeline.
Waypoint was this exactly: `waypoint.hcl` with `build`, `deploy` and `release` stanzas, a plugin
per platform, `waypoint up` as the one command the ui and CI called. HashiCorp stopped it on
2023-10-11 (archived 2024-01-08) and rebuilt HCP Waypoint as templates and add-ons over
Terraform: golden-path infrastructure, which is pim's blueprint half. What it taught:
- Everyone already had CI; a second pipeline runner competed with it and added a layer.
- A plugin per platform is a treadmill a large vendor could not keep up; a team of one cannot.
- The tools it wrapped (Kamal, Helm, wrangler, buildpacks) already own build, release and
  rollback with their own config and secrets. `ship: kamal` adds little but indirection: Kamal
  builds the image itself, keeps its secrets in `.kamal/secrets`, and has `kamal rollback`.
- The part that survived is the catalog of approved infrastructure, not the universal deploy.

Where each belongs:
- Build: CI, or anything that builds a pinned commit in a clean tree with the repo's toolchain.
  Never the operator's working checkout (dirty tree, local node_modules, no record of what was
  built). Build once, promote the artifact (12-factor's build, release, run).
- Release: the platform's own tool (wrangler for Workers, Kamal for hosts), called by a task in
  the repo, so it runs the same from a laptop, CI or pim.
- Provision: pim, approved in the inbox from a tofu plan.
- Two kinds of approval: an infrastructure change approves a plan; a release approves "version
  X to environment Y" (Kamal has no plan to show). The proposal folds both into one screen.

The static-site contract carries the clearest instance: `assets` as an OpenTofu input makes
every content change an infrastructure plan (a hash diff to approve for each typo fix), keeps
asset hashes in state, and likely cannot be implemented the same way on DigitalOcean (App
Platform static sites build from a git repo or an image, not an uploaded folder; to be checked
in anfs-w6lbp). Cloudflare's own path is `wrangler deploy` or `wrangler versions upload`, which
gives a preview URL per version and `wrangler rollback` for free.

The baseline, head on (the person's question): for anfs's website, a GitHub Actions workflow
(merge to main, build, `wrangler deploy`) is about fifteen lines added to the `build.yml` that
already builds it. Cost is not the reason to avoid it: the repo is private, a static build is a
minute or two, and GitHub Free's 2,000 private minutes a month cover hundreds of merges; for
client organisations the minutes are their own plans'. GitHub's announced $0.002 per minute on
self-hosted runners (2025-12-16) was postponed within days; check before counting on free.
- GitHub Actions, hosted runners: the right answer for building and releasing anfs's own sites.
  Cost: a Cloudflare token as an Actions environment secret, outside the vault; Cloudflare
  tokens scope to an account's Workers, not one script. Acceptable for anfs's own account; not
  the pattern for client organisations.
- Self-hosted runners on our machines: free compute and standard YAML, but a runner on the host
  that holds a hundred organisations' vaults is the largest blast radius in the design. Only in
  an isolated VM per organisation (pmm), and only when hosted minutes actually cost something.
- Forgejo or Gitea Actions: right if the repos leave GitHub; until then a second forge to run.
- CI calls pim: right for infrastructure changes later (Atlantis-like: plan on the PR, apply on
  approval), on a runner that is ours, so credentials never sit in CI. Wrong for the website
  release, which needs no pim at all.

The shape recommended:
- The repo owns build and release as ordinary tasks (`mise run build`, `mise run release`, with
  the environment as an argument): the "one command" every caller knows already, CI included.
- The deployment file drops `build:` and `ship:`; a deployment may name `release:` (the repo's
  task), run after a successful apply with the deployment's outputs and the target's
  credentials in its environment. No shipper plugins; Kamal is the first user of a plain
  command, and a shipper earns its own code only when the ui needs its status or rollback.
- `pim deploy <deployment>` stays as the ui's and agents' one verb: plan, approval, apply, then
  the release task. CI calls the release task directly for content; it calls pim only on a
  runner of ours, for infrastructure.
- A release records what it shipped (commit, artifact digest or Workers version id), so
  rollback and promotion are "that version again", never a rebuild.

For the milestone I would pick: pim provisions the zone, Worker and DNS from the ui (plan,
approve, apply: the part nobody else offers self-hosted and multi-org); the website's content
ships with GitHub Actions on merge through the same `mise run release` that the ui's Deploy runs
for a newcomer, whose first deploy has no CI. Both paths are standard, and pim builds nothing.

### 4. Risks and gaps

1. State on one laptop. Local state under `~/.local/state/pim/` is lost with the disk, cannot
   be shared by an agent on another host, and has no lock beyond the machine. Practice: a
   remote backend from the first production deployment (the NAS's S3, anfs-en8v, with OpenTofu
   1.10's native S3 lock file); local only for a sandbox target.
2. Secrets in state and in saved plans. `TF_VAR_` keeps them out of tfvars, not out of the plan
   file (variable values are stored in it) or state. OpenTofu's native encryption (1.7+, state
   and plans, an OpenBao key provider) with a key per organisation is anfs-2ee4's design: needed
   before the first saved plan of a real target, not deferred. Pin OpenTofu 1.11+ and use
   ephemeral resources and write-only attributes where the provider has them.
3. Blueprints float. Read in place from a source clone, a `git pull` of extensions changes what
   the next plan does in production; the commit check guards plan to apply only. "Edit it once,
   it changes everywhere" is right for skills and wrong for infrastructure. Practice: module
   versions pinned (`?ref=`, registry versions); upgrades as reviewed changes. Also commit a
   `.terraform.lock.hcl` per implementation and carry it into the generated root module, or
   provider versions float too.
4. Multi-org isolation. Credentials per process is good, but one Unix user per machine means any
   process (any agent) can read every organisation's state, plans and run folders. Spacelift's
   answer is a worker per tenant. Run each organisation's tofu in a container (podman) or a user
   of its own with only its run folder mounted; a state key per organisation.
5. Approvals. Bind an approval to the plan file's hash and commit; expire plans; classify by
   action from `tofu show -json` (create or update may be an agent's; replace or delete always
   the person's), as policy keys in anfs-m1y4f; conftest-style rules rather than code per case.
6. Drift. No drift detection: Spacelift, env0, Terramate and HCP all schedule `plan
   -detailed-exitcode`. An anfsd rule doing it and raising an event to the inbox fits anfs.
7. Rollback. OpenTofu has none: roll forward from a reverted commit. Releases roll back with
   their tool (`kamal rollback`, `wrangler rollback`), which is another reason to keep them out
   of tofu.
8. Preview environments. Content previews come free from `wrangler versions upload`; infra
   previews need generated deployments with a time to live and a destroy (env0's TTL, Pulumi's
   review stacks). Not needed for the milestone; say so.
9. Promotion. Staging and production as two hand-written files will copy inputs. Practice: a
   base plus per-environment overrides (Atmos inheritance, Terragrunt `include`), and promotion
   of the same released version, not a rebuild.
10. Lifecycle. Deleting a deployment file orphans its resources: `pim destroy`, and a list of
    state with no file. The anfs.io zone exists already: `import` blocks, not a recreate.
11. Testing blueprints. `pim blueprint check` is static. Add `tofu test` with mock providers per
    implementation, one contract test suite run against every implementation (what actually
    holds a contract, as `crossplane render` tests compositions), tflint or trivy, and a
    scheduled apply and destroy against a sandbox target.

### 5. Verdict

Go with changes. Do not stop: no existing tool covers catalog-addressed contracts, per-org
targets and credentials, and an agent inbox on self-hosted machines for many organisations;
Atmos is closest and lacks contracts, the catalog and isolation. Do not build `build:`, `ship:`
or shippers.

**Needs the person:**
1. Drop `build:` and `ship:` from the deployment file; a deployment may name `release:`, the
   repo's own task (`mise run release`), run after apply with outputs and credentials.
2. Ship anfs's sites' content with GitHub Actions on merge (hosted runners; extend `build.yml`),
   calling that same task; pim provisions the zone, Worker and DNS from the ui.
3. Take `assets` out of the static-site contract: the blueprint makes the place, the release
   task fills it (wrangler versions, with preview URLs and rollback); recheck DigitalOcean.
4. Encrypted remote state (NAS S3, a key per organisation in OpenBao) before the first real
   saved plan; OpenTofu 1.11+, ephemeral and write-only for secrets.
5. Pin blueprint versions per deployment, and providers through committed lock files; upgrades
   as reviewed changes.
6. No planning placeholders: plan a dependent after its dependency applies; generated
   Terragrunt units when parallelism, mocks or ordered destroy are first needed. Compare
   Atmos's stack YAML before freezing the deployment file's schema.
7. Approvals bound to the plan hash, with expiry, and destroy or replace always the person's.
8. Each organisation's tofu runs isolated (a container or user per organisation).
9. Drift checks by an anfsd rule; `pim destroy`, orphan listing and `import` in the first build's
   follow-up.
10. Contract tests (`tofu test`, mock providers, one suite per contract) beside `pim blueprint
    check`.
11. CI calling pim only later, for infrastructure changes, on a runner of ours in an isolated VM;
    Forgejo only if the repos leave GitHub.

Sources (fetched 2026-12-22): hashicorp.com/blog/a-new-vision-for-hcp-waypoint (2023-10-11);
github.com/hashicorp/waypoint (archived 2024-01-08); gruntwork.io/blog/terragrunt-1-0-released;
opentofu.org/blog/opentofu-1-11-0 (2025-12-09); github.blog/changelog/2025-12-16 (Actions
pricing) and theregister.com/2025/12/17 (the self-hosted charge postponed). The rest from
knowledge; Crossplane v2, Score, Kamal 2 and the DigitalOcean App Platform point unverified today.

## Preflight checks as the newcomer's guide (the person, 2026-12-22; proposed, not decided)

Where small blueprints shine: each declares checks that run before its plan, and the ui shows the
failures as the next step, so the deployment becomes a wizard.
- "Deploy my site" → static-site needs a zone: no `anfs/dns-zone` deployment for this hostname →
  "Create your zone first" (a prefilled form).
- The target needs `CLOUDFLARE_API_TOKEN`: the reference does not resolve → "Create a token with
  these scopes, put it in your password manager, then continue" (a guide link, the scopes listed).
  Secure from day one: the key is born in the vault, never pasted into a file.
- Shape to settle: checks declared in `blueprint.yml` (a dependency on another contract; a
  credential the target must resolve; a fact such as "the zone is active"), run by `pim check
  <deployment>`, each failure with its fix as an action link. The same checks give agents and CI
  a reason to stop that is not a failed plan.
