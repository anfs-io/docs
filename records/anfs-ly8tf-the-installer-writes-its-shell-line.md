---
type: item
id: anfs-ly8tf
title: "The installer writes its shell line itself (marked, reversible) and the prompt takes effect"
kind: bug
state: done
unit_id: i1bzyccu4i
name: cactus
created_at: "2026-12-31T15:29:23+08:00"
epic_id: anfs-az85u
closed_at: "2026-12-31T19:00:03+08:00"
generated: {by: claude, at: "2026-12-31T15:29:23+08:00"}
---

# The installer writes its shell line itself (marked, reversible) and the prompt takes effect

## Report

The person (2026-12-31), two installs on Debian (bash) from the GitHub curl line: everything installs cleanly, but the installer adds Homebrew to no shell config and asks the person to paste a line into their rc: a bad experience. After doing it by hand and installing Oh My Bash, no colours or prompt took effect.

Today install.sh's step 6 says: "Writes nothing into your shell's config (~/.zshrc, ~/.bashrc, ~/.profile: they are yours). It ends with the line your rc needs, eval "$(anfs shell init <shell>)", unless it has it". `anfs shell init <shell>` emits Homebrew, PATH and the tools' snippets.

## Proposal

1. The installer writes the one line itself: a marked block (`# >>> anfs >>>` … `# <<< anfs <<<`) holding `eval "$(anfs shell init <shell>)"` (which brings Homebrew's shellenv, so no separate brew line), in the rc of the person's login shell (zsh: ~/.zshrc; bash: ~/.bashrc, and ~/.bash_profile or ~/.profile sourcing it on macOS and where a login shell would miss it). Shown in the plan, idempotent, skipped when present, removed by `anfs implode`; `--no-modify-rc` opts out (rustup's and mise's pattern). Homebrew already on PATH: unchanged, the block still harmless.
2. The prompt and colours: find what the shell layer was meant to give (the shell packages, `anfs shell init`'s snippets) and why Oh My Bash showed nothing after it (order in .bashrc, PS1 or PROMPT_COMMAND reset, TERM, a theme not set); fix it so a fresh Debian bash and a fresh macOS zsh get the intended prompt, with a test of the rc as written.
Tests with fakes in a temp HOME for bash and zsh, macOS and Linux.

**Decided:** (the person, 2026-12-31, in asking for it: "if it's installing Homebrew, it should do that convenient thing for the user; if Homebrew is already installed, it should skip it") Q1: the installer writes its shell line itself, a marked block, shown in the plan, skipped when present, removed by implode, `--no-modify-rc` to opt out; reverses install.sh's "writes nothing into your shell's config".

## Log

### 2026-12-31

- state: draft → done (claude)
- Done: install.sh writes anfs's line in a marked block; anfs/bash no longer moves the home's rc under a package root
  - Q1 built: install.sh (both paths) ends by writing `if [ -x <anfs> ]; then eval "$(<anfs> shell init <shell>)"; fi` in a block marked `# >>> anfs >>>` / `# <<< anfs <<<` at the end of the login shell's rc (account's shell via dscl/getent): zsh `~/.zshrc` (ZDOTDIR's only when inside the home), bash `~/.bashrc` plus the login file (first of .bash_profile, .bash_login, .profile; none: macOS .bash_profile, Linux .profile) sourcing ~/.bashrc when it does not (Debian's .profile does: left). Created when missing, skipped when the rc has the line, never through a link; bootstrap record `rc_blocks`, `rc_created`. `anfs implode --all` takes out exactly the block (and the blank line before it) and deletes a file it made once empty; plain implode and `-n` list it under what the installer added (the block stays with Homebrew, which it loads). `--no-modify-rc` (or `_ANFS_INSTALL_NO_MODIFY_RC=1`) says the line instead. Homebrew's shellenv comes through `anfs shell init` (found at init, loaded only when the shell has no HOMEBREW_PREFIX): tested with a fake prefix. setup's summary no longer says "nothing was written" under install.sh.
  - Q2, the prompt: the person's Debian case is anfs/bash's pre_install under a package root: `ppm install oh-my-bash` brings anfs/bash, whose pre_install moved the home's ~/.bashrc (with the hand-added anfs line) to ~/.bashrc.pre-ppm while the package's own .bashrc went into the root, unread: a new shell had no ~/.bashrc at all (no anfs, no Oh My Bash, the distro's plain prompt). Fixed in anfs/bash 0.3.4: under a root the home's rc stays, and one moved aside earlier is put back (`ppm upgrade` reinstalls it). The block at the rc's end leaves a prompt the rc set (Debian's coloured PS1, a framework's PROMPT_COMMAND theme hook, a zsh PROMPT): tested with `bash -i`, `bash -l -i`, `zsh -i` in a temp home. anfs/zsh's prompt still only gives way to a package that sets ZSH_PROMPT_OWNER (anfs/zsh names no framework: its test). Found beside it: anfs-6pqzc (rc-only steps lost under a package root: zsh's compinit, oh-my-bash's OSH_CUSTOM).
  - Commits: kernel f5525c93 (install.sh, implode, setup, onboard's detect, README, guides, AGENTS.md; tests install-rc.bats new, install-brew, install-dev, setup, onboard); extensions 8b4109b (bash 0.3.4, backup.bats). Tests: install-rc 10/10, install-brew 11/11, install-dev 6/6 (the real --dev install then implode --all leaves the home as it was, .bashrc and .bash_profile included), setup 24/24, onboard 44/44, shell 10/10, bash 17/17; the kernel fix suite's fails are main's, by name (72 tests in 31 files, the same set on main 5481df1c).
