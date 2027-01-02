---
type: item
id: anfs-0dy7o
title: "A default sort and columns for every list command: <TOOL>_<COMMAND>_SORT and _COLUMNS settings"
kind: task
state: done
unit_id: 88snwjneq8
name: elder
created_at: "2026-12-30T14:11:44+08:00"
closed_at: "2026-12-30T22:09:25+08:00"
generated: {by: claude, at: "2026-12-30T14:11:45+08:00"}
---

# A default sort and columns for every list command: <TOOL>_<COMMAND>_SORT and _COLUMNS settings

## Why

The person (2026-12-30, on `anfs source ls`): a default sort order for every list command, which a person sets once as their own setting. Every list goes through core's `anfs_table` (table.sh, `CLI_SORT` from `--sort`), so one change in core gives it to every tool.

## Spec

1. A setting per list, `<TOOL>_<COMMAND>_SORT` (the command path in upper case, `_` between words, the canonical names not aliases: `ANFS_SOURCE_LIST_SORT`, `WIM_LIST_SORT`, `PPM_LIST_SORT`), its value `--sort`'s (keys, `-key` descending, comma-separated).
2. The same for columns: `<TOOL>_<COMMAND>_COLUMNS`, `--columns`' value.
3. Precedence: `--sort`/`--columns` on the command line, then the environment, then the tool's settings (`<tool> config set NAME=value`, its `local.env`), then the command's own order. `--sort=` (empty) gives the command's own order for one run.
4. A key the list does not have: one warning on stderr naming the setting and the key, then the command's own order (never a failure; a typo in a setting never breaks a list).
5. Paging (`--limit`, `--after`, cursors) works with a default sort as with `--sort` (the cursor carries the order's keys).
6. `--json` and `_ANFS_TABLE=tsv` honour it too (the same rows, sorted); completion runs ignore it.
7. Documented in the cli conventions (the standard that says how a list's flags work) and in `cli.sh`'s header; a `<tool> config` listing shows these settings when set.
8. Tests (core's cli and table bats): the setting sorts, the environment beats the setting, `--sort` beats both, `--sort=` restores, an unknown key warns and falls back, paging with a default sort, columns the same. A list's time stays within 25% (one more lookup).

## Plan

Undo first: the change is core's library and docs only (cli.sh, table.sh, config.sh, their bats,
AGENTS.md "Lists and --json"); `git revert` of its commits on kernel main undoes it whole. A person's
setting is a line in `<tool>.local.env`: `<tool> config remove <NAME>` takes it out; nothing else
is written.

1. The name: the tool's settings prefix (`anfs_tool_prefix`: `ANFS` for anfs, `ANFS_<TOOL>` for
   the others, as the renames of 2026-12-29 made every setting) then the command as declared,
   the implicit noun off (`source list`, wim's `list`): `ANFS_SOURCE_LIST_SORT`,
   `ANFS_WIM_LIST_SORT`, `ANFS_PPM_LIST_COLUMNS`. The Spec's `WIM_LIST_SORT` predates the
   renames.
2. cli.sh: `_cli_parse` notes whether `--sort`/`--columns` was given (`--sort=` too); after the
   line, a command with a `--table` takes the setting's value where it was not, through the same
   key check as the flag, but an unknown key is one warning naming the setting and the key, and
   the command's own order. The value is the environment's, which `anfs_load_conf` filled from
   `local.env` and the shipped file without overriding the environment: that is the precedence.
   Not while completion runs the list. `--columns`' setting is the person's forms only (aligned,
   piped): under `--json` every key stays (table.sh's THE RULE: a program reads every key).
3. table.sh: the cursor already carries `CLI_SORT`, so paging works as with `--sort`; the
   cursor's error names the setting too.
4. config.sh: `config update` takes a list setting of the tool's (a `--table` command's
   `_SORT`/`_COLUMNS`), its keys checked; `config list` shows one when set (local or the
   environment); `show` reads it.
5. Docs: cli.sh's LISTS header, table.sh's, kernel AGENTS.md "Lists and --json".
6. Tests: core's cli and table bats for each Spec 8 line; a list's time before and after.

## Log

### 2026-12-30

- state: draft → done (claude)
- landed in kernel main (8dcc98fa): <PREFIX>_<COMMAND>_SORT and _COLUMNS (ANFS_SOURCE_LIST_SORT=source; anfs config set checks the keys); table.bats and config.bats, 39 suite files the same as main
