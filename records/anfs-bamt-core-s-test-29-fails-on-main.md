---
type: item
id: anfs-bamt
title: "core's `iso.bats` test 29 fails on main"
kind: bug
state: done
unit_id: shqle1y94k
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-13T14:00:00+08:00"
---

# core's `iso.bats` test 29 fails on main

**Done** (core `375a7ed`, anfs 0.25.2; the column: macOS's `ls -h` says `18B`, GNU's `18`; code): ~~**core's `iso.bats` test 29 fails on main**~~ (found by records/anfs-8hpd-cleanup.md, 2026-12-13): "iso
ls: an older release is outdated, the newest verified; ..." expects the SIZE column as `18`
(bytes) and `iso ls` prints `18B`. Either the table's size formatting changed under the test,
or the test is right and the column should be bytes in the piped form. Not looked into further.

