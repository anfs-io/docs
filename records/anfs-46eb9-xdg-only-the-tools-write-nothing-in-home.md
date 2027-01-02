---
type: item
id: anfs-46eb9
title: "XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work"
kind: plan
state: ready
unit_id: 4s0uotm6r0
blocked_by_ids: [anfs-k61py]
needs: person
tags: [opening-night]
name: tractor
created_at: "2026-12-23T22:13:19+08:00"
generated: {by: claude-code, at: "2026-12-23T22:13:19+08:00"}
---

# XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work

After the 0.51.0 release.

**Decided:** (the person, 2026-12-23) anfs and fleet are completely XDG compliant: the tools never
write into the user's home outside the XDG directories. The person's own content (their config,
their packages) goes into the XDG directories because they are the user.

## What writes outside XDG today

A scan of kernel's and extensions' packages (2026-12-23) finds three kinds:

1. Defaults the tools choose, to go: wsm's `WSM_SPACES_HOME` (default `~/spaces`:
   `packages/wsm/install.sh`, `distro/lib/anfs/rename.sh:95`, `events.sh:178`) and agm's job
   worktrees, `ANFS_WORK_HOME` (default `~/work`: `distro/lib/anfs/work.sh:36`).
2. Paths another program requires, the exceptions: `~/.claude` and `~/.agents` (the harnesses'
   settings and skills), `~/.pi`, `~/.gemini`, `~/.ssh`, `~/.gitconfig`, macOS's
   `~/Library/LaunchAgents`. The rule for them: only the package that needs one writes it, it is
   declared (the package's README and `-n` plan say so), and its remove undoes it (kernel
   AGENTS.md "Every change to the machine is shown and reversible").
3. The person's content: theirs to place.

Also found: the cutover runbook's step 0 (anfs-k61py) wrote `~/k61py-before.*` into home; they move
to `~/.local/state/anfs/k61py-before/` and the runbook says so.

## The design

**Decided:** (the person, 2026-12-23) XDG always, with no question at setup: the spaces' default
is `$XDG_DATA_HOME/anfs/spaces` and the job worktrees' `$XDG_DATA_HOME/anfs/work`. The reasons:
headless and CLI first; no conflict with a `~/spaces` a person already has, or with a person who
dislikes the word; a person who wants a short path makes a link themselves; and it leads people
to the commands (`wsm cd <org>/<space>`, `agm work cd <job>`) instead of `cd`, which they should
be using anyway.

- A check: a test (bats, temp HOME) that runs setup, a space's install and a job, then lists what
  appeared in HOME outside `.config`, `.local`, `.cache` and the declared exceptions: nothing.
- The docs, AGENTS.md and the skills: every mention of `~/spaces` or `~/work` as the default says
  `WSM_SPACES_HOME` and `ANFS_WORK_HOME` (their XDG defaults) and `wsm cd`, `agm work cd`; the
  consumers' docs show the link as the person's own shortcut (`ln -s
  ~/.local/share/anfs/spaces ~/spaces`).
- `anfs setup` says nothing about it: the default needs no word; `wsm cd` is what its next lines
  point to.

**Decided:** (the person, 2026-12-23) the job worktrees keep their own setting,
`ANFS_WORK_HOME` (default `$XDG_DATA_HOME/anfs/work`), so the spaces' home holds only spaces.

**Decided:** (the person, 2026-12-23) this Mac keeps `~/spaces` and `~/work` for now, set in its
settings; they move to the XDG defaults within a day (by 2026-12-24), as part of the cleanup, so
every machine runs the same way. The move is the person's `wsm` commands.

## Log

### 2026-12-23

- state: draft → ready (claude-code)

