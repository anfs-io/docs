---
type: item
id: anfs-ymo3
title: "ppm: a higher layer takes over a lower layer's link; a lower layer never drops a higher one's"
kind: bug
state: done
closed_at: "2026-12-16T20:27:02+08:00"
unit_id: 6uto690puj
created_at: "2026-12-16T20:27:02+08:00"
generated: {by: claude-code, at: "2026-12-16T20:14:46+08:00"}
---

# ppm: a higher layer takes over a lower layer's link; a lower layer never drops a higher one's

## Spec

Found by anfs-khyn's lifecycle run 3 on Sapphire (core f84ad45): after a fresh onboard
`~/.config/anfs/anfs.env` had no link. install.sh links core/anfs's anfs.env, then installs
lcuser/anfs (`ppm install -f`); lcuser/anfs's tracker held only `.config/anfs/user.yml`, then
`anfs install system` installed core/anfs, whose tracker lacked anfs.env too: neither layer owned
it. Rule (extends anfs-d7ro, ppm 0.12.3): a higher layer's install takes over a lower layer's link
it provides and records it (as user.yml is moved aside); a lower layer's install never removes a
link a higher installed layer provides.

## Log

### 2026-12-16

- state: done → ready (claude-code)
- state: ready → done (claude-code)
Fixed in core@3b39a7d (ppm 0.13.3). `_pkg_layer_link`: an installed layer (it has a tracker) whose
live link is in the way owns it, whether or not its tracker still holds the path, so a lower
layer's install (`-f` too, install.sh's bootstrap too) leaves it; and the path goes back into that
layer's tracker (`_pkg_layer_keep`), also when the lists place it higher. Before, a tracker that
had lost the path made the link "another package's": `-f` removed it, the bootstrap stopped on it.
The takeover half was already right: lcuser listed above core replaces core's link and records it
(reproduced off-VM with the real install.sh `--script-only`, `anfs src __own` and `ppm install -f
lcuser/anfs` in a temp HOME: tracker holds anfs.env and user.yml). How the run's tracker lost
anfs.env was not reproduced here (no VM); the next run shows whether another path drops it.
Tests (temp HOME): layered-deps.bats 21/21 (new: core again keeps the higher layer's link its
tracker lost, listed or not, and records it), install-sources.bats 13/13 (new: install.sh rerun
over such a link), plan, backup, check, records.

### 2026-12-16 (reopened: anfs-khyn's run 4)

- 0.13.3 did not take: run 4's fresh guests still had no anfs.env link. Reproduced for real in a
  temp HOME (install.sh --sources core,stack --repo file:// clone of the lifecycle fixture
  --skip-deps --no-shell, brew/mise/launchctl stubbed): after install_repo the link and
  lcuser's tracker were right; `anfs install system` dropped both. **Root cause**: the system
  stack names `core/anfs`; core/podman's bare `anfs` adds `lcuser/anfs` after it, so the lower
  layer ran first in the same run. Its skip of lcuser's live anfs.env (the "higher" rule) went
  into the shared skip list; lcuser/anfs then skipped its own file, its tracker was rewritten
  without it, and meta_cleanup_stale removed the link. Not install.sh's stow_base and not the
  reinstall. Fix core@884e3c9 (ppm 0.13.4): the skip list records whose each entry is
  (`PPM_SKIP_BY`); before a layer plans, its own and lower layers' entries come off
  (`_skip_release`), so it keeps its link, or replaces a lower one's and drops it from that
  tracker. Tests: new install-repo-layer.bats 3/3 (the real install.sh --repo + anfs install
  system; the plan order core then lcuser; a lower layer's link taken over), failing before the
  fix; layered-deps 21, backup 22 (its two-layer test now sets each layer's
  PPM_CURRENT_PACKAGE, as installs do), manifest, move, plan, check, records, dirs,
  install-sources all pass.
- state: ready → done
