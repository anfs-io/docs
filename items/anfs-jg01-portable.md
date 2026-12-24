---
type: item
id: anfs-jg01
title: "portable by default: one file per package in `sh/`, per-shell files only where they must be"
kind: plan
state: done
unit: shell-frameworks
alias: [shell-frameworks/02]
created: 2026-12-12
v1_status: "merged"
---

# Plan 02 — portable by default: one file per package in `sh/`, per-shell files only where they must be

Written 2026-12-12 with the person, after plan 01 was merged. Against core, stack, cnfs and
rjayroach main of that day.

## Why

The person, after 01, opened `~/.config/{sh,zsh,bash}` and found many small files, and aliases
and functions in zsh files that would work in bash too. The `sh/` tier (ADR anfs-001, core
AGENTS.md "Shell Integration") already means "the subset bash 5.2 and zsh share", and "portable
first" is already the rule. It wasn't followed, for reasons that are mechanical:

- **Completion has no portable call.** `zcomp` is zsh-only and lives in stack/zsh's `zsh/10-lib`,
  which loads after the whole `sh/` tier. So a `sh/` file can't call it, and any package with a
  completion grew a `.zsh` file.
- **Activation differs only by a word**, as in `mise activate zsh` against `mise activate bash`, or
  `fzf --zsh` against `fzf --bash`. Each one still got a file per shell.
- **`os` and `load_conf` are stack/zsh's**, so core's `mconf` and `sconf` are zsh-only. core
  depending on stack/zsh is backwards.

The count on 2026-12-12 was 59 files under `zsh/` and `bash/` across the sources, most of them one
or two lines. bash has none of the git, claude, rust, node or podman aliases and functions.

## Decisions (with the person, 2026-12-12)

1. **One directory by default.** A package ships `sh/<band>/<pkg>.sh`. It ships a `zsh/` or
   `bash/` file only for code that won't *parse* in the other shell. Branching on the shell inside
   a `sh/` file is fine for a line or two. It isn't fine for zsh syntax (glob qualifiers, `${(f)…}`,
   `$+functions`, `vared`, `add-zsh-hook`), because bash parses the whole file and fails even on a
   branch it never runs.
2. **`ANFS_SHELL`**, set by each rc in its base-environment block to `zsh` or `bash`. It is a
   shell variable, not exported: a child shell of the other kind sets its own, and scripts never
   see a stale one. One line then serves both shells: `eval "$(mise activate $ANFS_SHELL)"`.
3. **`anfs_complete <cmd> [args…]`** in core/anfs `sh/10-lib/`. It replaces `zcomp` everywhere,
   with no shim left behind (ADR anfs-001: configs move forward).
   - It runs `<cmd> <args…> <shell>`, and with no args, `<cmd> completion <shell>`. A tool whose
     subcommand differs passes it, as in `anfs_complete varlock complete`.
   - It caches the output in both shells, with `zcomp`'s staleness rules: the binary, its
     `lib/<cmd>/completion.sh`, or `lib/anfs/cli.sh` is newer than the cache.
   - In zsh, the cache is `_cmd` in `$PPM_FPATH`, as now.
   - In bash, the cache is `$XDG_CACHE_HOME/bash/completions/<cmd>`. It is sourced, and skipped
     when `complete -p <cmd>` already has one.
   - A tool that isn't installed does nothing, silently.
   - A tool's own extra arguments (`varlock`'s `_get_comp_words_by_ref` check, `podman`'s plain
     `completion zsh`) are found by reading each caller, not assumed.
4. **`os` and `load_conf` move to core/anfs `sh/10-lib/`.** core's `mconf` and `sconf` then work
   in bash and stop depending on stack/zsh. `xt` goes to stack/cli `sh/30-ui/`. `zsrc` stays in
   stack/zsh: it is zsh's reload, and bash's is `_ppm_shell_reload` sourcing `.bashrc`.
