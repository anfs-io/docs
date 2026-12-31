---
type: item
id: anfs-6pqzc
title: "Shell packages under a package root: what their rc files did (compinit, completion) is lost"
kind: bug
state: draft
unit_id: platform
name: cedar
created_at: "2026-12-31T17:13:43+08:00"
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
