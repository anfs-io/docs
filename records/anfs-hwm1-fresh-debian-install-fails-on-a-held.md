---
type: item
id: anfs-hwm1
title: "Fresh Debian install fails on a held dpkg lock, said as psm not installed"
kind: bug
state: done
closed_at: "2026-12-17T01:07:06+08:00"
unit_id: 6uto690puj
created_at: "2026-12-17T01:07:06+08:00"
generated: {by: claude-code, at: "2026-12-17T01:02:42+08:00"}
---

# Fresh Debian install fails on a held dpkg lock, said as psm not installed

anfs-khyn's lifecycle run 8, onboard: a fresh `install.sh --repo <lcuser>` on a debian-13 guest
exited 69, "psm is still not installed after the packages, and the stack has skills (ppm install
core/psm)". Runs 5-7 passed; run 8's reinstall loop ran the same install on another fresh guest
and passed.

Not anfs-k1hm (`ppm __tidy` runs after `anfs install system`, where the 69 is raised; psm 0.7.0
only adds `psm __adopt`). ppm installs a run's declared system packages in one batch before any
package (`_install_declared_deps`); core/podman's apt packages meet the dpkg lock a fresh guest's
unattended-upgrades holds, apt-get exits 100 at once, the whole ppm run fails (every core/system
package with it), and anfs install then said only that psm was missing. Run 7's log predicted it
("For core: ppm's own apt-get does not wait for the lock").

## Log

- 2026-12-17, **fixed** (core ec145fe: ppm 0.15.1, anfs 0.41.1): reproduced with the real install.sh in
  a temp HOME (local sources, anfs-dev's lifecycle new/ fixture as a file:// repo, a held lock
  simulated in ppm's system_pkg_install): the exact message. ppm's apt-get (system_pkg_install,
  install.sh's prerequisites too, and `ppm upgrade --system`) runs with
  `-o DPkg::Lock::Timeout=${PPM_APT_LOCK_WAIT:-600}`; anfs install, when a tool's own package
  failed, ends "psm is not installed: core/psm failed (said above), and core/system has skills;
  once that is fixed, run anfs install core/system again", exit 1. Tests: ppm sudo-exit.bats 2/2,
  upgrade.bats --system, anfs stacks.bats 46/46. Not pushed.
