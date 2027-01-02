---
type: item
id: anfs-xyil
title: "No magic user alias: a user source takes its name; upgrade renames an old 'user' source"
kind: task
state: done
unit_id: v2w88ouq21
created_at: "2026-12-16T23:53:05+08:00"
closed_at: "2026-12-16T23:53:05+08:00"
generated: {by: claude-code, at: "2026-12-16T23:25:50+08:00"}
---

# No magic user alias: a user source takes its name; upgrade renames an old 'user' source

The person's decision on anfs-khyn (2026-12-16): there is no magic `user` source alias. A user
source's alias is its name (e.g. `rjayroach`), at onboarding and going forward, so a second source
in user.yml stays unique; `user` means only the layer (user.yml vs system.yml). An upgrade from
the old shape (old install.sh registered `--repo` as `user`) renames it by itself, unattended.

**Done when:** nothing in core, stack or anfs-dev treats `user` as an alias or a default
(install.sh `--repo`, `anfs src __own`, onboard, ppm's `ppm_user_repo`, `ppm file claim`, docs,
tests, fixtures); the alias comes from the repo's own list, else the repo's name, or install.sh's
`--as`; an old-shape host upgraded with `install.sh --repo` or `anfs src update` has its `user`
source renamed to its name with `anfs src rename`'s machinery (records, links, trackers,
user.yml), non-interactively, idempotent, one line; a taken name stops it with a clear message.
Test: core `packages/anfs/tests/install-user-alias.bats` (an old-shape HOME upgraded: alias is
the repo's name, `ppm check` clean of `user/*`).

## Log

### 2026-12-16

- Landed: core@c9f94a5 (core/anfs 0.40.0, ppm 0.13.7), stack@6f34edd (stack/git 0.4.4),
  anfs-dev@9c57050 (dev 0.1.33); not pushed. **Audit:** install.sh (`--repo` fell back to `user`;
  new `--as`/`ANFS_INSTALL_AS`), sources.sh (`GITSRC_OWN_FALLBACK`, `gitsrc_add_own` cloned as
  `user` first, `gitsrc_own_repo` fell back to a listed `user`), onboard.sh (`ONBOARD_USER_ALIAS`;
  now `--repo-name`, an option only, default the user name), ppm core.sh (`PPM_USER_REPO_ALIAS`,
  `ppm_user_repo`'s fallback), ppm file.sh/ppm.env (`PPM_DEFAULT_REPO=user`), ppm onboard.sh,
  stack/git's publish (`$PPM_USER_REPO_ALIAS`), AGENTS.md, README.md, core/anfs and ppm READMEs,
  tests (sources, onboard, tool, stack/git onboard), anfs-dev README. `user` stays the layer only
  (sources.sh's `list=user`, anfs-hooks' `_hooks_aliases_in user`); anfs-dev's lifecycle fixture
  keeps `user` as the old shape on purpose. The alias: `--as`, else the alias the list has
  already, else the repo's own user.yml's, else the repo's name; an own list naming it `user`
  (or other than `--as`) has that entry renamed in the repo (said, to commit); a taken name stops
  (1) with what to do. `gitsrc_own_repo` with a plain list is its first source.
- **Migration:** `anfs_src_user_migrate` (rename.sh), run by `anfs src __own` (install.sh
  --repo) before anything and by `anfs src update` after the pull: the `user` source renamed to
  its name (`gitsrc_user_target`) through `anfs src rename`, unattended, idempotent, one line
  (`anfs: renamed the source 'user' to 'lcuser' (6 changes, nothing removed)`, `; its list
  changed: commit ... in lcuser` when the repo's list was rewritten). `_rn_check` refusals (the
  name another source's) stop it, nothing changed, with `anfs src rename user <alias>`.
  `anfs src rename x user` is refused.
- **Run 6's orphans:** yes, cleared by install.sh --repo: user/anfs and user/hello's trackers
  move to lcuser/*, and the reinstall of lcuser/anfs drops the old package's anfs.conf and
  user.list links, so `ppm check` names no user/* (install-user-alias.bats test 1, with both
  files in the fixture). `anfs src update` alone moves the trackers; the two stale links then
  wait for `ppm install -f lcuser/anfs` (install.sh's next run). The lifecycle's checks gain "no
  source user, nothing installed as user/*".
- Tests (named, temp HOME): core install-user-alias.bats 5/5 (new, failed first), sources 42,
  onboard 43, tool 16, src-rename 5, install-sources 12, install-repo-layer 3, ppm file-lines 5;
  stack git/onboard.bats 25 (with this core); anfs-dev lifecycle.bats 24. settings.bats' two
  failures are main's (ANFS_LOCK_WHY, PMM_REMOTE_*), as anfs-khyn's log says.
- Out of scope, not done: (1) stack/op gone, its dangling zsh links and opm.env: `ppm remove
  stack/op` (the from-the-record remove: only links still pointing where the package was and its
  tracker; no hooks), safe as an upgrade step for every `gone` layer that only stacks ask for;
  (2) the pre-psm skill dirs ~/.claude/skills/{pcm-containers,pmm-images,chorus-hello}: move each
  aside to `$PSM_STATE_HOME/backup/` only when `diff -r` matches a source's `skills/<name>`, then
  `psm add <source>/<name>` links it; a dir that differs is left and named.
- state: ready -> done (claude-code)
