---
type: item
id: anfs-uxyg
title: "cnfs: `cnfs.bats` 1 fails on main"
kind: bug
state: done
tags: [toolkit]
created_at: "2026-12-15T19:32:15+08:00"
closed_at: "2026-12-15T19:32:15+08:00"
---

# cnfs: `cnfs.bats` 1 fails on main

**Done** (cnfs `f71ab31`, rails 0.1.8; test 1 checks the sections and the group's -h now):
~~**cnfs: `cnfs.bats` 1 fails on main**~~ (2026-12-15, seen by machines/08 at cnfs dc565d2, the file
alone under `env -i`, a temp HOME, `ANFS_TEST_LIB` at core's lib): "help lists the commands"
expects `template <list|apply>` in the help (line 58). The same on the branch; not looked into.
(Without `ANFS_TEST_LIB` every cnfs test skips: the runner must pass it.)

