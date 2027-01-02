---
type: item
id: anfs-384f5
title: "The host's data by noun: every resource a person names a root of its own, tools/ for internals"
kind: plan
state: draft
unit_id: v2w88ouq21
blocked_by_ids: [anfs-61j5z]
name: planet
created_at: "2026-12-27T17:26:37+08:00"
generated: {by: claude-code, at: "2026-12-27T17:26:29+08:00"}
---

# The host's data by noun: every resource a person names a root of its own, tools/ for internals

**Needs the person:** 

The person (2026-12-27), looking at `~/.local/share/anfs`: `jobs`, `sources`, `spaces` and `tools`
sit side by side, so wsm's spaces, psm's sources and agm's jobs are named at the root by what they
are, while pmm's machines, images and snapshots, pcm's volumes and container sources, and cnfs's
apps are under `tools/<tool>/`, named by who keeps them. "spaces" reads well, as "machines" and
"containers" would: the two rules are out of step. (`work/`, empty, the old `agm work`'s, made by
no code on main: removed.)

The same rule venture decided for the document store (anfs-pfjaa Q1: a part per kind of document,
named by its noun, not directories named by tool) and the grammar's (anfs-gptfs Q28: a command is
a noun), applied to the host's data.

Today (`anfs path list`, the paths register, anfs-61j5z): roots `data.spaces`, `data.sources`,
`data.jobs`, and `data.tools` for everything else (`tools/pmm/{machines,images,keys,snapshots}`,
`tools/pcm/{sources,volumes}`, `tools/cnfs/apps`, `tools/wsm/space.schema.yml`).

What is there today (2026-12-27), against the kinds register (`anfs kind list`):

| Today | What it is | Its kind |
|---|---|---|
| `tools/pmm/machines/vm-mac` | a machine's disks | machines (resource, pmm) |
| `tools/pmm/snapshots` | a machine's snapshots | machine-snapshots (state of a machine) |
| `tools/pmm/images/debian-13/arm64` | a built image | images (resource, pmm) |
| `tools/pmm/keys/debian-13` | the key baked into an image | none: part of its image |
| `tools/pcm/volumes/postgres` | a container's data | none: part of its container (containers, resource, pcm) |
| `tools/cnfs/apps` (empty) | cnfs's rails package's | none: no kind declares apps |
| `tools/pcm/sources/core` (a clone, 2026-09) | legacy, before sources | none |
| `tools/psm/{cnfs,services,skills}` (2026-03, -09) | legacy | none |
| `tools/{anfsd,nats}/<version>`, `anfs-ui/bundle`, `wsm/space.schema.yml`, `agm/coordinator.md` | a tool's own files | internals |

A resource's **definition** is in its source (`sources/<org>/<label>/<kind>/<name>/`, read by the
catalog as `<org>/<name>`); what is under `~/.local/share/anfs` is an **instance's data** (disks,
volumes, a built image). `spaces` is no kind in the register (wsm declares none): a gap.

Asked (replacing the first three) and withdrawn: the person's layout below replaces 1-7.

## The person's layout (2026-12-27): by organisation

Not a root per kind with the organisation inside (`machines/<org>/...`), but the organisation
first: beside `sources/` and `tools/`, a directory per organisation, holding a directory per kind
it uses (spaces, jobs, machines, containers), made as its kinds need them, a template. `cd` into an
organisation and everything it runs is in view; nothing of two organisations can clash (jobs
included); an organisation is removed, backed up or moved (to a fleet node) as one directory.

```
~/.local/share/anfs/
  sources/<org>/<label>/          what an organisation publishes: definitions, used by any org
  organizations/<org>/            what an organisation runs here
    spaces/<path>/                its root space; subspaces inside, as today
    jobs/<job>/                   its jobs, each job's own instances inside
    machines/<name>/              disks, snapshots/
    containers/<name>/            volumes/<volume>/
  tools/<tool>/                   a tool's own files
```

The coordinator's points: the name "runtime" is taken twice (anfs's Go repository, the space's
`runtime` clone; XDG's runtime directory), "organizations" is the register's kind (the namespaces
every address names); the split is published (sources) against run (organizations); an instance
lives in the organisation that runs it, which may not be its definition's (lgat running
anfs/postgres); a built image is a definition's artifact, gigabytes, used by every organisation's
machines, so by the definition, not the user; a job's number (its ports, 9292+100n) stays
host-wide.

Asked (answered below):

8. The layout by organisation above: `organizations/<org>/<kind>/...` beside `sources/` and
   `tools/`, each organisation's directories made as its kinds need them (the register gives each
   kind's directory). Rec: yes.
