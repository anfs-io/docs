---
type: item
id: anfs-5pzvj
title: "One core library for layered settings and policies with provenance (layers.sh), adopted"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-23T06:55:46+08:00"
generated: {by: claude-code, at: "2026-12-23T06:27:03+08:00"}
---

# One core library for layered settings and policies with provenance (layers.sh), adopted

## The request (the person, 2026-12-23)

Extract one core library for layered settings and policies with provenance, and adopt it. When
documents, settings and policies cascade there should be one consistent way, as `anfs
organization show` did yesterday: the merged view, each value's layer named in a comment. `wsm
show marketing` shows "Recorded at install: coordinator: claude hooks (space.yml: claude hooks)"
although marketing's space.yml says nothing (the value is wsm's built-in default), which is not a
merge and misleads.

## The cascades today (Claude, 2026-12-23)

Kernel and extensions, surveyed with `rg -L` from ~/spaces/anfs. Layers lowest first.

| Cascade | Layers | Merge rule per key | Provenance shown |
| --- | --- | --- | --- |
| `anfs organization show/list` (lib/anfs/sources.sh, gitsrc_collect) | default (the tool's list), org (organization.yml), machine (machine.yml); implied | override per key; sources union (org's order, then default's, then machine's); organisations ordered by priority; a name that is not the org's own refused | a `# <layer>` comment per value; LAYER column in list |
| Tool settings (lib/anfs/paths.sh, config.sh) | the commented default in `<tool>.env`, its active line, `<tool>.local.env`, the environment; a lower layer's copy of the file (`layer`) | override per name; `*_HOME` and ANFS_WORK refused in files | `config list` FROM (env, local, shipped, default, layer) |
| ppm's package layers (lib/ppm, resolve.sh) | every source with a package of the name, by priority | union of files, a file whole from the highest layer; package.yml not merged | `ppm show` a section per layer; `ppm check` layer column |
| pcm (no `from:`) | sources by priority; `x-pcm.overrides:` compose files; `.env.schema`, `.env`, `local.env`, environment | a container whole from the highest source; overrides deep-merged by compose; env override per name | `pcm list` FROM, status shadowed; `pcm show` shadowed_by, also_in |
| pmm image `from:` (lib/pmm/image.sh) | the chain from the root image to the child | root-only keys (distro, iso, user...; a child's warned); build.cpus/memory/disk the child's else the root's; timeouts the child's only; provision steps by build, each image its own | `pmm image show` the chain; nothing per key |
| psm skills (resource.sh) | sources by priority | a skill whole from the highest source | install's "shadows"; `psm ls -a` status shadowed |
| wsm nested spaces (`_roles_load`, `_role_of`) | the space, its ancestors, a default | docs and register only: the nearest that has one; mcp:, skills:, links: never inherited | `wsm role ls` FROM (own, the ancestor's id, default) |
| wsm `coordinator:` and `anfs:` | wsm's built-in default (coordinator: claude), the machine's WSM_ANFS, space.yml | override; the space's coordinator: read whole | none for the value; show's "Recorded at install" named space.yml for wsm's default (the bug) |
| Catalog (resolve.sh), stacks (stacks.sh) | sources by priority; a stack's stacks: first | the highest source whole, two in one organisation refused; stacks union of resources | SOURCE column, status refused; `anfs show <stack>` FROM |
| dsm docs stores (stores.sh) | the space, up the tree; register falls back to the top's docs | the nearest; `--up` a union of stores | each row's store |

## The library (Claude, 2026-12-23)

`distro/lib/anfs/layers.sh` in anfs/kernel, on yq. The caller adds its layers, lowest first,
with `anfs_layers_add <name> [--file F | --json J] [--label L] [--at PATH]` (a missing file
states nothing; --at mounts a layer at a path, an organisation's organization.yml at
.organizations.acme). It declares rules with `anfs_layers_rule <pattern> merge|override|replace|union|refuse`
(a pattern is a yq path, `*` one key). By default a map's keys merge and a scalar or a list is
the highest layer's. `replace` takes a map whole, `union` takes a list's items once each, and
`refuse` means a layer may not change a value a lower one stated. Then it calls
`anfs_layers_merge`.

Every value keeps its layer. A value no layer states is `anfs_layers_imply`'s (`implied`, or a
label). A tool's built-in default is a layer of its own, the lowest. A null states nothing.

Output comes three ways. `anfs_layers_yaml` prints the files' shape with `  # <label>` after each
value. `anfs_layers_json` prints `{"values", "provenance": {<yq path>: <layer>}, "layers":
[{name, label, file}]}`. `anfs_layers_get <path>` gives one value and its layer.

A caller whose merge has rules of its own hands its values to `anfs_layers_set <path> <json>
<layer>` and prints through the library. sources.sh's order by priority is one such merge. Layer
`-` puts a value in the JSON only, and `anfs_layers_note` adds a comment on a key.

The coordinator cascade (anfs-1msga: the organisation's policy, the ancestors' spaces) is more
layers below the space's in wsm's `_policy_merged`. A `refuse` or `replace` rule takes whatever
the policy decides, and nothing of that policy is built here.

## Adopted (Claude, 2026-12-23)

- `anfs organization show` prints through the library. Its output is unchanged: organization.bats
  passes unedited, and the real machine's text and --json are byte for byte main's.
- `wsm show` has a Policy section: `coordinator: claude  # wsm's default` when space.yml says
  nothing, `# space.yml` when it does. `anfs:` is the same, or `# WSM_ANFS (wsm.local.env)` /
  `(the environment)`. --json `merged` is the library's object.
- The drift check is a separate section, "Recorded at install, against the policy now". It
  reads `coordinator: claude hooks (the policy: claude hooks)` and `anfs: unset (space.yml's
  anfs: unset, the adapter takes WSM_ANFS)`.
- detail.sh: `anfs_block --text T` (the YAML shown, the JSON parsed from the value).
- Docs: core AGENTS.md "Cascades: one library", lib/anfs's list, wsm's keys table; wsm README;
  the anfs-tool skill's rule.

Not on it yet, each with its own provenance column: config.sh, wsm's roles, ppm's layers, pmm's
`from:`, stacks, the catalog. Each moves when it is next changed.

Merged into anfs/kernel main at 9e7e423 (edc34bc the library and organization show, 9e7e423
wsm show), not pushed. Tests: layers.bats, detail.bats, organization.bats unedited, sources.bats,
source.bats, and wsm's suite (coordinator.bats a new show test; manage.bats's keys list gains
`merged`; `policy` stays another tool's key, roles.bats). `anfs tool check` on anfs and wsm: no
new finding.
