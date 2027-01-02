# Version bumps at push time

2026-10-24. Decision 4 of [../dev-speed.md](../roi3zadogj-dev-speed.md). One job, `bumps`, repos anfs-dev, core, docs. Evidence: [code.md](code.md) (twelve logs say "already bumped in this unpushed series"; a rebase skips the hook, so main pushed before a rebase means a by-hand re-bump).

## What changes

- anfs-dev's git hooks (installed to `~/.config/git/ppm-hooks`, the `core.hooksPath`): the pre-commit hook stops bumping versions. A pre-push hook bumps the patch level of each package whose files changed between the remote's ref and the pushed one and whose version was not already raised in that range, commits the bumps as one commit ("versions: <pkg> x.y.z, ..."), and pushes that too. Decide whether the hook commits-and-pushes in one go or refuses the push with "bumped: push again"; the second is simpler and safer, prefer it unless it is awkward.
- The checks the pre-commit hook makes on manifests (if any besides the bump) stay in pre-commit.
- wsm's second version goes: `WSM_VERSION` in `packages/wsm/home/.local/bin/wsm` is read from the package's `package.yml` (or dropped, with `CLI_VERSION` from the manifest), so there is one version.
- Docs that describe the bump: core AGENTS.md (`version` field, line ~133 and ~1025), anfs-dev AGENTS.md "Git Hooks", and the job prompts in anfs-dev's `prompts/` that mention re-bumping.
- Tests for the hook in temp repos with a bare remote (temp HOME, every `XDG_*` redirected).

## By hand

- The person's next push runs the new hook; the log says what to expect and how to skip it (`--no-verify`) if it misfires.

## Done when

- The hook tests pass, core's full suite passes, and `bumps-log.md` beside this file says what changed and the by-hand steps.
