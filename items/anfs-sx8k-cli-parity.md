---
type: item
id: anfs-sx8k
title: "pcm and pmm: the commands they share"
kind: plan
state: done
unit: machines
alias: [machines/03]
created: 2026-12-14
objective: "pcm and pmm share every command name whose meaning is the same, with the same syntax, flags and list semantics; nothing is stretched to hide what the underlying thing is"
v1_status: "done"
---

# 03 — pcm and pmm: the commands they share

Agreed with the person on 2026-12-14. The rule: **one name only where the meaning is the same**. A
command that exposes what is underneath (pcm's `machine`, pmm's `image`, `-s` for a service's
container) stays with its own tool. The rows still open (`logs`, `run`, `provision`, `init`,
`network`) are `04-cli-open`'s and are not touched here.

## The commands

| Command | pcm today | pmm today | Here |
| --- | --- | --- | --- |
| `up`, `down` | yes | yes (alias `stop`) | same flags where the meaning is the same (`down -f`; `up --share`/`-p` only where both can) |
| `list`, `ps` | `list`: definitions with status; `ps`: podman's | `list`: every machine; `ps`: running | one meaning in both: `list` is definitions and their state (incl. `-a`, `from`), `ps` is what is running |
| `show`, `path`, `cd`, `validate`, `install`, `remove`, `implode`, `config`, `completion` | yes | yes | check help text, flags (`-y`, `-f`), exit codes and `--json` keys agree; fix whichever drifts |
| `exec`, `shell` | yes, plus `-s NAME` | yes | same; `-u USER` in both; `--` the same; `-s` stays pcm's |
| `reset` | `reset [-y] <svc> [snapshot]` | `reset [-y] <machine> [snapshot]` | same |
| `snapshot` | `snapshot <svc> [name]` (saves, or lists) | group: `list`, `create`, `remove` | **pcm moves to the group form**: `pcm snapshot list|create|remove`; the old form is an error naming the new one |

## Lists

Both lists have the same leading columns, `NAME STATUS`, and both end with `FROM`: the source,
the project file, or nothing. pcm's `list` gains `from` and `-a` where they mean what pmm's do. The
`--json` keys follow the same names; write any key that changes into the tables in core
AGENTS.md.

## Steps

1. A side-by-side table of both tools' full help (commands, flags, exit codes, `--json` keys) in
   `anfs-sx8k-cli-parity.log.md`: the facts, before changes.
2. pcm `snapshot` as a group; its tests.
3. `list`/`ps` and their columns; `from` in pcm.
4. The drift found in step 1 for the shared commands, fixed in whichever tool drifted (prefer the
   form core AGENTS.md documents; else pmm's, the newer).
5. core AGENTS.md (pcm, pmm sections and the key tables), both tools' help, the pcm-containers and
   pmm-images skills where they show a changed command; version bumps; the named bats files.

## Not here

`04-cli-open` (the five open rows), `05-push`, the settings keys in Compose's names (a later
plan on the file format), profiles as settings, and `space.yml` stanzas.
