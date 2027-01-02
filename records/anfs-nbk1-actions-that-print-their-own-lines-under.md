---
type: item
id: anfs-nbk1
title: "Actions that print their own lines under --json"
kind: idea
state: draft
unit_id: 88snwjneq8
tags: [toolkit]
name: bouquet
created_at: "2026-12-15T19:32:15+08:00"
---

# Actions that print their own lines under --json

**Actions that print their own lines under --json** (2026-12-15, cli/09): these print text on
stdout where the JSON Lines should be.
- `anfs onboard -n` prints its plan as text (done) Done (core b82721e): log.sh's
  `anfs_json_action` (a run of a command declared a list that only acts); the plan's lines are
  `info`, each step an `item` (`would run`, `done`, `skipped`), then the summary. The applying
  walk (no `-n`) still prints its `== step` lines as text before its table under `--json`.
- ppm `install -n`'s link plan; `remove`'s `Warning: pre_remove failed` / `Aborted` echo
  lines; installer's `WARNING! stowing`.
- `anfs remove <stack>` lets its children's stdout through, where `install` sends it to stderr.
The check can only run `-n` commands with no arguments. A fixture HOME per tool (the
detail-json item above) would let it run an action with arguments.
