---
type: document
kind: note
id: ux1njp9s30
name: old-names
title: "Old names"
created_at: "2026-10-24T16:16:06-04:00"
---

# Old names

Docs written before the repos merged use the old names. Unfinished units have been updated; finished ones are left as they were written.

| Old | Now |
| --- | --- |
| `anfs` source (anfs-io/system) | `core` source, same repo: `sources/core` |
| `ai`, `pde`, `pdt`, `utils` sources (also `pde-ppm`, `pdt-ppm`...) | `stack` (anfs-io/stack), flat `packages/`, grouped by `categories:` |
| `core` source (maxcole/core-pcm, containers) | `stack/containers/` |
| `<repo>/chorus/units/`, `<repo>/chorus/*.md` | `units/`, `notes/` here |
| `pde/packages/op/docs/ADR-001-...` | `records/fnes4st9ev-op-001-remote-credential-forwarding.md` |
| package `anfs/anfs` (core's package; anfs-mku3m) | `anfs/core`, `packages/core` (the source anfs/anfs keeps its name) |
| package `anfs/anfs-temp` (anfs-mku3m) | `anfs/agents`, `packages/agents` |
| formula `anfs-io/tap/anfs`, `anfs-io/tap/fleet` (anfs-mku3m) | `anfs-io/tap/anfs-agents`, `anfs-io/tap/anfs-fleet` (`formula_renames.json`) |
| layer marks `anfs`, `anfs-extensions` (anfs-mku3m) | `agents`, `agents-extensions` |
| repository anfs-io/stack (the source `anfs/extensions`; talc, anfs-xd0jk) | anfs-io/anfs-extensions, the standard name of an organisation's public source |
| setup file `setup.d/anfs.yml` (anfs-mku3m) | `setup.d/agents.yml` |
| stack `anfs/agents` (anfs-mku3m) | `anfs/bus`, `stacks/bus` (the package `anfs/agents` keeps its name) |
| rjayroach's package `agents` (anfs-mku3m) | `rjayroach/agents-conf` |
| `chorus`, `stack/chorus` (the agent layer; `records/mwuwe6que9-chorus.md`, dropped; anfs-1cmao, anfs-ov2uo, anfs-yf77n) | its pieces' owners: the records dsm (anfs-hgiui); the guard, skips and a session's start agm's lifecycle hooks; reports rsm; dispatch and notify anfsd; the harness adapters anfs/claude, anfs/opencode, anfs/pi; the `chorus` stack core's `bus` and `ui` |
| trailer `Chorus-Item:`, chorus format 2 | `Dsm-Item:`, format 2 (dsm's FORMAT.md) |
| a milestone of DELIVERABLE.md (`M<n>`), a unit's `milestones:` (anfs-pfjaa Q30) | an epic, its groups child epics (the record: anfs-e1zqi) |
| docs store, documents store; sub-store, substore never used (anfs-pfjaa Q33, Q40) | document store; one inside another a child document store; dsm the document store manager (`store.yml`, `dsm store`, the `docs` repository keep their names) |
| subspace, sub-space; sub-epic, subepic (anfs-pfjaa Q40; Q30's sub-epic reversed) | child space, child epic: parent, child and root for every tree, above and below for any depth |
| kind (a resource's), state (the developers': a machine's working data) (anfs-pfjaa Q39) | resource kind, XDG state; with state kind, record kind, item kind and workflow state, the glossaries' terms are scoped (the fields `kind:`, `state:`, the register's `class:` values and the commands keep their names) |
| schema, data config (for what a store's documents are; anfs-pfjaa Q35) | document type |