9. Its name: `organizations` (the kinds register's), not `runtime`. Rec: organizations.
10. Published against run: `sources/<org>` holds what an organisation publishes, `organizations/
    <org>` what it runs; an instance is in the organisation whose space declares it, its
    definition's address (`anfs/postgres`) recorded in it. Rec: yes.
11. A service several organisations use on one host (today one postgres, valkey and telemetry for
    every app): a) each organisation runs its own; b) one organisation runs it (the one whose space
    declares it, the person's own for this Mac's) and the others name it by its address
    (`rjayroach/postgres`) in their declarations. Rec: b; a when tenancy needs it (rws).
12. Built images by their definition, rebuildable: `~/.cache/anfs/images/<org>/<name>/<arch>`;
    the key baked in today moves to the machine made from it. Rec: yes.
13. Jobs under their organisation, a job's number host-wide. Rec: yes.
14. Carried from 4-7: `spaces` and `organizations` kinds in the register (sources is one); the
    legacy (`tools/pcm/sources/core`, `tools/psm/...`) removed on its own go once checked; the note
    to cnfs on `tools/cnfs/apps`; the last move, settled with fleet's nodes and tailor's job
    instances in view, then one `anfs migrate` step per tool, no compatibility links, run by the
    person. Rec: yes.

**Decided:** (the person, 2026-12-27) y all: Q8-14 as recommended (organizations/<org>/<kind>/...,
the name organizations, published against run, a shared service run by one organisation and named
by address by the others (each its own where tenancy needs it), built images by definition in the
cache, jobs under their organisation with a host-wide number, Q14's carry-overs). And: the
coordinator may stop containers, machines and services to make the migration clean and quick.

## Log

### 2026-12-28

- planet-2 follow-up: migrate counts Finder's litter as empty; the claude step follows a linked projects folder
  planet-2's real run moved everything but exited 1 at validate's layout row: ~/.local/share/anfs/spaces held only
  Finder's .DS_Store. Job planet-followup, merged ff to main (live), job removed:
  - kernel 5a273416: anfs_migrate_empty (nothing but .DS_Store, and ._ files on macOS) and anfs_migrate_rmdir (such
    a directory removed with its litter); used by anfs_migrate_move (an empty target, the parent left), validate's
    layout rows (the old roots, the jobs cache warning) and wsm's, agm's and pcm's steps for their old roots. Tests:
    core migrate.bats (two new), wsm migrate-step.bats (one new).
  - extensions 892393d: the claude step follows a projects folder that is a link (before the folders): its directory
    read from the folder it names by the link's key; that folder renamed to the link's new key (merged into one there
    already) and the link dropped when its own directory is gone (this host's case); when its own directory is there
    or moved, the link takes the new key, naming it (by its new name). The by-name fallback (cwds another spelling,
    or a long session's first 20 lines elsewhere): each moved place read once, six deep (was four), links to
    directories too (a space's links to the sources), a key two paths share no one's. Tests: claude migrate.bats
    (five new).
  Suites: claude migrate.bats 12/12, core migrate.bats 10/10, wsm migrate-step 6/6, agm migrate 5/5, pcm migrate 7/7,
  pmm migrate 4/4, core migrate-host 3/3; kernel ownership, layering, calls clean. wsm migrate.bats (space.yml blocks)
  fails 1 and 4, as on main. Clean-up: the 6 orphan job scratch folders under ~/.cache/anfs/jobs and the folder
  removed; validate's layout row now ok (the tools/* legacy warnings and the cim playbooks left for the person).
- planet-2.sh run 1 stopped at its plan check (nothing moved; the merges to planet-2 done, services stopped): the claude step skips a projects folder that is a link. This host's anfs/technical folder was a link to the older -spaces-anfs-dev folder, whose sessions' first cwds are ~/spaces/anfs-dev. Fix on this host: the link replaced by the folder it names, then the script again. To do: the claude step follows a projects link (renames its target, drops the link), with a test.
- phase 1 done live: pcm's volumes moved after the stale PCM_VOLUMES_HOME export was fixed; planet-2 rebased, planet-2.sh hardened
  planet-1.sh's run moved pmm's (images, keys, vm-mac) but not pcm's: pcm's shell integration
  (20-tools/pcm.sh) exported PCM_VOLUMES_HOME as tools/pcm/volumes, which pcm takes for the person's own
  tree, so __migrate skipped silently (tmux's global environment held older PCM_* too: cleared). Fixed
  on planet-1 and merged live: kernel b7c7993c (no export; __migrate says when that setting keeps the
  volumes), a832207e (migrate's gate is validate's layout rows only; a kind's name fails only under its
  own tool: rpi-imager's downloaded images are its own); extensions f9fdd17 (glitchtip's mcp-headers
  never starts glitchtip); anfs ff4343b (technical's grafana and glitchtip MCP servers off: uncomment
  in space.yml and wsm mcp apply to turn them back on). The hooks fails (rjayroach, lgat, cnfs,
  roteoh/anfs: no core.hooksPath) predated planet (the rule since 2026-12-24, their pulls unreachable):
  pointed at the runner. Re-run: pcm's six volumes to organizations/rjayroach/containers/<n>/volumes/<n>,
  validate's layout ok, the services and the four containers up on the new places, ui answers, vm-mac's
  record and key resolve. planet-2 rebased on it (kernel e69e2f42, extensions fa6429f, anfs 1ffd74d);
  planet-2.sh pinned to them, clears stale tool env, links every declared step before -n and checks
  the plan names the spaces, the jobs and the session's Claude Code folder.
- planet split into planet-1 and planet-2; phase 1's real run stopped: the glitchtip MCP's bind restarts the containers; scripts planet-1.sh, planet-2.sh in the job's scratch
  Split: kernel planet-1 = 42798ea5 (register's organization, machine, container, image; kinds' path:;
  migrate frame and core passes; implode keeps organizations/), 5751f598 pcm, 4143c7a2 pmm, 5518a764
  path.bats; the spaces and jobs roots unchanged. planet-2 on top: 734f6d7f the flip, 6c96fbc3 wsm/dsm,
  0ab22a94 agm, fc5d8c26 docs, 193c35b1 the interim host's migrate (a job's old vms/ mapped to its
  machines/, so pmm's records follow). extensions planet-1 a93bb92 (container READMEs), planet-2 on top
  (claude, ruby, pi, opencode, mise). anfs/anfs: planet-2 only. Tests: migrate suites at each tip, and a
  chain (planet-1's migrate then planet's) on one fake host: pass; core, pmm and pcm suites at planet-1
  fail only where main does.
  Real run stopped at its first step: pcm down holds only seconds. A Claude Code session in
  anfs/technical reconnects glitchtip's MCP server, whose headersHelper runs `pcm bind glitchtip`,
  which starts glitchtip, postgres and valkey again (anfsd too, while it runs). Nothing merged or moved;
  services and the four containers put back as before (ui answers). Phase 1 is now a script too,
  scratch/planet-1.sh, for the same sitting as planet-2.sh, every session closed.

### 2026-12-27

- planet built in job planet, unmerged: the register by organisation, anfs migrate with a step per tool, tests
  Job planet (kernel, extensions, anfs), not merged: paths.sh and every tool are linked, so a merge is live at once and the tools would look for the data where migrate has not yet put it. The coordinator merges it and runs `anfs migrate` with the person, services stopped.

  - The paths register: organization (data, cache), space organizations/<org>/spaces/<path>, job organizations/<org>/jobs/<job> (a job names its organisation), scratch and vm (machines/) under the job, machine, container, image (cache images/<org>/<name>/<arch>). The kinds register's path: names each instance kind's activity (organizations, spaces, jobs, machines, containers, images).
  - `anfs migrate [-n] [-y]` (lib/anfs/migrate.sh): every step's --check first (one refusal, nothing moved), the packages' steps (meta: migrate) in order: wsm 10, agm 20, pmm 30, pcm 40, mise 80, gem-local 85, claude 90, pi 91, opencode 92; then core's passes over the map: links (absolute and relative), git worktrees' .git and gitdir files, anfs's settings and records and the services' units; ends with `anfs validate installed` (layout rows: an old place fails, legacy under tools/ warns).
  - Tests: core path, migrate, migrate-host (wsm, agm, pmm, pcm steps on a fake host), scope, events (its two fails on main now pass), system; each step's own bats; layering, ownership, calls clean in kernel and extensions.
  - Legacy, kept (Q14, the person's go): tools/pcm/sources/core a clean clone of maxcole/core-pcm (main = origin/main, nothing unpushed, no stash, last 2026-09-28); tools/psm/cnfs a clean clone of cnfs-io/psm (nothing unpushed, no stash, last 2026-03-21); tools/psm/services/psm/postgres three empty directories; tools/psm/skills/pcm-containers/SKILL.md a dangling link into ~/.local/share/ppm/pdt-ppm; tools/psm/.installed/cnfs/postgres.yml a record; tools/cnfs/apps empty.
  - Fleet's nodes keep nothing on a host: a node is a definition in its organisation's source (nodes/<node>/node.yml, machine.yml linked to it); no organizations/<org>/nodes.
