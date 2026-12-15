---
type: item
id: anfs-ghi1
title: "The machine file in Compose's terms; pcm's project files"
kind: plan
state: done
unit: machines
aka: [machines/07]
created: 2026-12-15
objective: "pmm.yml in Compose's terms (with project networks as Compose has them), and pcm gets project files the same way — a compose.yml found upward, `pcm init`, `-a`, instances `<project>/<name>`"
v1_status: "done (2026-12-15: core 43d1cad, anfs-dev 8dd0fe6; log.md)"
---

# 07 — The machine file in Compose's terms; pcm's project files

The second of the pmm plans (`../units/machines.md`, decided 2026-12-15). Draft: objective, scope and
open points; the full spec is written when 06 is done.

## Context

- `anfs-ydvw-review.md`, questions 2, 3 and 8 (a Compose-shaped `pmm.yml`; shares at guest
  paths; catalog vs file, `extends:` later).
- `anfs-dk9y-cli-open.md`, "Decided": `init` for both, pcm's project files, `-a`.
- `../units/resources.md`, "Decided (2026-12-15)": networks leave sources; a `pmm.yml`'s `networks:`
  follow Compose.
- core AGENTS.md, pmm's "Projects: a pmm.yml" and "Networks (Linux)"; `lib/pmm/project.sh`,
  `lib/pmm/network.sh`; pcm's `lib/pcm/sources.sh`, `compose.sh`.
- `anfs-1il8-lookup.md` — the lookup library both tools' catalogs now use.

## Scope

**pmm.yml in Compose's terms.**
- `machines:` as Compose's `services:`; Compose's key names where the meaning is the same: `image`,
  `volumes` (short syntax `anfs-ghi1-machine-file.md:/work:ro`, the guest path real: qemu mounts at it, tart links it after
  boot), `ports`, `environment`, `profiles`, `depends_on`, `networks`, `x-` extensions; pmm's own
  keys (`cpus`, `memory`, `disk`, `gui`, `provision`) kept, named as pmm names them.
- The project's name is its directory's (Compose's), not `<dir>-<hash>`.
- A source's `machine.yml` takes the same keys (one parser, as today).

**Networks** (decided 2026-12-15).
- Networks leave sources: `machines/networks/` and `~/.config/pmm/machines/networks/` go; a host's
  networks are pmm's config or `pmm network create`.
- A `pmm.yml`'s top-level `networks:` are the project's own, made with it and prefixed by the
  project (Compose's `<project>_<name>`); `external: true` names a host network.
- pmm's separate network loader (`load_networks`, outside the lookup library) goes with them.

**pcm's project files.**
- A `compose.yml` found from the current directory upwards (as `pmm.yml`, short of `$HOME`), `-f`
  to name one; pcm's keys under `x-pcm`, so `podman compose` still runs it.
- The project's name is its directory's; instances `<project>/<name>`; sources' containers stay
  the catalog (a plain name in a project: the file's service first, then the catalog's, as pmm).
- `pcm init` writes a starter; `-a` widens `list`/`ps` to everything, as pmm's.
- Any Compose project is a pcm project.

## What it changes

- pmm: the file's keys (`shares:` → `volumes:`, `interfaces:` → `networks:`, ...), the project
  identity (existing projects' machines are found under a new name), network definitions dropped.
- pcm: a new origin (the project file) beside the catalog; `-a`; `init`; a project's service
  names in `list`, `ps`, `show`.
- Docs: core AGENTS.md (pmm projects, networks, pcm), the `pmm-images` and `pcm-containers`
  skills, `pmm help`'s topics.

## Decided (the person, 2026-12-15)

"All as recommended", every open point below:

1. **Old keys: a clean break.** `shares:` and `interfaces:` are no longer read; `pmm validate`
   (and so `up`) names the new key (`volumes:`, `networks:`).
2. **Project identity: Compose's rule.** A project is its directory's name; a top-level `name:`
   overrides it (as Compose's). Machines made under the old `<dir>-<hash>` names show in `pmm ps
   -a` (and `pmm list -a`) and get a one-time adoption step to their new name.
3. **pcm's project volumes are separate from the catalog's**, prefixed by the project (Compose's
   way): a project's `postgres` never shares data with the catalog's.
4. **A project file (the local origin) may depend on anything in the catalog**
   (`x-pcm.depends_on`, 06's rule: it is the highest origin).
5. **No `depends_on` between pcm and pmm** for now (`items/anfs-9mr4-boxes.md`, later).

## Open points (for the person)

1. **Old keys**: accept `shares:`/`interfaces:` for a while with a warning, or a clean break (the
   only `pmm.yml` files are the person's and anfs-dev's)? Recommended: clean break, a `validate`
   error naming the new key.
2. **Project identity**: the directory's name alone (Compose) means two `app/` directories collide
   (Compose has the same; `-p`/`name:` override). Machines made under today's `<dir>-<hash>` names:
   migrate, or leave as orphans for `pmm rm`? Recommended: Compose's rule plus `name:`; orphans.
3. **pcm's project instances and the shared runtime**: today a name is one compose project and one
   `$PCM_VOLUMES_HOME/<name>`; a project's `postgres` beside the catalog's needs its own
   (`<project>_postgres`). Confirm a project's services never share volumes with the catalog's.
4. **`x-pcm.depends_on` from a project file**: the project is a new, highest origin; by 06's rule
   it may depend on anything in the catalog. Confirm.
5. **`depends_on` across tools** (a machine on a container, or the reverse): not now
   (`items/anfs-9mr4-boxes.md`), as decided 2026-12-12?
