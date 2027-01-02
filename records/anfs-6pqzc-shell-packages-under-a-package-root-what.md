---
type: item
id: anfs-6pqzc
title: "Shell packages under a package root: what their rc files did (compinit, completion) is lost"
kind: bug
state: draft
unit_id: i1bzyccu4i
name: cedar
created_at: "2026-12-31T17:13:43+08:00"
needs: person
generated: {by: claude, at: "2026-12-31T17:13:44+08:00"}
---

# Shell packages under a package root: what their rc files did (compinit, completion) is lost

## What

Found in cactus (anfs-ly8tf). Under a package root (a new machine's layout, anfs-u2r9o) a shell
package's own rc files go into the root, where no shell reads them; only their band snippets
load, through anfs's line (`anfs shell init`, which loads the root's `.config` then `~/.config`).
What lives in the rc files, not in a snippet, is lost there:

1. anfs/zsh: `.zshrc` runs `_zsh_compinit` once after the bands (10-lib/completion.zsh defines it,
   queues `compdef`s): under a root compinit never runs and the queued `compdef`s are never made;
   `.base.zsh`'s `setopt extended_glob` and `ensure_path` are missing too.
2. anfs/bash: `.bashrc` loads bash-completion and Homebrew's `etc/bash_completion.d`: under a root
   that is whatever the person's own rc does (Debian's does the distro's; macOS's none).
3. anfs/oh-my-bash: `OSH_CUSTOM=$XDG_CONFIG_HOME/oh-my-bash`, but its `lib/bourne-shell.sh`
   override is linked into the root's `.config/oh-my-bash`: oh-my-bash uses its own copy there
   (bash-completion loaded a second time, its PS1 before the theme's).

## Proposal

What an rc file did that every layout needs moves into a band snippet (a 90-local or a late
30-ui step for compinit), so the package-root and home layouts load the same; OSH_CUSTOM the
root's directory, the person's own customisations kept where they are. Tests in each package's
suite with the root layout.

**Needs the person:** the go to merge cedar-fix (kernel b165160d, extensions 3734374). The merge changes this Mac's shell at once (its rc files and lib/anfs are links into the sources), and every machine then runs `ppm upgrade` to place the new snippets (until then plain zsh has no compinit, bash no bash-completion). Rec: go: `agm job merge cedar-fix`, then `ppm upgrade` and a new shell here and on Sapphire.

## Log

### 2026-12-31

- Q1 go (the person, 2026-12-31): merged, kernel 9348ea46, extensions 3734374; shell.bats, root.bats, zsh/bash/oh-my-bash tests 0 failures after the rebase. Next: ppm upgrade and a new shell (the person's).
- Built on branch cedar-fix, tested; the merge waits for the person's go (it changes this Mac's live shell)
    - The rcs are anfs's line only; everything they did reaches the shell through `anfs shell init <shell>` and band snippets, so the package-root and home layouts start alike. Core (kernel b165160d, branch cedar-fix): lib/anfs/shell.sh's `anfs_shell_start <shell> <roots> [brew]` (XDG, ANFS_CLI_SHELL not exported, Homebrew's shellenv where none, PATH re-asserted every start: Homebrew's sbin/bin, the root's bin, ~/.local/bin first; `ensure_path`; a bash < 5.2 the environment only), called by `anfs shell init`; the loader sets `ANFS_SHELL_ROOT` while a snippet loads (its own tree) and `ANFS_SHELL_ROOTS` (for zsrc). AGENTS.md's Shell Integration rules rewritten to it.
    - Extensions (3734374, branch cedar-fix): zsh 0.7.0 (compinit `30-ui/compinit.zsh`; `extended_glob` in `00-env/zsh.zsh`; the early hook `00-env/early.zsh` where .zshrc did not run it; zsrc reloads ANFS_SHELL_ROOTS; .base.zsh finds anfs by path), bash 0.4.0 (bash-completion and brew's bash_completion.d in `bash/00-env/bash-completion.bash`), oh-my-bash 0.3.0 (`OSH_CUSTOM=${OSH_CUSTOM:-$ANFS_SHELL_ROOT/oh-my-bash}`: the root's on a package root, so the package's lib/bourne-shell.sh is the one loaded; one set earlier kept). oh-my-zsh had nothing rc-only (test and README only).
    - Tests: new both-layout cases with core's real `anfs shell init` and a fake Homebrew, `zsh -i`/`zsh -l -i` (compinit once, a queued compdef made, extended_glob, the prompt, PATH, early hook before 10-lib, zsrc), `bash -i`/`bash -l -i` (bash-completion once, a reload too, the rc's prompt), `bash -l -c`, oh-my-bash (custom dir, override loaded, theme prompt), oh-my-zsh (its compinit the one run, theme prompt). zsh 21/21, bash 19/19, oh-my-bash 19/19, oh-my-zsh 16/16; core shell 13/13, install-rc 10/10, install-dev 6/6, cd 14/14, ppm root 9/9. Kernel fix suite: its fails are in files that never call shell init (sampled config, xdg, settings: the same tests fail on main); the run hit its 50-minute limit in the reruns.
    - Not merged: the rc files and lib/anfs are live on this Mac through the source links, so the merge changes the person's shell at once; held for the go. After it, a machine's new snippets are placed only by `ppm upgrade` (or `ppm install anfs/zsh anfs/bash anfs/oh-my-bash`): until then plain zsh has no compinit and bash no bash-completion (oh-my-zsh's compinit still runs).
    - Left: a person's own oh-my-bash dir under a package root is theirs to name (OSH_CUSTOM in a bash/00-env file); anfs/ruby's `$LIB_DIR/ruby` in RUBYLIB was only bash's export (zsh never had it) and is now empty in both.
