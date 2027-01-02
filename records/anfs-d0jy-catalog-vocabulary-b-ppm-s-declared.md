---
type: item
id: anfs-d0jy
title: "Catalog vocabulary (b): ppm's declared resources removed (code, tests, docs)"
kind: plan
state: done
unit_id: 6uto690puj
blocked_by_ids: [anfs-r353]
created_at: "2026-12-17T17:44:42+08:00"
closed_at: "2026-12-17T18:18:23+08:00"
generated: {by: claude-code, at: "2026-12-17T17:41:12+08:00"}
---

# Catalog vocabulary (b): ppm's declared resources removed (code, tests, docs)

## Spec

ppm's "Declared Resources" get the name the person picks (anfs-vkaq, Needs the person 1; recommended "extension keys"): `ppm_resource_<key>`, `meta_add_resource`/`meta_resources`, the tracker's `resources:`, tests and AGENTS.md renamed, the old handler names and tracker key still read for one release.

**Decided:** the person, 2026-12-17: remove the mechanism (ppm_resource_<key> handlers, the tracker's `resources:` from them, ppm show's lines, docs), not rename it: no package uses it. Confirm none in any source first.

## Log

### 2026-12-17

- state: draft → done (claude-code)
Landed: core@8dec34b (core/ppm 0.17.0, core/anfs 0.42.2).

- **Checked first (read-only):** no package.yml in any source (core 14, stack 51, anfs-dev 8,
  rjayroach 11, rws 4, cnfs 1; lgat and anfs-admin have none) has a top-level key outside
  `PPM_CORE_KEYS`; none of this host's 54 trackers has `resources:` or lacks `version`.
- **Removed:** `ppm_resource_<key>`/`_remove` dispatch (`_install_declared_resources`,
  `_remove_declared_resources`), `meta_add_resource`, `meta_resources`, `meta_resource_keys`,
  the tracker's `resources:` (no longer carried by `meta_mark_installed`, nor merged by `anfs src
  rename`), `ppm show`'s "Resources (<key>)" and `--json` `resources`, the unhandled-key report.
- **Decided: an unknown top-level key is invalid.** `_pkg_key_errors` (packages.sh) adds
  `unknown key '<key>': not a key ppm reads (put metadata under meta:)` to the manifest's errors
  (`_pkg_manifest`): the package is not installed (as for a bad `links:`), and `ppm show` lists it.
  install.sh's bootstrap (no packages.sh) skips the check; it links only anfs and ppm. A
  version-less tracker (a seed an older ppm left) still reads as no install (by.sh, check.sh,
  `meta_mark_installed`): tolerance, not a writer.
- `PPM_CORE_KEYS`' comment now says what any other key is; AGENTS.md "The keys ppm reads"
  replaces "Declared Resources" (`replaces` added to its list, which it lacked).
- **anfs-dev's hooks' `meta_resources`** (the umbrella sense) collided by name only: they run in
  their own process and never source ppm's packages.sh, and core's is gone now. Left to slice (f).
- **anfs-8f6o** (a handler's seed counts as installed): dropped, nothing writes a seed now.
- Tests: extensions.bats (the ext's same-run reload now through a hook calling its function; an
  unknown key refused, naming `meta:`), records.bats (an old seed), titles in callbacks,
  categories, backup, list; ran those and check, anfs src-rename and detail: all pass.
