---
type: item
id: anfs-1il8
title: "One lookup library"
kind: plan
state: done
unit: machines
aka: [machines/06]
created: 2026-12-15
objective: "One lookup library and one rule for every kind's definitions — a tool's local origin first, then the sources in priority order; the same name in two sources, the higher wins (ppm's layering stays ppm's); a dependency resolves in the same or a lower source"
v1_status: "done"
---

# 06 — One lookup library

The first of the pmm plans (`../units/machines.md`, decided 2026-12-15); the resources review's
recommendation 4, decided the same day (`../units/resources.md`).

## Context — read these first

- `anfs-3yf4-inventory.inventory.md` — section 0 ("Two lookup libraries"), the summary
  rows "Lookup library", "Same name in two sources", "Dependency between definitions".
- core `packages/anfs/home/.local/lib/anfs/resolve.sh` — `anfs_sources`, `anfs_find`,
  `anfs_resolve` (ppm, wsm, stacks, onboard, move).
- core `packages/anfs/home/.local/lib/anfs/catalog.sh` — `catalog_load`, `catalog_canon`, ... (pcm,
  pmm images and machines).
- core `packages/pcm/home/.local/lib/pcm/{sources,deps,validate,remove,run}.sh` — `canon` on
  `x-pcm.depends_on`.
- core `packages/pmm/home/.local/lib/pmm/{sources,image-sources,image,settings}.sh`.
- core AGENTS.md, "Source Precedence".

## Today

| | resolve.sh | catalog.sh |
| --- | --- | --- |
| Users | ppm, wsm, stacks (and onboard, move) | pcm, pmm (images, machines) |
| A local origin | none | first (`local`, index 0) |
| Same name in two sources | every match is a layer, unless `ANFS_RESOLVE_FIRST=true` (wsm) | the higher wins, the rest are listed shadowed |
| A dependency | same or lower source | pmm `from:`: same or lower; pcm `x-pcm.depends_on`: the highest match anywhere |

## The rule

1. **Origins, in order**: the tool's local origin when it has one (pcm's
   `$PCM_CONTAINERS_HOME`, pmm's `$PMM_MACHINES_HOME`/`$PMM_IMAGES_HOME`), then the sources holding
   the kind's directory, in priority order. A source whose alias is the local one is ignored, with a
   warning.
2. **The same name in two origins: the higher wins**; the others are shadowed (listed, never
   resolved by the bare name). `source/name` names exactly that one.
3. **Layering is ppm's alone**: ppm asks for every layer (`ANFS_RESOLVE_LAYERS=true`); nothing else
   does.
4. **A dependency resolves in the dependent's origin or a lower one**, bare or qualified. pcm's
   `x-pcm.depends_on` follows it; the implicit dependencies pcm adds itself (the active proxy, an
   edge) are host settings, not a definition's, and are not held to it.

## Implementation

- `resolve.sh` takes catalog.sh's functions; `catalog.sh` is deleted.
  - `anfs_sources <dir> [<local alias> <local dir>]` fills `ANFS_SRC_NAMES`, `ANFS_SRC_DIRS` (the
    source's root; empty for the local origin) and `ANFS_SRC_KDIRS` (the directory holding the
    names: `<root>/<dir>`, or the local dir).
  - `anfs_catalog <dir> <marker> <local alias> <local dir>`: `anfs_sources` with a local origin
    and the marker file a definition holds (`ANFS_RESOLVE_MARKER`).
  - `anfs_find` reads `ANFS_SRC_KDIRS`; a name of one segment unless `ANFS_NAME_NEST`.
  - `anfs_resolve`: the first match unless `ANFS_RESOLVE_LAYERS=true` (replaces
    `ANFS_RESOLVE_FIRST`, the old default inverted).
  - From catalog.sh, renamed: `anfs_id <spec> [min]`, `anfs_source_index`, `anfs_source_kdir`,
    `anfs_dir <id>`, `anfs_ids` (every definition, shadowed included), `anfs_effective_ids`.
- ppm sets `ANFS_RESOLVE_LAYERS=true` (`lib/ppm/sources.sh`), as onboard.sh's package order;
  wsm drops `ANFS_RESOLVE_FIRST`; move.sh reads the new switch; skill.sh keeps `ANFS_SRC_KDIRS`
  with the other two arrays.
- pcm and pmm load through `anfs_catalog`; their wrappers (`canon`, `svc_dir`, `img_dir`, ...)
  call the new names; pmm's profiles read `ANFS_SRC_KDIRS`.
- pcm: `dep_canon <service> <spec>` resolves a declared dependency from the service's own origin
  down; every place that resolved a dependency with `canon` (deps, validate, remove, run, inspect)
  uses it.
- psm and iso: only if trivial (else BACKLOG).
- Docs: core AGENTS.md ("Source Precedence", the pcm and pmm sections naming catalog.sh, the
  testing list), anfs.env's variable list, the anfs-tool skill.
- Versions: anfs, ppm, wsm, pcm, pmm bumped.

## Tests

- `packages/anfs/tests/resolve.bats`: catalog.bats's cases moved in (local first, the reserved
  alias, canon, min, ids), plus: first wins by default, `ANFS_RESOLVE_LAYERS` keeps every layer.
  `catalog.bats` removed.
- The named suites that touch the switch: ppm's `layered-deps.bats`, wsm's (spaces' dependency
  order), `anfs/tests/stacks.bats`, `move.bats`, `settings.bats`, `onboard` if any.
- pcm's and pmm's bats suites are off (ROADMAP: agents do not set `ANFS_TESTS_PMM_PCM`); their
  lookup is covered at the library, and checked by hand under a temp HOME.

## Verification

- `grep -r catalog_ packages/` finds nothing; `catalog.sh` is gone.
- The named suites pass, or fail exactly as on main.
- A source container depending on a bare name a higher source alone has is refused by `pcm
  validate`; the lgat→stack dependencies of today (twenty → postgres, valkey) still resolve.

## Behaviour changes

Listed in `anfs-1il8-lookup.log.md`.
