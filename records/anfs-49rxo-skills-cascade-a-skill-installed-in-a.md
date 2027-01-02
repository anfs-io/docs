---
type: item
id: anfs-49rxo
title: "Skills cascade: a skill installed in a space reaches its subspaces, as a setting"
kind: task
state: done
unit_id: 5lzols7sd3
created_at: "2026-12-24T02:38:12+08:00"
closed_at: "2026-12-24T04:57:38+08:00"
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

## Log

### 2026-12-24

- state: draft → done (claude-code)
- built and merged (fast-forward), not pushed (claude-code): kernel aa0e4dfd, on anfs-7lsa5's
  settings.
- The setting: space.yml's `wsm: {inherit_skills: true|false}` (true by default; wsm's second
  setting, the cascade as `on_enter`'s, no machine layer). A space's skills (`_skill_rows`) are its
  own and, while it inherits, its parent's as that one has them, up to the root space or the first
  that does not (`_skill_chain`); each skill once; an inherited entry that cannot be is left out
  quietly (its own space says it).
- Installed in the subspace's own directory at its install or entering (anfs-7lsa5), never by
  the parent's install: `wsm ls` says the subspace is incomplete (`N skill links missing`) until
  then. A link into a source's `skills/` that no space of the chain declares any more goes then
  (`_skill_undeclared`, one readlink a place; `wsm ls`: `N skill links no longer declared`); a link
  or copy of the person's stays. `wsm skill ls --json` adds `from`, the space that states each.
- Effect here once entered: the anfs root space's skills reach anfs/marketing (`wsm ls` says it is
  incomplete, 7 skill links missing; its next `wsm cd` or session start links them). Whether they
  belong there is anfs-0ty9d's review.
- Tests: skills.bats (30: the old "a child does not run its parent's" now the cascade, and four
  new: a root's skill reaching two levels down and a subspace adding its own; a subspace turning it
  off, below it inheriting that, one below stating true again; a dropped skill leaving the
  subspace by entering and by install; an added one linked by entering), install, list, enter,
  validate: all pass. `anfs tool check packages/wsm`: no new fail, help-time unchanged; `wsm ls
  --all` here +50 ms (the inherited links checked).
