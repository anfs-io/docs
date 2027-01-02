---
type: item
id: anfs-hps9
title: "Retire ppm vm and ppm container"
kind: plan
state: dropped
unit_id: vyc5p2ov6a
created_at: "2026-12-15T08:39:29+08:00"
closed_at: "2026-12-29T15:40:29+08:00"
objective: "anfs-dev's `ppm vm` and `ppm container` retired: the round trips run from a `pmm.yml` (macOS) and a `compose.yml` (the Linux boxes) with plain `pmm`/`pcm` commands"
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
  `pmm.yml`; whether `machines/` in sources stays at all is `../units/catalog.md`'s open item.
- The `anfs work` variables (`PMM_SOCK_DIR`, ports, `ROUNDTRIP_SRC_ROOT`) keep working with the
  project files.

## What it changes

- anfs-dev: dev's commands, its AGENTS.md, the round-trip docs; the test boxes' resources move.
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
   drop it (`../units/catalog.md`, "Open")?
4. **When**: the round trips need a VM to verify; this plan is the first to boot one since the
   suites went off. Run with the person present?

## Log

### 2026-12-29

- state: done → dropped (claude)
- Dropped before 0.52.0 (the person, 2026-12-29: old history, not worth carrying): done in passing by another item's commits (see the log)

### 2026-12-24

- state: ready → done (claude-code)

- Done in passing by anfs-fzo46 (claude-code, 2026-12-24; anfs/anfs c86901a, kernel 7c0fa2c9,
  merged, not pushed): `ppm container`, `ppm vm` and `ppm user` deleted at once. The boxes stay
  this source's resources (`containers/anfs-test-*`, `machines/anfs-test-macos`), run by pcm and
  pmm themselves; an install in one is `install.sh --sources /src` (anfs/anfs AGENTS.md). The
  round trips already called podman (`tests/harness`) and pmm directly, and moved to anfs/anfs's
  top-level `tests/` (e20e962). The project files this plan named (`pmm.yml`, a `compose.yml` of
  the boxes) were not made: the resources serve.
