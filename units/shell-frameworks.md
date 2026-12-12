---
objective: oh-my-zsh and oh-my-bash are packages of their own, each on its shell's package, so a shell can be installed plain and the framework added or removed on its own
status: 01 merged and installed 2026-12-12; 02 (portable by default) ready; 03 (oh-my-bash) after it
---

# shell-frameworks

Asked by the person 2026-12-11. Today stack/zsh is "zsh, with oh-my-zsh, powerlevel10k and
aliases": its `install.sh` clones ohmyzsh with git. stack/bash has no framework.

The first work run through chorus as it stands (01 the guard, 02 the harnesses): what goes wrong
in the doing is the input to chorus's plans 03 and 04.

## Decisions (with the person, 2026-12-11)

1. **stack/oh-my-zsh** depends on stack/zsh; oh-my-zsh, its plugins and **powerlevel10k** leave
   stack/zsh for it.
2. **stack/oh-my-bash** depends on stack/bash, and installs oh-my-bash on the system.
3. **The frameworks are enhancements, not the base.** Every zsh and bash file anfs ships (the rc
   files, every package's snippets, the tools' completions) works with no framework installed. What
   oh-my-zsh gives today that our files rely on (`compinit`, the completions directory, history
   and shell options, the aliases our files call, a prompt) becomes stack/zsh's own, plainly.
   Installing a framework adds to that; removing it leaves a working shell.
4. **Portable by default** (2026-12-12). A package's shell code is one `sh/` file. A `zsh/` or
   `bash/` file is only for code that won't parse in the other shell. `ANFS_SHELL` and
   `anfs_complete` (core) take the one-word differences, and the rcs load band-major so moving to
   `sh/` doesn't hand alias precedence to a framework. Plan 02.

## Found (2026-12-11, for the plans)

- `PPM_FPATH` is `$XDG_DATA_HOME/omz/custom/completions` (stack/zsh `10-lib/aliases.zsh`); `zcomp`,
  core's `anfs.zsh` and `ppm.zsh`, and stack/solana write or read it.
- `.zshrc` sources `$ZSH/oh-my-zsh.sh` before the snippet loop, with 14 OMZ plugins and the p10k
  theme; the p10k instant prompt is at its top; `30-ui/p10k.zsh` is p10k's config.
- `30-ui/zsh.zsh`'s `lsar` calls `lsa`, an OMZ alias.
- stack/bash's `.bashrc` has no framework: bash-completion and the band loop.

## Plans

1. `01-oh-my-zsh` — plain zsh complete on its own; stack/oh-my-zsh with p10k.
2. `02-portable` — one `sh/` file per package; `ANFS_SHELL`, `anfs_complete`, band-major
   loading; plan 01's open questions 1–3 (core's ppm, podman, README).
3. `03-oh-my-bash` — stack/oh-my-bash on a bash that already stands alone and has everything.
