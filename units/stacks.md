---
type: unit
id: stacks
objective: "anfs manages stacks — manifests of resources from the catalog applied to a target — so every non-trivial install, the toolkit's own included, is declared, repeatable and reversible"
state: active
---

ANFS is the Agent Native Full Stack: what anfs manages is stacks of resources from the
catalog. Every other top-level directory of a source is a kind, with its tool (`packages/` ppm,
`containers/` pcm, `machines/` pmm, `skills/` psm, `spaces/` wsm). This unit adds `stacks/`,
anfs's own kind. (Vaults were a kind here until `ovm/01` took them out: pvm left core as stack's
`ovm`, and a vault is not a kind of resource; `units/ovm.md`.)

(Vocabulary of 2026-12-22, [anfs-l2q6l](../items/anfs-l2q6l-catalog-vocabulary-g-definitions-become.md):
one item of the catalog is a *resource*, of a *kind*; from 2026-12-17 to 2026-12-22 it was a *definition*.)

Decided with the person, 2026-10-19.

## What a stack is

A manifest that declares resources to install onto a target. It names no target: the same stack
is applied to this host, a container or a VM.

```yaml
# stacks/rails/stack.yml (in lgat's source)
version: 0.2.0
description: LGAT's rails app and what it runs on
stacks: [lgat/base]                      # other stacks this one depends on, installed first
packages: [stack/ruby, stack/rails, stack/solana]
skills: [lgat/rails-conventions]
spaces:
  - lgat/: { status: installed }
containers:
  - core/anfs-ui: { status: running }
```

- **A directory, `stacks/<name>/stack.yml`**, as packages, containers, machines and images are,
  so a stack can carry a README or a hook beside it.
