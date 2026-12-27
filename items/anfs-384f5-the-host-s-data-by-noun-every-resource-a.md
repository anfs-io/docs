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

Asked:

1. A resource a person names (a space, a source, a job, a machine, an image, a volume, an app) is
   a root of its own named by its noun, `~/.local/share/anfs/<noun>s`, its owner the kinds
   register's (one tool per noun, so no two packages collide), never the path's; `tools/<tool>/`
   keeps only a tool's own internals (a copied schema, keys it generates, its index). Config, state
   and cache stay by tool (`~/.config/anfs/tools/<tool>` and the like: settings are the tool's,
   anfs-pfjaa Q32). The other way: everything under `tools/<tool>/`, spaces and sources included.
   Rec: the first.
2. The register derives a resource's root from the kinds register (`data.<noun>`), so a package
   that declares a kind gets its root without a line in core's register; `anfs path list` shows
   each with its owner. Rec: yes.
3. The move: one `anfs migrate` step per tool (machines down for pmm's, as `anfs path update`
   requires), no compatibility links (nothing in production), run by the person as the end-to-end
   test; `anfs validate` reports a resource left under `tools/`. Rec: yes.
