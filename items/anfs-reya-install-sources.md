---
type: item
id: anfs-reya
title: "install.sh --sources"
kind: plan
state: done
unit: setup
alias: [setup/07]
created: 2026-12-13
objective: "install.sh takes local checkouts for its sources (--sources DIR), so a test or a person installs an unpushed anfs on a fresh machine with install.sh's own options and nothing invented around it"
v1_status: "done 2026-12-15 (reviewed against machines/06-08 and the 2026-12-15 cleanup; built: core 73fe8e0, anfs-dev e16c6c6; log.md)"
---

# Plan 07: install.sh --sources

## Why

Testing an install means testing install.sh itself, with its own options: `--repo` for a user's
repo, none for a newcomer (onboarding's main case: no git repos, maybe no GitHub account). The one
thing the round trips and the VM scripts invent is pre-linking core and stack from `/src/<alias>`
into `~/.local/share/anfs/sources/` and writing `user.list`, so install.sh uses the working trees
instead of cloning GitHub's (2026-12-13, `~/scratch/vm-mac/install-anfs*.sh`).

## Review (2026-12-15)

Against what machines/06-08 and the cleanup built (core 3fc21a7, anfs-dev d76ad41).

**What changed since the draft**

- `/src` is no longer the image's to say. anfs-dev's test machine mounts the sources as a
  Compose volume (`machines/anfs-test-macos` 0.2.0: `volumes: ["${ANFS_SOURCES_HOME}/*:/src:ro"]`),
  `roundtrip-macos` passes `--volume <copy>/<alias>:/src/<alias>:ro`, the Linux harness `--src
  alias=dir` (at `/src/<alias>`), pcm's `anfs-sources` mount set `target: /src`. The image still
  makes `/src` with `synthetic.conf` until machines/09 (plain images); install.sh does not care:
  it takes whatever DIR the machine mounts.
- `--repo` with a repo whose own `user.list` names it otherwise (the "finding being checked") is
  fixed: core f1a82ba, `gitsrc_add_own` (`anfs src __own`). Dropped from Related.
- machines/10 (draft, after 09) moves the round trips onto a `pmm.yml` and a `compose.yml` and
  retires `ppm vm`/`ppm container`. It keeps `install.sh --sources /src` as built here; nothing
  here waits for it.

**What --sources replaces (four places, one invention)**

`roundtrip`, `roundtrip-macos`, `ppm container install` and `ppm vm install` (anfs-dev
`packages/dev`), and the person's `~/scratch/vm-mac/install-anfs*.sh`, all do the same before
`bash /src/core/install.sh`: link every `/src/<alias>` into the sources and write `user.list` with a
local-path line for each (`/src/<alias>  <alias>`), core last. Local-path lines are what keep
`anfs src update` from pulling them. Two problems with it besides being invented: install.sh
writes no `user.list` (its header, rule 7), and with `--repo` the plain `user.list` is replaced by
the repo's link, whose git-URL lines then name the linked checkouts, which `anfs src update` pulls
(the Open point below).

**Decided here (covered by an existing rule, not a new decision)**

The Open point: **a source whose directory is a link is never cloned or pulled**, whatever its
list line says. AGENTS.md ("Your Customization Repo") and `sources.sh` already say a local-path
source is never pulled; a link to a checkout is a local source, so the rule is extended, not
made. "Pulled only when clean and on its upstream branch" was set aside: it changes a person's
working copy under them. `anfs src list` shows such a source's path as its URL.

## Built

```sh
install.sh --sources /src                          # a newcomer, no repo
install.sh --sources /src --repo /src/rjayroach    # with a user repo
```

- **`--sources DIR`** (or `ANFS_INSTALL_SOURCES`): every source install.sh would clone, core and
  the lists' (`system.list`; with `--repo`, the repo's `user.list` too), is linked from
  `DIR/<alias>` when DIR has it, before anything would clone it: core in place of the clone,
  the lists' after the base packages are linked and again after `--repo`. The rest as usual
  (cloned by `anfs src update`). A directory in DIR no list names is not made a source: `anfs
  src add DIR/<alias>`. DIR must exist; an existing source directory is left (a re-run), with a
  warning when it is not DIR's. Piped (`curl | bash -s -- --sources DIR`), the bootstrap
  libraries come from `DIR/core`.
- **`anfs src update`, the automatic update and `anfs src ssh` leave a linked source alone**
  (`sources.sh`), the rule above.
- `--repo` unchanged; it may be a path under DIR.
- The round trips and `ppm container|vm install` run `install.sh --sources /src` (plus askpass /
  sudo priming for unattended runs, which they already had) and add the sources no list names
  (`anfs-dev`, `acme`, a job's others) with `anfs src add` + `anfs src update`, as a person would.
  `ppm container|vm install` add none: the lists' sources only.

## Test spec

- core `packages/anfs/tests/install-sources.bats`: install.sh's option and env var (a missing
  DIR, no value), `--script-only --sources` links core and the base packages from DIR with no
  clone (git stubbed to fail on clone), linking the lists' aliases (only those DIR has; an existing
  directory left, warned), and the bootstrap libraries from DIR/core.
- core `packages/anfs/tests/sources.bats`: a linked source with a git URL line is not pulled by
  `src update` nor the automatic update, `src ssh` leaves its origin, `src list` shows its path.
- A real install in a Linux container (a throwaway pcm project, the worktrees mounted read-only
  at `/src`): no options, `--sources /src`, and `--sources /src --repo /src/<repo>`; then `anfs src
  update` pulls nothing linked.
- Not here: the round trips themselves and any VM (with the person, machines/10's run).

## Related

- `items/anfs-eysi-revisit.md` (onboarding) uses the same flags.
- `items/anfs-hps9-retire-ppm-vm.md`: the round trips' machines as project files.
