---
type: item
id: anfs-3zpg1
title: "The updater in every install: the system stack, linger, a place migrate never moves, arm64 Linux"
kind: plan
state: done
unit_id: 88snwjneq8
name: sausage
created_at: "2026-12-29T11:08:42+08:00"
closed_at: "2026-12-29T13:26:02+08:00"
generated: {by: claude, at: "2026-12-29T11:08:29+08:00"}
---

# The updater in every install: the system stack, linger, a place migrate never moves, arm64 Linux

The person (2026-12-29): no Homebrew formula for the updater (mammoth, anfs-05orl, dropped); the
updater stays the ppm package `anfs/updater` (kernel `packages/updater`), installed with every anfs
through the system stack, with linger on Linux, so a fresh install on a Raspberry Pi (BP1, arm64
Linux, systemd) has it and `anfs upgrade --now` hands it its plan. Built in the job `updater-prod`
(kernel), with lizard (anfs-x3638) after it on the same branch.

## Plan

1. **The system stack** (`stacks/system/stack.yml`): `anfs/linger` and `anfs/updater` join its
   packages. A stack has no platform-only member, and needs none: anfs/linger's hooks do nothing on
   macOS (its package.yml: "every platform"). anfs/updater (layer core) cannot depend on anfs/linger
   (layer common: core depends on core only, AGENTS.md "Each package says its layer"), so the stack
   names both; a stack is no package's depends, and the system stack names agents-layer packages
   already (psm, wsm, dsm). The stack's comment: "one service of its own, the updater".
   Undo: the two lines out. Test: system.bats (the manifest lists both).
2. **The copy's place**: a paths-register activity `updater` (base lib, template `updater`):
   `~/.local/lib/anfs/updater/anfs-updater`, the copy (never a link), and `~/.local/bin/anfs-updater`
   a link to it (never into a source). `anfs migrate` declares the root `lib.updater` one it never
   moves (`ANFS_MIGRATE_NEVER` in migrate.sh): a step's move of it, or of a directory holding it, is
   refused; its units (`io.anfs-updater.plist`, `anfs-updater.service`) are the runner's own, never
   rewritten by the files pass; `anfs path update lib.updater=...` is refused. upgrade.sh's
   `ANFS_UPDATER_BIN` defaults to the register's place. post_install removes the spike's
   `~/anfs-updater` when it is an anfs-updater (its header) and no run of it is going on; else it is
   kept and said. post_remove takes the link and the copy. The runner's own state stays
   `~/.local/state/anfs-updater` (outside anfs's directories, so no pass touches it).
   Undo: `ppm remove anfs/updater`; the code by reverting the commit. Tests: migrate.bats (the
   never-moved root: a step's move refused, the units and the link untouched by a run), path.bats
   (path update refused), updater.bats (the copy, the link, the old place removed, Linux's units).
3. **install.sh on arm64 Linux**: Homebrew needs a 64-bit userland (a Pi's 64-bit kernel may run a
   32-bit Raspberry Pi OS: `uname -m` says aarch64 while Homebrew's Ruby cannot run): checked
   first, with a line saying what to install instead. The rest read and said in the report: the
   distro's prerequisites (build-essential procps curl file git: Raspberry Pi OS is ID=debian, or
   raspbian with ID_LIKE=debian), Homebrew's prefix (/home/linuxbrew/.linuxbrew, sudo once), the
   user units without a login (anfs/linger, now in the stack). Test: a bats file for install.sh's
   check with a fake getconf and uname.
4. **The updater's units for systemd**: the package's install hands the runner the services' PATH
   (`anfs_service_path`), never the installing shell's, as service.sh does for core's units.
5. **Smoke** (a temp HOME under the job's scratchpad; fakes for brew, systemctl, launchctl, git
   first on PATH, each checked to be the one found): `stm install anfs/system -n` from this
   checkout lists anfs/updater and anfs/linger; the updater's install with `ANFS_UPDATER_OS=linux`
   writes `anfs-updater.service` and `.path` naming the copy at its register's place; `anfs upgrade
   --now` from upgrade.bats's fixture hands it a plan.

Timings: each step's tests under 2 minutes (named bats files only); the smoke under a minute.
Only the Pi proves: Homebrew's arm64 Linux bottles for anfs's dependencies, linger through
loginctl or sudo there, the user manager starting the units at boot, and a real upgrade.

## Log

### 2026-12-29

- state: ready → done (claude)
- Q1 built (kernel 6ec46e0f, ff to main): anfs setup's base (step 3) installs anfs/ppm, anfs/core, anfs/linger, anfs/updater, anfs/updates (linger first; nothing on macOS), so the fleet door and --core have them; the system stack still names them (agents door unchanged). Docs: setup.sh, anfs help setup, AGENTS.md, README.md, core README, docs/guides/core-alone.md, docs/architecture/overview.md, the stack's comment. Tests: setup.bats 21/21 (the two base tests fail without the change), system.bats 6 and registry 41-43,52,75,77,78 fail on main too; ownership, layering, calls, anfs tool validate packages/core: ok. Not run on Linux: linger before the updater there is only proved on BP1.
- The person, 2026-12-29: Q1 yes (the updater, linger and updates in anfs setup's base, every door and --core); Q2 yes (tag 1: this merged, the tap's mku3m merged, 0.52.0 released with vrm, the person's push, then BP1). Merged: kernel updater-prod ff to main (58c51733); homebrew-tap mku3m ff to main (144767d), its tests 7/7.
- Built on the branch updater-prod (kernel dfe6599d, not merged: it changes the live installs): steps 1-4 as planned. Tests: updater.bats 8, migrate.bats 12, path.bats 12, install-brew.bats 10, upgrade.bats, updates.bats, linger.bats; system.bats 'anfs setup: the last step is stm install system' fails on main too. Smoke in a temp HOME with fakes: stm install anfs/system -n lists anfs/linger and anfs/updater; ppm install anfs/updater (Linux) writes anfs-updater.service and .path naming ~/.local/lib/anfs/updater/anfs-updater, the services' PATH, removes the spike's copy. ownership, layering, calls, anfs tool validate: ok.

**Decided:** the person, 2026-12-29 (the log): yes to both below; Q1 built, kernel 6ec46e0f.

1. The doors: the system stack is the agents door's only (`distro/share/anfs/setup.d/agents.yml`);
   the fleet door (`anfs/fleet`) and core alone (`--core`) install no stack, so they get no updater.
   "Installed with every anfs" means anfs setup's base (step 3, today anfs/ppm and anfs/core) adds
   anfs/updater and anfs/linger (and lizard's anfs/updates). Rec: yes, the base; the agents door
   unchanged for BP1 either way.
2. BP1 from install.sh: the piped install.sh taps GitHub's anfs-io/tap and installs
   `anfs-agents`, which is only on the tap's unmerged branch `mku3m` (GitHub's main has
   `anfs.rb`); and Homebrew's anfs-core is the release's tarball (0.51.0): its library (upgrade.sh,
   migrate.sh, the paths register) and the source anfs/kernel at v0.51.0 have none of this work. So
   the Pi gets the updater only from a release cut after this branch lands (0.52.0: the tap's
   formulas moved by the release). Rec: land this branch and the tap's mku3m, cut 0.52.0, then
   install BP1.
