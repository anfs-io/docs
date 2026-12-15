---
type: item
id: anfs-arsm
title: "The commands, and space.yml's stanzas"
kind: plan
state: done
unit: machines
aka: [machines/08]
created: 2026-12-15
objective: "The commands decided in 04 — `pmm logs`, pcm's `provision` renamed `bind`/`unbind`, `pmm init` on the new file — and space.yml's unused features dropped, with its `machines:`/`containers:` reference stanzas"
v1_status: "done (decided 2026-12-15 with the person; built 2026-12-15: log.md)"
---

# 08 — The commands, and space.yml's stanzas

The third of the pmm plans (`../../machines.md`, decided 2026-12-15). Draft; the full spec after 07.

## Context

- `../04-cli-open/plan.md`, "Decided (the person, 2026-12-15)".
- `../../wsm-spaces/06-review/review.md`, §4 ("unused features") and decision 5 (drop them before
  pmm adds a stanza).
- `../../resources.md`, the scope rule (2026-12-14): `space.yml` and `stack.yml` reference, never
  define.
- core `lib/pcm/provision.sh`, `deps.sh` (the hook), `lib/pmm/project.sh` (`pmm init`), wsm's bin.

## Scope

**pmm logs.** `pmm logs <machine> [-f]`: the console log pmm already writes (boot, cloud-init);
its help says that is what it shows, not the guest's journal.

**pcm bind / unbind** (the service-binding term: Cloud Foundry, OSB, the Kubernetes Service Binding
spec).
- `pcm provision <consumer> <dep>` → `pcm bind <consumer> <dep>`; `pcm deprovision` → `pcm unbind`.
- `x-pcm.depends_on`'s hook files: `provision` → `bind`, `deprovision` → `unbind`
  (`<service>/bind`, `<service>/unbind`), the env it leaves (`PCM_<NAME>_*`) unchanged.
- `provision` stays pmm's: configuring inside the guest.

**pmm init** on 07's file: writes a starter `pmm.yml` in Compose's terms (it exists today for the
old keys).

**space.yml.**
- Drop the unused features (review §4, decision 5): `depends:`, `files:`, `links:` `platforms`, a
  stack's `spaces:`, the `skills:` map form (each removed from wsm, its docs and tests, with a
  validate error naming what replaces it, if anything).
- Add `containers:` and `machines:` as references (names or `source/name`, as a stack's lists),
  installed and removed with the space: `pcm install`/`pmm up` by the space, claimed as
  `space:<id>` in each tool's record (`by:`, resources/05).

## What it changes

- pcm: two commands renamed, the hook files renamed in every source's containers (stack:
  postgres, valkey, ...; anfs-dev's), the `pcm-containers` skill.
- pmm: a new `logs`; `init`'s output.
- wsm: keys removed (spaces in rjayroach, lgat, cnfs, anfs-dev, anfs-admin, rws checked first);
  two stanzas; dropping `depends:` also drops wsm's use of `anfs_resolve` (06).

## Decided (the person, 2026-12-15)

"All as recommended", every open point below:

1. **`pcm provision` → `bind`/`unbind`: a clean rename, no alias.** The hooks already in sources
   (core and stack: the postgres-type containers' `provision`/`deprovision` files) are renamed in
   the same plan; `x-pcm.depends_on`'s hook key is `bind:`.
2. **`unbind` only on `pcm remove`.** `pcm down` keeps the data and the credentials.
3. **space.yml: drop each feature a search of the spaces shows unused**; `depends:` too, decided
   by that search.
4. **A space only declares machines and containers** (references, never definitions); starting
   them stays explicit (`pmm up`, `pcm up`).
5. **`pmm logs` on tart shows pmm's own run log**, and its help says so (qemu: the console log).

## Open points (for the person)

1. **The old names**: `pcm provision` kept as a hidden alias for one release, or removed at once
   (it is pcm's internal hook as much as a command)? And old hook files in other people's sources:
   refuse with a message naming `bind`, or read both for a while?
2. **`unbind` on `pcm remove`**: today remove runs the dependency's deprovision hook; same with
   unbind (yes, recommended), and also on `pcm down`? (no, recommended: down keeps the binding).
3. **Which unused features have a user** after all: the review found none on this Mac; the other
   machines' spaces are not known. Confirm the list, especially `depends:` (anfs-dev's spaces).
4. **A space's machines**: started on `wsm install` (as containers would be) or only declared
   (`wsm up`)? A VM is heavier than a container. Recommended: declared; `pmm up` in the space starts
   them.
5. **`pmm logs` for a tart guest**: tart has no serial console log; show what pmm has (its own run
   log) and say so, or refuse?
