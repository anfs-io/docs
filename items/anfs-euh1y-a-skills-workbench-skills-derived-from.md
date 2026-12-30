---
type: item
id: anfs-euh1y
title: "A skills workbench: skills derived from others record their upstream; psm shows when it moved"
kind: idea
state: draft
tags: [christmas-2026]
name: album
created_at: "2026-12-23T05:04:57+08:00"
generated: {by: claude-code, at: "2026-12-23T05:04:57+08:00"}
---

# A skills workbench: skills derived from others record their upstream; psm shows when it moved

The person (2026-12-23): if we write our own skill on Matt Pocock's (anfs-ix0ql), his will go on
being refined; do we keep ours in sync? Not only his: any skill we take inspiration from (the
audit skills now). A workbench: a pile of skills collected from the internet that we fashion into
our own, somewhat as pcm's compose files carry our own `x-` stanzas.

Claude's proposal (not decided), closer to pmm's images (`from:` changes a shipped image without
forking it):
- Three kinds: adopted (installed as is: ponytail-audit, security-audit, sharp-edges), derived
  (ours, made from another's), original (ours alone).
- A derived skill records its upstream and the commit it was taken from (e.g. `from:
  mattpocock/skills/domain-modeling@<commit>`) and what we changed: an overlay on top of theirs
  (pmm's `from:`), or a rewrite that remembers its source.
- psm watches upstreams (e.g. `psm upstream`): for each derived skill, whether its source moved
  since the commit taken, and the diff. A periodic report or an event makes "upstream changed"
  an item; we decide what to take. Nothing syncs by itself.
- The workbench is a view: the collected upstreams, what was derived from each, which moved.
First case: the audit-rounds skill (anfs-ho7k0), derived from three audit skills.
Open: overlay or rewrite as the default; where derived skills live (an organisation's source,
beside its packages); the ui's view (psm's plugin, anfs-bk802).
Related: anfs-ix0ql (domain-modeling), anfs-ho7k0, anfs-bk802 (psm search and install),
anfs-ccw7p (the skill evaluation).

**Decided:** (the person, 2026-12-23)
1. Start with a `skill.yml` beside each skill's SKILL.md: skills become a catalog kind (today a
   skill is a SKILL.md and its references only; `anfs catalog list` knows blueprints and targets).
   It declares the upstream and how the workbench treats the skill; psm reads it.
2. Derived skills live in a source's `skills/` resource (kernel/skills, extensions/skills, an
   organisation's source), where ours already are.
Claude's note: `skill.yml` fields, proposed: kind (adopted, derived, original), upstream (repo,
path, the commit taken), the overlay (what we changed), version, harnesses, and `requires:`
(dependencies). `requires:` would have caught today's broken install: `grill-with-docs` needs
`grilling` and `domain-modeling` (anfs-ix0ql).
Correction (Claude, 2026-12-23): skills are already a resource kind in the sources (e.g.
kernel/skills/pcm-containers/, eleven in the kernel, more in extensions), and psm already reads
them (`psm ls`: `anfs/pcm-containers ok link`, linked into ~/.agents/skills). What is missing:
a metadata file (only SKILL.md's front matter: name, description), and `anfs catalog list`, which
knows only blueprints and targets (packages, containers and images are read by their own tools
too). So: `skill.yml` is added to an existing kind; listing every kind in `anfs catalog list` is
a separate, small consistency step.

## Log

### 2026-12-30

- skill.yml with requires: is built as mountain's (anfs-fk39q) first step (the person, 2026-12-30, mountain Q1 c1).
