---
status: complete
summary: Five doc/code mismatches fixed in core and stack; residue.md and residue-remove.sh list the pre-anfs residue, and nothing was deleted
started_at: 2026-12-13
completed_at: 2026-12-13
deviations: ventoy does not adopt the iso group; the doc was corrected instead. Status is done, not verified, because one named test file (iso.bats) has a failure that is also on main.
---

## In the repos

Both repos were changed in worktrees under `~/work/resources-cleanup-{core,stack}`, then
fast-forward merged into `main`. The worktrees are removed and nothing was pushed.

**core** (`96f1c10..7473942`)
- `f653db2` psm 0.1.10:
  - core AGENTS.md "Lists and --json" rule 3 now says pcm and pmm (and `iso`'s catalog) have the
    implicit `local` source. psm has none: its `~/.config/psm/*.yml` are configs named by their
    file, read after the sources' `skills/`. (Item 1, described and not redesigned.)
  - The `builtin` repo is gone from psm's `example.yml` and from psm's AGENTS.md. A source's
    `skills/` is what psm syncs without a config. (Item 2.)
  - AGENTS.md's iso.sh note now says `bin/iso` is the only caller of `anfs_iso_cli`.
- `7473942` anfs 0.3.7:
  - `isos` is added to `GITSRC_DIRS` (`anfs_gitsrc_env`), so `anfs src list`'s `provides` shows it.
    New test in `stacks.bats`: "src list shows isos in PROVIDES". It fails without the change and
    passes with it. AGENTS.md's "One tool, one top-level directory" says so. (Item 5.)
  - The header of the shipped `system.list` now says what a protected copy is
    (`ppm file protect` / `unprotect`). (Item 4.) The shipped file is linked by core/anfs, and
    its header already said "symlink". The machine's `~/.config/anfs/system.list` is a plain
    file because the person protected it (`~/.local/state/ppm/installed/protected.yml`, `git@`
    URLs). Its "stow symlink" header is the copy's own old text. That file was left alone and is
    a row in anfs-8hpd-cleanup.residue.md.

**stack** (`1ad9c5f..08fb028`)
- `08fb028` AGENTS.md: the catalog and the store have one command, core's `iso`. ventoy calls
  `lib/anfs/iso.sh`'s functions, not its commands. (Item 3.) Adopting was not done: since the
  `iso` tool exists, iso.sh's own header says other tools call the functions and not the
  commands, and no tool but `bin/iso` calls `anfs_iso_cli`. No package changed, so no version
  was bumped.

## Tests

Each was run with `timeout 300 bats <file> </dev/null`, in a temp HOME with the XDG variables
inside it.

| File | Result |
| --- | --- |
| `core/packages/anfs/tests/stacks.bats` | 34/34 ok (the new test among them) |
| `core/packages/anfs/tests/sources.bats` | 29/29 ok |
| `core/packages/psm/tests/sources.bats` | 16/16 ok |
| `core/packages/anfs/tests/iso.bats` | 34/35. **not ok 29** "iso ls: an older release is outdated, the newest verified; prune deletes the older; rm takes @version" (line 806): it expects SIZE `18`, and `iso ls` prints `18B`. It fails the same way on main before this change. Added to BACKLOG. |

## On this machine

`anfs-8hpd-cleanup.residue.md` and `residue-remove.sh` are written here. The script was not run on the real
`$HOME`. It was only checked with `bash -n` and on a scratch HOME.

## Backlog

- core's `iso.bats` test 29 (above).
- `stack/containers/telemetry/README.md` still points at `~/.config/pcm/registry.yml`.
