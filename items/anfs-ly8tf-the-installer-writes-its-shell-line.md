---
type: item
id: anfs-ly8tf
title: "The installer writes its shell line itself (marked, reversible) and the prompt takes effect"
kind: bug
state: draft
unit_id: platform
name: cactus
created_at: "2026-12-31T15:29:23+08:00"
epic_id: anfs-az85u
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

