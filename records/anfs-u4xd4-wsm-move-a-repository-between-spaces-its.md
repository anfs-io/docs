---
type: item
id: anfs-u4xd4
title: "wsm: move a repository between spaces, its clone and local work with it (no wsm repo move)"
kind: task
state: ready
needs: person
name: marlin
unit_id: 5lzols7sd3
created_at: "2026-12-23T04:09:52+08:00"
generated: {by: claude-code, at: "2026-12-23T04:09:41+08:00"}
---

# wsm: move a repository between spaces, its clone and local work with it (no wsm repo move)

Found 2026-12-23 (the person, restructuring the anfs space: the website moves from the default
space into a new marketing child space). Today: edit both space.yml files, `wsm install` clones the
repository afresh under the new space, and the old clone stays where it was (wsm never deletes a
clone), with any local branches, stashes or uncommitted work left there. Proposed: `wsm repo move
<repo> <space>`: refuses when the clone has unsaved work (unless --force, as implode's scan:
anfs-g3v89), edits both space.yml files, moves the clone (and its worktrees' links) to the new
space's tree, and reinstalls both spaces. CLI first; the ui's drag and drop (anfs-veglg) calls it.

**Decided:** (the person, 2026-12-23) approved; CLI first, the person runs it on the anfs space
(the website into anfs/marketing) as the end-to-end test; they do nothing by hand.

## Spec (as built)

1. `wsm repo move <repository> <space> [-n] [-y]`. REPOSITORY: an id as `repo ls` names it
   (`<space>/<path>`), `<space>/<name>`, a bare name from the directory (scope.sh, ANFS_SCOPE=directory),
   else the one id it ends (`/<arg>`; several: exit 2). SPACE: as `show`/`install` take one
   (`_spec_named`). Completion: the clones and `source:` links of the installed spaces and the
   installed spaces, both through `anfs_complete_scoped` (bare names).
2. The declaration moves as text, not through yq (yq rewrites flow maps, inline comments and
   blank lines: tried on the anfs space.yml, its dispatch entries were reflowed). The entry's lines
   and its own comments above it (at its dash) go; the blank lines and comments after it at the
   dash or left of it stay (they are what follows's). Into a block list after its last entry,
   reindented to its dash; into `repositories: []`, `repositories:` with nothing, or no key, as a
   new block list. The last entry out leaves `repositories: []`. Both results are checked against
   yq's reading (`del(.repositories[i])` of the one, the entry appended to the other, nothing else
   different) before either is written; a list written on one line (`[...]` with entries) is
   refused, saying to write one entry a line. The unclear-intent case is not guessed: what else
   in the old space.yml names the repository (`stores:`, `guard.except`, ...) is a `note` line, never
   edited (not wsm's keys).
3. The clone: one `mv` (same device, `stat`, else refused: wsm only renames), its uncommitted
   changes, untracked files, stashes, unpushed branches with it; `git worktree repair` from its new
   place for its worktrees elsewhere (and when it is itself a worktree). Refused, nothing changed:
   something at the new path (73), a path component in the way, the target space not installed while
   there is a clone to move, the same space, a declared path or URL there already, a link or a
   non-git directory at the old path. Not cloned here: the declaration only, and the line says
   how it gets cloned.
4. A `source:` entry: a new absolute link to the source at the new place, the old link removed
   after both files are written; the source's clone is never touched.
5. What recorded the old place: anfs work's `.job.yml` (`repos[].origin`, the clone's path, as
   recorded or canonical) is rewritten for the jobs that name it; the worktrees are repaired. Re-derived
   by themselves, nothing edited: dsm's stores cache (it watches every clone and each installed
   space's space.yml: the old clone gone and both files newer make it stale) and the guard's cache
   above it (it watches dsm's). Untouched because not keyed by a repository's path: leases and
   coordinator records (space ids), the sources-view cache (the source lists' text), wsm (no records).
6. Order: the clone (or the new link), then the destination's file, then the source's; each undone
   when a later one fails, so a refusal or failure leaves both files and the clone as they were.
7. `-n` prints every step (`repo`, `edit` x2, `move`/`link`, `repair`, `job`, `note`, `commit`) and
   changes nothing; the real run prints the same, then asks (`anfs_confirm`: exit 77 without a
   terminal unless `-y`). Nothing is committed: `commit it in <source>` for each source edited
   (`RM_SRCS`, `_rm_commit`: where the shared `--commit` goes).

**Needs the person:** the end-to-end run, from `~/spaces/anfs`: `wsm repo move website marketing -n`,
then without `-n`; then commit both space.yml edits in anfs/anfs (`spaces/marketing/` is
untracked there today: commit it with them). Before it: nothing running from
`~/spaces/anfs/website` (a dev server, an editor's file watcher: they keep the old path), and the
job worktree `~/work/9s6kb-website` is repaired by the run (its branch 9s6kb is kept).

## Log

### 2026-12-23

- Implemented (claude-code), merged to kernel main (ff), not pushed: kernel 5690dc5. wsm
  `repo move` (wsm help repositories, wsm README, core AGENTS.md "wsm: spaces"), a consumer guide
  (`docs/guides/reorganise-spaces.md`, linked from docs/README.md).
- Tests (temp HOME under the scratchpad, PCM_* unset, ANFS_TEST_UNSET=CLAUDE, named files):
  `repo-move.bats` 8 ok (the person's case with -n, exact output; the move with an uncommitted
  change, an untracked file, a stash, an unpushed branch and a job's worktree: same inode, git state,
  worktree repaired, .job.yml origin; no terminal without -y: 77; bare names and completion; a
  source: link; refusals; across sources into another indentation with comments and keys; notes and
  a one-line list refused); with manage, scope, move, sources: 72 ok. Also tried once on a copy of
  the anfs space.yml and the marketing template in a fixture: one line out, the entry in below
  `repositories:`, nothing else changed. `anfs tool check packages/wsm`: ok but the description's
  warn (63 characters, as before). shellcheck: nothing new. Not run: the ui's help_contents_test
  (needs the ui's bundle); the guide is linked under Guides as the others are.
- Not covered by a test: two filesystems (the refusal is a `stat` device compare).
- The person's decision implemented (claude-code), merged to kernel main (ff), not pushed: kernel
  2fef607. `repo move` silent on success (only commit.sh's `next: commit it in <source>`, or
  `committed` with --commit), `-v` each step once done (moved, edited, repaired; the plan's
  layout), `-n` the plan as before, `-i` asks (no terminal: 77). scope.sh's `anfs_scope_note`: the
  bare-name notes only with `-v` or `-n` (cli.sh's new `ANFS_DRY_RUN`). The scoped lists' header
  (`<org> (from the current directory); --all ...`) kept: without it a list gives no sign it is
  partial. anfs-tool skill: the convention. Tests: repo-move 9 ok, scope (wsm, anfs, ppm, pcm) ok;
  psm scope.bats 17 fails on main too (not this change); manage, move, sources, ids, install,
  commit: 115 ok. `anfs tool check packages/wsm`: ok but the description's warn, as before.

**Decided:** (the person, 2026-12-23, after `wsm repo move website marketing -n` in the e2e run)
`wsm repo move` works like `mv`:
1. Silent by default: it acts and prints nothing on success.
2. `-v` prints each step as it is done (past tense: moved, edited, repaired).
3. `-n` prints the plan, as now.
4. No "Move it?" prompt (the move is reversible); `-i` asks first, as `mv -i`.
5. The "(from the current directory)" notes of the shared scope library print only with `-v` or
   `-n`, in every tool.
