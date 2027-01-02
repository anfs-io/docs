---
type: item
id: anfs-vkbjd
title: "ppm validate: no cycles in depends, and a tool calls only the packages it declares"
kind: task
state: draft
unit_id: 6uto690puj
created_at: "2026-12-24T11:41:46+08:00"
generated: {by: claude-code, at: "2026-12-24T11:41:46+08:00"}
needs: person
name: snow
---

# ppm validate: no cycles in depends, and a tool calls only the packages it declares

Found today (2026-12-25): agm calls anfsd's library while anfsd depends on agm, and nothing noticed: agm never declared `depends: anfsd`, and ppm's install resolver has no cycle detection (only implode handles a cycle, by removing the rest in any order).

Two rules, in the validate family (anfs-g2buy: `ppm validate package`, and across packages `ppm validate installed` or a source-wide form):
1. The `depends:` graph across a source's packages (and the installed ones) has no cycle; a cycle is a fail row naming the loop.
2. A package's executables and libraries call or source only tools and libraries of packages it declares in `depends:` (core's always). A ratchet like ownership.sh and layering.sh: lands with today's violations listed in an allow file, each with its item, then worked down.

Starts after the validate family's step 1 (core's group, ppm's `validate package`).

## Log

### 2026-12-24

- Built: the depends cycle check and the calls ratchet (anfs/kernel 5d0fc6b7, f5259545; anfs/extensions bffbb51); debts in anfs-1jel4
  - Cycle check: `ppm validate package` (kernel lib/ppm/validate.sh `_ppm_v_cycles`), not `validate installed`: a cycle is a property of the manifests, caught where they are written and before install (the resolver cannot order one); the graph is every source's packages, the installed ones among them (a package no source has any more has no manifest to read). A `depends` row per package: ok, or fail naming the shortest loop. A bare dependency on its own name is the package's other layers (rjayroach/tsm on tsm): no edge. Today: 104 ok, no cycle (agm does not declare anfsd, so its cycle is invisible to depends; the calls ratchet shows it).
  - Calls ratchet: kernel `tests/calls.sh` + `tests/calls.bats`, `.calls-allow` in kernel (17) and extensions (5): 22 entries; core's pre-commit piece runs it beside layering and ownership. A hit is an undeclared package's tool in a command's place, by its path or through `anfs_tool_bin`, or any other package's library (`anfs_lib_dir`, `.local/lib/<name>`; Q5). Core's layer is everyone's.
  - Violations by package (call = undeclared, library = loads another's; item that removes it):
    - core (distro/): anfs calls anfsd and wsm; lib/anfs/events.sh loads nats's bus.sh; lib/anfs/stacks.sh calls psm (anfs-1jel4)
    - ppm: lib/ppm/upgrade.sh calls psm (anfs-1jel4)
    - agm: loads anfsd's library and probes anfsd's anfs-bus (anfs-1e99h); lib/agm/runs.sh and upgrade.sh load nats's bus.sh (anfs-1jel4)
    - anfsd: anfs-bus calls pcm (anfs-1e99h); anfs-bus and anfs-inbox load nats's bus.sh (anfs-1jel4)
    - nats: bus.sh calls dvm (anfs-1jel4)
    - vrm: vrm and lib/vrm/release.sh call dsm (anfs-1jel4)
    - wsm: calls agm and psm (anfs-1jel4)
    - claude (extensions): agm.d hook calls wsm; wsm.d hook calls wsm and anfsd's anfs-inbox (anfs-1jel4)
    - firstmate (extensions): calls wsm (anfs-1jel4)
    - pim (extensions): calls wsm (anfs-1jel4)
  - Q5's dsm part: `meta.keeps.library` gone from dsm's package.yml (nothing outside dsm loads it: checked across kernel, extensions, runtime, sdk); README and dsm.sh say so.
