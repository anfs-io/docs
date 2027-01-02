---
type: item
id: anfs-vbp1v
title: "People and roles as records in a source, so who decided and who answered is first-class"
kind: plan
state: dropped
unit_id: 4oxn1ouk65
created_at: "2026-12-19T12:46:16+08:00"
closed_at: "2026-12-21T05:57:08+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:52+08:00"}
---

# People and roles as records in a source, so who decided and who answered is first-class

**Superseded by anfs-ox8dn** (hrm, 2026-12-21): people are `people/<handle>/person.yml` definitions; the roles here become anfs-zzmqe's `level:`, and `role` is a seat's.

For "who decided this, who answered, who to ask" to be answerable, people and roles are records,
not names in commit messages.

1. `people/<handle>.yml` in a source: name, roles (owner, operator, reviewer...), the identities
   that map to them (git author email, Tailscale login, a harness account), what they own (units,
   spaces). Never secrets.
2. chorus resolves `answered_by` (anfs-nvjor), `--needs person`, and commit authors to a handle;
   lint checks references.
3. The ui: a person's page (what they own, decided, answered); the profile in the rail's lower
   left (anfs-nqwgb point 5) reads it once auth (anfs-3u87v) says who is signed in.

## Log

### 2026-12-21

- state: draft → dropped (claude-code)
