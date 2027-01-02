---
type: item
id: anfs-flywa
title: "ppm: when a package needs a newer anfs, offer the upgrade and do it (-y: no question)"
kind: plan
state: draft
unit_id: 6uto690puj
tags: [fleet]
name: butte
created_at: "2026-12-22T18:24:13+08:00"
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
version sorts before its release); fixed in extensions 993631f. `anfs tool validate` could warn when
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
- `anfs tool validate` has an `anfs.min` row: warn when the min is above the anfs the package is
  developed against (the package's own source's release.yml when it is core, else core's).

## Decisions on the questions

**Decided:** (the person, 2026-12-22) after `brew upgrade`, the source anfs/kernel moves to the new
release's tag (`anfs source set anfs/kernel ref v<new>`, then `anfs source update anfs/kernel`), so
packages come from the kernel matching the installed anfs. Built as: when the source follows a
tag (anfs setup's `ref:`); a source following its branch is left on it.

**Decided:** (the person, 2026-12-22) on a checkout only anfs/anfs is installed again before the
re-run, and ppm prints `next: ppm upgrade`.

**Decided:** (the person, 2026-12-22) when the tap's formula looks too old: with `-y` ppm runs
`brew update` and looks again; without `-y` it asks (77 without a terminal).

**Decided:** (the person, 2026-12-22) the version compare fails closed: an empty or unparsable
result refuses with a clear message instead of letting the package through (`_ppm_version_cmp`;
a bats test stubs the compare to give nothing).

## Known issue

Homebrew's bash 5.3 on this Mac (macOS 27) now and then segfaults in a subshell's setlocale when
the environment has no locale (`env -i`): `anfs_version_cmp` (its `local LC_ALL=C`) then returns
nothing. ppm's min check now refuses on that instead of passing; the anfs-upgrade bats sets
`LC_ALL=C`. The fault itself is not fixed or reported.
