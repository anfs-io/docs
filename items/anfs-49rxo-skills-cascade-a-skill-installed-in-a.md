---
type: item
id: anfs-49rxo
title: "Skills cascade: a skill installed in a space reaches its subspaces, as a setting"
kind: task
state: draft
unit: wsm-spaces
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T02:37:36+08:00"}
---

# Skills cascade: a skill installed in a space reaches its subspaces, as a setting

From anfs-3x19l's third Decided (the person, 2026-12-24): skills cascade down as a setting, a
subspace inheriting its parent's, up to the root space.

What: wsm installs a parent space's skills (`space.yml`'s `skills:`) into its subspaces'
harness folders; a subspace may add its own. Tested (a parent's skill reaches a subspace; a
subspace's own skill stays its own; removing it from the parent takes it from the subspaces).

Why: `bug-fix` (anfs-k3ehi) and the other workflow skills are installed by `skills:`; a coordinator in
a subspace needs its organisation's.
