---
type: document
kind: research
id: g6mundki3q
title: "anfs implode: evaluation, and a proposed `ppm doctor`"
created_at: "2026-12-11T15:25:31+08:00"
---

# anfs implode: evaluation, and a proposed `ppm doctor`

Date: 2026-12-11. Context: after large package changes (ADR anfs-001), other machines need to be
brought in line, and they accumulate dangling files. `anfs implode` exists to remove everything and
restore the host to its pre-anfs state, but had not been exercised by hand.

## What implode does today

`anfs implode [-y] [--all]` (core `packages/anfs/home/.local/bin/anfs`, `cmd_implode`), in order:

1. The toolkit API's listener (launchd/systemd unit, tokens), first.
2. Every other installed stack, last installed first.
3. Each installed tool's implode but ppm's: wsm, psm, pmm, pcm (spaces' skills, containers, VMs).
   Space contents are kept.
4. `anfs remove system`, keeping core/ppm and core/anfs.
5. `ppm implode` (core `lib/ppm/implode.sh`):
   - every remaining package through the normal `remove`, dependents first (hooks, unlinking,
     the brew formulas and casks ppm installed);
   - files `-f` moved aside are restored as `.pre-ppm`;
   - every symlink under `$HOME` pointing into `~/.local/share/anfs/sources` (live or broken) is
     removed;
   - directories linking created are pruned once empty; ppm's own dirs deleted.
6. anfs's dirs and the sources.
7. `--all`: what `install.sh` recorded it added (Homebrew, formulas, tool homes, GitHub host keys),
   refusing while the login shell comes from Homebrew.

Tested: unit tests (`anfs/tests/system.bats` ordering, `ppm/tests/events.bats`, `backup.bats`), and
real round trips in anfs-dev/dev: `tests/roundtrip-macos` (tart VM) and a Linux container version:
fresh install, a fixture source (`acme`) and stack/pi, implode, `$HOME` compared with before.

## Gaps

1. **Legacy leftovers are not swept.** The sweep matches only links into `anfs/sources`. This Mac
   has 190 links into the pre-anfs `~/.local/share/ppm/...` paths, and 40+ dangling links
   (`~/.claude/*`, `.config/tmuxinator/*`, `.config/ppm/ppm.conf`,
   `.local/bin/anfs-*-manager`), plus pre-anfs config dirs (`.config/builder`, `pim`, `ventoy`).
   Implode leaves all of them. That is what older machines look like.
2. **The round trip doesn't cover daily packages.** It installs the toolkit, a fixture source and
   stack/pi; not zsh, git, nvim, op, ssh, fnox or a user layer. 11 packages across the sources have
   install hooks and no remove hooks, and some install hooks write outside their links (op's sshd
   drop-in and `AcceptEnv`, `/etc/shells`, generated state like `~/.local/state/fnox`, omz clones).
   The round trip's ignore list also skips `.local/state` and `.config`.
3. **No dry run.** `ppm install` has `-n`; implode prints categories, not files.
4. **The wrong tool for "bring this machine in line".** Implode plus reinstall rebuilds everything:
   skills, containers, brew formulas, mise tools. `ppm install -f` already removes tracked files a
   package no longer ships; what is missing is anything outside the trackers.

Found on this Mac during the anfs-001 work, all of the kind a doctor would catch:

- `~/.local/lib/ppm` a real directory of per-file links (old layout) where core/ppm declares one
  directory link; inside, a dangling `ruby.sh`; and no `~/.local/lib/ppm.d/` at all, so stack/ruby's
  `install_gem` never loaded.
- `~/.bashrc` and `~/.bash_profile` dangling into `~/.local/share/ppm/pde-ppm/...`.
- `anfs.conf` and `anfs.local.conf` (no longer read) shipped and present, silently ignoring
  `ANFS_QUIET_SKIPPED_REPOS=true`.
- stack/claude blocked by 7 `~/.claude/*` links into `~/.local/share/ppm/user/...`.

## Recommendations

### 1. `ppm doctor [--fix]` (first)

Report, and with `--fix` repair:

| Finding | Fix |
|---|---|
| A broken symlink under `$HOME` (pruned: `.git`, `node_modules`, `Library`, spaces) | remove |
| A link into the legacy `~/.local/share/ppm` paths (live or broken) | remove; reinstall the package that now ships the path |
| A link into the sources no tracker records | remove, or adopt into the owning package's tracker when that package is installed and ships the path |
| A real directory where an installed package declares a directory link (`links:`) | move aside to ppm's backup, link |
| A tracked file whose package no longer ships it | unlink, drop from the tracker |
| A settings file no tool reads (`anfs.conf`, `*.local.conf`) | report the values and their current names |

Per machine, the upgrade becomes: `ppm doctor --fix`, then `ppm install -f <packages>`. `anfs implode`
calls the same sweep as its last step, so legacy links go too.

### 2. `anfs implode -n`

Each step's plan, file by file, changing nothing, so implode can be tried on a real machine.

### 3. A remove-symmetry rule

A test like `settings.bats`: a package whose `install.sh` writes outside its linked files has a
matching remove hook. Turns gap 2 into a list.

### 4. Round trip with the real package set

The Linux container round trip with the user layer (rjayroach) and the daily stack packages, so
implode is tested against what is actually installed.

## Order

Doctor first (it fixes the pain on every machine, and implode reuses it), then `-n`, then the
symmetry rule and the round trip.
