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
