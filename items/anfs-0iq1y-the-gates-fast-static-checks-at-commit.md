---
type: item
id: anfs-0iq1y
title: "The gates: fast static checks at commit, the whole at release; versions bumped at release only"
kind: plan
state: done
unit_id: toolkit-api
created_at: "2026-12-24T08:51:44+08:00"
closed_at: "2026-12-24T17:41:58+08:00"
generated: {by: claude-code, at: "2026-12-24T08:51:44+08:00"}
---

# The gates: fast static checks at commit, the whole at release; versions bumped at release only

**Decided:** (the person, 2026-12-25)

1. The principle: pre-commit and commit-msg are fast, static checks of what is being committed (a
   second or so): manifests, layering, ownership, a valid trailer block (refused, not warned). The
   release checks the whole: the full suite, performance (anfs-vez6n), versions, the hooks' path.
2. Versions are bumped at the release only. The pre-push bump (`vrm bump --pre-push`, core's
   `anfs.bump patch`) dates from before there were releases, when every commit on a development
   machine was a change to its packages: it goes, and the freeze sets the versions.
3. The release gate checks each part's repo has a working core.hooksPath (with the stale-path
   fix, anfs-46eb9's follow-up: the hooks ran nowhere after core moved).

The person's proposal, agreed by Claude (2026-12-25): every tool gets a `git` group from core's
cli.sh, as it gets `--json`: `<tool> git ls` (its own kind's history: rows of commit, date,
author, subject, trailers and files, through table.sh's filters, `--json`, `--limit`; a tool adds
its own columns, such as ppm's version at each commit; scoped to the files its `meta.kinds[]`
declares, so a tool reads git only for its own records) and `<tool> git check <hook>` (what that
tool checks at pre-commit, commit-msg or pre-push; empty for most). The hook runner then only runs
`<tool> git check <hook>` for each installed tool, with no paths and no linked hook pieces. rsm
reads versions through `ppm git ls`; dsm's `log` and `commits` fold into `dsm git ls`.

**Decided:** (the person, 2026-12-25) the generic git API, in every tool from core's cli.sh:

```
<tool> git history ls [NAME] [filters] [--limit N --after C] [--json]
<tool> git history show <commit>
<tool> git diff [BASE..HEAD]
<tool> git status
<tool> git check <hook>
```

- `git history ls`: the commits that touched the tool's records (commit, date, author, subject,
  trailers, records), scoped to the files its `meta.kinds[]` declares; a tool adds columns (ppm:
  the version at each commit). `--trailer KEY[=VALUE]` filters by trailer.
- `git history show <commit>`: that commit as the tool's records, with a record-level summary.
- `git diff BASE..HEAD`: the tool's records a range changed, and what each needs (`ppm changed`
  becomes `ppm git diff`).
- `git status`: the tool's records with uncommitted changes.
- `git check <hook>`: the tool's checks at pre-commit, commit-msg or pre-push (empty for most);
  the hook runner calls it for each installed tool, no paths and no linked pieces.
- Outside the group, on every read: `--at <rev>` (the records as at a commit).
- Replaces dsm's `log` and `commits`, ppm's `changed`, rsm's direct `git log -p`, the linked hook
  pieces. Every list through table.sh (filters, `--json`, paging); RPC with read grants.

## Log

### 2026-12-24

- state: ready → done (claude-code)
- follow-ups built (claude-code; kernel 377239bd, 62dd9532; anfs/anfs 562ffa9), merged ff, not pushed: versions are bumped at the release only. core's pre-push piece (anfs.bump patch) and vrm's (vrm bump --pre-push) deleted, and vrm bump with them; vrm freeze's versions step is the one bump (every manifest of a part, now one with no version yet too, its version_file, the release resource), cut takes the resource's version less its pre-release (the next minor when that is released). meta.sh's bump_patch, due, push_base and version_at gone; anfs_repo_push's retry on 'bumped: push again' gone (anfs source push and wsm repo push: a plain push, no '(after version bump)'). The superseded pieces: dsm's commit-msg piece deleted (dsm links no anfs.d now); core's pre-commit keeps the bands, layering and ownership, its manifest rules go (ppm git check pre-commit now also refuses a package.yml deleted alone; no commit gives a manifest 0.1.0, the freeze does). Tests, each in a temp HOME: core push 9/9, repo 13/13, hooks 5/5, source-update 10/10; vrm vrm 9/9, freeze 9/9; dsm hooks 6/6; ppm git 11/11; wsm manage 38/38; sources, system, bash: the fails main has, none new. ownership.sh and layering.sh 0; anfs tool check vrm, core, wsm, dsm, ppm, agm: no new fail. A probe commit after the merge: ppm's check, core's bands and dsm's commit-msg check refused or warned as before; a push made no bump commit. Not done: the SDK's regeneration (anfs source push, wsm repo push descriptions still say 'bumped: push again'); on this Mac ~/.local/lib/anfs.d/dsm and vrm are dangling links (ppm install anfs/dsm anfs/vrm removes them: the person's).
- SDK regenerated (sdk b8e8cda), 0.52.0-dev.1 (core's release.yml): 85 <tool>.git.* methods (history.list, history.show, diff, status, check for agm, anfs and its bus, callback, inbox and tool, anfs-ui, cxm, dsm, fleet, pcm, pmm, ppm, psm, stm, tsm, wsm); ppm.changed gone, also ppm.container/user/vm.* and wsm.enter; dsm.commits was never in it. The generator squeezes a param's non-alphanumerics (wsm run's "__ cmd" is cmd). rake: 81 runs, 0 failures, RuboCop clean. The lander's pcm git diff: anfs-cmkek's log.
- built (kernel d12f16e8, a73fc66d, 84755465..fdaec1d2; extensions 230dd9a): every tool's git group from cli.sh (history ls/show, diff, status, check; lib/anfs/git.sh, scoped to meta.kinds files, one git call a command, --grant read); ppm git history ls (VERSION/was), ppm git diff (ppm changed gone, bug-fix skill moved), ppm git check pre-commit; stm's VERSION; pcm git diff (down and up); rsm reads ppm/stm git history ls and dsm git history ls; dsm git history ls --trailer (commit_trailers index) and show replace dsm commits, dsm git check commit-msg; dsm log stays (a write, not git's). The runner calls <tool> git check <hook> (meta.git.checks) and skips that package's piece. Not done: --limit/--after (table.sh has no paging), anfsd's lander reading pcm git diff (runtime), the SDK's regeneration (ppm.changed, dsm.commits gone; <tool>.git.* new). Pieces left: core pre-commit (manifests, bands, layering, ownership), core pre-push (bump), vrm pre-push, dsm's commit-msg file (not run). ppm --time git history ls on the kernel (742 commits): 1294-1511 ms first cut, 800 ms now (--json ~910).
- state: draft → ready (claude-code)

Closed done by the coordinator (2026-12-24, triage of the ready items): fast checks at commit, versions at release: Built: kernel 377239bd, 62dd9532, a73fc66d..fdaec1d2, sdk b8e8cda, anfs 562ffa9; leftovers are gptfs's.
