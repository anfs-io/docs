---
type: item
id: anfs-cgaui
title: "A --commit flag for every tool that writes into a source"
kind: idea
state: done
tags: [christmas-2026]
created_at: "2026-12-23T05:55:04+08:00"
closed_at: "2026-12-23T06:34:36+08:00"
generated: {by: claude-code, at: "2026-12-23T05:54:54+08:00"}
---

# A --commit flag for every tool that writes into a source

The person (2026-12-23), after `wsm new marketing` said "commit it in ~/.local/share/anfs/sources/
anfs/anfs": should `wsm new` have a flag that commits? Some tools create a lot of things; a flag
to commit could be handy across them.

Claude (proposed, not decided): yes, as a convention of every tool, not one tool's flag.
1. `--commit` in core's shared flags (cli.sh, beside `--json`), for every tool that writes into a
   source: `wsm new`, `wsm repo add`, pcm's and pmm's new resources, `anfs tool new`.
2. It commits only the tool's own paths (`git commit --only`), with a generated message
   (`wsm new anfs/marketing`); it never pushes (that stays the person's go).
3. A setting makes it the default: `ANFS_COMMIT=auto` in anfs.local.env.
4. No `-C`: most tools mean "change directory" by it (git, make, tar).
5. Part of the tool contract (anfs-x11ls): a tool that writes into a source declares it, and
   `anfs tool check` checks it offers `--commit`.
Precedent: dsm commits every change it makes.

**Decided:** (the person, 2026-12-23) all five, as proposed above.

## Built (Claude, 2026-12-23)

kernel 3179fac, f155b0c; extensions 25e0397. Not pushed.

- **The library**: `distro/lib/anfs/commit.sh`, loaded with cli.sh. A command declares
  `cli_cmd ... --writes-source`; cli.sh gives it `--commit` and `--no-commit` (no short form).
  It records each path with `anfs_wrote` (a link followed to its target) and may name the
  commit (`anfs_commit_message`, default the command and its positional arguments). When the
  command returns 0, the library makes one commit per repository: `git add -A` and then
  `git commit --only` of those paths, on the current branch, with hooks run and
  `ANFS_COMMIT_TRAILERS` added. It never pushes, and it prints `committed <sha> in <repo>`.
  Without `--commit` it prints `next: commit it in <repo> (--commit does it)`. It refuses, leaving
  the files as written, when the repository is in a merge, rebase, cherry-pick or revert, when
  HEAD is detached, or when one of the paths is already staged. A refusal is a warning under
  `ANFS_COMMIT=auto` and exit 1 under `--commit`. A failed command commits nothing.
- **Settings**: `ANFS_COMMIT=auto` (default `off`), with `--no-commit` to skip one run, and
  `ANFS_COMMIT_TRAILERS` (`;` between trailers). Both are in anfs.env.
- **The contract**: `anfs tool check` has a new `commit` row. It fails when a command declared
  `--writes-source` has no `--commit`/`--no-commit`, when a tool calls `anfs_wrote` but declares
  nothing, or when it declares but never calls `anfs_wrote`. It warns when a tool prints a
  "commit it in" hint and records nothing. `__commits` lists the declared commands.
- **Adopted**:
  - `anfs tool new`
  - `pmm image new --source` (pcm has no command that writes into a source: `pcm init` writes
    the current directory)
  - `hrm add`, `seat` and `unseat`
  - `ppm file add`, `claim` and `reset`
  - `wsm new`, `add`, `id --new`, `migrate` and `repo move`, as the second commit, after u4xd4
    merged
  - extensions' vsm: `init`, `vault add`, `create` and `record`, `item move` and `secret add`.
    vsm checks for the declaration and falls back to its old git hint on an older core.
  - Not adopted: `wsm repo id --new`, which writes into clones, not sources. dvm, vrm and dsm
    already commit every write by design.
- **Docs**:
  - kernel docs/reference "What every tool takes", packages/anfs README and core AGENTS.md
    ("The Command Line", Configuration, the check)
  - the READMEs and skills of hrm, wsm, vsm and pmm-images
  - the anfs-tool skill, which gets a MUST rule
- **Tests**:
  - commit.bats: temp repositories, several sources, a link, a removal, trailers, `auto` and
    `--no-commit`, and the refusal cases, including a worktree
  - one test each in tool.bats, image-sources.bats, hrm.bats, seats.bats, file-commit.bats,
    manage.bats, ids.bats, repo-move.bats and vsm's secret.bats
  - `anfs tool check` passes on hrm, pmm, wsm and vsm. pmm's `run -h` 27/25 was already failing
    on main.
- **agm**: its distro/lib changes (detail.sh, paths.sh, resolve.sh, sources.sh) do not overlap
  with this work.
- **Seen, not fixed**:
  - `ppm file add` prints `by.sh: line 166: <org>: unbound variable`.
  - On main, in this environment, `settings.bats` (ANFS_MACHINE_DEFAULT, ANFS_SCOPE_SPACE,
    PPM_MSG_FILE), `registry.bats` (dsm, tsm), `bash.bats` (psm) and `layering.bats` 8 fail.
  - The `claims` row of `anfs tool check` pipes into `grep -q`, the same SIGPIPE pattern the
    `commit` row had, so a large tool may be skipped.

## Log

### 2026-12-23

- state: draft → done (claude-code): built: --commit in core, adopted by anfs tool, pmm, hrm, ppm, wsm, vsm
