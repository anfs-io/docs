---
type: item
id: anfs-y7xwg
title: "anfs reads ppm's tracker and package.yml itself: through ppm list --json and --meta"
kind: plan
state: draft
unit_id: 6uto690puj
name: windsock
created_at: "2026-12-24T05:14:33+08:00"
generated: {by: claude-code, at: "2026-12-24T05:03:27+08:00"}
---

# anfs reads ppm's tracker and package.yml itself: through ppm list --json and --meta

## Spec

One tool keeps each kind (core AGENTS.md, "One tool keeps each kind"; anfs-860hm): packages are
ppm's, so its tracker (`$PPM_STATE_HOME/installed`) and a package's `package.yml` are read through
`ppm list --json` and `ppm list --meta <key>`, never as files. The ratchet (core's
`tests/ownership.sh`) lists these as debts with this item, 20 lines of `.ownership-allow`:

- kernel: `distro/bin/anfs` (the rpc declarations' tracker reads), `lib/anfs/` config.sh,
  kinds.sh (the register's cache stamp), onboard.sh, paths.sh (it defines `PPM_*_HOME`), rename.sh,
  report.sh, sections.sh, setup.sh, skill.sh, stacks.sh (state); cli.sh, onboard.sh, skill.sh,
  stacks.sh, tool.sh (package.yml parsed); rsm's facts.sh (package.yml versions from git history).
- extensions: `images/solana-dev/test.sh`, `packages/cli` (the `tsap` shell function), `packages/fnox`'s
  install.sh.

When this is done:

- When core or a package needs what ppm installed, or a package's metadata, it shall call ppm's
  commands; `.ownership-allow` shall have no `:ppm:` line.
- Where a read is a hot path (the kinds register, the rpc declarations), measure the command first;
  if it is too slow, ppm gains a cheaper read (a stamp, a cached list), not a file read elsewhere.

Some may be core's to keep (paths.sh setting the variable, tool.sh checking a manifest): say so
and move the declaration, rather than allowing it.

Asked (answered below):

1. `distro/lib/anfs/tool.sh` (`anfs tool validate`, 12 lines): it lints the manifest of the package it
   is pointed at, in a checkout, before ppm has installed it: version, a quoted description under
   80, `meta.anfs.min`, `meta.kinds`, `onboard:` questions, `meta.scripts`, and the sibling
   packages' titles. No ppm record is read. Recommended: core's to keep, as the item foresaw, the
   exemption moved into the rule (`lib/anfs/ownership.sh`'s "Never a hit": anfs tool check reading
   the package it checks, as a package reading its own manifest) and the allow line deleted. The
   other way: package.yml's own rows (parses, version, description, anfs.min) move to `ppm validate
   <dir> --json` and tool check shows them, the onboard and scripts reads through a manifest read
   ppm hands out (`ppm show <dir> --json`). The line stays until you choose.

## Log

### 2026-12-24

- Done as decided (kernel f54dbe3d, 0500f684): anfs tool check reads no package.yml. ppm gained a package by its directory (a path: /, ., ~; no source list needed): `ppm validate <dir> --json` gives the rows tool check shows (package.yml, description, anfs.min; a CHECK column, layer for the rows by name), `ppm show <dir>...` takes several packages and has scripts, kinds (the defaults filled in) and questions (--json only). tool.sh: one ppm validate and one ppm show a package, one ppm show for the siblings' titles (only with onboard questions); meta.kinds comes from show, not validate (its rows stay the three tool check shows). anfs tool check over all 87 packages of kernel and extensions, before and after: identical but the help's times. Tests: ppm validate.bats, list.bats; tool.bats (+ onboard choices); ownership.bats, vrm bench, core detail/rpc/config: pass, but settings.bats's anfs.env and ppm.env rows, failing on main before. The allow line goes; tests/ownership.sh and layering.sh 0. Merged ff-only, not pushed.
- rsm's facts.sh reads the version bumps from ppm git history ls --json (anfs-0iq1y, kernel a73fc66d): its .ownership-allow line for ppm:packages is gone.
- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): its `:ppm:` debts.
- Paid 18 of the 20 lines (kernel fb911107..57922bb5, one commit a caller; extensions
  707d236, d66a1b1, c2285d5). ppm gained `lib/ppm/installed.sh` (packages/ppm/tests/installed.bats):
  `ppm_installed`, `_list`, `_names`, `_version`, `_newer` (the folders' times, no process),
  `_watch`, `_bins`, `_manifests`, `_meta <key>` (`ppm list --meta`'s value in-process),
  `ppm_claims_rename`, `ppm_depends`, `ppm_lock`/`ppm_unlock`, `ppm_homes`; and
  `lib/ppm/relocate.sh` (`ppm_relocate`: organization migrate's ppm step, moved from rename.sh as
  it was). A library, not commands: the callers are core's libraries in-process (the kinds
  register's and sections' stamps on every tool's start, rpc's declarations, anfs bug, which must
  not run a broken ppm). Core's kinds gained `anfs_kinds_declare_json` (stacks.sh's pending kinds,
  from `ppm list --all --meta kinds`, matched by dir; a test where there was none).
- Hot paths, measured: kinds' freshness 0.81 ms before, 0.86 after (100 checks, 59 packages; the
  cache byte-identical); `anfs_sections_load` 39 ms, 35 after (20 loads); `anfs rpc anfs.version`
  0.75 s both; `psm ls --json` 0.42 s, 0.43, the same output. `ppm_installed_newer` reads the
  folders only (ppm replaces a record, anfs_record_write): rpc-declared.bats and sections.bats now
  replace a record as ppm does, not touch it in place; with every file's time too the check was 1.9
  ms.
- paths.sh's PPM_STATE_HOME and PPM_CACHE_HOME under another root moved to ppm (`ppm_homes`, called
  by bin/ppm before anfs_tool_paths): every reader goes through ppm's library, which follows the
  root itself. pcm's `legacy/compose.sh` and `quadlet.sh` (anfs-3l4nz) read PPM_CACHE_HOME and now
  get the home's under a root.
- cli.sh: a false positive (`cli_package_version` reads the running tool's own package.yml); its
  variable named `pkg_dir`, the rule's mark of a package's own. cli's `tsap` showed
  `$XDG_DATA_HOME/ppm`, which ppm no longer keeps: now `tsap <package>` is `ppm path`'s directory.
- Left: tool.sh (above) and `packages/rsm/home/.local/lib/rsm/facts.sh` (`ppm:packages`), a false
  positive: rsm reads versions from `git log -p -- '*package.yml'`, git history, which the rule
  says is no tool's; the scanner sees the pathspec on a continuation line with awk. Kept;
  recommended with anfs-860hm: the scan leaves out a `git log`/`show`/`diff` pathspec, then this
  line and rsm's `stm:stacks` (anfs-3l4nz) go.
- Not flagged but the same debt, left as they were: skill.sh's `anfs_skill_source_folders` and
  onboard.sh's offers read every source's package.yml through a variable (`ppm list --all --meta
  skills`, `--meta` has no top-level `onboard:`).
- Tests (temp HOME): ppm installed, root, list; core config, onboard, report, rpc-declared, rpc,
  sections, setup, skill, organization, resolve, registry; stm stacks, rename; psm skills; fnox
  wraps; tests/ownership.bats: all pass but setup 8, organization 19, resolve 31, registry 41-42,
  each failing on main before. `anfs tool check` ppm, core, stm, rsm, fnox, cli: no new fail.
  tests/ownership.sh 0 in both. Merged ff-only, not pushed.

**Decided:** (the person, 2026-12-25) `anfs tool check` goes through ppm, as the rule says: package.yml's rows from `ppm validate <dir> --json`, the onboard and scripts reads from `ppm show <dir> --json`; the allow lines go. rsm's `git log -p`: `ppm git history ls` (anfs-0iq1y).
