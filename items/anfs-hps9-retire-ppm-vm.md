---
type: item
id: anfs-hps9
title: "Retire ppm vm and ppm container"
kind: plan
state: ready
unit: machines
aka: [machines/10]
created: 2026-12-15
objective: "anfs-dev's `ppm vm` and `ppm container` retired: the round trips run from a `pmm.yml` (macOS) and a `compose.yml` (the Linux boxes) with plain `pmm`/`pcm` commands"
v1_status: "decided 2026-12-15 with the person; not started (after 09; run with the person present)"
---

# 10 — Retire ppm vm and ppm container

The fifth of the pmm plans (`../units/machines.md`, decided 2026-12-15), in anfs-dev; then `setup/07`.
Draft; the full spec after 09.

## Context

- `anfs-ydvw-review.md`, question 5 and "Test-shaped assumptions found".
- anfs-dev `packages/dev/` (`ppm vm`, `ppm container`, `roundtrip*`, `harness`), its
  `containers/anfs-test-{debian,fedora}` and `machines/` (the anfs-test-macos machine and image),
  its AGENTS.md.
- `anfs-sx8k-cli-parity.log.md` (what `ppm container` reads of pcm today).

## Scope

- The round trips' machines as project files in anfs-dev: a `pmm.yml` for the macOS box (07's
  keys, 09's `user_data`, the sources as volumes at `/src`) and a `compose.yml` for the Linux boxes
  (pcm's project file, 07).
- `roundtrip`, `roundtrip-macos` call `pmm up|exec|reset|down` and `pcm up|exec|snapshot|reset`
  directly; `ppm vm` and `ppm container` are removed, with a message naming the replacement for a
  while (open).
- anfs-dev's `machines/anfs-test-macos/machine.yml` (the one machine in any source) becomes the
  `pmm.yml`; whether `machines/` in sources stays at all is `../units/resources.md`'s open item.
- The `anfs work` variables (`PMM_SOCK_DIR`, ports, `ROUNDTRIP_SRC_ROOT`) keep working with the
  project files.

## What it changes

- anfs-dev: dev's commands, its AGENTS.md, the round-trip docs; the test boxes' definitions move.
- core: nothing, unless a pcm/pmm gap shows up (then a BACKLOG entry or a small fix there).
- ROADMAP's testing rules that name `ppm vm`.

## Decided (the person, 2026-12-15)

"All as recommended", every open point below:

1. **`harness` stays** (podman alone, so a broken pcm cannot break its own test).
2. **`ppm vm` and `ppm container` are removed at once**, no deprecation period.
3. **Machines stay a kind in sources** (`machines/<name>/machine.yml`, the catalog).
4. **Run with the person present**: the first plan since the suites went off that boots a VM.

## Open points (for the person)

1. **`harness`** (podman alone, so a broken pcm cannot break its own test): keep it beside the
   round trips, or retire it too?
2. **A deprecation period**: `ppm vm`/`ppm container` print the new command for a release, or go at
   once (the person and agents are the only users)?
3. **Machines in sources**: once anfs-dev's machine is a `pmm.yml`, no source holds a machine;
   keep `machines/<name>/machine.yml` as a catalog kind (02's question 8, `extends:` later) or
   drop it (`../units/resources.md`, "Open")?
4. **When**: the round trips need a VM to verify; this plan is the first to boot one since the
   suites went off. Run with the person present?
