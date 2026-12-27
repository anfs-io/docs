---
type: item
id: anfs-384f5
title: "The host's data by noun: every resource a person names a root of its own, tools/ for internals"
kind: plan
state: draft
unit: config
after: [anfs-61j5z]
alias: [planet]
created: 2026-12-27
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

The same rule venture decided for the docs store (anfs-pfjaa Q1: a part per kind of document,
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
