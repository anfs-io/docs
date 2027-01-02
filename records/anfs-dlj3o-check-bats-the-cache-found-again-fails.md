---
type: item
id: anfs-dlj3o
title: "check.bats: 'the cache: found again' fails on main (no #w user.list line)"
kind: bug
state: done
unit_id: mwuwe6que9
created_at: "2026-12-18T14:01:32+08:00"
closed_at: "2026-12-20T07:59:37+08:00"
generated: {by: claude-code, at: "2026-12-18T14:01:22+08:00"}
---

# check.bats: 'the cache: found again' fails on main (no #w user.list line)

`bats packages/chorus/tests/check.bats -f 'the cache: found again'` fails on stack main (68f2cb2, and
after chorus 0.19.0): line 194, `grep -q '^#w .*/.config/anfs/user.list$' .cache/chorus/projects.tsv`
finds no `#w` line for user.list. Seen while building anfs-v19zc; not caused by it (it fails the
same on main before). Every other chorus test passes.

## Log

### 2026-12-20

- state: draft → done (claude-code)
