---
objective: The prompt has the same polish in bash as p10k gives zsh, and one package owns it in each shell, so a framework's theme and a cross-shell prompt never fight
status: idea 2026-12-12; bash's default theme done (powerbash10k, stack/oh-my-bash 0.1.2); the rest to come back to
---

# prompts

The person, 2026-12-12, after shell-frameworks/03: oh-my-bash in a new terminal "is nice but it
could use some chrome". p10k is zsh-only (it is built on zsh's prompt system and zle), so bash needs
something else.

## What there is

1. **oh-my-bash's themes**, already installed (`~/.local/share/omb/themes`, about 70). p10k-like
   ones are `powerbash10k`, `powerline`, `powerline-multiline`, `powerline-icon`,
   `powerline-wizard` and `agnoster`. They need a Nerd Font, and one is in `~/Library/Fonts` (likely
   p10k's MesloLGS NF). A one-off preview in the current shell:
   `source ~/.local/share/omb/themes/powerbash10k/powerbash10k.theme.sh`.
   - stack/oh-my-bash's snippet hardcodes `OSH_THEME=font`. Making it
     `OSH_THEME=${OSH_THEME:-font}` lets the person choose in their layer or a `90-local` file:
     a one-line change.
2. **Starship**: one fast prompt (Rust), one `starship.toml`, the same in bash and zsh. p10k-like
   presets (`pastel-powerline`, `tokyo-night`, `gruvbox-rainbow`). As `stack/starship`: one
   `sh/30-ui/starship.sh`, `eval "$(starship init $ANFS_SHELL)"` (shell-frameworks/02's
   `ANFS_SHELL`).
3. **oh-my-posh**: the same idea in Go, with a `powerlevel10k_rainbow` theme. Starship is the more
   common choice and simpler to configure.

## To decide

- **Per-shell polish, or one prompt everywhere?** oh-my-bash's theme for bash and p10k for zsh, or
  Starship in both.
- **With Starship, zsh's prompt:** keep p10k in zsh (its instant prompt is faster) or replace it.
  Measure startup both ways first (`zsh -i -c exit` ×10, as shell-frameworks/01 did).
- **Who owns the prompt.** zsh has `ZSH_PROMPT_OWNER` (stack/zsh's plain prompt steps aside for
  p10k). bash needs the same, so oh-my-bash's theme, Starship and stack/bash's plain prompt agree
  on one owner. Better: one shell-neutral variable for both shells.
- **Fonts:** a Nerd Font is declared by whichever package needs it (cask on macOS), not assumed.
  Ghostty's font setting comes from stack/ghostty.

## Plans

Done 2026-12-12 (with the person): stack/oh-my-bash's theme defaults to `powerbash10k`, and an
`OSH_THEME` set earlier (a `~/.config/bash/00-env/*.bash` file, or the environment) wins. Then, if
wanted, `stack/starship` and the prompt-owner rule for both shells.
