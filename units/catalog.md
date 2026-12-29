---
type: unit
id: catalog
objective: "A clear rule for what an anfs source holds as a kind of resource in the catalog, and where every tool's resources come from, so no tool has a split brain (sources vs its own local dir vs an outside registry)"
state: active
---

# catalog

(This unit was `resources` until 2026-12-17: renamed by the person, since `resources` now names the Terraform/Pulumi kind.)

The catalog: what sources hold, and the words for it. Since 2026-12-22 (D2 below) a source
provides a catalog of *resources*: *the catalog* is everything installable, merged across sources
by priority; a *resource* is one item in it; every resource has a *kind*, a top-level directory of
a source, each with its tool. The kind made outside this host (OpenTofu/Terraform, Pulumi) is
`blueprints/`. From 2026-12-17 to 2026-12-22 (D1) one item was a *definition* and that kind was
`resources/`; before 2026-12-17 this unit said *resource* for both. The dated text below keeps
the words of its day.

The person (2026-12-13): machines and machine profiles as first-class resources may be an overreach;
tools differ in whether they have a top-level kind (skills, ISOs, containers, machines...); some
have a split brain (psm: skills from sources, local, and npx). Step back and settle what sources
and tools should inventory before pmm's plans go on.

## Today (to be confirmed by the inventory, 01)

| Source directory | Tool | Also defined outside sources |
| --- | --- | --- |
| `packages/` | ppm | - |
| `containers/` | pcm | `~/.config/anfs/tools/pcm/containers` (local) |
| `machines/` (+ `images/`, `networks/`, `profiles.yml`) | pmm | `~/.config/anfs/tools/pmm/machines` (local); a project's `pmm.yml` |
| `skills/` | psm | local configs; remote repos through npx |
| `spaces/` | wsm | a space's `skills:` pull from npx |
| `stacks/` | anfs | - |
| `isos/isos.yml` | anfs (iso) | `~/.config/anfs/isos.yml`; products' release feeds |

## Proposals (for discussion)

**A test for a top-level kind.** A thing earns a directory in a source when all four hold:
1. it is a definition (versioned, shareable, for many machines), not state or settings;
2. it has a lifecycle on a machine: install/remove, tracked, with a status;
3. layering means something (a higher source overriding a lower one is useful);
4. other things name it (`depends:`, stacks, `from:`, `extends:`).

First reading: packages, containers, skills, spaces, stacks, images pass; `profiles.yml` (pmm's
setting), machine definitions in sources (nothing but the test box names them), the ISO catalog
(reference data, no lifecycle) probably fail; networks borderline.

**One rule for origins.** A tool's definitions come from sources only, its own local directory
counted as the implicit `local` source. An outside origin (npx, brew, an OCI registry, a release
feed) is something a definition points to, never a parallel catalog: a skill definition says "from
npx repo X", as a compose file names an image and a package's `brew:` a formula. One list per tool,
one resolution, and "where did this come from" is always a file to open.

## Recommendations after the inventory (2026-12-13; to decide with the person)

1. **Top-level kinds stay**: packages, containers, skills, spaces, stacks, images (each passes the
   test, or would once named).
2. **Become pmm's settings or a project's**: `profiles.yml` (pmm config, shipped by core/pmm, a
   person's in `~/.config/anfs/tools/pmm/`); machine definitions in sources (dropped: machines live in a
   project's `pmm.yml`; anfs-dev's test box becomes a `pmm.yml`); networks (a `pmm.yml`'s
   `networks:`, as Compose's, plus `network create`; none are defined in any source).
3. **The ISO catalog** is reference data images name: kept in sources as data, not a kind with a
   lifecycle; its local file moves beside its settings (`~/.config/anfs/tools/iso/`).
4. **One lookup library and one rule** for every kind: a local origin first where the tool has one,
   then sources; same name in two sources shadows (the higher wins), except ppm's layering (the one
   kind that uses it); a dependency resolves in the same or a lower source everywhere (pcm's
   `x-pcm.depends_on` changes). `resolve.sh` and `catalog.sh` become one.
5. **psm has one origin**: skills are definitions in sources (and local); a remote skill is a
   definition pointing at its repo (`skills/<name>/skill.yml: {from: npx:mattpocock/skills}`), not
   psm's own `~/.config/anfs/tools/psm/*.yml`; psm records what it installed. A space's `skills:` names skills
   (which may point at a remote), not npx repos directly.
6. **Stack tools' own config is not a resource** (vsm, ovm, cim...): fine as it is; vsm
   writing into a source checkout is flagged for vsm's review (secrets/04).
