---
type: item
id: anfs-fxou
title: "Catalog vocabulary (c): images promoted to a top-level images/ kind"
kind: plan
state: done
unit_id: machine-images
blocked_by_ids: [anfs-d0jy]
created_at: "2026-12-17T17:44:42+08:00"
closed_at: "2026-12-17T18:30:01+08:00"
generated: {by: claude-code, at: "2026-12-17T17:41:16+08:00"}
---

# Catalog vocabulary (c): images promoted to a top-level images/ kind

## Spec

`images/` is a top-level kind (anfs-vkaq): pmm reads `<source>/images/<name>/` (and `~/.config/pmm/images/` locally), core's and stack's images move there with history, sources' provides/manifests, the pmm-images skill and tests follow, and `machines/images/` is still read, with a deprecation warning, for one release (anfs-6do3's image moves with them).

## Log

### 2026-12-17

- state: draft → done (claude-code)
Landed: core@b232848 and core@e2f0f06 (core/pmm 0.15.0, core/anfs 0.43.0), stack@4e83845,
anfs-dev@59b253f (dev 0.2.4).

- **pmm reads `<source>/images/<name>/`.** `anfs_catalog` gained an `<old dir>`: a source with no
  `images/` is read from `machines/images/` for one release, with a warning once per source and
  run naming `git mv machines/images images`; beside an `images/` the old directory is not read
  (warned). `ANFS_SRC_OLD_QUIET=1` silences it.
- **Local: `~/.config/pmm/images/`** (decided by the XDG rule: a definition the person declares
  is CONFIG, and the local origin mirrors a source's layout, as pcm's `~/.config/pcm/containers`).
  `~/.config/pmm/machines/images/` is read for one release when it holds an image and the new
  directory is not there (bin/pmm, a warning with the `mv`). This host's old one is empty: nothing
  to move.
- `anfs_tool_dir pmm` says `machines images` (both kinds); `anfs src install`, `src list`'s
  provides and `src show`'s counts follow; `pmm install <source>/` accepts a source with only
  `images/`. `pmm image new --source` writes `images/`; completion, `pmm image cd`, `pmm help
  images`, AGENTS.md (kinds table, Images, resolve.sh), the pmm-images skill, stack's AGENTS.md
  and docs/pdt.md, anfs-dev's AGENTS.md and fixture README say `images/`. anfs-dev's hooks'
  `META_KINDS` read `images/` and, for one release, `machines/images/`.
- **Moved** with `git mv`: core's debian-13, debian-13-netinst, fedora-44, fedora-44-netinst;
  stack's app-host, rails-dev, solana-dev; anfs-dev's anfs-dev, anfs-test-macos, the acme
  fixture's hello. Core's move landed as two commits (the rebase's autostash unstaged the
  removals): core's images' history before b232848 is under `machines/images/<name>`.
- **Build keys unchanged:** a key hashes image.yml (not its path), the answer file, the steps'
  fingerprints (contents; the names a fingerprint prints are not in the key) and `files/`.
  Checked: `def_key` of core's four images on both arches, from main's layout and the new one,
  identical. Nothing rebuilds for the move but anfs-dev's `anfs-dev` (its `.anfs` step is
  `sources: host`: every source's HEAD is in its key, so any commit makes it stale anyway).
  Image versions not bumped (`version:` is in the key).
- Tests (temp HOME; pmm's with `ANFS_TESTS_PMM_PCM=1`, named files only): pmm image-sources (a
  new test: the old layout read and warned once, images/ winning beside it), sources,
  image-build, image-transfer, image-validate; anfs cd, sources; anfs-dev hooks: all pass.
