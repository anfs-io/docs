---
type: item
id: anfs-ycgo
title: "The ppm command link vanished on mbp2 while ppm stays recorded as installed"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-17T00:29:01+08:00"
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

## Log

### 2026-12-17

- **Found:** `packages/ppm/tests/dirs.bats` (anfs-ii85's implode test). It sources
  `lib/ppm/implode.sh` and runs `cmd_implode` in a temp HOME, but implode removed `"$BIN_DIR/ppm"`,
  and stack/zsh's `.zshrc` (and stack/bash's `.bashrc`) export `BIN_DIR=$HOME/.local/bin` into every
  agent's environment: each run of dirs.bats deleted the host's real `~/.local/bin/ppm` (no ppm run,
  so nothing in anfs.log). Reproduced with a canary (real link's inode checked around each candidate
  file): upgrade-leftovers, install-repo-layer, anfs-work, work left it; dirs.bats removed it.
  Relinked at once (01:12).
- **Fixed** in core@ceecac1 (core/ppm 0.15.2): implode removes `$HOME/.local/bin/ppm` (paths.sh's
  ANFS_BIN_DIR), never `$BIN_DIR`; dirs.bats unsets BIN_DIR and the tools' variables; a failing test
  first (a decoy BIN_DIR survives implode).
- **Guard:** `packages/anfs/tests/setup_suite.bash`, linked into every `packages/*/tests` (bats loads
  it from the first file's directory): it unsets every exported variable naming a path under the
  real home (but HOME, PATH, BATS_*, the toolchains'), drops the real `~/.local/bin` from PATH, refuses
  a run with one it cannot unset, and fails the run when an entry of the real `~/.local/bin` is gone
  or changed after the last test. **Decided:** scrub, not refuse, on inherited paths: this host
  always exports them, so refusing would fail every run. isolation.bats checks every suite has it.
- Loose ends seen on main, not this item's: isolation.bats 9 (check.bats lacks the ANFS_WORK/run
  unsets) and settings.bats 1, 2, 4 (ANFS_LOCK_WHY, ANFS_WORK_TMP, PPM_APT_LOCK_WAIT,
  PMM_REMOTE_*, PMM_RSYNC, PMM_SSH undocumented) fail before and after this change.
- upgrade-leftovers.bats 4, 5 fail in a worktree not named `core` (the link reads the worktree's
  absolute path, not `*core/packages/...`).
