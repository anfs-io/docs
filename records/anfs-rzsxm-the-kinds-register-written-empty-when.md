---
type: item
id: anfs-rzsxm
title: "The kinds register written empty when ppm answers [] mid-merge: every dsm and wim command fails"
kind: bug
state: done
unit_id: i1bzyccu4i
name: possum
created_at: "2026-12-29T13:11:14+08:00"
closed_at: "2026-12-29T13:25:36+08:00"
generated: {by: claude, at: "2026-12-29T13:11:06+08:00"}
---

# The kinds register written empty when ppm answers [] mid-merge: every dsm and wim command fails

At 13:04 on 2026-12-29, right as kernel's `updater-prod` was fast-forwarded to main, the kinds
register's cache (`~/.local/state/anfs/kinds/declared`) was rebuilt with its 68 `#watch` lines and
no kind at all. Every dsm and wim command then failed: `dsm: --type units: no record type dsm keeps
(none)`. `ppm list --meta kinds --json` answered correctly a minute later; moving the cache away
rebuilt it with 87 kinds.

`_anfs_kinds_build` (kernel `distro/lib/anfs/kinds.sh:256`) checks `want` (the installed packages
that declare kinds) only when ppm's answer is non-empty and not `[]`: an empty or `[]` answer from a
ppm caught mid-merge (its package.yml files changing under it) writes an empty register, which then
looks fresh because the watched files did not change again.

Fix: never write a register with no kind while any installed package declares kinds (ppm's
manifests say so without ppm's answer); an empty build returns 1 and leaves the old cache. Test: a
fake ppm answering `[]` with a manifest that declares kinds leaves the old cache in place.

## Log

### 2026-12-29

- state: draft → done (claude)
- Fixed (kernel eb099a5a, ff to main): _anfs_kinds_build, with no kind in ppm's answer ([] or nothing), reads the installed manifests (ppm_installed_manifests); one declaring meta.kinds makes it return 1 and keep the old cache. Tests: kinds-cache.bats 11/11 (3 new, the 2 kept-cache ones failed before the fix); a build from this machine's tracker into a scratch cache: 87 kinds.
