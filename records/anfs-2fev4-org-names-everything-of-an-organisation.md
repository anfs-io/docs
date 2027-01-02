---
type: item
id: anfs-2fev4
title: "An action selects as its list does: <org>/, filters on any field and metadata, negation, plan first"
kind: task
state: done
unit_id: 88snwjneq8
name: quantum
created_at: "2026-12-30T15:05:50+08:00"
closed_at: "2026-12-31T00:50:49+08:00"
generated: {by: claude, at: "2026-12-30T15:05:51+08:00"}
---

# An action selects as its list does: <org>/, filters on any field and metadata, negation, plan first

## Why

The person (2026-12-30, via cnfs/technical, report 3b4db168): a convention across the tools, beside tab completion: `<org>/` names everything of that organisation. Their examples: `anfs source ls rws/` lists rws's sources; `anfs source push rws/` pushes them.

## What is true now (cnfs's check on this Mac)

- Lists: `rws/` matches nothing in `anfs source ls`, `ppm ls`, `psm ls`, `pcm ls`, `pmm image ls`, `stm ls`; the quoted glob `'rws/*'` works (anfs source, ppm, psm, pcm). `wsm ls` and `wsm repo ls` take `cnfs/` already ("Specs are ids or prefixes").
- Actions: `anfs source push -n` refuses `rws/` and `rws/*` ("no source"); `install` takes `<org>/` already and asks.

## Spec

1. Lists: one rule in cli.sh's `[PATTERN]`: a trailing `/` means everything under it (`rws/` = `rws/*`), for every list through anfs_table.
2. Actions that take several objects (push, pull, install, remove, update...): `<org>/` takes every object of that organisation; the plan is shown and asked first unless `-y` (as wsm's and install's do); push takes only what is ahead (as `--all`).
3. Completion offers `<org>/` itself.
4. Documented in the cli conventions; tests per rule.

**Decided:** (the person, 2026-12-30, "y all", widening this item) an action on several objects (install, remove, push, pull, update...) selects exactly as its list does, then acts on the result: the same patterns (`<org>/`, `<org>/*`, globs) and the same `--<key> <value>` filters on any field; a resource's metadata (`meta.*`: audience, category, any future key) exposed as filterable fields; a negation (`--audience '!developer'`; the list code's "no NOT" ends); the plan shown first and asked unless `-y`. Stacks stay as named, reviewed selections. The old `ppm install @ai` returns as `ppm install anfs/ --category ai`. Built right after anfs-0dy7o (the same list code); mountain's held steps and spider build on it.

## Plan

Undo first: core's library (cli.sh, table.sh), dsm's index condition, ppm's and psm's install and
remove, their tests and AGENTS.md "Lists and --json"; `git revert` of its commits on kernel main
undoes it whole. Nothing is written on the machine but what an install or remove the person
confirms does, as today.

1. Lists (table.sh): a pattern ending in `/` is everything under it (`rws/` = `rws/*`). A value
   `!glob` in a pattern or a filter's comma list excludes: a flag (or the patterns) keeps a row
   that matches any of its plain globs, or all rows when it has none, and none of its `!` ones
   (`\!` a literal `!`). The "no NOT" lines go. anfs_list_filters hands the `!` values on as they
   are; dsm's index leaves a condition with one to anfs_table (`_idx_glob_cond` says it cannot).
2. Metadata: a list may declare a `meta{}` key (the resource's `meta:`, compact JSON). On it a
   flag `--<name> VALUES` that is no column filters on `meta.<name>` (dotted; a list's items
   each), one jq over the rows; ppm's list gets `:meta{}`. A name is the declared key's: ppm's
   is `--categories ai` (`--category` is no key; the Decided example's wording).
3. Actions (cli.sh): `cli_cmd <action> --selects "<list command> [its flags]"` gives the action
   the list's filter flags (and the meta ones), and `cli_select <arg>...` its selection into
   CLI_SELECTED: names as given when no argument is a pattern (`*?[`, `/` at the end, `!`) and no
   filter is set; else the list itself, run in this process (cli_run, tsv) with the patterns and
   the filters, its first column. CLI_SELECT_WIDE is true then (more than was named). Nothing
   selected: 69, naming what was asked.
4. ppm install (`--selects "package list --all"`) and remove (`"package list"`), psm install
   (`"skill list --all"`) and remove (`"skill list"`): their arguments through cli_select; a
   wide selection shows its plan and asks unless -y, as `<org>/` does today (which it replaces
   in both). ppm's `@category` stays until the person retires it.
5. Completion offers `<org>/` beside the values (Spec 3).
6. Docs: cli.sh's LISTS, table.sh's header, AGENTS.md. Tests: table.bats (trailing /, `!`,
   meta), a selects tool in table.bats, ppm's and psm's bats for `<org>/`, globs, a filter, `!`,
   -n's plan and the question.

## Log

### 2026-12-31

- state: draft → done (claude)
- landed in kernel main (dd2384f2): actions select as their list does (cli_cmd --selects, cli_select); <org>/, !<glob>, a key's singular, meta: keys (one no row has: 64); ppm and psm install/remove wired; the fix suite's failing files all fail on main
