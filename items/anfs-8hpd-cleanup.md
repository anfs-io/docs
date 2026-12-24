---
type: item
id: anfs-8hpd
title: "Cleanup after the inventory"
kind: plan
state: done
unit: catalog
alias: [resources/02]
created: 2026-12-13
objective: "Fix the doc/code mismatches and list the pre-anfs residue the inventory found"
v1_status: "done"
---

# 02 — Cleanup after the inventory

From `01-inventory/inventory.md`, "Observations". Mechanical; no decision of the resources review
depends on it, and none of the review's open questions is settled here.

## In the repos (core, stack; on branches, fast-forward merged)

1. `core/AGENTS.md` (~1373) says pcm, pmm and psm have the implicit `local` source: only pcm and
   pmm do. Say what psm does today (its `~/.config/psm/*.yml`, after the sources). psm's origins
   are an open question of the review: describe, don't redesign.
2. psm's `builtin` repo (`example.yml`, psm's AGENTS.md section): no code reads it. Remove it from
   the docs and the example.
3. `stack/AGENTS.md` says ventoy adopts the iso group (`anfs_iso_cli`); it does not. If adopting is
   the one call the docs describe and ventoy's tests pass, adopt it; otherwise correct the doc.
4. `~/.config/anfs/system.list`: its header says it is a stow link; it is a plain file. Find which
   is meant (core/anfs's package, the code that writes it) and make header and behaviour agree.
5. `anfs src list`'s `provides` omits `isos` (not in `GITSRC_DIRS`): add it, with its test.

Each with the package's version bumped and its named tests run (`timeout`, `</dev/null`).

## On this machine (listed, not deleted)

The pre-anfs residue: `~/.config/pim/`, `~/.config/pcm/{registry.yml,system.list}`,
`~/.config/ppm/{ppm.conf,system.list}`, `~/.config/ventoy/isos.yml`,
`~/.config/chorus/{hubs.d,repos.d}`, `~/.local/share/pcm/sources/core`, `~/.local/share/psm/*`,
`~/.local/state/wsm/{installed,stow,workspaces}`, and any other dangling link under `~/.config`,
`~/.local/{bin,lib,share,state}` into a path that no longer exists. For each: what it is, that no
current code reads it (grep core and stack), and whether it holds anything a person wrote. The
result is `anfs-8hpd-cleanup.residue.md` here and a script `residue-remove.sh` the person reviews and runs; nothing
is deleted by the agent.

## Not here

Unused-but-implemented references (stack `skills:`/`machines:`, wsm `depends:`, machine
`profile:`, `interfaces[].network`) and the two lookup libraries: the review decides them.
