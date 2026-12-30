---
type: item
id: anfs-2fev4
title: "<org>/ names everything of an organisation, in every list and every action on several objects"
kind: task
state: draft
unit_id: cli
name: quantum
created_at: "2026-12-30T15:05:50+08:00"
generated: {by: claude, at: "2026-12-30T15:05:51+08:00"}
---

# <org>/ names everything of an organisation, in every list and every action on several objects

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