**Decided:** (the person, 2026-12-23: "Option 1, I totally agree. That's the right way") both
folders are named for their kind, the organisation first, and mirror each other:
`$XDG_DATA_HOME/anfs/sources/<org>/<label>` (as now) and `$XDG_DATA_HOME/anfs/spaces/<org>/<space>`
(the organisation's root space at `spaces/<org>`, its child spaces below). One word for the
namespace a person or a group holds, organisation; "owner" goes into the glossary's Avoid, and
fleet's design moves to it with anfs-e1qgw. `.anfs` is the organisation's default source and a
private repo one more source: no "control repository". `organizations/`, `owners/` and one folder
per organisation holding both were weighed and not taken.

### 2026-12-24

- Built on branch `46eb9` (claude-code): kernel (off main 56a07d21) and extensions (off main
  dfb0613). The inventory: [24 paths](anfs-46eb9-xdg-only-the-tools-write-nothing-in-home.inventory.md),
  7 ours (6 moved here, anfsd's plan display left for runtime), 17 another program's.
- The defaults: `WSM_SPACES_HOME` `$XDG_DATA_HOME/anfs/spaces` (paths.sh's `anfs_spaces_home`, which
  wsm, agm's guard, dsm's stores, events and rename call), `ANFS_WORK_HOME` `$XDG_DATA_HOME/anfs/work`
  (work.sh's `anfs_work_home`); ovm's vaults `$XDG_DATA_HOME/ovm/vaults`, remotefs's mounts
  `$XDG_DATA_HOME/remotefs/mnt`; the k61py runbook's step 0 writes `~/.local/state/anfs/k61py-before/`.
  `anfs implode` keeps the two homes when they hold anything. Tested: a fresh machine's install and
  job leave nothing in home outside XDG (wsm home.bats, agm work.bats).
- The move: `wsm home ls|path|move [spaces|work] [--to DIR] [--back] [-n] [-v] [-i]`. One rename
  per home, then the links in and into it, every git worktree (`git worktree repair`), the jobs'
  `.job.yml`, wsm's, agm's and anfsd's records, each harness adapter's
  (`~/.local/lib/wsm.d/<package>/home plan|move <old> <new>`: the claude package's renames Claude
  Code's project directories and `~/.claude.json`'s keys); recorded in `$WSM_STATE_HOME/home.moves`,
  `--back` reads it. Tested in a temp HOME with real worktrees (a job's, one by hand of a source,
  one elsewhere): wsm home.bats 8, claude home.bats 3.
- The docs: kernel docs/guides/move-your-spaces.md (new), the overview, dsm and reorganise guides,
  the READMEs, AGENTS.md; "owner" under organisation's Avoid in the consumers' glossary and out of
  the docs and the developers' glossary; "control repository" was nowhere.
- Claude's choice, not confirmed by the person: one command moves both homes, `wsm home move`
  (each names the other; `anfs work` is gone and agm has no third level), the work home's place
  only its environment's or the default (no `--to`: it is env only).
- Claude's choice, not confirmed by the person: a machine whose files are still at `~/spaces`
  (wsm's links in it) or `~/work` (a `.job.yml`), with nothing at the new place, keeps using them,
  read only, until moved; this Mac needed no setting written.
- Claude's choice, not confirmed by the person: the shell snippet's export is marked
  (`WSM_SPACES_HOME_SHELL`) and read as no setting, as is an export of a `~/spaces` that is gone, so
  a shell or herdr opened before the move still finds the spaces.
- Claude's choice, not confirmed by the person: ovm's `~/vaults` and remotefs's `~/mnt` follow the
  same rule (old place while it holds them); each moves by a `mv`, no command.
- Left: anfsd's plan shows `$HOME/work/<job>` when `ANFS_WORK_HOME` is unset (runtime,
  go/cmd/anfsd/commands.go:444; display only); `~/.inputrc` and `~/.gemrc` could move to XDG
  config (`INPUTRC`, `GEMRC`).
- Speed of `wsm show` and `wsm ls` (claude-code; kernel c99a70bd): `wsm show anfs` 2.4 s to 0.9 s,
  `wsm ls --all --json` 0.74 s to 0.56 s on this Mac (median of 5, loaded), output byte-identical
  (main's and the branch's show, ls, skill ls/show and repo ls diffed on the live spaces). What was
  per call: a subshell for every JSON value (detail.sh, layers.sh), every link's state, a skill's
  place and status, a resource lookup; the harnesses' folders and agents read again after ls's
  fork; eight yq for the source lists (now two: the machine's lists in one, the declarations in
  another); two git calls per clone (now one status). show now starts the skills CLI (npx, ~0.5 s
  alone) and every clone's status at once, behind its other reads. The bench has a `wsm show` row
  (packages/wsm/bench/run). Left: under 0.5 s is not reached: npx's own start is ~0.38 s of the
  CLI's 0.5 (the CLI itself 0.13 s); running the cached CLI without npx is a decision of its own.
- Speed of `wsm show`, under 0.5 s (claude-code; kernel 749e3235): `wsm show anfs`
  987 ms to 470 ms (`wsm --time`, median of 7, main and the branch in turns, load ~9; the first
  baseline, 838 ms, at less load), output byte-identical (`wsm show` and `--json` of the 13 live
  spaces diffed; `wsm ls`, `ls --all --json`, `repo ls`, `skill ls`, `anfs source ls` too). With the
  skills CLI Homebrew's (anfs-etut4), what was left was ours: show ran ls in a subshell (~210 ms)
  and then its reads; ls now runs in a fork beside them, the skills (the CLI's list) in another,
  and every clone's `git status` is one fork of parallel calls (the clones' status cached by the
  index's mtime was not needed: it is off the critical path). Per call: `ppm_installed_meta`'s
  find of 79 packages ran three times for the agents and the skills' folders (now once a process,
  `ppm_installed_meta_files`), a `readlink` for each link and skill (a `cd -P` in the shell), a
  subshell for each scope's canonical path, the kinds' and the sources' order (a `sort | cut`, now
  sorted in the shell), the manifest's expression, a group's parent; a text show parses no block
  it does not print. The bench's root declares 5 repositories (show reads their status): `wsm
  show` 304 ms for 10 spaces.
- Claude's choice, not confirmed by the person: a link to a directory that is there resolves as
  `cd -P` enters it, not by its text applied lexically: they differ only for a link made by hand
  whose text has a linked directory followed by `..`. Show's warnings (ls's, the skills') can come
  in another order on stderr; stdout and the exit status are as before (ls's failure first).

**Needs the person:** move this Mac, after the branches are merged and `anfs source update` has
run: close the Claude Code sessions (it rewrites `~/.claude.json`), then in a new shell
`env -u WSM_SPACES_HOME wsm home move -n`, then `env -u WSM_SPACES_HOME wsm home move`; open new
shells and restart herdr. Then `mkdir -p ~/.local/state/anfs/k61py-before && for f in ~/k61py-before.*;
do mv "$f" ~/.local/state/anfs/k61py-before/"${f##*.}"; done`; optional `ln -s ~/.local/share/anfs/spaces ~/spaces`.
`wsm home move --back` undoes the move. `~/mnt` stays remotefs's while it is there: with nothing
mounted (`remotefs ls`), `mkdir -p ~/.local/share/remotefs && mv ~/mnt ~/.local/share/remotefs/mnt`.
