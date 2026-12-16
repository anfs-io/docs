---
type: item
id: anfs-ycgo
title: "The ppm command link vanished on mbp2 while ppm stays recorded as installed"
kind: bug
state: ready
unit: ppm
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T00:29:00+08:00"}
---

# The ppm command link vanished on mbp2 while ppm stays recorded as installed

Found 2026-12-17 by the dispatch agent (anfs-f03d): on mbp2 `~/.local/bin/ppm` did not exist, while
`installed/core/ppm.yml` (0.12.2, 2026-12-16T08:20Z) lists it and every other ppm link was fine
(`ppm check`: 196 paths, 1 missing: that one). Relinked by hand to the source's
`packages/ppm/home/.local/bin/ppm` (now 196 ok, ppm 0.13.7). Unknown what removed it: candidates
are a stale-link cleanup run from an older ppm during a self-reinstall (ppm replacing its own
link mid-run), the anfs.env layering bug's cleanup (anfs-ymo3), or a test leaking the real HOME.
Look for the remover; a ppm self-upgrade should never leave the host without ppm (relink first,
or refuse to remove its own entry point).
- 2026-12-17: **it happened again**, within the hour: relinked at 00:28 (local), gone by 01:08;
  `~/.local/bin`'s mtime is 00:31. No ppm run removed it (anfs.log has only `ppm check` runs then).
  Agents were running bats in core worktrees at the time (dispatch slice 1, the `anfs work` move).
  Suspect a test or tool removing `~/.local/bin/ppm` through a path not derived from the temp HOME
  (this host exports PSM_CONFIG_HOME, WSM_SPACES_HOME, PPM_FPATH and the XDG dirs into every
  agent's environment). Relinked again 01:08.
