---
type: item
id: anfs-7xlta
title: "check.bats: the cache test fails on main (no #w line for ~/.config/anfs/user.list in projects.tsv)"
kind: bug
state: done
unit: chorus
created: 2026-12-19
closed: 2026-12-20
generated: {by: claude-code, at: "2026-12-19T13:44:09+08:00"}
---

# check.bats: the cache test fails on main (no #w line for ~/.config/anfs/user.list in projects.tsv)

Found running stack's chorus tests for anfs-adru2 (stack main at 0b51d7e, before that item's
commit too): `bats packages/chorus/tests/check.bats -f "the cache: found again"` fails at line 194,
`grep -q '^#w .*/.config/anfs/user.list$' .cache/chorus/projects.tsv`: the projects cache no longer
records the user source list as a path it was found from (or records it under another name). Either
the cache lost a dependency (a source added to ~/.config/anfs/user.list would not refresh it) or the
test is out of date with anfs's source lists. Not looked into further.

## Log

### 2026-12-20

- state: draft → done (claude-code)
