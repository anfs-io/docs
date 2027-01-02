---
type: item
id: anfs-zzez3
title: "Reminder: the home folder cleanup and ~/apex (from the untracked-projects audit, 2026-12-22)"
kind: task
state: draft
unit_id: mgjj62c0y0
needs: person
name: lily
created_at: "2026-12-22T15:03:57+08:00"
generated: {by: claude-code, at: "2026-12-22T15:03:48+08:00"}
---

# Reminder: the home folder cleanup and ~/apex (from the untracked-projects audit, 2026-12-22)


**Needs the person:** the person's word on each (they will do the cleanup later, "remind me").

From the audit (all checked: no unpushed or uncommitted work unless said):
- Delete (suggested): `~/core`, `~/docs`, `~/repo`, `~/stack` (20 Dec tap test repos, no remotes);
  `~/scratch` (244 MB, the distro and tap rehearsals); the 12 empty `~/work` folders and
  `~/work/runtest.sh`; `~/.local/share/pcm/sources/core`, `~/.local/share/psm/cnfs` (pre-anfs,
  pushed); `~/user.yml.orgs-todo`, `~/onboard-try.yml`.
- Move: `~/.local/share/anfs-dev-spikes` (4 bench scripts, only here) into `~/spikes`.
- The person's call: `~/remote-host` (8 KB, July 2025); `~/Projects/code/infra/{customer,genesis,paas}`
  (pushed); `~/spaces/lgat/next` (877 MB, an installed space); `~/spaces/cnfs/orig`.
- `~/spikes`: kept whole; the person reviews it by hand.
- `~/apex`, the Obsidian vault: no git, no copy anywhere. The person creates a GitHub repo; then it
  is made a repo and pushed.
- Links broken since before the cut (old `anfs-*-manager` names, `~/.local/lib.orig`, tsm under
  extensions): removed.
- `~/.config/pim` (builds.d, installs.d): the old image builder's, before pmm; delete.
- The two audits, kept in the home folder: `~/cleanup-untracked-audit-20261222.md` (projects anfs does not track) and `~/cleanup-xdg-audit-20261222.md` (the XDG folders: 46 rows to delete, 34 to keep, 20 to ask; the delete commands written out, not run).
