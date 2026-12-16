---
type: item
id: anfs-khyn
title: "Test implode and onboarding loops on a VM: install, implode, reinstall, upgrade from old"
kind: task
state: ready
needs: person
unit: audit
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T17:23:51+08:00"}
---

# Test implode and onboarding loops on a VM: install, implode, reinstall, upgrade from old

## Spec

The person, 2026-12-16, soon: prove the lifecycle on a throwaway VM before relying on it on real
hosts. Prompted by bp1's upgrade (anfs-jw4h): an implode there was ruled out (it would remove
Claude Code, which the upgrading agent runs on, and maybe ssh access), and the in-place upgrade
from anfs 0.2.19 hit three snags (pre-psm skill dirs in the way; a stack record naming a renamed
package, anfs-9q1t; install.sh without `--repo` conflicting on a higher layer's anfs.env,
anfs-d7ro's class).

Loops, each on a fresh pmm VM (debian-13 arm64; a macOS guest for the Mac path, anfs-test-macos),
non-interactive end to end, scripted so they rerun:
1. **Onboard**: `curl … | bash` / `install.sh --repo <a user source>` on a bare guest; then the
   source's stacks; everything resolves (`ppm check`, anfs-f1sx, once it exists).
2. **Implode and reinstall**: `ppm implode -y`, then check what is left (files, links, services,
   brew/apt software, ~/.ssh untouched), then onboard again: same result as 1.
3. **Upgrade from old**: install an old core/stack (e.g. tags around 2026-11-29, bp1's), install a
   user source and a stack, then upgrade to main the way bp1 does: pull, `install.sh --repo`,
   `ppm upgrade`; record every snag as an item.
4. **Remote, hands-off**: the same over ssh with the agent inside the guest, the person absent;
   sudo-needing steps reported, not prompted.
Report: a pass/fail table per loop, with times. Related: units/audit.md lenses 1, 2 and 7;
anfs-dev's machines and roundtrip-macos.

**Needs the person:** the go to push anfs-dev main (bf0addb) and to run the loops on Sapphire
(commands in the Log below and in anfs-dev's `packages/dev/tests/LIFECYCLE.md`).

## Log

- 2026-12-16, **the loops written, statically checked, not run** (no VM booted, no image built:
  this Mac is short on disk, Sapphire busy). anfs-dev bf0addb (dev 0.1.26, local main, not
  pushed): `packages/dev/tests/lifecycle [--local] [--all] [--keep] [--out DIR] [loop...]`, loops
  `onboard`, `reinstall`, `upgrade`, `remote`, each runnable alone, each on a fresh `debian-13`
  arm64 guest (`pmm run`, machines `anfs-lc-<loop>`), ending in a table (a row per step with its
  time, a TOTAL per loop) and `snags.txt` (a line per failed or timed-out step, warning printed,
  and thing implode left or deleted: to file). Host-side logic `lifecycle.bash`, tested with no VM
  by `lifecycle.bats` (20 tests; the dev suite 74/74, shellcheck clean); user source
  `fixtures/lifecycle` (lcuser, old shape `user.list`/`anfs.conf`/`stack/op`, new `user.yml`/
  `anfs.env`/`stack/1password`/a skill); `LIFECYCLE.md` has the commands, the durations (estimates)
  and what a run leaves. Upgrade pins GitHub's core 00c99a7 and stack c5669d7 through git's
  environment config (the clones keep GitHub's URLs, so the later `git pull` is bp1's). Remote runs
  as `agent` (no sudo) over pmm's ssh_config with BatchMode: an exit 77 names the need, root does
  it, the round repeats. `ppm check` (anfs-f1sx) is a `skip` row until it exists.
  **On Sapphire**, once anfs-dev main is pushed (the person's go) and pulled there (sapphire-main):

  ```bash
  anfs src update anfs-dev
  pmm image build debian-13                  # once, ~5 min
  cd ~/.local/share/anfs/sources/anfs-dev
  out=~/lifecycle-$(date +%Y%m%d-%H%M)
  packages/dev/tests/lifecycle --out "$out" 2>&1 | tee "$out.log"   # all four, ~2-3 h (estimate)
  packages/dev/tests/lifecycle upgrade       # one loop: onboard ~30, reinstall ~50 alone, upgrade ~60, remote ~45 min
  ```

  Needs ~15 GB free per machine at once. Then each line of `$out/snags.txt` becomes an item.
