---
type: item
id: anfs-d955c
title: "Every machine-changing command takes -n: add it where missing, a tool check rule"
kind: task
state: draft
unit: toolkit-api
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T10:25:58+08:00"}
---

# Every machine-changing command takes -n: add it where missing, a tool check rule

Every command that changes the machine shows its plan with `-n` (the person, 2026-12-25: every
change is shown and reversible). anfs-zcfzt gave `ppm remove -n` the shape: links, hooks, each
formula and cask and why, backups, what brew's autoremove would take; `stm remove -n` and `pcm
remove -n` include ppm's plan.

1. `-n` (and `--dry-run`) on what lacks it: `pmm remove` (the networks it deletes named), `psm
   remove`, `wsm remove`, `ppm implode`, `anfs implode` (main's), then every other changing command
   in kernel's and extensions' tools; without `-y` at a terminal, the plan before the question.
2. A rule in `anfs tool check`: a command marked as changing the machine with no `-n` fails.
3. Tests: each new `-n` changes nothing (fakes on PATH record calls) and lists the plan; the rule
   fails a test package without it.

## Log
