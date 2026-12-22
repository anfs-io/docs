---
type: item
id: anfs-3corl
title: "wsm ls: a declared space never installed here shows '- - no id'; say 'not installed'"
kind: task
state: draft
unit: wsm-spaces
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T04:09:40+08:00"}
---

# wsm ls: a declared space never installed here shows '- - no id'; say 'not installed'

Found 2026-12-23 (the person, restructuring the anfs space with wsm by hand): `wsm ls` listed
`anfs/orig  -  -  no id`. It is not stale state: `anfs/anfs/spaces/orig/space.yml` declares a
sub-space (earlier code, read only: anfs-io/marketplace and anfs-io/ans) that was never installed
here; a space's id comes at install. `rjayroach/evals`, `lgat/orig` and `roteoh` show the same.
Read as breakage. Fix: the STATUS column says `not installed` (and DIR stays `-`), and the last
column is empty rather than "no id" for a space not installed; "no id" only for an installed one
missing it.
