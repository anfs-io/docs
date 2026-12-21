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

## Done (work 1 and 2)

- The standard is written down: core AGENTS.md "Definitions: the standard (lib/anfs/definition.sh)"
  (the six parts, the library, how a new type joins) and core/docs `concepts/definitions.md`
  (linked from the docs index).
- core 249a39e. psm's engine is shared: `lib/anfs/definition.sh` holds addresses, the list of a source's
  definitions, live links over places the tool names, and the install record with `--by`
  (`anfs_def_*`, its header the reference). skill.sh is the skills type over it; psm's `_rec_*` call
  it. psm's and wsm's tests unchanged and green; `packages/anfs/tests/definition.bats` tests it with
  a made-up type.

## The gaps (work 3)

Each tool's parts against the standard. "debt" is a missing part, to be fixed in its own change;
"n/a" is a part the type has a reason not to have (the reason beside it). rsm is as planned
(anfs-esvxe), not built; hrm 0.1 is built (anfs-ox8dn slice 1, merged during this work).

| Tool (type) | 1. Folder | 2. Priority | 3. `from:` | 4. By address | 5. Live links | 6. Skill |
| --- | --- | --- | --- | --- | --- | --- |
| ppm (`packages/`) | yes | layers instead (by design) | debt | debt | yes: files linked | debt |
| pcm (`containers/`) | yes | yes, local origin first | debt | debt (or n/a: open question 1) | read in place, no links | `pcm-containers` |
| pmm (`images/`) | yes | yes | yes (the reference) | debt (or n/a) | built in place | `pmm-images` |
| pmm (`machines/`) | yes | yes | debt | debt (or n/a) | read in place | debt (pmm-images covers user_data only) |
| psm (`skills/`) | yes | yes | debt | yes, npx (the reference) | yes (the reference) | debt: none for writing a skill |
| wsm (`spaces/`) | nested names (by design) | yes | debt | debt | yes | debt |
| rsm (`reports/`, planned) | planned, flat | planned | planned (slice 2) | planned, `rsm add` (slice 2) | not said | planned (slice 2) |
| hrm (`people/`, 0.1) | yes, flat | yes | debt (the plan's "adjusts a shared preset") | n/a: read in place, never installed | n/a: read in place | `hrm` |

Also against part 4's record (who asked): pcm, pmm and wsm keep no `by:` (Records); wsm records
none of a space's installs. And no tool but psm uses definition.sh yet: pcm, pmm and wsm resolve
through resolve.sh directly (parts 1 and 2 are met that way), as hrm 0.1 does; rsm is to use it.

Headline: `from:` is images' alone (six built types lack it); install by address is skills'
alone; only containers, images and people have a skill for writing them; rsm should take every
part from the start, through definition.sh.

## Decisions made while building

**Decided:** (the person, 2026-12-21) all five, as proposed:

1. An outside address parses as `how: address` in definition.sh; each tool names its fetcher in
   its record (psm keeps `npx`). Kept.
2. `anfs_def_rec_put` writes the entry whole from the call (a key not given is dropped,
   `installed_at` kept), as psm's did. Kept.
3. definition.sh is for flat types; spaces' nested names stay resolve.sh's. Kept until a second nested type exists.
4. `anfs tool check` counts `anfs_def_claim`, `anfs_def_rec_put` and `_unclaim` as recording who
   asked, and does not count definition.sh itself as core/anfs's own recording. Kept.
5. Parse and list now restore the caller's `ANFS_SRC_ACTIVE` with its other `ANFS_SRC_*` (the
   skills versions did not). Kept.

**Decided:** (the person, 2026-12-21) a list's lifecycle column is STATE or STATUS, whichever the
record calls it; rsm's and vrm's lists follow rule 1 (REPORT, RELEASE). Done in core 93a3cf3:
`rsm list` and `vrm list` start with `source/name` (keys `report`, `release`; no `source`).
