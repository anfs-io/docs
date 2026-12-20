---
type: item
id: anfs-tq2dn
title: "The definition standard: typed folders, priority, from:, install by address; psm's engine shared"
kind: plan
state: draft
unit: catalog
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T05:29:49+08:00"}
---
# The definition standard: typed folders, priority, from:, install by address; psm's engine shared

The person, 2026-12-21, from the rsm plan (anfs-esvxe): psm's machinery, and rsm's after it,
becomes an anfs standard, written down for every definition type.

## The standard

**Decided:** (the person, 2026-12-21) adopt it and document it. Its parts, as proposed:

1. **One folder per definition** in a source's typed folder: `packages/`, `containers/`,
   `images/`, `machines/`, `skills/`, `spaces/`, `stacks/`, `reports/`. Each type belongs to one
   tool (ppm, pcm, pmm, psm, wsm, rsm).
2. **Source priority** decides between definitions with the same name.
3. **`from: <name>`** extends a definition without forking it (pmm's images today).
4. **Install by address** from outside any source, recorded with who asked (`--by`), as psm does
   with npx addresses.
5. **Live links** for a definition from a source; copies for one from an address.
6. **A skill** that teaches agents to write the type (pcm-containers, pmm-images, the rsm skill).

Not every type needs every part; each tool says which it supports, and its docs say why a part is
missing.

## Work

1. **Write it down:** core AGENTS.md (builders: the parts, and how a new type joins) and core/docs's
   concepts (users: "Definitions").
2. **Share psm's engine.** **Decided:** (the person, 2026-12-21) generalise `lib/anfs/skill.sh`'s
   type-free parts (addresses, links from sources, installs by address, the install record) into a
   shared library that psm and rsm both use, and later types too. psm's behaviour does not change.
3. **List the gaps:** each tool's parts against the standard, in this item; a missing part is a
   debt, as the layering debts are (anfs-6g8un), not fixed all at once. Expected: psm and ppm have
   no `from:`.

## Open, not decided

1. Which tools must support install by address (containers and images may not need it).
2. Whether the conformance becomes a check, like the layering ratchet.