- **Keys are the kinds, the source's directories, plural.** Each is installed by its tool. A key's value is
  a list of `source/name` (the same strings the tools' lists print); an entry may be a map with
  `status:`.
- **`status:` is a string, per kind**, the same word the kind's list shows in its STATUS column:
  `running|stopped` for containers and machines, `installed|cloned` for spaces. Absent means the
  tool's default after install.
- **The order is anfs's, not the manifest's**: stacks it depends on, then packages, skills,
  spaces, containers, machines. Remove is the reverse.
- **A stack may depend on stacks**: `stacks:` lists them, resolved with the same layering rule as
  package dependencies (same or lower-priority source). A cycle is an error.
- **Use one for anything non-trivial**: an install that is repeated, or that spans more than one
  resource. The first is `system`, the toolkit itself.

## Commands

The stack is anfs's own kind, so it is at anfs's top level (the shape every tool has since
`../items/anfs-gizn-one-shape.md`):

```
anfs list                        STACK STATUS VERSION (source/name, installed|partial|-)
anfs show <stack>                its resources, resolved through its stacks, each declared vs actual
anfs install <stack>... [-t T]   apply; -t/--target: host (default), container:<name>, machine:<name>
anfs remove <stack>... [-t T]    reverse it: what it installed and nothing else holds
anfs path <stack>                its directory
anfs src install <source>...     what `anfs install <source>` does today
```

- `--build` installs only the kinds that belong in an image (packages, skills); the rest (spaces,
  containers, machines, statuses) is for when the box starts.

## Reversible

ppm's trackers record what a package put down, not why it was installed. So anfs keeps its own
record: `$ANFS_STATE_HOME/stacks/<source>/<name>.yml`, every resource the install touched, and
for each whether it was already there. `anfs remove` removes what this stack installed and that
nothing else holds: not another installed stack's, and not one that was there before.
`anfs remove system` is today's `anfs implode` (plus the bootstrap with `--all`).

## Targets

- `host`: this machine.
- `container:<name>`, `machine:<name>`: through `pcm exec` / `pmm exec`. anfs must be on the target
  first; when it is not, `install` bootstraps it there (`install.sh`, with the host's sources
  copied or mounted), as the round trips do by hand today.
- In a Containerfile a stack is applied the native way: `RUN anfs install <stack> --build`, with
  the rest at start (the entrypoint or a compose command). A pmm image's `anfs` provision step names
  a stack. Nothing in pcm or pmm re-declares resources; a stack is the one place.

## Plans

| # | Plan | What |
| --- | --- | --- |
| 01 | `01-stacks` | `stacks/`, the manifest, `anfs list\|show\|install\|remove\|path` on the host, the record, `--build`, `anfs src install` |
| 02 | `02-system` | `core/stacks/system`; `install.sh` ends with `anfs install system`; `core/anfs` depends on nothing but what anfs itself runs; implode is `remove system` |
| 03 | `03-container-manifest` | `container.yml` per container (version, description, upstream, memory); the hook bumps any resource's `<kind>.yml`; pcm's memory check |
| 04 | `04-boxes` | A box is a Containerfile + compose + a stack, or a pmm image whose `anfs` step names one; `-t container:\|machine:`; pcm validate's mount roots; the anfs-dev box replaces `ppm container` and `ppm vm` |
| 05 | `05-roundtrips` | The round trips become "a stack onto a target" |

Superseded by this unit: `../items/anfs-cbec-pmm-optional.md` (pmm is not in `system`),
`../items/anfs-wwsz-profiles.md` (a host's role is a stack that depends on stacks), `../items/anfs-t8hc-boxes.md`
(plan 04).

Later: the `stack` source is renamed, so `stack/...` and `stacks/` do not read alike.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-9mr4](../items/anfs-9mr4-boxes.md) plan, ready: Boxes: a stack applied to a container or a VM
- [anfs-xkgt](../items/anfs-xkgt-roundtrips.md) plan, ready: The round trips as "a stack onto a target"
- [anfs-b142](../items/anfs-b142-anfs-implode-refuses-while-a-source.md) bug, ready: anfs implode refuses while a source clone is dirty or ahead
- [anfs-6iad](../items/anfs-6iad-rename-the-source.md) idea, draft: Rename the `stack` source
- [anfs-hoy9](../items/anfs-hoy9-stack-obsidian-sync-test-failed-once-in.md) bug, draft: stack obsidian `init.bats`' sync test failed once in a full ovm-02 run (passed alone and in two…
- [anfs-zxqi](../items/anfs-zxqi-stack-op-is-stack-1password.md) idea, draft: stack/op is stack/1password
- [anfs-u7vhm](../items/anfs-u7vhm-telemetry-the-collector-s-spanmetrics.md) task, draft: telemetry: the collector's spanmetrics connector (request rate, errors, latency from traces)
- [anfs-x5367](../items/anfs-x5367-stm-install-anfs-cim-lab-stack-anfs.md) bug, draft: stm install anfs/cim-lab: stack anfs/system not found from extensions
- [anfs-wbk1o](../items/anfs-wbk1o-pmm-finds-no-installer-a-package-ships.md) bug, draft: pmm finds no installer a package ships in the package root; cim-lab lacks podman and pcm
- [anfs-cg77](../items/anfs-cg77-container-manifest.md) plan, done: `container.yml`, the hook for every resource, pcm's memory
- [anfs-ohgz](../items/anfs-ohgz-system.md) plan, done: `system`: the toolkit is a stack
- [anfs-x74c](../items/anfs-x74c-stacks.md) plan, done: Stacks: the manifest and anfs's commands on the host
- [anfs-1uv3](../items/anfs-1uv3-tests-failing-on-main-2026-10-22.md) bug, done: Tests failing on main (2026-10-22)
- [anfs-lwwy7](../items/anfs-lwwy7-fix-the-tests-failing-on-main-in-core.md) task, done: Fix the tests failing on main in core and stack, at their cause
- [anfs-vtxz](../items/anfs-vtxz-partly-done.md) idea, dropped: Partly done
- [anfs-bmyo](../items/anfs-bmyo-path-set-outside-the-env-band-bash-lc.md) bug, dropped: PATH set outside the env band: bash -lc has no solana, cargo-build-sbf or local gems
- [anfs-geo0](../items/anfs-geo0-stack-solana-source-build-no-agave.md) bug, dropped: stack/solana source build: no agave-install config.yml, so agave-install list fails
- [anfs-pcvv](../items/anfs-pcvv-stack-txtx-the-linux-arm64-source-build.md) bug, dropped: stack/txtx: the linux-arm64 source build fails on the supervisor_ui feature
- [anfs-9zu7](../items/anfs-9zu7-anfs-list-right-after-anfs-install-or.md) bug, dropped: anfs list right after anfs install or implode misses a source's rows until later
<!-- /dsm:items -->
