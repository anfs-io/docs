---
type: document
kind: note
id: hrm27yxj8v
name: tool-compliance-review
title: "Project: bring every anfs tool up to the conventions"
tags: [proposal]
created_at: "2026-12-11T17:08:22+08:00"
---

# Project: bring every anfs tool up to the conventions

A project brief for a Claude Code session. **It depends on `anfs-tool-dev-efficiency.md`:** start only once `ppm tool validate` (P2) and the `anfs-tools` skill (P3) exist. Without the validator, every audit means reading all the conventions again, and different sessions would judge "compliant" differently.

## Goal

Every tool a package puts in `~/.local/bin` passes `ppm tool validate`, has bats tests that pass, and either follows the conventions or records why it doesn't.

## Scope

The tools found across the sources installed on 2026-12-10: 27 scripts.

| Group | Tools |
|---|---|
| Use `cli.sh` (21) | **core:** `anfs`, `ppm`, `psm`, `wsm`, `anfs-agents`, `anfs-bus`, `anfs-inbox` · **stack:** `ventoy`, `ssh-key`, `tsm`, `remotefs`, `cim`, `pikvm`, `git-account`, `gem-local`, `opm`, `ovm`, `chorus` · **anfs-dev:** `anfs-hooks`, `anfs-work` · **cnfs:** `cnfs` |
| Don't use `cli.sh` (5) | `pcm`, `pmm`, `iso` (core): these may hand off to libraries or other tools on purpose, so check before changing them. `rpi-imager`, `firstmate` (stack): listed under "Not yet" in `stack/AGENTS.md`, with no tests |
| Not bash (1) | `stack/ruby`'s `bip39`: to be replaced by the anfs version from the scratch session |

To rebuild the list, look for scripts under `*/packages/*/home/.local/bin/*` in `~/.local/share/anfs/sources`. The list may have changed by the time this project starts.

## How to run it

1. **List.** Run `ppm tool validate` on every tool and save the findings as JSON (`--json`) to `findings.json` in the project's workspace. This is the baseline.
2. **Sort.** Put each tool in one of three groups:
   - **clean:** no findings;
   - **mechanical:** only findings with a known fix, such as a missing `zcomp`, a bare `exit 1`, or an undocumented setting;
   - **needs a decision:** a tool that doesn't use `cli.sh`, has no tests, or has a finding that might be intended.

   Write a table with one row per tool and give it to the user before changing anything.
3. **Fix the mechanical group.** Work one package at a time, with one commit per package in that package's source repo. After each package, run `ppm tool validate` and the package's bats tests, and both must pass. Use the `anfs-tools` skill; read only the `AGENTS.md` sections it points to.
4. **Decide on the rest with the user.** For each tool in "needs a decision", propose one of: bring it up to the conventions, record a documented exception (P2 could gain an inline marker for this, like `# anfs-validate: allow <rule> — <reason>`), or retire the tool.
5. **Fix validator mistakes as you go.** Each time the validator flags something that's actually fine, or misses something wrong, fix the validator and add a bats case for it, rather than working around it. Improving the validator is half of what this project delivers.
6. **Report.** Give the before and after findings counts per source, the exceptions you recorded, and any changes to the validator or skill.

## Ground rules

- **Use subagents, one per package.** Each one gets the skill and one package's tool, and returns a diff with the validator output. A one-package task with the skill is small enough for a cheaper model; check the first few diffs before relying on that.
- **Don't change behavior.** Compliance fixes must keep each command's output the same, except for formatting the conventions dictate, such as `--json` and table layout. If a fix would change what a command does, move the tool to "needs a decision".
- **Use the existing tests.** A tool with no tests gets tests for its current behavior before anything else changes.
- **Report problems in anfs itself with `anfs report`,** not with a workaround inside one package.
- **Stop at the decision points:** after the step 2 table, and before any tool is retired.

## Done when

- `ppm tool validate` on every source has no errors, and every remaining warning is a recorded exception.
- Each package's bats tests pass.
- The `anfs-tools` skill and the validator include what the project taught, so the next new tool gets it for free.
