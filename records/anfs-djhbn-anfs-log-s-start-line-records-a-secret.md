---
type: item
id: anfs-djhbn
title: "anfs.log's start line records a secret given as an option"
kind: bug
state: draft
unit_id: 88snwjneq8
tags: [security, opening-night]
name: spindle
created_at: "2026-12-19T14:55:56+08:00"
generated: {by: claude-code, at: "2026-12-19T14:54:59+08:00"}
---

# anfs.log's start line records a secret given as an option

Found while doing anfs-atrus. log.sh's `anfs_log_start "$@"` writes every invocation's arguments to
`~/.local/state/anfs/anfs.log` (`start: <id> <args>`), so a secret passed as an option is kept
there in the clear: `anfs onboard --bitwarden-client-secret <secret>` (a `secret: true` question is
"given at apply time (-i asks it, or its option)", core AGENTS.md) and any tool's option that takes
a secret. The process's argv (`ps`) shows it too, which is the caller's choice; the log keeping it
is anfs's.

Possible fix: a cli_cmd option declared secret (onboard's `secret: true` questions, a tool's
`--opt` marked so) recorded as `--<name> <KIND>` in the start line; or the start line written after
cli_dispatch has parsed the line. lib/anfs/mask.sh (`_anfs_mask_apply`) can do the replacement.
