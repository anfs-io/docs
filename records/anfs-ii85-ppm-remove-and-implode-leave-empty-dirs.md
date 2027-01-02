---
type: item
id: anfs-ii85
title: "ppm remove and implode leave empty dirs linking made; core/podman leaves podman.socket enabled"
kind: bug
state: done
unit_id: 6uto690puj
created_at: "2026-12-16T20:27:00+08:00"
closed_at: "2026-12-16T20:27:00+08:00"
generated: {by: claude-code, at: "2026-12-16T20:14:44+08:00"}
---

# ppm remove and implode leave empty dirs linking made; core/podman leaves podman.socket enabled

## Spec

Found by anfs-khyn's lifecycle run 3: implode left core/podman's `systemctl --user enable --now
podman.socket` (packages/podman/install.sh) enabled, with no remove hook; and empty directories
that links implode removed sat in: `.config/opm`, `.config/wsm`, `.local/lib/vsm.d`,
`.local/lib/wsm.d`, `.config/systemd/user/sockets.target.wants`. Prune the empty parents ppm
created, never a dir that existed before or holds anything.

## Log

### 2026-12-16

- state: ready → done (claude-code)
Fixed in core@0ec6fba (ppm 0.13.2, podman 0.3.1, anfs 0.38.6). Cause of the dirs: `anfs implode`
removes the stacks first (`ppm remove`), which pruned nothing; only `ppm implode`'s own prune ran,
for what was left. Now linking records each directory it has to make in `$PPM_STATE_HOME/dirs`
(stow_package; install.sh's bootstrap too), a remove takes away those its links sat in once empty,
deepest first up the parents, and implode every recorded one left; never one that was there
before, holds anything, or an XDG base dir. Hooks get `ppm_dirs_missing`, `ppm_dirs_made`,
`ppm_prune_dirs` (AGENTS.md). core/podman: `remove_linux` runs `systemctl --user disable --now
podman.socket` and prunes the wants directory its install made. Tests (temp HOME, systemctl
stubbed): ppm dirs.bats 7/7, podman.bats 8/8, events, messages, system.bats.
