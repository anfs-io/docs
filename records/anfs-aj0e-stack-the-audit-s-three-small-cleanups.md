---
type: item
id: anfs-aj0e
title: "Stack: the audit's three small cleanups"
kind: idea
state: ready
unit_id: 6uto690puj
needs: person
name: lawyer
created_at: "2026-12-17T16:50:04+08:00"
generated: {by: claude-code, at: "2026-12-17T16:49:51+08:00"}
---

# Stack: the audit's three small cleanups

## Spec

From the ponytail audit, anfs-gvlp (anfs-gvlp-run-the-ponytail-audit-skill-on-core.audit-stack.md, finding stack 4; filed by the person's go, 2026-12-17). Priority P4. Read the finding in that attachment first.

## Log

- 2026-12-24: finding 4 done (extensions 279024c, bash 0.3.3): `pre_install` puts the next backup
  one past the newest `.pre-ppm.<n>` (numbers compared as numbers, a gap not reused) and
  `post_remove` restores the newest, the older ones left beside it
  (`packages/bash/tests/backup.bats`). Finding 6, its quoting half (tmux 0.5.1): the paths quoted
  and local, a failed tpm clone fails the install. Left: finding 5 (one `_omz_checkout`) and
  finding 6's pin (tpm at a pinned commit), which is the same helper's third caller.

**Needs the person:** where the one pinned-checkout helper lives (finding 5, and tpm's pin of
finding 6 uses it: `<dir> <url> <commit>`, cloned, fetched only when the commit is missing,
checked out detached). (a) core's ppm hook API (`ppm_git_checkout` in kernel `lib/ppm/core.sh`):
git is core's own requirement, so oh-my-zsh, oh-my-bash and tmux depend on nothing new; (b) a
ppm.d extension of anfs/git, as the audit wrote: the three then depend on anfs/git, which brings
gh, git-filter-repo and its setup steps. Rec: (a).
