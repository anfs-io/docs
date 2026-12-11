---
plan: chorus/01-guard
status: draft
---

# Plan 01 — the guard: chorus knows its projects, and an agent is told before it changes one

Written 2026-12-11 against stack main and core main of that day, for review with the person.
Decisions are the unit's (`units/chorus.md`); this plan adds none without saying so.

## Context — read these files first

The job is `anfs work new chorus-guard stack docs`. Paths are stack's unless they name core or docs.

- `docs/units/chorus.md`: the decisions, above all 1 (projects do not know chorus), 2 (sources),
  6 (harnesses), 7 (`settings.json` shared), 9 (by the path changed)
- `packages/obsidian/home/.local/bin/chorus`, `tests/chorus.bats`, `tests/helper.bash`, the README's
  "chorus" section, `home/.config/zsh/20-tools/chorus.zsh`: what moves
- `packages/claude/home/.local/lib/wsm.d/claude/settings`: how a package merges its own hooks into
  `~/.claude/settings.json` and takes only its own out (the `MERGE` expression; owner by the
  handler's command path); `.../claude/hook`: an adapter that costs one bash start outside its
  scope and reads the hook's JSON with bash patterns, no jq
- `packages/claude/install.sh`, `package.yml` (`meta.agent`)
- `skills/methodology.md`, `skills/chorus-hello/SKILL.md`: the old method; a skill's form here
- core `AGENTS.md`: an entry point's bootstrap header and lib order, "The Command Line"
  (`cli_cmd`, `cli_group`, exit codes), "Lists and --json", "Configuration: `<tool>.env`",
  "Where files go" (the XDG rule), "Linking"
- `docs/dev-process/README.md`, Thread 1: why

## Overview

`stack/chorus` ships `chorus` with what it does today (`ls`, `show`) and four things new:

1. **Projects**: chorus's own config says which projects it manages, where each one's work is
   written down (its source) and which repos it governs.
2. **`chorus check <path>`**: is this path in a governed repo, and may it be changed now. The
   rule needs only git: a governed repo's default branch is not changed in place.
3. **`chorus brief [<dir>]`**: what an agent should know on starting there.
4. **The agents and git**: the Claude Code adapter (SessionStart, PreToolUse), the git
   pre-commit backstop, the `chorus` skill.

Plus `chorus skip`, the way past the guard that leaves a record.

## The interface

### Projects

One file per project, `~/.config/chorus/projects/<name>.yml` (CONFIG: the person writes it; a
`.local` form is not needed, a project is one machine's knowledge):

```yaml
source: {type: chorus, path: ~/spaces/anfs-dev/docs}   # where the work is written down
repos:                                                  # what the project governs
  - ~/.local/share/anfs/sources/core
  - ~/.local/share/anfs/sources/stack
  - ~/.local/share/anfs/sources/anfs-dev
  - ~/.local/share/anfs/sources/runtime
level: block                                            # block | warn
```

- `source.type: chorus` is the default format, the only source in this plan. Plan 01 reads
  nothing from it but its path (the brief names it); the interface comes in plan 05.
- A repo is named by a clone's path. A repo is matched by its **git common directory**
  (`git rev-parse --path-format=absolute --git-common-dir`), so every worktree of a governed clone,
  wherever it is (`~/work/<job>/core`), is governed too.
- The docs repo is a source, not a governed repo, unless the person lists it under `repos:`.
- `chorus project list|show|add|remove` (`cli_group project`): `add <name> --source PATH --repo
  PATH... [--level warn]` writes the file; `list` is `PROJECT LEVEL SOURCE REPOS`, `--json`.
  `remove` deletes the file only.

### `chorus check <path>`

The rule, in order:

1. The path's git repo (the nearest existing directory at or above it, so a new file is checked
   by where it will go). None: **not governed**, exit 0, nothing printed.
2. Its common directory matched against every project's repos. No match: **not governed**.
3. The worktree's branch. Not the repo's default branch (`origin/HEAD`, else `main`, else
   `master`): **allowed**. Detached HEAD: allowed.
4. On the default branch: a live `chorus skip` for this project (below): **allowed**, with a
   one-line reminder. Else the project's `level`: **warn** or **block**.

Output: one line per finding for a person; `--json` gives `{path, project, repo, branch,
verdict, level, reason, brief}`. Exit codes, core's: 0 not governed or allowed; 1 block. Warn is
0 with the message (an adapter shows it). A project file that does not parse is a warning naming
it, and that project is skipped, never a block of everything.

Time: a path outside any git repo costs one bash start and a directory walk; inside one, one `git
rev-parse` and a read of the project files. No yq on the hot path: the project files are read once
into a cache in `$XDG_CACHE_HOME/chorus/projects.tsv`, rebuilt when a project file is newer.
Budget: under 50 ms on this Mac for a governed path (a bats timing test, tagged slow).

### `chorus brief [<dir>]`

For a directory (default `.`) in a governed repo, or in a project's source: up to about 20 lines,
for an agent's context:

- the project, its source (type and path), its level;
- the repo and branch, and what `check` would say about a change here;
- what the project expects: work off the default branch (a branch, or `anfs work` where the
  project uses jobs, as its config says in plan 06; until then the brief says "a branch");
  findings written to the source, not left in the conversation; load the `chorus` skill;
- the live skip, if any.

Outside every project: nothing, exit 0.

### `chorus skip <reason> [--project NAME] [--for DURATION]`

Lets changes on a governed default branch through for a while (default 1h, at most 24h),
recorded. The project defaults to the one the current directory is in. Appends to
`$XDG_STATE_HOME/chorus/skips.jsonl` (`{at, project, until, reason, by}`; `by` is the person at
a terminal, or `agent` with `CHORUS_AGENT` set by an adapter). Never asks the agent to run it:
the brief and the block say it is the person's to run. `chorus skip list` shows the live ones and
the last 20; `chorus skip end [--project]` ends one early. (Plan 03 or 04 copies skips into the
source, where the person reviews them.)

### The Claude Code adapter

`~/.local/lib/chorus/claude/hook` (the package's link `.local/lib/chorus/`), and its writer
`.../claude/settings install|remove|status`, built on stack/claude's `settings` (same `MERGE` shape:
our handlers are those whose command ends in `/chorus/claude/hook`; everyone else's kept; a link
or a non-object refused). Handlers:

- **SessionStart** (sync, 5 s): `hook session-start`: `chorus brief` of the session's `cwd`, on
  stdout (Claude's context). Nothing outside a project.
- **PreToolUse**, matcher `Edit|Write|MultiEdit|NotebookEdit` (sync, 5 s): `hook pre-edit`: the
  tool input's `file_path` (or `notebook_path`) to `chorus check --json`. Block: the decision
  `deny` with the reason and the brief (so an agent that started elsewhere learns the project at
  its first edit). Warn: allow, the message as additional context. Not governed: exit 0 at once.

The hook reads the JSON with bash patterns, as wsm.d/claude/hook does (no jq). Bash commands are
not inspected: a shell `git commit` on main is the git backstop's.

The exact hook output fields (`hookSpecificOutput.permissionDecision`, `additionalContext`) are
checked against Claude Code's hooks documentation of the day before they are written, and the
check named in the log.

### The git backstop

A pre-commit hook, `~/.local/lib/chorus/git/pre-commit`: `chorus check` on the repo root; block
fails the commit with the reason. It is wired per governed repo, never globally (a global
`core.hooksPath` turns off every repo's own hooks; `anfs hooks` explains why).

**The conflict, to settle with the person before building this part:** git 2.52 here has one
hooks directory per repo, and anfs's sources already point `core.hooksPath` at anfs-dev's
`~/.config/git/ppm-hooks`. Proposals:

- (a) chorus wires only repos with no `core.hooksPath` and no `.git/hooks/pre-commit`, and
  `chorus hooks status` names every governed repo it could not wire and why; for anfs's sources,
  anfs-dev's pre-commit runs every executable in a `pre-commit.d/` beside it, and chorus is one
  (anfs-dev learns of a directory, not of chorus).
- (b) leave git out of this plan: the harness hooks are the guard, git comes with plan 03 (status
  from what the work does), which needs git hooks anyway.

### `chorus hooks status|install|remove`

What is wired: for each harness chorus has an adapter for (Claude Code in this plan), installed or
not (the stack package that declares the harness's `meta.agent`), and the adapter's state
(`ok`, `missing`, `outdated`, `refused`); for each governed repo, the git backstop's state.
`install` and `remove` are what `install.sh`'s `post_install` and `post_remove` run.

### The skill: `skills/chorus/SKILL.md` (stack)

Short. When: any change in a project chorus manages, or the brief or a block said so. What:

- `chorus brief` first; the project's source holds the work: read the plan before changing code.
- Work off the default branch; never ask to `chorus skip`, say a block to the person.
- Findings go to the source (until plan 04's `chorus note`, the project's backlog), not only to
  the conversation.
- The method itself is the source's: for the default format, a link to its description
  (methodology, moved into the skill's `references/`).

`chorus-hello` stays as it is (a probe).

### The move out of `stack/obsidian`

`chorus`, `chorus.zsh`, `tests/chorus.bats` (and what it needs of `helper.bash`), the README
section move to `packages/chorus/`; obsidian's description, `install.sh` header and README lose
chorus; obsidian's version is bumped. `ls` and `show` keep their behaviour and tests.

### Outside the package: the person's

- `~/.claude/CLAUDE.md` is a dangling link into the pre-anfs `~/.local/share/ppm/user/...`; the
  file is `rjayroach/packages/claude/home/.claude/CLAUDE.md`. By hand: `ppm install
  rjayroach/claude`. Its `CHORUS_PATH=~/spaces` line is the Ruby chorus's: the person removes it.
- The first project file, anfs's (above), written by the person with `chorus project add`.

## Files

| File | What |
| --- | --- |
| `packages/chorus/package.yml` | version 0.1.0, description, `links: [.local/lib/chorus/]` |
| `packages/chorus/install.sh` | `post_install`: `chorus hooks install`; `post_remove`: the package's own copy, `hooks remove` |
| `packages/chorus/home/.local/bin/chorus` | moved; `project`, `check`, `brief`, `skip`, `hooks` added |
| `packages/chorus/home/.local/lib/chorus/claude/{hook,settings}` | the adapter and its writer |
| `packages/chorus/home/.local/lib/chorus/git/pre-commit` | the backstop (as settled above) |
| `packages/chorus/home/.config/zsh/20-tools/chorus.zsh` | moved |
| `packages/chorus/tests/*.bats`, `helper.bash` | below |
| `packages/chorus/README.md` | the tool, its config, the adapters |
| `skills/chorus/SKILL.md`, `references/method.md` | the skill; methodology.md moved in |
| `packages/obsidian/*` | chorus taken out; version bumped |

## Test Spec

Temp `HOME`, `ANFS_LOG=off`, git repos made in the test, as `chorus.bats` does today.

- `project.bats`: add, list (`--json`), show, remove; a bad file is a warning and is skipped.
- `check.bats`: not in git; in an ungoverned repo; governed on main (block, warn by level);
  governed on a branch; a worktree of a governed clone elsewhere, on main and on a branch; a new
  file in a new directory; detached HEAD; `origin/HEAD` naming a default other than main; a live
  skip, an expired one; `--json` fields; the cache rebuilt when a project file changes; timing
  (slow).
- `brief.bats`: in a project, in its source, outside (nothing).
- `skip.bats`: default and `--for`, the 24h cap, `list`, `end`, `by`.
- `claude.bats`: the hook with SessionStart and PreToolUse JSON on stdin (governed, not, a path
  with spaces, `notebook_path`); the writer: merge into a file with the person's and stack/claude's
  hooks, both kept; remove takes only ours; a link refused; status's four states.
- `git.bats`: per the decision taken on the backstop.
- `chorus.bats` (moved): unchanged and passing.

## Verification

- `anfs work run chorus-guard stack -- bats packages/chorus/tests </dev/null`, and obsidian's
  suite.
- By hand, after the person installs `stack/chorus` and writes anfs's project: a Claude Code session
  started in `~/Downloads` asked to edit a file in core's live checkout is denied with the brief;
  the same in a job's worktree goes through; a session started in `~/spaces/anfs-dev` opens with
  the brief; `chorus skip "..."` lets one edit through and `chorus skip list` shows it.
