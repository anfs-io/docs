---
type: item
id: anfs-khyn
title: "Test implode and onboarding loops on a VM: install, implode, reinstall, upgrade from old"
kind: task
state: ready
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