7. **A cleanup plan**: the doc/code mismatches and pre-anfs leftovers the inventory lists.

## Plans

1. `01-inventory` — every tool, every origin of its definitions, how each resolves, what is state or
   config instead (an agent gathers; facts only).
2. Then: the test and the rule applied per tool, decided with the person; the rule into core
   AGENTS.md; follow-on plans per tool (pmm's machines/03-06 rewritten against it; psm's origins).
3. `02-cleanup` — the inventory's doc/code mismatches fixed, the pre-anfs residue listed with a
   removal script for the person (recommendation 7; done 2026-12-13).
4. `03-skills` — live source skills, npx for the rest, scope from who asks, psm's record (done 2026-12-14 but step 5, package skills, which waits; log.md has open questions).
5. `04-install-state` — should psm record installs the way ppm does? ppm's trackers judged (placement
   good, intent and durability missing), a common record contract and claims vocabulary proposed
   (review, 2026-12-14; decisions for the person at its end).
6. `05-records` — `by:` in every tool's record, ppm removing from its tracker, prune, safe writes
   (ready, 2026-12-14).

## Decided (2026-12-13)

- **Profiles are pmm's settings**, not a resource kind: core/pmm ships the standard shapes in its
  config (`~/.config/anfs/tools/pmm/`), a person's own beside them; `machines/profiles.yml` leaves the sources.

