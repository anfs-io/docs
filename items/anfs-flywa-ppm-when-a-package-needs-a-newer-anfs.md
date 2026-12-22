---
type: item
id: anfs-flywa
title: "ppm: when a package needs a newer anfs, offer the upgrade and do it (-y: no question)"
kind: plan
state: draft
unit: ppm
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T18:24:04+08:00"}
---

# ppm: when a package needs a newer anfs, offer the upgrade and do it (-y: no question)

**Decided:** (the person, 2026-12-22) after `ppm install anfs/pim` refused ("needs anfs 0.51.0 or
later"; next: brew upgrade anfs-io/tap/anfs): ask, then upgrade and carry on with the install; with
`-y`, no question.

Proposed (Claude):
- The upgrade follows how this anfs was installed: Homebrew (`brew upgrade anfs-io/tap/anfs`),
  or a source checkout (anfs/kernel: `anfs source update anfs` then `ppm install anfs/anfs`). On a
  checkout the brew hint is wrong: it would install an older release beside it (this Mac today).
- Only when the version wanted exists where the upgrade comes from (the tap's formula, the
  source's main); otherwise say so and stop, as now.
- After the upgrade, ppm re-execs itself (the new ppm) and resumes the install.
- Agents: `-y` upgrades; the policy (anfs-m1y4f) may hold an anfs upgrade for the person.

Also found: pim declared `min: 0.51.0` while the anfs giving its kinds is 0.51.0-dev.7 (a dev
version sorts before its release); fixed in extensions 993631f. `anfs tool check` could warn when
a package's min is above the anfs it is developed against.

## Built (Claude, 2026-12-22, kernel branch flywa)

The proposed bullets as written, in the kernel's `distro/lib/ppm/anfs.sh`, called from
installer.sh's `_install_check_anfs_min`:
- How this anfs is installed: a Homebrew keg (the prefix of the running ppm resolves under
  `brew --prefix`/Cellar and has `lib/anfs/VERSION`), or a checkout (`releases/anfs/release.yml`
  beside `distro/`, in the clone of a source anfs lists: on this Mac `anfs/kernel`). Anything else
  stops as before, saying the install is not known.
- Available: brew, the tap formula's version from `brew info --json=v2`; checkout, the upstream's
  `releases/anfs/release.yml` after a fetch (origin/main when the branch has no upstream). A source
  that follows a ref is not offered (the update would not move it).
- Asked with `anfs_confirm` (no terminal: 77 with the question; `-y`: unasked). `-n` never upgrades.
- After it, the new ppm (brew: `<prefix>/opt/anfs/bin/ppm`; checkout: the same path) is exec'd with
  the original arguments; `PPM_ANFS_UPGRADED` marks that run, which stops instead of upgrading again.
- The hint follows the install: never brew's on a checkout.
- The seam: `ppm_anfs_upgrade_allowed`, allowing everything today; anfs-m1y4f plugs in there.
- `anfs tool check` has an `anfs.min` row: warn when the min is above the anfs the package is
  developed against (the package's own source's release.yml when it is core, else core's).

## Open questions

1. After `brew upgrade`, the source `anfs/kernel` still follows the old `ref: v<version>` (anfs
   setup sets it); should the upgrade also move the ref (`anfs source set anfs/kernel ref
   v<new>` and `anfs source update`), as the README describes doing by hand? Not done.
2. On a checkout, `ppm install anfs/anfs` is run before the re-exec, as proposed; other installed
   packages of the kernel are not reinstalled (`ppm upgrade` does that). Enough?
3. The tap's version is what brew knows now (`brew update` runs at most daily in `ppm install`);
   when it is too old ppm says a `brew update` may bring a newer one rather than running it. Run
   `brew update` there instead?
4. Found while testing: Homebrew's bash 5.3 on this Mac now and then segfaults in a subshell's
   setlocale when the environment has no locale (env -i), so `anfs_version_cmp` (its `local
   LC_ALL=C`) returns nothing and a min check passes silently. The new bats sets LC_ALL=C; the
   underlying fault is not fixed or reported yet.

