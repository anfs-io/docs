# Version bumps at push time: log

2026-10-24. Job `bumps`, plan [bumps.md](bumps.md). Repos anfs-dev, core, docs, each on branch `bumps`. Not pushed.

## Commits

- anfs-dev
  - `3ae076c` versions are bumped at push time: pre-push bumps, commits and refuses (push again); pre-commit only keeps the manifests
  - `f5934fd` AGENTS.md "Git Hooks", dev's README and `anfs hooks --help`: the bump is at push time
  - `ea9cb8e` bash.bats: the pre-push hook keeps to the bash floor and parses, as pre-commit does
- core
  - `5ac4eaa` wsm: one version: `--version` is package.yml's (0.14.0, past the script's 0.13.0); `WSM_VERSION` is gone
  - `068034b` AGENTS.md, cli.sh, move.sh: versions are bumped at push time, by anfs-dev's pre-push hook
- docs: BACKLOG and COMMANDS (the bump is the pre-push hook's; the pathspec item is down to a created manifest); this log.
- Versions: these commits went through the old pre-commit hook (installed live). It bumped nothing: dev 0.1.18 and anfs 0.2.19 were already bumped since the last push; wsm is 0.14.0 by hand (below).

## Design: refuse and push again

- `packages/dev/home/.config/git/ppm-hooks/pre-push` (new). For each branch pushed, the range is the remote's ref to the pushed commit; a new branch counts from its merge base with `<remote>/HEAD`, else `main`, else `master`. A resource with a file changed in the range whose version is still the remote's gets its patch level bumped.
- Left alone: a resource new in the range, one deleted in it, a version already raised in it (by hand, or by the last refused push), one that isn't `N.N.N`. A repo that tracks nothing of the remote (first push, or a URL for a remote) gets no bumps, so a new resource goes out at 0.1.0, as before.
- The bumps are one commit on HEAD, `versions: <resource> <version>, ...` (a package by its name, the rest by their path: `versions: dev 0.1.19, containers/ui 0.3.4`), committed with `--no-verify -- <manifests>`, so other staged and unstaged work stays as it was and out of the commit. The hook prints each bump, the commit, and `error: bumped: push again`, and exits 1. The same push command then goes, bump included.
- Why not commit-and-push: a push from inside the hook still has to fail the outer push (git would otherwise send the stale commit), so the person sees `failed to push` after a push that went. Refusing keeps git's own push the only one, and its exit status true.
- Refused as well: a pushed branch that is not HEAD and needs a bump (check it out and push it from there), and a manifest with changes of its own (commit or stash it). Tags and deletes are never bumped. `git push --no-verify` skips the hook.
- A rebase, an amend, or main pushed before a job's branch was rebased onto it needs nothing by hand now: the push compares against what the remote has. Tested: another clone pushes y at 0.1.1, this one rebases a change to y onto it, and its push bumps to 0.1.2.
- `pre-commit` keeps the manifest work only: it creates a missing manifest at 0.1.0, gives one without a version 0.1.0, and refuses a resource left without its manifest or with one that isn't a YAML map. No bump.
- `lib/package-meta.sh`: `meta_push_base <remote> <sha>` (the merge base with the remote's default branch) replaces the upstream lookup; `meta_due <base> <tip>` lists what a range has to bump.
- wsm: `WSM_VERSION` and `CLI_VERSION="$WSM_VERSION"` are gone; `--version` comes from `package.yml` (`cli_package_version`). The package was 0.1.13 and the script 0.13.0; package.yml is now 0.14.0, so the version wsm prints never goes backwards. events.bats checks `wsm --version` prints the package's.
- Docs: anfs-dev AGENTS.md "Git Hooks" and dev's README (the push-time rule, refuse-and-push-again and why), `anfs hooks --help`; core AGENTS.md (container.yml's `version`, package.yml's `version`, move's commits, the bash-floor entry points) and the comments in cli.sh and move.sh; docs COMMANDS and BACKLOG.
- No job prompt mentions re-bumping: `spaces/prompts/report-filed.md` does not, and the dispatch rules in `spaces/space.yml` (speed-2's) were left alone.

## Tests

- anfs-dev `packages/dev/tests` (hooks, work, bash, space): 48 passed, 0 failed. hooks.bats has seven new hook tests, all against a local bare repo: the bump, the refusal and the second push; a raised version, a new resource and files in no resource; other work left staged and unstaged; a dirty manifest (and `--no-verify`); a new branch, one not checked out, a tag and a delete; main bumped before a rebase. The old pre-commit bump tests became "pre-commit: a change leaves its version alone".
- The hooks tests also set `GIT_CONFIG_GLOBAL`, `XDG_RUNTIME_DIR` and `ANFSD_STATE_HOME` into the test dir, on top of dev_setup's HOME and `XDG_*`.
- core `packages/anfs/tests/all` (pmm and pcm off): 855 passed, 0 failed, 61 files, 134 s.

## By hand

1. Merge (ff) anfs-dev, core and docs.
2. Pull anfs-dev's source (`~/.local/share/anfs/sources/anfs-dev`) to main. The stowed `pre-commit` is a link into it, so commits stop bumping at once.
3. Link the new hook: `ppm install -f anfs-dev/dev` (its post_install re-runs `anfs hooks install`, which changes nothing that is already wired). Check: `ls -l ~/.config/git/ppm-hooks/pre-push` is a link into the source. Until this step nothing bumps at all.
4. Optional: `ppm install -f core/wsm` so ppm's tracker says 0.14.0 (`ppm list` shows wsm `outdated` until then). wsm prints 0.14.0 as soon as core's source is at main.
5. The next push: the old hook bumped every resource these unpushed series touched, so most pushes go on the first try with no bump. A resource changed since the remote whose version is still the remote's (a rebase skipped the old hook) makes the push stop with `versions: ...` committed and `error: bumped: push again`: push again. `anfs src push` and `wsm repo push` show that as a failed row (`error: bumped: push again`); run them again. If the hook misfires, `git push --no-verify` skips it; set the version by hand and push.

## Decisions needed

1. wsm at 0.14.0 (the package jumps from 0.1.13; what `--version` printed was 0.13.0). The other choice is 0.1.14, and `wsm --version` going from 0.13.0 to 0.1.14. Recommendation: keep 0.14.0.
2. `anfs src push` and `wsm repo push` could push once more when the first push says `bumped: push again`, instead of a failed row to re-run. Recommendation: yes, as a small core follow-up (`anfs_repo_push`, one retry on that line).
3. A branch that is not HEAD and needs a bump is refused rather than bumped through plumbing (a temp index and `commit-tree`), since the branch may be checked out in another worktree (`anfs work`'s). Recommendation: keep the refusal.
