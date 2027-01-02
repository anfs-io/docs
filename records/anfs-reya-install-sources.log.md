---
status: done
summary: install.sh --sources DIR (links the sources it would clone from DIR/<alias>); a linked source is never cloned or pulled; the round trips and ppm container|vm install on it; pcm.env documents PCM_FILE (core 73fe8e0: anfs 0.26.0, pcm 0.12.1; anfs-dev e16c6c6: dev 0.1.24)
started_at: "2026-12-15"
completed_at: "2026-12-15"
---

# Log: records/anfs-reya-install-sources.md (core 73fe8e0, anfs-dev e16c6c6)

Reviewed first (the plan's "Review" section), then built in worktrees (`~/work/setup-07/{core,anfs-dev}`,
branch `setup-07`), rebased onto main, fast-forwarded, not pushed; worktrees and branches removed.
Status is `done`, not `verified`: the round trips and the VM scripts were changed but not run (no
VM; the round trips with the person, machines/10).

## The review

- `/src` is now the machine file's volume (anfs-test-macos 0.2.0), the harness's `--src`, pcm's
  `anfs-sources` mount set; install.sh takes DIR, whatever mounts it.
- The `--repo` alias finding was fixed (core f1a82ba): dropped.
- The Open point (a linked `--repo` checkout pulled by `anfs src update`) is settled by extending
  the existing rule "local-path sources are never pulled" to a source whose directory is a link;
  not a new decision for the person. "Pull when clean" set aside: it moves a person's working copy.
- Four places pre-linked `/src/<alias>` and wrote `user.list` (roundtrip, roundtrip-macos, `ppm
  container install`, `ppm vm install`), plus the person's `~/scratch/vm-mac/install-anfs*.sh`.

## What was built

**core (anfs 0.26.0)**
- `install.sh --sources DIR` / `ANFS_INSTALL_SOURCES`: `link_source` (core, in `clone_anfs`,
  before the clone) and `link_sources` (every alias `anfs src list --json` names that DIR has),
  run after the base packages are linked and again after `--repo`, before `anfs src update`.
  DIR made absolute; not a directory or no value: an error before anything is done. A source
  directory already there is left (warned when it is not DIR's). Piped, the bootstrap libraries
  come from `DIR/core`. No `user.list` written. Header, README ("Advanced Installation"),
  AGENTS.md ("Your Customization Repo").
- `sources.sh`: `gitsrc_linked`; `gitsrc_update` prints `Not pulling <alias>: a link to <path>
  (a local checkout)` (silent with `--auto`) and neither clones nor pulls it;
  `gitsrc_update_stale` skips it; `src ssh` leaves its origin; `src list` shows the link's path
  as its URL (a local-path entry's too, which showed the checkout's origin before).

**core (pcm 0.12.1)**: `pcm.env`'s Internal section documents `PCM_FILE` (settings.bats 3 passes).

**anfs-dev (dev 0.1.24)**
- `roundtrip`, `roundtrip-macos`: `bash /src/core/install.sh --sources /src`, then the other mounted
  sources (anfs-dev, acme, a job's others) with `anfs src add /src/<alias>` + `anfs src update`. In
  `roundtrip --all`, `.config`, `.local`, `.local/share` stay ignored, the comment now says why
  (install.sh makes them; implode --all removes them only once empty).
- `ppm container install`, `ppm vm install`: `install.sh --sources /src [args]`, the `--pushed`
  clone check kept; they add no other source (before, every `/src/*` was in `user.list`; with
  `--repo` that list was replaced anyway).
- AGENTS.md ("The Round Trips"), packages/dev/README.md.

## Tests

Each named file alone under `env -i`, a temp HOME with every XDG dir inside, `timeout`, `</dev/null`.
- New: anfs `install-sources.bats` (8: `--script-only --sources` under /bin/bash with git, curl and
  wget stubs failing, so no clone or download; the env var; errors; piped; a source in the way;
  no `--sources` still clones; `link_sources`; main's order). `sources.bats` +2 (linked: not
  pulled by update/auto/stale; list shows the path, ssh leaves the origin). 31/31.
- Pass: anfs `settings` (8/8, was 3 failing), `bash`, `xdg`, `system`, `repo`, `onboard`, `move`,
  `push`, `rpc`, `stacks`; ppm `layered-deps`, `manifest`, `plan`, `records`, `software`, `upgrade`;
  psm `skills`; anfs-dev `bash`, `hooks`.
- **A real install in a Linux container** (a throwaway pcm project in the scratchpad: Debian 13,
  owner with passwordless sudo, Homebrew/yq/mise prebrewed; core's worktree, stack and a test user
  repo mounted read-only at `/src`; `pcm run box /scenario.sh <mode>`; removed after):
  - `--sources /src`: core and stack linked from `/src`, the installed anfs the worktree's, no
    `user.list`, `anfs src update` pulls nothing (`Not pulling core/stack`), `src list` shows the paths.
  - `--sources /src --repo /src/myrepo` (its `user.list` names it by a GitHub URL nobody can pull):
    the repo is source `mine`, linked; `user.list` the repo's link; `anfs src update` does not pull it.
  - No options: core and stack cloned from GitHub, no `user.list`; install.sh's steps ran.
  - All three ended non-zero, not from install.sh: with `--sources`, `anfs install system` left
    core/system `partial` (core/ui: the nats reader file it mounts does not exist; BACKLOG); with no
    options, GitHub's pushed core (behind local main) stopped at `pcm is not installed` (69).
- Not run: the round trips, `ppm container|vm install`, anything that boots a VM.

## For the person

- `~/scratch/vm-mac/install-anfs.sh` and `install-anfs-2.sh` still pre-link and write `user.list`.
  Replace their bodies with `bash /src/core/install.sh --sources /src` (plain) or `... --sources /src
  --repo /src/rjayroach` (keeping the askpass lines). Their `pmm.yml` still needs `volumes:` and
  `size:` (BACKLOG, the cleanup's item).

## Left

- core/ui fails on a fresh install (Linux container, no core/nats): BACKLOG.
- The anfs-test-macos image still makes `/src` with `synthetic.conf` (machines/09's plain images).
- `anfs src add <local path>` links only at the next `anfs src update` (the round trips run both).
