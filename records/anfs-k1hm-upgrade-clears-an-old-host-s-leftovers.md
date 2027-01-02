---
type: item
id: anfs-k1hm
title: "Upgrade clears an old host's leftovers: gone packages' links and trackers, pre-psm skill dirs"
kind: task
state: done
closed_at: "2026-12-17T00:35:15+08:00"
unit_id: 6uto690puj
created_at: "2026-12-17T00:35:15+08:00"
generated: {by: claude-code, at: "2026-12-17T00:20:39+08:00"}
---

# Upgrade clears an old host's leftovers: gone packages' links and trackers, pre-psm skill dirs

From anfs-khyn's lifecycle run 7 (onboard and reinstall PASS; the upgrade loop's post-upgrade
checks), with the cleanup designs in anfs-xyil's log. An upgrade (`ppm upgrade`, and install.sh's
rerun) clears an old host's leftovers by itself, non-interactively, one line each:

1. **Gone packages (core, ppm):** stack/op no longer exists in its source (renamed stack/1password,
   anfs-zxqi), so after `ppm upgrade` it shows as gone with 5 files (~/.local/bin/opm, mise
   conf.d/op.toml, zsh/op.zsh, zsh/ssh/op.zsh, ~/.config/opm/opm.env) and ~/.config/zsh/op.zsh
   dangles. Remove only the links that still point into the gone package's old path (dangling or
   not) and its tracker; run no hooks; never touch a file that is not such a link (name it); a path
   another package claims now stays. Reuse `ppm remove`'s gone path where it does exactly this.
2. **Pre-psm skill dirs (core, psm):** ~/.claude/skills/{chorus-hello,pcm-containers} are plain dirs
   from before psm. For each plain dir named as a skill a source provides: identical to that skill,
   set it aside (psm's backup, the one its pre-psm migration uses) and `psm add` it; different,
   leave it and print one line naming it. Never delete user content.

**Done when:** core `packages/anfs/tests/upgrade-leftovers.bats` (a fixture HOME with a gone package
and pre-psm skill dirs, upgraded: links gone, tracker gone, `ppm check` clean; the identical dir
linked, the differing one kept) passes; anfs-khyn's next lifecycle run checks the upgrade loop.

## Log

### 2026-12-17

- Landed: core@7cc425a (core/ppm 0.14.0, psm 0.7.0, anfs 0.40.1), not pushed. **Gone packages:**
  `ppm remove` of a gone package did not do exactly this (it also uninstalls the software ppm
  installed for it, restores its backups and runs resource removers; it never checked another
  package's claim nor named what it left), so its unlinking became `_remove_gone_links`
  (installer.sh), which both use: each path the tracker records (files, links) is removed only when
  it is a link resolving into `<source>/packages/<pkg>` (dangling or not) and no other tracker
  records it; anything else into `PPM_GONE_LEFT`, named. `ppm upgrade`'s first step (not -n),
  `ppm_tidy` (upgrade.sh), clears each gone layer whose source is here (a source not cloned is not
  its package gone): those links, the empty dirs ppm made, the tracker, its callback and by:
  records; no hook, software and backups stay. One line: `stack/op  cleared  no source has it: 3
  links and its tracker removed; left (not its links): ~/.config/opm/opm.env`. install.sh's
  rerun runs it as `ppm __tidy` after `anfs install system` (it never ran ppm upgrade).
- **Pre-psm skill dirs:** `psm __adopt` (plumbing), run by ppm_tidy through `~/.local/bin/psm` only
  (never another psm on PATH): each plain dir in a skills folder (`~/.agents/skills`, each
  harness's) named as a source's skill (a bare name's: the highest-priority source's). **Changed
  from the spec:** "identical" is psm's own precopy rule (`_skill_precopy`, the one `psm add`
  already moves a copy by): every file as the source has it now *or had it in its history*. Old
  psm copied the skill as it was then, and core's pcm-containers and pmm-images changed since
  00c99a7 (bp1's), so a strict diff would have kept every real one; a file not in the skill's
  history (the person's change) still keeps the dir. A copy is `psm add`ed (moved into
  `$PSM_STATE_HOME/backup/<time>/`, linked, recorded by hand); anything else is left and named on
  every run, with why. A name with any such copy is not added.
- Tests (named, temp HOME): core upgrade-leftovers.bats 3/3 (new, failed first: ppm upgrade,
  install.sh's rerun, ppm remove of a gone package; identical, older-version and changed skill
  dirs), ppm upgrade 23, records 29, check 10, list 17, dirs 7, psm skills 31, anfs
  install-user-alias 5. registry.bats 40 fails on main too (a list with STATE; not touched).
