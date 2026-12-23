---
type: item
id: anfs-46eb9
title: "XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work"
kind: plan
state: draft
unit: setup
after: [anfs-k61py]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T22:13:19+08:00"}
---

# XDG only: the tools write nothing in home outside XDG; spaces and work move from ~/spaces and ~/work

**Needs the person:** 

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

**Needs the person:** 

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

## Proposal (Claude's)

Spaces are the person's working content (repos they cd into and edit), a category the XDG base
directory spec does not cover; hidden under `~/.local/share` they would be awkward every day.

- The tools' default is XDG: `$XDG_DATA_HOME/anfs/spaces` and `$XDG_DATA_HOME/anfs/work`. A
  headless or fleet-only machine gets them without a question, and nothing appears in home.
- A visible place is the person's choice: `anfs setup` asks once in a terminal ("Where should your
  spaces live?", offering `~/spaces`), and writes `WSM_SPACES_HOME` (and `ANFS_WORK_HOME`) into the
  settings; `anfs implode` removes the folder only when anfs made it and it is empty.
- This Mac keeps `~/spaces` and `~/work`, set in its settings explicitly.
- A check: a test (bats, temp HOME) that runs setup, a space's install and a job, then lists what
  appeared in HOME outside `.config`, `.local`, `.cache` and the declared exceptions: nothing.
- Every mention of `~/spaces` and `~/work` as the default in the docs, AGENTS.md and the skills
  says `WSM_SPACES_HOME` and `ANFS_WORK_HOME` (their default) instead.

**Needs the person:**

1. The work worktrees: their own setting as now (`ANFS_WORK_HOME`), or inside the spaces home
   (`<spaces>/.work`), one choice for both? (Claude's recommendation: their own setting, so the spaces' home holds
   only spaces.)
2. This Mac: keep `~/spaces` and `~/work` through its settings (`WSM_SPACES_HOME`,
   `ANFS_WORK_HOME`), or move them to the XDG defaults (the person's `wsm` commands) and keep
   links? (Claude's recommendation: keep them set for now; move after the restructure's e2e.)