5. **The rc loads band-major, not tier-major.** For each band, it loads `sh/<band>/*.sh` and then
   `<shell>/<band>/*.<shell>`: `sh/00-env`, `zsh/00-env`, `sh/10-lib`, `zsh/10-lib`, and so on.
   This is a change to ADR anfs-001 §1, and it is needed, not a matter of taste.
   - Under tier-major, moving our aliases from `zsh/20-tools` to `sh/20-tools` would make them
     load *before* oh-my-zsh (`zsh/10-lib`). Then an OMZ plugin alias of the same name would beat
     ours, where today ours win. oh-my-bash in plan 03 has the same problem.
   - Band-major keeps "the band says when", across tiers.
   - The rule that within a band, order must not matter already forbids a `sh/` file calling a
     `<shell>/` file's function of the same band at load time, so nothing new is allowed.
   - It also lets a later `sh/` band use what a `<shell>/` earlier band set up: mise activated in
     `00-env` before `sh/20-tools`.
   - Before switching, grep every rc, reload helper and test for the tier-major assumption: stack/zsh
     `.zshrc` and `_zsh_snippets`/`zsrc`, stack/bash `.bashrc`, the oh-my-zsh tests, core's
     AGENTS.md wording, and anfs-dev/dev's pre-commit band check.

## Context — read these files first

- `units/shell-frameworks.md`; plan 01 and its log (its open questions 1–3 are done here, below)
- `adr/anfs-001-shell-bands-and-events.md` (docs): §1 the bands, the constraints (the bash 5.2
  floor, the shared subset, no compatibility shims), the risks (word splitting, array indexing)
- core `AGENTS.md` "Shell Integration" (around line 2233): the tiers, the bands, the rules. This
  plan changes that section.
- stack `packages/zsh/home/.config/zsh/{.zshrc,10-lib/aliases.zsh,10-lib/completion.zsh}`
  (`zcomp`, `PPM_FPATH`, `zsrc`, `_zsh_snippets`, `_zsh_compinit`); stack `packages/bash/home/.bashrc`
- core `packages/anfs/home/.config/sh/10-lib/{anfs.sh,anfs-events.sh}` and its tests (how core
  tests a `sh/` library under both shells); core `packages/anfs/home/.config/zsh/20-tools/anfs.zsh`
  (noglob: genuinely zsh, stays)
- Every file under `home/.config/zsh/` and `home/.config/bash/` in core, stack, cnfs and
  rjayroach: `find */packages -path '*/home/.config/zsh/*' -o -path '*/home/.config/bash/*'`

## The work

