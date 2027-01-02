---
type: item
id: anfs-2aubg
title: "anfs event ls in Go: a million lines in seconds, and -f --once without reading the month first"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: heron
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:15+08:00"}
---

# anfs event ls in Go: a million lines in seconds, and -f --once without reading the month first

`anfs event ls` and `wsm event ls` (bash) read every month file of a scope with `mapfile`, parse
each line in bash and sort; `--since` skips whole months only, and `-f --once` (how an agent and
`report wait` wait) reads the backlog first. Measured: 10,000 lines 25 s (`--json`) and 5.9 s
(`--type`), 100,000 lines 60 s filtered and over 9 minutes `--json`; a million about 10 minutes
filtered. This Mac's machine scope already holds about 18,000 lines for December (about 11 s).

The fix: a Go reader (anfsd parses the whole spec at 21 s a million lines; an index by type or
time cuts that further), `--since` inside a month, and `-f --once` that starts at the end
without reading the month. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 2, Measured).
