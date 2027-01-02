---
type: document
kind: research
id: fz5n53dbje
title: "Making new anfs tools cheaper to build"
created_at: "2026-12-11T15:25:31+08:00"
---

# Making new anfs tools cheaper to build

## Purpose

Writing a new anfs tool takes an agent much longer and many more tokens than it used to. The anfs framework has grown, and the cost of following its conventions grew with it. This document explains where that cost comes from and proposes changes to anfs's tools, skills and docs, so that an agent can build a compliant tool without first reading most of the framework.

An anfs tool here means a script that a package puts in `~/.local/bin` and that follows core's conventions: it sources `~/.local/lib/anfs/*.sh`, declares its commands with `cli_cmd`, prints lists through `anfs_table`, and so on.

**What prompted this:** in a scratch session, a coding agent wrote a small Ruby `bip39` script and then converted it into an anfs-compliant bash tool with bats tests. The session used more than 350k input tokens. That agent was a DIY harness (a spike in cnfs/partitia), which has no prompt caching or result truncation yet, so it overstates the cost. The causes below apply to any agent, Claude Code included.

## Evaluation

### 1. The conventions live in a single 262 KB file

`core/AGENTS.md` is 2,851 lines, about 65k tokens, and covers every part of anfs. `stack/AGENTS.md` sends tool authors to five of its sections. Sizes are measured from the current file:

| Section | Size |
|---|---|
| The Command Line (`cli.sh`) | 13.7 KB |
| Lists and --json (`table.sh`) | 14.8 KB |
| Messages, Debugging and the Log | 1.4 KB |
| Configuration: `<tool>.env` | 6.8 KB |
| Shell Integration | 6.8 KB |
| Testing | 14.9 KB |

That is about 60 KB of the 262 KB, and agents tend to read the whole file to find those sections. In a harness without caching, the file is then resent on every step. One full read carried through five steps costs about 325k input tokens.

### 2. The model tool is large

`stack/AGENTS.md` says "`packages/ventoy/home/.local/bin/ventoy` is the model". `ventoy` is 1,285 lines, and with its tests it comes to about 79 KB, roughly 20k tokens. An agent reads all of it to copy a pattern that fits in about 150 lines.

### 3. About 40% of a small tool is boilerplate

In the `bip39` tool from that session (136 lines), the first 41 lines are the same for every tool:

- the `ANFS_WORK` re-exec line;
- the checks that the anfs libraries exist, exiting 69 if not;
- sourcing `bash.sh`, `paths.sh`, `log.sh`, `cli.sh` and `table.sh`;
- `anfs_tool_paths`, `CLI_TOOL`, the `cli_cmd` declarations and `cli_standard`.

The first 40 or so lines of its `.bats` setup are standard too: a temporary `HOME`, the XDG variables, the link to the anfs libraries, `ANFS_LOG=off` and `ANFS_TABLE=tsv`. Every new tool pays tokens to rediscover this and type it out again.

### 4. Nothing checks that a tool is compliant

Containers have `pcm validate`, and images have `pmm image validate`, but tools have no checker. An agent has to learn every rule before writing, because nothing reports what it got wrong. With a validator, the loop becomes write, check, fix: much cheaper, and the result is more reliable.

### 5. There is no skill for writing tools

Core ships `pcm-containers` (16 KB) and `pmm-images`, both condensed and focused on the task. Tools are the most common thing to write, and they have no skill. So every tool task starts from `AGENTS.md`.

### Summary

The conventions themselves are fine. The cost comes from how they are delivered: a single large reference document, a large model tool, boilerplate typed by hand, and no feedback. Each of the proposals below removes one of these costs.

## Proposed changes

These are ordered by payoff for the effort. The command names are suggestions.

### P1. A scaffold command: `ppm tool new <package> <tool>`

It generates everything that is the same for every tool:

- `home/.local/bin/<tool>`: the standard header and library sourcing, `CLI_TOOL`, one example `cli_cmd`, an empty `cmd_*` function, `cli_standard` and a `cli_help_epilogue` stub;
- `tests/<tool>.bats`: the standard `setup()`, with a temporary HOME, the XDG variables, the link to the anfs libraries and the stub-binary folder on `PATH`, plus one passing test (`<tool> --help` exits 0);
- `home/.config/<tool>/<tool>.env`, with a commented example setting, but only when `--config` is passed;
- the zsh completion line (`zcomp <tool>`) in the package's zsh file;
- a `package.yml` with a `description:` placeholder, if the package doesn't exist yet.

The templates live next to the command, under `core/packages/ppm/`. They're kept up to date with `cli.sh` by a bats test: scaffold a tool, then run P2's validator on it.

