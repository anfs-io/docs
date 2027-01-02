---
type: item
id: anfs-lp0r
title: "stack/oh-my-bash, an enhancement on a bash that already stands alone"
kind: plan
state: done
unit_id: 8jgvwnz4ri
created_at: "2026-12-11T19:40:14+08:00"
---

# Plan 03 — stack/oh-my-bash, an enhancement on a bash that already stands alone

Written 2026-12-11 as plan 02; renumbered 03 on 2026-12-12, after `02-portable`, so bash
already has the portable aliases, functions and `anfs_complete` and loads band-major. After plan 01 (it follows 01's shape: pins, the loading snippet, what the plain
shell keeps). stack/bash has no framework today, so nothing moves out of it.

## Context — read these files first

- `records/8jgvwnz4ri-shell-frameworks.md`; plan 02 and its log (band-major loading: oh-my-bash's snippet in
  `bash/10-lib` loads before `sh/20-tools`, so our aliases win over its general aliases; check
  that it holds); plan 01 and its log (the shape to follow, and what was decided
  there about loading order, a second `compinit`-like double load, and the prompt)
- stack `packages/bash/`: `package.yml` (why bash itself is not declared), `install.sh`,
  `home/.bashrc` (bash-completion, then the band loop), `home/.bash_profile`
- stack `AGENTS.md`; oh-my-bash's `oh-my-bash.sh` and `templates/bashrc.osh-template` (in a temp
  clone): what it expects (`OSH`, `OSH_THEME`, `completions`, `aliases`, `plugins`), and what it
  sets that could fight ours (PS1, `PROMPT_COMMAND`, history, its own completion loading beside
  bash-completion)

## The package

- `package.yml`: depends on `bash`; version 0.1.0.
- `install.sh`: clones oh-my-bash into `$XDG_DATA_HOME/omb` at a pinned commit (as 01 pins OMZ);
  its updater off; `post_remove` removes it.
- **Loading**: a bash-tier band snippet that sets `OSH`, a theme, a short list of plugins,
  completions and aliases, and sources `oh-my-bash.sh`. It must not load completions bash-completion
  already loaded, nor replace `PROMPT_COMMAND` entries other packages added (chain, don't assign);
  say in the log what oh-my-bash does with each and how it was kept from clobbering.
- **"On the system"**: oh-my-bash for the person's interactive bash. Not a login-shell change
  (`ppm_login_shell` stays stack/zsh's choice).

## Test Spec

bats, temp `HOME` with every `XDG_*` inside it, `bash -i` with the temp tree's `.bashrc`, a local
stub or a local bare repo for oh-my-bash (no network):

- plain bash (no oh-my-bash): starts clean, as today (a regression test stack/bash lacks);
- with it: sourced once, prompt from its theme, our `PROMPT_COMMAND` entries survive, a tool's
  completion still completes;
- removed: plain again; `install.sh` pins and `post_remove`.

## Verification

- `bats packages/bash/tests packages/oh-my-bash/tests </dev/null` in the job.
- After the merge: `ppm install stack/oh-my-bash`, `bash -i` themed; `ppm remove`, plain.
