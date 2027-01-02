---
type: item
id: anfs-0bw53
title: "Completion of catalog resources: one kernel walk (anfs_complete_kind) for every tool"
kind: plan
state: done
unit_id: 88snwjneq8
created_at: "2026-12-22T17:34:18+08:00"
generated: {by: claude-code, at: "2026-12-22T17:33:40+08:00"}
---

# Completion of catalog resources: one kernel walk (anfs_complete_kind) for every tool

## Spec

`ppm cd <TAB>` broke when sources moved to `sources/<org>/<source>` (kernel 20c7823 fixed ppm alone) while `wsm cd` and `pcm cd` kept working. The suspicion: every tool finds and completes its resources with its own code. Checked: the `cd` half is already one code path, the completion half is not.

- `cd`: every tool's shell wrapper calls `_anfs_cd` (anfs's `sh/10-lib/anfs.sh`), which runs `<tool> [word] path <arg>`; each `path` resolves through the kernel resolver (`anfs_find`, `anfs_catalog`). One code path; no layout in it.
- Completion: each `complete_<kind>` walks the sources itself. Four tools glob `$ANFS_SOURCES_HOME/*/*/<kind>/*`, hard-coding the checkout layout (what broke ppm). The resolver-based ones each shape their own output.

### Inventory

| Tool | cd (`<tool> path`) | Completion of its kind | Layout it assumes |
|---|---|---|---|
| ppm | `_anfs_cd` → `ppm path` → `anfs_find packages` | `complete_package`, `_package_spec`: glob `sources/*/*/packages/*/`; `complete_source`: glob `sources/*/*/` | org two above `packages/` (fixed only in 20c7823); every checkout, listed or not; bare name from explicit orgs too |
| pcm | `_anfs_cd` → `pcm path` → `anfs_catalog containers` | `complete_service`, `_service_spec`: glob `$PCM_CONTAINERS_HOME/*/` + `sources/*/*/containers/*/compose.yml` | org two above `containers/` |
| pmm | `_anfs_cd` → `pmm path`, `pmm image path` → `anfs_catalog machines`, `images` | `complete_machine`, `_machine_spec`, `complete_image`: globs incl. the old `machines/images/`; `complete_source`: glob `sources/*/*/`, default label hard-coded `anfs` | org two above the kind; `anfs` as the default source's label |
| psm | `_anfs_cd psm ""` → config dir (no resource) | `complete_address`: glob `sources/*/*/skills/*/SKILL.md`, `<org>/<name>` only | org two above `skills/` |
| anfs (stacks) | `anfs path` → `anfs_find stacks` | `complete_stack`: `anfs_sources` + `anfs_list` (ids only) | none (resolver) |
| vrm | none | `complete_release`: `anfs_res_list` (names only) | none (resolver) |
| hrm | none | `complete_person`: `_people_load` (resolver, its own status loop) | none |
| dvm | none | `complete_device`: `_dev_load` (resolver, its own status loop) | none |
| rsm | none | `complete_report`: `_rs_defs` (resolver, unshadowed names) | none |
| pim (extension) | none | `complete_blueprint`, `_target`: `pim_rows` (resolver, ids only) | none |
| wsm | `_anfs_cd` → `wsm path` (installed spaces under the root) | `complete_spec`: `anfs_sources spaces` + its own `find` (nested names, prefixes) | none (the resolver's dirs); nested kind |
| ovm, cim, chorus, remotefs, gem-local (extensions) | own `path` (vaults, mounts, gems) | their own records, not catalog kinds; ovm's `complete_spec` asks `wsm __complete` | n/a |

Finding: the `cd` half is shared; completion of catalog kinds is ten implementations, four of them hard-coding `sources/<org>/<source>/<kind>`, the rest re-deriving shadowing and explicit sources each their own way (bare names offered or not, `<org>/<name>` offered or not).

### Plan

- Kernel, `distro/lib/anfs/resolve.sh`: `anfs_complete_kind <dir> [marker [local name, local dir [old dir]]]` loads the kind and prints its candidates from `anfs_list`'s own walk: `<org>/<name>` for each, `<name>` once for each a bare name reaches (auto organisations; the local origin's by name only). `anfs_complete_origins` (`<org>/`, what install takes) and `anfs_complete_sources` (`<org>` for a default source, `<org>/<label>` else, checked out only). File names only, no YAML.
- Speed: the walk's cost is `gitsrc_collect` (yq over the source lists, about 100 ms). During completion it keeps its view in `$ANFS_CACHE_HOME/sources-view`, keyed by the exact content of the lists it read, so it is never stale.
- Every tool's `complete_<kind>` calls them with only its kind (and marker, local origin): ppm, pcm, pmm, psm, anfs, vrm, hrm, dvm, rsm; pim in extensions. A test per tool: completion offers `<org>/<name>` for the `sources/<org>/<source>` layout.
- Left as they are: wsm's `complete_spec` (a nested kind: prefixes and mounts, which `anfs_list` does not walk; already on the resolver's dirs), and completions of state (installed records, snapshots), not of catalog kinds.

## Result

Done in anfs-io/system 3626042 and anfs-io/stack 39a1bb3, as planned, plus iso (its `isos/` catalogs walked by `anfs_complete_load isos`) and pmm's `complete_size` (the kind's directories). An explicit organisation's resources are now offered by their full name only, as they resolve; pmm's machine names (`<org>-<name>`) stay offered for every organisation.

Timings, `time <tool> __complete <cmd> ''`, best of five on the MacBook, before and after:

| Command | Before | After |
|---|---|---|
| ppm cd | 79 ms | 84 ms |
| pcm cd | 172 ms | 162 ms |
| pmm cd | 81 ms | 78 ms |
| pmm image cd | 76 ms | 73 ms |
| psm install | 44 ms | 42 ms |
| anfs path (stacks) | 175 ms | 70 ms |
| vrm show | 154 ms | 46 ms |
| hrm show | 146 ms | 41 ms |
| rsm show | 155 ms | 46 ms |
| iso pull | 49 ms | 49 ms |

Tests: a completion test for the `sources/<org>/<source>` layout in resolve, iso, stacks, pcm, pmm, psm, vrm, hrm, dvm, rsm and pim; ppm's names.bats one kept.

Not changed: wsm's `complete_spec`, for the nested spaces (it already walks the resolver's directories). Some `sources/*/*` globs outside completion remain (tool.sh, link.sh, events.sh).
