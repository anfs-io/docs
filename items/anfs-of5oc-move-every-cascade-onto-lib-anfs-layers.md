---
type: item
id: anfs-of5oc
title: "Move every cascade onto lib/anfs/layers.sh, one tool at a time, no change in behaviour"
kind: task
state: draft
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T07:45:15+08:00"}
---

# Move every cascade onto lib/anfs/layers.sh, one tool at a time, no change in behaviour

The person (2026-12-23): file it and start it. anfs-5pzvj found ten cascades (its table) and moved organization show and wsm show onto the library; the rest (tool settings, ppm layers, pmm image from:, psm highest-source-wins, the catalog and stacks, dsm stores, wsm roles) move one tool at a time, each with its output unchanged, and the five-layer order (machine defaults, organisation, ancestors, space, machine overrides: anfs-1msga) where a cascade has those layers; show names each value's layer.

## Log

- 2026-12-23 config.sh (tool settings) on layers.sh: kernel 15d7c64. Each settings file two layers (commented below active), lower layers' files lowest (core's lowest), linked, local, env; FROM the winning layer's kind. Every tool's `config list` (text, --json, --export), `config get` of each name and `anfs config list --all` byte for byte unchanged here; config.bats, layers.bats and the config tests of tsm, wsm coordinator, setup unedited, passing; `anfs tool check` no new finding. Cost: one yq per non-empty layer (`anfs config list --all` 0.3s to about 0.6s).
- 2026-12-23 dsm's stores (docs and register up the space tree) on layers.sh: kernel dd69736. A default layer (register: the top's docs), then one layer per distance up the tree, the farthest first, the space's own (up.0) highest: one yq a level, not a space. `dsm store list/spaces/show`, `notice list`, `counts` (text and --json, five directories) and the stores cache byte for byte unchanged; notices, counts, records, refs, store-migrate bats unedited, passing; `anfs tool check` no new finding.
- 2026-12-23 skipped: ppm's layers (a file whole from the highest layer, made as links at install with skip lists across the run: no document is merged, `ppm show` and `ppm check` already name each file's layer); pmm's `from:` (no merge: each key read from a fixed image by its own rule, root-only or child-only; the one fallback, build.cpus/memory/disk, child's else root's else pmm's, is read only by build and image test, which nothing here may run); psm's highest-source-wins (resolve.sh's anfs_find, the catalog's lookup, split into winner and shadowed by resource.sh: a lookup, not a merge, whose shadowed list the library does not keep; it moves with the catalog).
- 2026-12-23 wsm's roles (docs and register up the space tree) on layers.sh: kernel b33ba91. `_roles_up`, as dsm's: a default (register: the top's docs), a layer per distance up, the space's own highest; computed once a process, forgotten by `_spaces_reset`; `_role_of` reads it (reference and code stay own only). `wsm role ls`/`role show` (each role, each space), `wsm show` of every space and `wsm ls` (text and --json) byte for byte unchanged here (bar repos' ahead counts other sessions moved); roles.bats, coordinator.bats and the migrate tests unedited, passing; `anfs tool check` unchanged. This machine has no role: entries left, so roles.bats is the proof of the tree cases.
- 2026-12-23 not started: the catalog (resolve.sh) and stacks (stacks.sh), held for anfs-x11ls's stm step, not on kernel main yet (b33ba91). They are next once it merges.
