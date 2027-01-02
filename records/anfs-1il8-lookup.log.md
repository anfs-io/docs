---
status: done
summary: resolve.sh is the one lookup library (catalog.sh folded in and deleted); one rule for every kind; ppm's layering opt-in; pcm's x-pcm.depends_on follows the dependency rule (anfs 0.24.0, ppm 0.11.2, wsm 0.16.1, pcm 0.9.0, pmm 0.4.2)
started_at: "2026-12-15"
completed_at: "2026-12-15"
---

# Log: records/anfs-1il8-lookup.md (core 6ca4f4b)

Worked in a worktree (`~/work/pmm-lookup/core`, branch `pmm-lookup`), fast-forwarded into main,
not pushed. Status is `done`, not `verified`: pcm's and pmm's bats suites were not run (off, per
ROADMAP), so the pcm tests changed here have not run; the same cases were run by hand (below).

## What was built

- **`lib/anfs/resolve.sh` is the one library**; `catalog.sh` and `tests/catalog.bats` are gone.
  - `anfs_sources <dir> [<local alias> <local dir>]` fills `ANFS_SRC_NAMES`, `ANFS_SRC_DIRS` (a
    source's root; empty for local) and the new `ANFS_SRC_KDIRS` (the directory holding the
    names) and `ANFS_SRC_KIND`. A source whose alias is the local one is ignored with catalog.sh's
    warning.
  - `anfs_catalog <dir> <marker> <local alias> <local dir>`: the local origin plus the marker
    (`ANFS_RESOLVE_MARKER`): what pcm and pmm load through.
  - catalog.sh's functions, renamed: `anfs_id` (was `catalog_canon`; not `anfs_canon`, which is paths.sh's path resolver), `anfs_dir`,
    `anfs_source_index`, `anfs_source_kdir` (was `catalog_source_dir`), `anfs_ids`
    (`catalog_all_ids`), `anfs_effective_ids`. `anfs_list` honours the marker.
  - `anfs_resolve`: the first match of a name by default; `ANFS_RESOLVE_LAYERS=true` keeps every
    layer. It replaces `ANFS_RESOLVE_FIRST`, whose default was the other way round.
  - `anfs_find` without `ANFS_NAME_NEST` takes a one-segment name only (catalog_canon's rule).
- **ppm** sets `ANFS_RESOLVE_LAYERS=true` (`lib/ppm/packages.sh`, so ppm's own process and its
  tests have it; move.sh's layers note reads it); onboard.sh's package order sets it in its
  subshell. **wsm** drops `ANFS_RESOLVE_FIRST` (the default now). **stacks** unchanged (first
  match already). skill.sh keeps `ANFS_SRC_KDIRS`/`KIND` with the other arrays.
- **pcm**: loads through `anfs_catalog`; `canon` takes `[min]`; `dep_canon <id> <spec>` resolves
  a declared `x-pcm.depends_on` entry from the service's own origin down, and `dep_unknown` says
  why one is not found. Used in deps (`dep_ids`, `start_deps`), validate (`check_deps`), remove
  (both deprovision loops), run (`declared_deps`), ingress (`is_ingress_dep`). The implicit
  dependencies pcm adds (the active proxy, edges) are host settings and resolve as before.
- **pmm**: machines and images load through `anfs_catalog`; profiles read `ANFS_SRC_KDIRS`. Image
  `from:` already used the rule. Networks keep their own loader (`load_networks`): they leave
  sources in 07, so they were not moved onto the library.
- **psm and iso: not moved** (BACKLOG). psm's `_anfs_skill_by_name` already follows the rule
  (first wins, the rest shadowed) over `anfs_sources skills`, but runs inside wsm too, whose global
  `ANFS_RESOLVE_MARKER=space.yml` would make `anfs_find` demand a space.yml: not trivial. iso's
  catalog is entries in one `isos/isos.yml` per source, not directories: not the library's shape;
  its rule (local first, the first catalog with the id wins) is the same already.
- Docs: core AGENTS.md ("Source Precedence" states the rule; the library paragraph; pcm's
  `x-pcm.depends_on`; pmm's "one kind loaded"; the lib list), anfs.env (`ANFS_RESOLVE_LAYERS`),
  anfs README, the `anfs-tool` and `pcm-containers` skills, `pcm help services`.

## Behaviour changes

1. **pcm `x-pcm.depends_on` follows the dependency rule.** A dependency resolves in the service's
   own origin or a lower-priority one, bare or `source/name`. Before, a bare name was the
   highest-priority match anywhere, so a local (`~/.config/pcm/containers/postgres`) or
   higher-source `postgres` replaced stack's for every dependent. Now:
   - a source's service never depends on a local one: `lgat/twenty`'s `postgres` is
     `stack/postgres` even when a local `postgres` exists (and `pcm up twenty` refuses while the
     local one runs: one name runs at a time);
   - a local service may depend on anything (it is the highest origin);
   - a dependency only a higher origin has is a `pcm validate` error (and `up` warns):
     `x-pcm.depends_on: 'db' is hi/db, above lo: a dependency is in the service's own source or a
     lower-priority one`; `source/name` above the service likewise.
   No setup on this Mac changes: every real dependency (lgat/twenty → postgres, valkey;
   stack/authentik, glitchtip, n8n → stack's) resolves lower or in the same source, and there is
   no `~/.config/pcm/containers`. `pcm show/validate` of twenty, glitchtip, n8n, authentik, ui and
   traefik print the same on main and the branch.
2. **`ANFS_RESOLVE_FIRST` is gone; first match is the default, `ANFS_RESOLVE_LAYERS=true` asks for
   layers.** A caller of `anfs_resolve` outside core that relied on the layered default (none
   found: no source but core sources resolve.sh, inventory §8) now gets the first match.
3. **`lib/anfs/catalog.sh` is gone** (its functions renamed, above). Nothing outside core sourced
   it (inventory §8).
4. **A non-nesting kind's spec with two slashes names nothing** in `anfs_find` too (`ppm install
   core/a/b` was a lookup of `packages/a/b`; now not found), as catalog_canon already did.

Unchanged, checked: ppm's layering (`ppm deps pmm`: rjayroach/anfs, rws/anfs, core/anfs), `ppm list
-a`, `wsm list --json`, `anfs list --json`, pmm `image list`, `list`, `image show`, `show`, `path`,
`image path`: the same bytes from main and the branch under a temp HOME over the real sources.

## Tests

Each file alone: `timeout 600 bats <file> </dev/null` under `env -i` with a temp HOME and every XDG
dir inside it, the branch and main side by side.

- `anfs/tests/resolve.bats` 22 (was 15; catalog.bats's 6 cases moved in as `anfs_catalog`/
  `anfs_id`/`anfs_ids`, plus: first match by default, `ANFS_RESOLVE_LAYERS`, a qualified
  dependency above refused, one-segment names, resolve over a catalog with a local origin): pass.
- Pass on both: anfs `move` 17, `settings` 8, `stacks` 38, `skill` 11, `onboard` 42, `registry` 76,
  `isolation` 9; ppm `layered-deps` 17, `categories` 9, `list` 17, `plan` 4, `move` 7, `records` 29,
  `software` 13, `upgrade` 22, `manifest` 17, `names` 2; wsm `install` 29, `manage` 36, `move` 9,
  `ids` 8; psm `skills` 29; anfs `tool` 15, `affected`.
- Failing the same on main (pre-existing; BACKLOG): `anfs/tests/pcm-local-env.bats` 2 and
  `pmm-runtime.bats` 6 and `runner.bats` 23 (the bare `!` lines; all known); wsm `skills.bats` 5
  ("no npx: a warning, not a failure", exit status; new to BACKLOG).
- A first run had the temp `TMPDIR` inside the temp HOME: wsm's guard refused every test, and
  pcm-local-env 7, 13, 14 failed on both trees (paths shown as `~`). Rerun with `TMPDIR` beside the
  HOME: those pass. The rerun also caught a real bug before the merge: the first name for the
  library's `anfs_id` was `anfs_canon`, which is paths.sh's path resolver (wsm's root check and
  pmm's project ids use it): wsm install.bats 15 and 22 failed; renamed.
- pcm `validate.bats` (one test rewritten for the rule, one added) and `sources.bats` (the arrays'
  new names) were edited but **not run**: pcm's suites are off. The same cases by hand with the
  branch's pcm under a temp HOME, two fake sources `hi` > `lo`: `lo/app` (`depends_on: [db]`, db
  only in hi) and `lo/app2` (`[hi/db]`) fail validate with the message above; `hi/top` is valid;
  a local `mine` depending on `postgres` gets `local/postgres`, and `lgat/twenty` gets
  `stack/postgres` beside it.
- Not run: pmm's and pcm's bats suites (off), any e2e.
