---
type: item
id: anfs-3l4nz
title: "psm's, pmm's, vrm's, stm's and agm's files read around them: core, wsm, fleet, rsm, rpi-imager"
kind: plan
state: draft
unit_id: shqle1y94k
name: lightning
created_at: "2026-12-24T05:14:33+08:00"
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

- Done as decided (extensions 3d1ed51): rpi-imager's profile file is rpi-image.yml: the code, the example, AGENTS.md, docs/utils.md. Nothing reads image.yml; list, show, write and verify refuse a profile that still has one (exit 1, next: mv <dir>/image.yml <dir>/rpi-image.yml). tests/rpi-imager.bats (the package's first): pass. Its .ownership-allow line goes (extensions has none of rpi-imager's now); tests/ownership.sh 0. The person's own: `mv ~/.config/rpi-imager/roc/image.yml ~/.config/rpi-imager/roc/rpi-image.yml`, then `ppm install --reinstall rpi-imager` (the example's link still points at the old name: ppm check says missing src). Merged ff-only, not pushed.
- rsm's facts.sh reads the stacks' version bumps from stm git history ls --json (anfs-0iq1y, kernel a73fc66d): its .ownership-allow line for stm:stacks is gone.
- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): the smaller keepers'
  debts.
- Paid 17 of the 19 lines (kernel e5c654b2, extensions 0264a17), one commit a caller:
  - pcm's `legacy/` deleted (5 lines).
  - skill.sh's `.meta.skills`: a false positive (a package.yml's meta key, not space.yml's
    `skills:` section); the scanner's section rule leaves `.meta.<key>` out (ownership.bats).
  - fleet node show: a node's machine.yml is core's machine list, not a pmm machine (same file
    name); read by core's `gitsrc_read_list`.
  - stacks.sh's stack rename: psm's claims by `psm __reclaim <old> <new>`.
  - rename.sh (`anfs organization migrate`): psm's skills and pmm's machines by `psm __relocate` and
    `pmm __relocate` over rename.sh's public `anfs_relocate_args`/`anfs_relocate_edit`,
    `ANFS_RN_ID`/`ANFS_RN_PATHS` (lib/ppm/relocate.sh moved onto them too); a failed step now
    keeps the old name's link, so a second run finishes.
  - cli.sh and version.sh: anfs's version is core's own `distro/lib/anfs/VERSION` (the path an
    install already has); vrm keeps it in step: a part's `version_file:` (release.yml's core part),
    written by bump and freeze. distro/bin/anfs, tool.sh, upgrade.sh and ppm/anfs.sh read it too.
  - wsm: home move through `agm __home_move`; validate and policy ls through `agm __section_check`
    (stdin: wsm ls's sections; one call for every space, ~30 ms); migrate's guard steps deleted
    (no space here needed them); `wsm skill show` through `psm __skill_md <dir>`.
  - Tests: psm skills, pmm machine, core organization/version/rpc/upgrade, stm rename, ppm
    anfs-upgrade/door-formulas, vrm bump/freeze/vrm, wsm home/move/validate/sections/skills/roles/
    sources/list, agm guard/hooks/agm, fleet, tests/ownership.bats: 389 ok, 0 failed. `anfs tool
    check`: no new fail. `anfs --version` and `wsm validate`/`policy ls` timed: no slower but
    `wsm validate <space>` (+30-55 ms: the one agm call).
- Asked (answered below): rsm's facts.sh `git log -p -- '*package.yml' '*stack.yml'` (the versions a
  window's commits changed) is git history, which stm (and ppm) do not keep and have no command
  for. Recommend: a false positive: the scanner leaves out a manifest named only as a git pathspec
  (the same line holds anfs-y7xwg's ppm:packages, so settled for both together).
- Asked (answered below): rpi-imager's `image.yml` is its own profile file, not pmm's image manifest
  (a false positive of the name). Recommend: rename it `profile.yml` in rpi-imager (the example
  and the docs), and `mv ~/.config/rpi-imager/roc/image.yml ~/.config/rpi-imager/roc/profile.yml`
  by hand; then the line goes.

**Decided:** (the person, 2026-12-25) rpi-imager's profile file is renamed `rpi-image.yml` (not profile.yml); the person moves their own roc file. rsm's `git log -p`: `ppm git history ls` (anfs-0iq1y).
