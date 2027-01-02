---
type: item
id: anfs-xbm2
title: "runner.bats' bare `!` check fails on main"
kind: bug
state: draft
unit_id: 6uto690puj
tags: [toolkit]
name: minstrel
created_at: "2026-12-14T14:00:00+08:00"
---

# runner.bats' bare `!` check fails on main

**runner.bats' bare `!` check fails on main** (2026-12-14, seen in records/anfs-lgd3-software.md): log.bats
287, pins.bats 70-84, report.bats 781, skill.bats 181-213, tool.bats 162-163 (done) (done, core
3fc21a7), login-shell.bats 105/139, wsm skills.bats 375 start a line with `! `. Each may hide a
check that never held (tool.bats' did). Done: the rest in core 375a7ed; runner.bats passes
at 3fc21a7. upgrade.bats' were fixed there (`not`). Again 2026-12-15: system.bats 119 and pcm
packages.bats 84, 168 (`not`, core b82721e; each check holds).
