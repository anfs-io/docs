---
type: item
id: anfs-384f5
title: "The host's data by noun: every resource a person names a root of its own, tools/ for internals"
kind: plan
state: draft
unit: config
after: [anfs-61j5z]
needs: person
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

Asked (replacing the first three):

1. The data root holds three things only: the places a person works in (`sources/<org>/<label>`,
   `spaces/<org>/<path>`, `jobs/<job>`); a root per resource kind whose instances keep data on the
   host, named as the register names the kind, each instance at its catalog address
   (`<kind>/<org>/<name>`, so anfs's postgres and another organisation's are apart); and
   `tools/<tool>/` for a tool's own files. Config, state and cache stay by tool. Rec: yes.
2. Today that is `machines/`, `images/` and `containers/`. What belongs to an instance is inside it
   (`containers/<org>/<name>/volumes/<volume>`, `machines/<org>/<name>/snapshots/`,
   `images/<org>/<name>/<arch>/` with its key): volumes, snapshots, keys and apps are no roots.
   Rec: yes.
3. A job's instances are under the job (`jobs/<job>/machines/...`, `jobs/<job>/containers/...`;
   today's `jobs/<job>/vms`), gone with it: tailor's job instances (anfs-f0rz0). Rec: yes.
4. `spaces` (wsm's) and `sources` are kinds in the register like any other, so the register lists
   every root. Rec: yes.
5. cnfs's `tools/cnfs/apps` (its rails package): a note to cnfs/technical: an app a person names is
   a kind its package declares, so a root of its own; otherwise its package's internals under
   `tools/<tool>/`. Rec: the note.
6. The legacy (`tools/pcm/sources/core`, `tools/psm/{cnfs,services,skills}`): checked for unpushed
   or uncommitted work, then removed on the person's go of its own (tier 3). Rec: yes.
7. The last move: the layout is settled with fleet's nodes (tomorrow's epic: a fleet node's data on
   this host, if any) and tailor's job instances in it, then built as one `anfs migrate` step per
   tool (machines down), no compatibility links, run by the person as the end-to-end test;
   `anfs validate` reports anything left under `tools/` that is no internal. Rec: yes.
