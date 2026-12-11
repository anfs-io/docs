---
objective: oh-my-zsh and oh-my-bash are packages of their own, each on its shell's package, so a shell can be installed plain and the framework added or removed on its own
status: decided 2026-12-11 with the person; plans to write; the first unit chorus manages in use
---

# shell-frameworks

Asked by the person 2026-12-11. Today stack/zsh is "zsh, with oh-my-zsh, powerlevel10k and
aliases": its `install.sh` clones ohmyzsh with git. stack/bash has no framework.

The first work run through chorus as it stands (01 the guard, 02 the harnesses): what goes wrong
in the doing is the input to chorus's plans 03 and 04.

## Decisions (with the person, 2026-12-11)

1. **stack/oh-my-zsh** depends on stack/zsh; oh-my-zsh leaves stack/zsh.
2. **stack/oh-my-bash** depends on stack/bash, and installs oh-my-bash on the system.

## Open questions

1. powerlevel10k: with oh-my-zsh (it is loaded as an oh-my-zsh theme here?) or stays in zsh.
2. Where each framework is cloned (XDG DATA, not `~/.oh-my-zsh`), pinned how (a tag or commit,
   as ovm pins plugins), and how updates are taken.
3. What of stack/zsh's `.zshrc` and aliases depends on oh-my-zsh today, and what a plain zsh keeps.
4. Removing a framework leaves the shell working (the remove-symmetry the dev loop asks for).

## Plans

To write: `01-oh-my-zsh`, `02-oh-my-bash`.
