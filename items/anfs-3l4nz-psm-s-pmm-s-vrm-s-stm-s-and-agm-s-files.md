---
type: item
id: anfs-3l4nz
title: "psm's, pmm's, vrm's, stm's and agm's files read around them: core, wsm, fleet, rsm, rpi-imager"
kind: plan
state: draft
unit: catalog
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T05:03:31+08:00"}
---

# psm's, pmm's, vrm's, stm's and agm's files read around them: core, wsm, fleet, rsm, rpi-imager

## Spec

One tool keeps each kind (core AGENTS.md, "One tool keeps each kind"; anfs-860hm): psm's skills
state, pmm's machines and images, vrm's release.yml, stm's stack.yml and agm's section and state
are read through their tools. The ratchet (core's `tests/ownership.sh`) lists these as debts with
this item, 19 lines of `.ownership-allow`:

- core's rename.sh and stacks.sh (psm's skills.yml, pmm's machines), skill.sh (`.skills` of a
  package.yml's meta and a lock), cli.sh and version.sh (anfs's version from vrm's
  `releases/anfs/release.yml`).
- wsm: its migrate of `agents.hooks` (agm's section), implode (agm's state), `wsm show` printing a
  skill's SKILL.md (psm's).
- fleet (pmm's machine.yml), rsm's facts.sh (stack.yml versions), pcm's `legacy/` (psm's old names:
  delete it, nothing in production).
- extensions: rpi-imager (pmm's image.yml).

When this is done:

- `.ownership-allow` shall have no `:psm:`, `:pmm:`, `:vrm:`, `:stm:` or `:agm:` line: each read
  goes through the keeper's command, or the thing read moves to the reader (anfs's version is
  core's own: say where it lives), with the declaration changed to match.

## Log

### 2026-12-24

- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): the smaller keepers'
  debts.
