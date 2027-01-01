---
type: item
id: anfs-hgazx
title: "agm.bats: session create's test hangs (on main too), no timeout of its own"
kind: bug
state: draft
unit_id: docs-cleanup
name: flint
created_at: "2027-01-01T15:48:09+08:00"
generated: {by: claude, at: "2027-01-01T15:48:09+08:00"}
---

# agm.bats: session create's test hangs (on main too), no timeout of its own

Seen 2027-01-01 (load 10-30): kernel packages/agm/tests/agm.bats test 14, "session create: in the space here, named by its id and a random suffix, labelled; refused outside the spaces" (line ~472), hangs past 180 s when run alone, on main and on a branch alike; earlier the same day the whole file ran 39/39 in 2m17s (gingham-fix). Something it waits on (a session host, tmux, a lock) is not bounded: a test that can hang needs its own timeout.