- **Skills (2026-12-14):** a source's skill is live, linked as its whole directory into every place
  it is installed (user scope, a space, a harness's folder), never copied and never through npx;
  every other skill is npx's, wrapped by psm, which links any address naming a source skill
  instead. No local skills directory: skills are developed in a source, like packages. Whoever asks
  sets the scope (the person's user source, a space, perhaps a package, `psm install` by hand); psm
  records every install. Plan `03-skills`.

- **The scope rule (2026-12-14):** definitions live in sources (or a tool's `~/.config/<tool>`, or
  a project file); scope comes from who asks. Host: cim/Ansible and host packages (networks,
  bridges). User: a stack (`stack.yml`). Space: `space.yml`. Project: a `compose.yml`/`pmm.yml` in
  any directory. **`space.yml` and `stack.yml` reference, never define**, alike for every kind
  (packages, skills, containers, machines, spaces). Instances are named by scope (`postgres`,
  `<space>/postgres`, `<project>/postgres`).
- **Machines stay in sources** as reusable definitions (a Postgres configured a certain way, a
  surfpool box), as containers do.
- **Profiles** are YAML: core/pmm ships `~/.config/anfs/tools/pmm/profiles.yml`; a larger host adds
  `profiles.local.yml` beside it, merged by name; `stack/machines/profiles.yml` goes.
- **pcm and pmm** share commands where the meaning is the same and never hide the underlying
  thing (machines/03-05).

- **Records (2026-12-14):** all of `04-install-state`'s recommendations: `by:` in each tool's
  record decides removal (`hand`, `stack:<id>`, `dep:<pkg>`, `package:<pkg>`); ppm removes from its
  tracker, gains `prune` and a dependents guard; `lib/anfs/record.sh` for safe writes, a lock and
  claims (not a shared schema); space skills stay wsm's. Plan `05-records`.

## Open, with findings

- **Machines in sources** (recommendation 2): the person is not yet sure they go.
- **Networks are host-scoped.** Findings: the host setup is already its own package,
  `core/pmm-network` (Linux: libvirt, dnsmasq, qemu's bridge helper, one sudo). A `nat`/`isolated`
  network is a libvirt network pmm makes on the host, shared by every machine whose
  `interfaces:` names it; a `bridged` one is only the name of a bridge the host already has (pmm
  never makes one). `pmm network create` already makes one with no definition, as `podman network
  create` does. No network definition exists in any source, and none could be portable: a subnet
  or bridge name depends on the host and its LAN. pcm went the same way earlier (6da0fa4):
  `registry.yml`'s declared network became a host setting, `PCM_SHARED_NETWORK=dev-net`, made on
  demand. Proposal: networks leave sources; a host's networks are its pmm config (or `pmm network
  create`), and a `pmm.yml` follows Compose: its `networks:` are the project's own (made with it,
  prefixed by the project), and `external: true` names a host network.
- ~~Recommendations 3, 4 and 6~~ and the networks proposal: decided 2026-12-15 (below).

## Decided (2026-12-15)

- **The ISO catalog (3)** is reference data, not a kind with a lifecycle: entries stay in sources
  (`<source>/isos/isos.yml`), images name them; `iso` stays in core/anfs (pmm, ventoy and cim use
  its store); the local catalog moves from `~/.config/anfs/isos.yml` to `~/.config/anfs/tools/iso/`. "Good
  enough for now", to review later (BACKLOG).
- **One lookup library (4)**: `resolve.sh` and `catalog.sh` become one; a tool's local origin
  first, then sources in order; the same name in two sources, the higher wins (ppm's layering
  stays ppm's alone); a dependency resolves in the same or a lower source (pcm's
  `x-pcm.depends_on` changes). Built 2026-12-15: `items/anfs-1il8-lookup.md` (core 6ca4f4b); psm
  and iso still to move (BACKLOG).
- **Stack tools' own config (6)** is not a resource; as it is.
- **Networks** leave sources: a host's networks are its pmm config or `pmm network create`; a
  `pmm.yml`'s `networks:` follow Compose (the project's own, prefixed; `external: true` names a
  host network).

## Decisions

### D1. The catalog's vocabulary: sources, the catalog, definitions, kinds

*Decided 2026-12-17 by the person; its words replaced by D2 (2026-12-22).* Recorded and planned in [anfs-vkaq](../items/anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md).

| Word | Means | Example |
| --- | --- | --- |
| source | a git repo (or local dir) added with `anfs src`, with a priority | `core`, `stack`, `rjayroach` |
| the catalog | everything installable, merged across sources by priority (`anfs_catalog` in `resolve.sh`) | the UI's Catalog page, later |
| definition | one item in the catalog: what a source holds, not the thing itself | `stack/postgres`, `core/debian-13` |
| kind | a definition's type: a top-level directory of a source, with its tool | `packages/` ppm |

The kinds: packages (ppm), skills (psm), spaces (wsm), containers (pcm), machines (pmm),
**images** (out of `machines/images/` to the top level; pmm builds them), **roles** (new: how a
host is configured, the host-level twin of packages; Ansible first; applied by pmm at an image's
build, cim on real hosts, cloud-init at first boot), **resources** (new: things made outside
this host by OpenTofu/Terraform or Pulumi: Proxmox VMs, cloud, DNS), stacks (anfs).

Not chosen: "provisioners" as a kind, a tool-named `ansible/`, renaming source to catalog,
"infra". ISOs are not a kind: entries in a source's `isos/isos.yml`, owned by `iso`, as they are.
After the rename "resource" means only the last kind; ppm's "declared resources" get a new name.

### D2. The catalog's vocabulary: sources, the catalog, resources, kinds

*Decided 2026-12-22 by the person.* Planned in [anfs-l2q6l](../items/anfs-l2q6l-catalog-vocabulary-g-definitions-become.md); replaces D1's words.

| Word | Means | Example |
| --- | --- | --- |
| source | a git repo (or local dir) added with `anfs src`, with a priority | `core`, `stack`, `rjayroach` |
| the catalog | the resources a source provides; merged across sources by priority, everything installable (`anfs_catalog` in `resolve.sh`) | the UI's Catalog page, later |
| resource | one item in the catalog: what a source holds, not the thing itself | `stack/postgres`, `core/debian-13` |
| kind | a resource's type: a top-level directory of a source, with its tool | `packages/` ppm |

The kinds: package, container, skill, space, machine, image, role, blueprint, stack (and the
read-in-place kinds since: people, devices, reports, releases). **blueprints** (`blueprints/`,
design only, anfs-mnbg) are things made outside this host by OpenTofu/Terraform or Pulumi
(Proxmox VMs, cloud, DNS); D1 called them `resources/`. A clean cut: no aliases. "Resource" in
its other senses (compose's `deploy.resources`, a Terraform resource inside a blueprint, an HTTP
resource) stays as it is.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-8uxg](../items/anfs-8uxg-install-state.md) plan, ready: Install state: ppm's trackers, psm's record, and who asked
- [anfs-zfmk](../items/anfs-zfmk-psm-s-npx-reads-an-unverified-key.md) idea, draft: psm's npx `version` reads an unverified key
- [anfs-vkaq](../items/anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md) plan, draft: anfs's catalog: sources, resources and kinds, once and for all
- [anfs-y5g4](../items/anfs-y5g4-contracts-and-consumers-what-a.md) plan, draft: Contracts and consumers: what a resource publishes, who uses it (a catalog 'used by')
- [anfs-w3tnj](../items/anfs-w3tnj-every-repository-has-one-stable-id-names.md) idea, draft: Deferred: every repository has one stable id; names like core and stack become labels
- [anfs-tq2dn](../items/anfs-tq2dn-the-definition-standard-typed-folders.md) plan, draft: The resource standard: typed folders, priority, from:, install by address; psm's engine shared
- [anfs-ox8dn](../items/anfs-ox8dn-hrm-people-as-source-definitions-a-space.md) plan, draft: hrm: people as source resources, a space's seats, identity resolution, then invite and revoke
- [anfs-ujoh1](../items/anfs-ujoh1-a-curated-rated-catalog-of-skills-and.md) idea, draft: A curated, rated catalog of skills (and other resources) for subscribers: which layer owns it
- [anfs-kgb74](../items/anfs-kgb74-the-catalog-as-a-hosted-app-on-anfs-io.md) idea, draft: The catalog as a hosted app on anfs.io, released by vrm and deployed by pdm: dogfooding both
- [anfs-y3w6q](../items/anfs-y3w6q-evaluate-microsoft-apm-vs-anfs-package.md) plan, draft: Evaluate: Microsoft APM vs anfs package, psm and the harness adapters (gaps, lift, incorporate)
- [anfs-pydub](../items/anfs-pydub-one-organisation-one-repo-anfs-dev-and.md) plan, draft: One organisation, one repo: anfs-dev and anfs-admin merge into anfs-io/.anfs
- [anfs-eg9ko](../items/anfs-eg9ko-pin-and-upgrade-channels-the-machine-s.md) plan, draft: Pin and upgrade: channels, the machine's pins, anfs upgrade, and the ui's automatic-upgrade switch
- [anfs-xjqse](../items/anfs-xjqse-sources-in-a-space-and-at-the-machine.md) idea, draft: Sources in a space and at the machine: the words and space.yml's keys, after XDG and node settings
- [anfs-3l4nz](../items/anfs-3l4nz-psm-s-pmm-s-vrm-s-stm-s-and-agm-s-files.md) plan, draft: psm's, pmm's, vrm's, stm's and agm's files read around them: core, wsm, fleet, rsm, rpi-imager
- [anfs-xd0jk](../items/anfs-xd0jk-publishers-apart-from-operation-anfs.md) plan, draft: Publishers apart from operation: .anfs private, published package repos public, subscribed alone
- [anfs-gglym](../items/anfs-gglym-third-party-software-anfs-installs.md) task, draft: Third-party software anfs installs pinned and checked: curl scripts, npx skills, mise tools, images
- [anfs-mh1cm](../items/anfs-mh1cm-what-each-repository-holds-anfs-the.md) plan, draft: What each repository holds: .anfs the organisation, sources definitions, spaces instances
- [anfs-3yf4](../items/anfs-3yf4-inventory.md) plan, done: inventory
- [anfs-8hpd](../items/anfs-8hpd-cleanup.md) plan, done: Cleanup after the inventory
- [anfs-6jk9](../items/anfs-6jk9-skills.md) plan, done: Skills: live source skills, npx for the rest
- [anfs-h33f](../items/anfs-h33f-records.md) plan, done: Records: who asked, removal from the record, safe writes
- [anfs-bamt](../items/anfs-bamt-core-s-test-29-fails-on-main.md) bug, done: core's `iso.bats` test 29 fails on main
- [anfs-aw87](../items/anfs-aw87-git-terminal-prompt-0-on-source-clone.md) bug, done: GIT_TERMINAL_PROMPT=0 on source clone and update
- [anfs-r353](../items/anfs-r353-catalog-vocabulary-a-core-and-stack.md) plan, done: Catalog vocabulary (a): core and stack AGENTS.md say catalog, definition, kind
- [anfs-z9y5](../items/anfs-z9y5-authentik-bind-user-seeding-cnfs-kgf1-s.md) task, done: authentik bind: user= seeding (cnfs-kgf1's spec) and group= for tenants
- [anfs-qalpi](../items/anfs-qalpi-authentik-production-ready-2026-11-base.md) plan, done: authentik production-ready: 2026.11, Base URL, confidential clients, MFA setting
- [anfs-l2q6l](../items/anfs-l2q6l-catalog-vocabulary-g-definitions-become.md) plan, done: Catalog vocabulary (g): definitions become resources, the resources kind becomes blueprints
- [anfs-8f6o](../items/anfs-8f6o-ppm-a-resource-handler-s-seed-counts-as.md) idea, dropped: ppm: a resource handler's seed counts as installed
<!-- /dsm:items -->