1. **Inventory, in the log, before any change.** List every `zsh/` and `bash/` file, giving its
   package and lines. Give each one a verdict: **moves** to `sh/`, **merges** into an existing
   `sh/` file of the package, **stays** (and why: which construct won't parse in the other shell),
   or **splits** (the portable part moves, the rest stays). Note where a zsh file and a bash file of
   one package do the same thing (mise, fnox, ppm, varlock, cli, remotefs, ruby, cnfs).
2. **core/anfs**: `anfs_complete`, `os`, `load_conf` in `sh/10-lib/`, with bats tests under bash
   and zsh.
3. **The rcs**: `ANFS_SHELL`, then band-major loading, in stack/zsh (`.zshrc`, `_zsh_snippets`,
   `zsrc`) and stack/bash (`.bashrc`). Remove `zcomp`, `os` and `load_conf` from stack/zsh's
   `aliases.zsh`, and remove the file if nothing is left.
4. **Each package, by the inventory**: one commit per repo for the mechanical moves is fine. Bump
   each package's version. Specific items:
   - **core/ppm** (plan 01 open question 1): `_ppm_shell_reload` in zsh drops its bare `compinit`,
     because `zsrc` runs it. `mise.zsh`/`mise.bash` become one `sh/00-env/mise.sh`. `mconf` goes to
     `sh/`.
   - **core/podman** (plan 01 open question 2): the snippet guards on `command -v podman`
     (`return` first), so a shell without podman prints nothing. Its aliases go to `sh/`. Keep
     starting the machine on macOS, and say in the log that it costs a `podman machine inspect` on
     every interactive start.
   - **stack/git**: in `gacp`, `vared` becomes a branch (`read -e -p` in bash), or `printf` plus
     `read -r` in both. `print -u2` becomes `printf … >&2`. Its aliases and other functions move.
   - **stack/claude**: the `cc*` aliases move. Their trailing `$@` is a no-op in an alias; drop it.
   - **stack/zsh**: `30-ui/zsh.zsh`'s portable parts (`lsar` and the like) move to `sh/` only if
     bash has their dependencies. Otherwise they stay.
   - **cnfs/rails and rjayroach** (`ethereum`, `pjm`): moved in the same job, because `zcomp` goes
     away with no shim.
5. **Docs** (in this job):
   - core AGENTS.md "Shell Integration": the rule for when a per-shell file is allowed (by
     parsing), `ANFS_SHELL`, `anfs_complete`, band-major load order, and the band table's
     examples (`zcomp` goes).
   - ADR anfs-001: an addendum dated 2026-12-12 for band-major and the two helpers. Don't rewrite
     §1.
   - core README line 72 (plan 01 open question 3): stack/zsh is plain zsh; oh-my-zsh and p10k
     are stack/oh-my-zsh.

## Out of scope

- oh-my-bash (plan 03, which comes next and gets a bash that already has everything).
- New aliases, or renaming existing ones. Moving is not redesigning: a function moves as it is,
  changed only enough to parse and behave the same in both shells.
- fish.

## Test Spec

bats, a temp `HOME` with every `XDG_*` inside it (this shell exports the real ones), the rc
started as `zsh -i` (`ZDOTDIR` at the temp tree) and `bash -i` (`--rcfile`), `</dev/null`, a time
limit.

- **Parse check** (stack/zsh and stack/bash tests, or the repo-wide place AGENTS.md names): every
  `home/.config/sh/**/*.sh` in core, stack, cnfs and rjayroach passes `bash -n` and `zsh -n`. This
  is the check that stops a zsh-only construct landing in `sh/` again.
- **Whole tier loads**: the real package trees of all four sources linked into the temp HOME, with
  the tools absent. `zsh -i -c exit` and `bash -i -c exit` print nothing on stderr. Run it again
  with stubs on PATH for mise, fzf, podman and ppm (scripts that print a valid empty completion or
  activation), also with nothing on stderr.
- **The same functions in both**: after start, `os`, `load_conf`, `mconf`, `sconf`, `gacp`,
  `git-status` and the `cc` alias are defined in zsh and in bash.
- **`anfs_complete`**, under each shell:
  - a stub tool's completion is cached on first start and not regenerated on the second;
  - it is regenerated when the stub is newer;
  - in zsh, `_stub` is in `$PPM_FPATH` and completable after compinit;
  - in bash, `complete -p stub` is set;
  - an absent tool does nothing.
- **Band-major order**: a fixture with `sh/10-lib/a.sh`, `zsh/10-lib/b.zsh` and `sh/20-tools/c.sh`
  loads in that order in zsh, and the bash equivalent likewise.
- **oh-my-zsh still wins nothing it shouldn't**: with the OMZ stub (plan 01's) defining an alias
  that one of ours also defines, ours is the one in effect.
- The existing tests of every touched package pass (`bats packages/*/tests` in core and stack, as
  AGENTS.md says).

## Verification

- In the job: the tests above, with `</dev/null`. Measure startup once by hand for both shells,
  before and after (`for i in {1..10}; do /usr/bin/time zsh -i -c exit; done`, with oh-my-zsh
  installed and without), and put the numbers in the log. Bash should get faster on second start
  (cached completions). zsh should be about the same.
- After the merge, the person: `ppm install` the touched packages (`ppm src update` may do it), then
  a new Ghostty tab in zsh (it looks and completes as before), then `bash -l` (the git and claude
  aliases, `mconf`, and completion of `ppm`, `anfs`, `chorus`).
