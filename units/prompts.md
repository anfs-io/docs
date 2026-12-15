---
type: unit
id: prompts
objective: "The prompt has the same polish in bash as p10k gives zsh, and one package owns it in each shell, so a framework's theme and a cross-shell prompt never fight"
state: idea
v1_status: "idea 2026-12-12; bash's default theme done (powerbash10k, stack/oh-my-bash 0.1.2); the rest to come back to"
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

## Design (proposed 2026-12-12; not scheduled, cosmetic)

The value is the contract more than Starship: after it, any prompt (Starship, oh-my-posh, a
person's own) is a package with one claim line, and no other package changes.

**Today:** zsh's theme is hardcoded in stack/oh-my-zsh (`ZSH_THEME="powerlevel10k/powerlevel10k"`),
which sets `ZSH_PROMPT_OWNER=oh-my-zsh`; stack/zsh's plain prompt steps aside when an owner is set.
p10k's instant prompt is sourced at the very top of `.zshrc`, before the bands. bash: `OSH_THEME`
is settable (default `powerbash10k`); no owner rule.

1. **One setting, `ANFS_PROMPT`, for both shells**
   - unset: each shell's default (p10k in zsh, powerbash10k in bash);
   - `starship`: Starship in both;
   - per shell: `ANFS_PROMPT="zsh:p10k bash:starship"`.
   A shell variable read at shell start, set either way the person wants: a file in their layer
   (`rjayroach` ships `~/.config/sh/00-env/prompt.sh`: the ppm-priority route), or the environment.
   A `.local.env` only if core already reads anfs settings at shell start (check; don't add a read).
2. **`anfs_prompt_claim <name>`** in core's `sh/10-lib/anfs-shell.sh`: true only if `ANFS_PROMPT`
   allows `<name>` for `$ANFS_SHELL` and nothing has claimed yet; records the owner in one
   shell-neutral `ANFS_PROMPT_OWNER` (replacing `ZSH_PROMPT_OWNER`). Every prompt asks it first:
   - stack/oh-my-zsh: `ZSH_THEME=""` unless p10k is claimed (plugins still load);
   - p10k's instant prompt at the top of `.zshrc`: the same check, or p10k flashes before Starship;
   - stack/oh-my-bash: `OSH_THEME=""` unless its theme is claimed (check oh-my-bash takes an empty
     theme);
   - stack/zsh's and stack/bash's plain prompts: the fallback when nothing claims.
3. **`stack/starship`**: `brew: [starship]` (and Linux the same way, if brew covers it); one
   `sh/30-ui/starship.sh`: `anfs_prompt_claim starship && eval "$(starship init $ANFS_SHELL)"`;
   a shipped `~/.config/starship.toml` from a p10k-like preset (`pastel-powerline`, `tokyo-night`),
   which the person's layer replaces whole. Installing it changes nothing until `ANFS_PROMPT` names
   it: installing and switching are separate.

**Trade-off:** Starship forks per prompt (a few ms to ~20 ms); p10k runs in zsh and has the instant
prompt. So p10k stays zsh's default; measure both before recommending otherwise.

**Size:** one plan: the core function and its tests (both shells), four snippet edits, the
instant-prompt check, the new package and its tests.

## To decide

- **Per-shell polish, or one prompt everywhere?** oh-my-bash's theme for bash and p10k for zsh, or
  Starship in both.
- **With Starship, zsh's prompt:** keep p10k in zsh (its instant prompt is faster) or replace it.
  Measure startup both ways first (`zsh -i -c exit` ×10, as shell-frameworks/01 did).
- **Who owns the prompt:** answered by the design (`anfs_prompt_claim`, `ANFS_PROMPT_OWNER`).
- **Fonts:** a Nerd Font is declared by whichever package needs it (cask on macOS), not assumed.
  Ghostty's font setting comes from stack/ghostty.

## Plans

Done 2026-12-12 (with the person): stack/oh-my-bash's theme defaults to `powerbash10k`, and an
`OSH_THEME` set earlier (a `~/.config/bash/00-env/*.bash` file, or the environment) wins. Then, if
wanted: one plan for the design above (the claim contract, then `stack/starship`). Not scheduled.

## Items

<!-- chorus:items: generated by chorus units sync; edits here are lost -->
<!-- /chorus:items -->
