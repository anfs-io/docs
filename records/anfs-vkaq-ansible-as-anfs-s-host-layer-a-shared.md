---
type: item
id: anfs-vkaq
title: "anfs's catalog: sources, resources and kinds, once and for all"
needs: 
name: signet
kind: plan
state: draft
unit_id: shqle1y94k
created_at: "2026-12-17T17:17:46+08:00"
generated: {by: claude-code, at: "2026-12-17T17:17:45+08:00"}
---

# anfs's catalog: sources, resources and kinds, once and for all

First titled "Ansible as anfs's host layer: a shared collection, a pmm provisioner, cim on top"
(unit machines): the question of where Ansible roles live opened the vocabulary question, which
the person decided 2026-12-17. The Ansible design is now slice (d) below.

## Spec

The person, 2026-12-17: anfs is the user level (ppm, pcm, wsm...); the host level is Ansible.
Like Packer + Ansible: an image (pmm) should be provisionable by an Ansible playbook, and those
playbooks/roles become a library anfs ships, used three ways: building images (pmm), configuring
real hosts (cim: today its playbooks and roles live inside the cim package,
`stack/packages/cloud-infrastructure-manager/home/.local/lib/cim/ansible/`, bootstrap for
debian/proxmox/pikvm/truenas: standalone, cim's own), and later a machine's provisioning.
Prompted by app-host's Docker Engine, installed by a raw shell step (anfs-470l): Docker Engine is
host-level (a root daemon, systemd, groups), so it belongs to a role, not a ppm package.

Questions for the design: where roles live in a source (a top-level `ansible/` as an Ansible
collection, `galaxy.yml`; one tool per top-level dir: which tool owns it); the pmm `yml`
provisioner (core AGENTS.md "Provisioners": a stack package stowing
`~/.config/pmm/provisioners/yml`, ansible declared as its software; ANFS_IMAGE_GUEST_* give the
ssh connection); how cim moves its roles into the shared collection; layering (a user source's
roles over stack's); testing roles (molecule? pmm boxes); what stays a shell step.

## Decisions

**Decided:** the person, 2026-12-22 ([anfs-l2q6l](anfs-l2q6l-catalog-vocabulary-g-definitions-become.md), the catalog unit's D2): a source provides a catalog of resources; one item is a *resource* (below: *definition*), of a *kind*; the `resources/` kind below is `blueprints/`. The 2026-12-17 text keeps its words.

### 2026-12-17: the catalog's vocabulary (decided by the person)

**Decided:** sources hold definitions of kinds; merged across sources they are the catalog.
Recorded as the unit's [D1](shqle1y94k-catalog.md#d1-the-catalogs-vocabulary-sources-the-catalog-definitions-kinds).

| Word | Means | Example | Replaces |
| --- | --- | --- | --- |
| source | a git repo (or local dir) added with `anfs src`, with a priority | `core`, `stack`, `rjayroach` | unchanged; the layering rule keeps its wording |
| the catalog | everything installable, merged across sources by priority | `anfs_catalog` in `resolve.sh`; the UI's Catalog page, later | "resources" as the umbrella |
| definition | one item in the catalog: what a source holds, not the thing itself | `stack/postgres`, `core/debian-13` | "a resource" |
| kind | a definition's type: a top-level directory of a source, with its tool | `packages/` (ppm) | "resource kind", "resource directory" |

The kinds and their tools:

| Kind | Tool | What |
| --- | --- | --- |
| `packages/` | ppm | user-level software and config |
| `skills/` | psm | agent skills |
| `spaces/` | wsm | workspaces |
| `containers/` | pcm | Compose services |
| `machines/` | pmm | VMs run from images |
| `images/` | pmm (builds them) | **promoted** out of `machines/images/`; Proxmox and cloud will consume them |
| `roles/` | applied by pmm (image build), cim (real hosts), cloud-init (first boot) | **new**: how a host is configured, the host-level twin of packages; Ansible roles first, any kind by file type as pmm's provisioners (`.yml`, `.sh`); cim's roles and playbooks (`stack/packages/cloud-infrastructure-manager/home/.local/lib/cim/ansible/`) move here |
| `resources/` | to come (cim runs tofu today) | **new**: things made outside this host by OpenTofu/Terraform or Pulumi: Proxmox VMs, cloud, DNS |
| `stacks/` | anfs | manifests of definitions applied to a target |

- **Not chosen**: "provisioners" as a kind (Terraform and Packer use "provisioning" for opposite
  things); a tool-named `ansible/` directory; renaming source to catalog; "infra".
- **ISOs are not a kind of definition**: entries in one `isos/isos.yml` per source, downloadable
  inputs images name; they stay as they are, owned by `iso` (anfs-e5o4 notes the entries shape).
  Docs say "ISO entries" where they said "the ISO catalogue".
- **"resource" had three meanings**: the umbrella (now the catalog / a definition), ppm's
  "Declared Resources" (a package.yml key another package's handler implements: renamed in slice
  (b)), and Terraform's. After the rename only the last remains, as the `resources/` kind.
- Other catalogs stay qualified and unaffected: dsm's *feature catalog* (a unit's table), the
  bus's *event catalog*, the website's *catalog* layer.

```mermaid
flowchart LR
  subgraph Sources["sources (anfs src, by priority)"]
    core[core]
    stack[stack]
    user[rjayroach]
  end
  Sources -->|merged by priority| Catalog[(the catalog)]
  Catalog --> D["definitions, by kind"]
  D --> packages --> ppm
  D --> skills --> psm
  D --> spaces --> wsm
  D --> containers --> pcm
  D --> machines --> pmm
  D --> images -->|built by| pmm
  D --> roles -->|applied by| R["pmm (build), cim (hosts), cloud-init (first boot)"]
  D --> resources -->|made by| T["tofu / Pulumi (tool to come; cim today)"]
  D --> stacks --> anfs
  ISOs["isos/isos.yml: entries, not a kind"] -.->|named by| images
```

## Plan

**Docs (done 2026-12-17, this item's commits):** the living documents use the new words; history
is kept. Inventory, docs and code (read-only): [anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.inventory.md](anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.inventory.md).

**Code, in slices** (each an item, chained by `after:`; core and stack AGENTS.md first so every
later slice is written in the new words):

| Slice | Item | Unit | What |
| --- | --- | --- | --- |
| (a) | [anfs-r353](anfs-r353-catalog-vocabulary-a-core-and-stack.md) | resources | core and stack AGENTS.md (and CLAUDE.md, READMEs) say source, catalog, definition, kind |
| (b) | [anfs-d0jy](anfs-d0jy-catalog-vocabulary-b-ppm-s-declared.md) | ppm | ppm's "declared resources" renamed in code, tests, docs, with the old names read for one release |
| (c) | [anfs-fxou](anfs-fxou-catalog-vocabulary-c-images-promoted-to.md) | machine-images | `images/` a top-level kind: pmm reads it, core's and stack's images move, `machines/images/` still read for one release |
| (d) | [anfs-xau0](anfs-xau0-catalog-vocabulary-d-the-roles-kind-pmm.md) | machines | the `roles/` kind, pmm's `.yml` (Ansible) provisioner, cim's roles and playbooks moved into it |
| (e) | [anfs-mnbg](anfs-mnbg-catalog-vocabulary-e-the-resources-kind.md) | deploy | the `blueprints/` kind (was `resources/`) and its tool, design only (reconciled with deploy's `targets/`, `deployments/`) |
| (f) | [anfs-eo6s](anfs-eo6s-catalog-vocabulary-f-the-ui-s-catalog.md) | cli | the UI's Catalog page; `anfs catalog ls\|search` (its first half, code saying definition, dropped by anfs-l2q6l) |
| (g) | [anfs-l2q6l](anfs-l2q6l-catalog-vocabulary-g-definitions-become.md) | catalog | definition becomes resource, the `resources/` kind `blueprints/`, in every governed repo and this store |

- **anfs-470l** (app-host, Docker Engine by a raw shell step) waits on (d): Docker Engine is
  host-level, so it becomes a role applied at the image's build; the shell step stays until then.
- **anfs-6do3** (pmm: an ISO image with an answer file, Proxmox): a new image; landed before (c)
  it is under `machines/images/` and moves with the rest.
- This item's first spec (above) is slice (d)'s input: where roles live (now `roles/`, not an
  `ansible/` collection dir), the `yml` provisioner, cim's move, layering, testing, what stays a
  shell step.
- anfs-6iad (rename the `stack` source, "`stack/` and `stacks/` read alike") is unchanged.

**Was needed from the person (decided below):**

1. **ppm's name for a declared resource.** Recommend **extension keys**: a package.yml key that
   an extension (a package's `~/.local/lib/ppm.d/<package>/`, already called its extension
   directory) handles; `ppm_ext_<key>`/`ppm_ext_<key>_remove`, the tracker's `extensions:`,
   `meta_add_extension`/`meta_extensions`, AGENTS.md "Extension keys". "Declared handlers" names
   the implementer, not what a package declares; "package extensions" reads as the directory.
2. **Which tool owns `roles/`.** Recommend **cim** (the host tool: `cim role ls|show|validate|apply`),
   with pmm's `.yml` provisioner and cloud-init consuming roles through the catalog; no new tool.
   The rule "one tool per kind" holds through cim; pmm is a consumer as wsm is of skills.
3. **Which tool owns `resources/`.** Recommend **the deploy unit's tool** (its name is open there,
   `pdm` a placeholder), its `targets/` and `deployments/` folded into `resources/` in (e); cim's
   tofu moves to it later. Until then the kind is a placeholder, and no source has one.
4. **Rename the unit `resources` to `catalog`.** dsm has no unit rename. Recommend yes, by hand
   in one commit (`git mv records/shqle1y94k-catalog.md records/shqle1y94k-catalog.md`, `dsm set <id> unit catalog` on
   its 11 items, the 12 files that link it), after (a): `resources` will name a kind. Or an idea for
   `dsm unit mv` first, if renames will recur.
5. **The ISO catalog's name.** `iso catalog ls|show|add|rm|update` and `anfs_iso_catalog*`
   (core, ~285 lines with tests) say "catalog" for the ISO entries, which are not the catalog.
   Recommend `iso entry ls|show|add|rm|update` (the docs say "ISO entries" already), in slice (a)'s
   wake, with `iso catalog` kept as an alias for one release; or leave it, as a qualified use like
   the feature catalog.

Found by the inventory: no package.yml in core, stack or anfs-dev uses a declared-resource key
(the only handler is a test stub), so (b) changes no package; and anfs-dev's hooks define
`meta_resources` in the umbrella sense, a name core's ppm uses for (2): (b) and (f) part them.

**Decided:** the person, 2026-12-17 (answers to the open questions):
- `roles/` and `resources/` have **no owning tool**: they are shared libraries of definitions that
  several tools apply, as skills are linked by psm and wsm, and repos listed by wsm. Roles: pmm
  (images, VMs) and cim (cluster hosts) both apply them, neither owns them. Resources: ctm
  (tenant resources on a Proxmox cluster), a Cloudflare tool, others. Proposed shape (to confirm
  in slice (d)/(e)): core's shared library finds, lists and validates them (`lib/anfs/`, `anfs
  role|resource ls/show/validate`, as anfs owns `stacks/`), and each consumer applies them; the
  "one tool, one top-level directory" rule gains this exception.
- `iso catalog` is renamed `iso entry` (the old name an alias for one release).
- Open still: ppm's declared-resource keys (explained to the person; rename or remove), and the
  unit rename resources → catalog.

**Decided:** the person, 2026-12-17 (the last open questions):
- ppm's declared-resource keys are **removed**, not renamed: no package uses the pattern any more
  (anfs-d0jy becomes the removal; `meta:` stays for metadata other tools read).
- **No top-level `anfs role` / `anfs resource` commands**: roles and resources are handled as
  sub-commands of the tools that apply them (pmm, cim for roles; ctm, a Cloudflare tool for
  resources), as `wsm skill install` and `wsm repo ls` are wsm's; how the shared lookup is
  factored (a `lib/anfs/` library) is slice (d)/(e)'s design.
- The unit `resources` is renamed **catalog** (done: records/shqle1y94k-catalog.md, its items' `unit:`).