**What it saves:** all of #3, and most of the reasons to open `AGENTS.md` at all. It costs no tokens and always produces the same output. **Effort:** small, about 50 lines of bash plus templates.

### P2. A validator: `ppm tool validate [<path>|<package>]`

It checks what can be checked mechanically, reporting each finding as `path:line: rule: message`. It exits non-zero when a finding is an error, and has `--json` like every list command.

| Rule | Check |
|---|---|
| `header` | Sources `bash.sh`, `paths.sh`, `log.sh` and `cli.sh` in that order, and exits 69 when they're missing |
| `cli` | Declares commands through `cli_cmd`, calls `cli_standard`, and every `cli_cmd X` has a `cmd_X` |
| `messages` | No bare `echo … >&2; exit 1`: uses `anfs_die`, `anfs_warn` and `anfs_info` |
| `exit-codes` | Exits only with 0, 1, 64 or 69, or through `anfs_die` |
| `tables` | A command whose output has rows prints them through `anfs_table`; reported as a warning |
| `config` | Each `<TOOL>_*` setting the script reads is documented in `<tool>.env`; `anfs_tool_paths` is called if there's config |
| `tests` | `tests/*.bats` exists, and `bats` passes with `</dev/null` |
| `completion` | `zcomp <tool>` is in the package's zsh file |
| `shellcheck` | `shellcheck` passes, if it's installed |
| `package` | `package.yml` has a `description:` under 80 characters |

**What it saves:** #4. Learning every rule up front becomes running the checker and fixing what it reports. It's also what makes the compliance review in `tool-compliance-review.md` affordable. **Effort:** medium. Each rule is a grep or a small parse, and most can be added one at a time.

### P3. A skill: `anfs-tools`

`core/skills/anfs-tools/SKILL.md`, sized like `pcm-containers` (about 5k tokens). Its description says to use it when creating or changing a tool a package puts in `~/.local/bin`. It contains:

1. **The workflow:** `ppm tool new` → fill in the `cmd_*` functions → `ppm tool validate` → `bats`.
2. **A one-screen checklist** of the conventions, with the reason for each.
3. **Which section to read for which question:** "adding a list command → core AGENTS.md, *Lists and --json*". It points at headings, so an agent reads 10 KB, not 262 KB.
4. **A small model tool:** the anfs `bip39` (136 lines) or `ssh-key` (132 lines) in place of `ventoy` (1,285 lines). `ventoy` stays as the reference for an advanced tool.
5. **Common mistakes** (to fill in as they turn up): for example, `mapfile` needs the bash 5 that `bash.sh` re-execs into, and tests need `</dev/null`.

**What it saves:** #2 and #5, and most of #1. **Effort:** small. Writing the skill largely means condensing existing text.

### P4. Split `core/AGENTS.md` into topic files

`AGENTS.md` becomes an index of about 10 KB: what anfs is, the source layout, and one line per topic pointing at `docs/<topic>.md`. The sections move out as they are: `docs/cli.md`, `docs/tables.md`, `docs/config.md`, `docs/testing.md`, `docs/wsm.md`, `docs/events.md`, and so on. `stack/AGENTS.md` and the skills then link to files, not headings.

**What it saves:** #1, for every anfs task, not only tools: an agent working on `wsm` no longer pays for `pmm`'s 400 lines. **Effort:** medium, mostly moving text and fixing cross-references. Do it after P3, so the skill's pointers can move to the new files in one pass.

### P5. Point `stack/AGENTS.md` at the skill

Replace "`packages/ventoy/home/.local/bin/ventoy` is the model" with "use the `anfs-tools` skill; `ventoy` is the reference for an advanced tool". **Effort:** a one-line change once P3 exists.

## Measuring it

Before landing P1–P3 in core, check that they pay off:

1. **The task:** a small tool with two commands, one of which prints a list and one of which has a setting, plus bats tests. `bip39` is a good choice: it's known and small.
2. **Baseline:** a fresh Claude Code session with today's sources. Record input and output tokens, wall time, the number of tool calls, and whether the result passes `bats` and a manual review against the conventions.
3. **With the changes:** the same task in a fresh session, using the draft scaffold, validator and skill.
4. **Compare.** The target is at least half the tokens and wall time for an equal or better result. Run each case twice, because agent runs vary.

## Out of scope

- **Tools in other languages** (a Ruby core called from a bash wrapper). It would be possible, but nothing needs it yet.
- **Changing the conventions themselves.** This document is only about making them cheaper to follow.
- **Auditing the existing tools against the conventions.** That's the follow-up in `tool-compliance-review.md`.
