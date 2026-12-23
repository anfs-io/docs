---
type: item
id: anfs-46eb9
title: "XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work"
kind: plan
state: ready
unit: setup
after: [anfs-k61py]
created: 2026-12-23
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
(the organisation's root space at `spaces/<org>`, its sub-spaces below). One word for the
namespace a person or a group holds, organisation; "owner" goes into the glossary's Avoid, and
fleet's design moves to it with anfs-e1qgw. `.anfs` is the organisation's default source and a
private repo one more source: no "control repository". `organizations/`, `owners/` and one folder
per organisation holding both were weighed and not taken.
