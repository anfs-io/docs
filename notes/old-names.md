---
type: note
title: "Old names"
---

# Old names

Docs written before the repos merged use the old names. Unfinished units have been updated; finished ones are left as they were written.

| Old | Now |
| --- | --- |
| `anfs` source (anfs-io/system) | `core` source, same repo: `sources/core` |
| `ai`, `pde`, `pdt`, `utils` sources (also `pde-ppm`, `pdt-ppm`...) | `stack` (anfs-io/stack), flat `packages/`, grouped by `categories:` |
| `core` source (maxcole/core-pcm, containers) | `stack/containers/` |
| `<repo>/chorus/units/`, `<repo>/chorus/*.md` | `units/`, `notes/` here |
| `pde/packages/op/docs/ADR-001-...` | `adr/op-001-remote-credential-forwarding.md` |
| package `anfs/anfs` (core's package; anfs-mku3m) | `anfs/core`, `packages/core` (the source anfs/anfs keeps its name) |
| package `anfs/anfs-temp` (anfs-mku3m) | `anfs/agents`, `packages/agents` |
| formula `anfs-io/tap/anfs`, `anfs-io/tap/fleet` (anfs-mku3m) | `anfs-io/tap/anfs-agents`, `anfs-io/tap/anfs-fleet` (`formula_renames.json`) |
| layer marks `anfs`, `anfs-extensions` (anfs-mku3m) | `agents`, `agents-extensions` |
| setup file `setup.d/anfs.yml` (anfs-mku3m) | `setup.d/agents.yml` |
| stack `anfs/agents` (anfs-mku3m) | `anfs/bus`, `stacks/bus` (the package `anfs/agents` keeps its name) |
| rjayroach's package `agents` (anfs-mku3m) | `rjayroach/agents-conf` |
