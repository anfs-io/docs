---
type: document
kind: findings
created_at: "2026-12-24T00:05:45+08:00"
description: "The generic config packages, line by line: framework or opinion, and the drop-in folder each gets"
generated: {by: claude-code, at: "2026-12-24T00:03:05+08:00"}
---

# Findings: Framework and content: generic packages set up drop-in folders, opinions move to an example source

For [anfs-k0ski](anfs-k0ski-framework-and-content-generic-packages.md).

Spec 1. A scan of extensions and kernel (2026-12-24) for every package that ships a program's
configuration (a file the program reads, not a tool of anfs's own), line by line: framework (the
program, its plugin manager, the folder its main file loads, and what another package relies on)
or opinion (a person's choice). Kernel ships no such package: its `home/` files are core's shell
loader and helpers (anfs/anfs's `sh/10-lib/`, already the bands' framework) and anfs/pmm's
`~/.ssh/config.d/05-pmm.conf` (a tool's fragment, through anfs/ssh's Include); kernel is out of
scope and had no worktree.

Where a row says "built", the k0ski branches make the split (extensions `k0ski`, rjayroach's
source `k0ski`); "listed" rows are left for the person.

## Built

### tmux (anfs/tmux, built)

| Line or file | Kind | Where it is now |
| --- | --- | --- |
| `brew: [tmux]` | framework | anfs/tmux |
| `brew: [entr]` (tmux-autoreload runs it) | opinion | rjayroach/tmux |
| `post_install`: clone tpm, `install_plugins` | framework | anfs/tmux |
| `tmux.conf`: `@plugin tmux-plugins/tpm`, `TMUX_PLUGIN_MANAGER_PATH`, `run .../tpm` | framework | anfs/tmux's `tmux.conf` |
| (new) `source-file -q $HOME/.config/tmux/conf.d/*.conf` | framework | anfs/tmux's `tmux.conf` |
| extended-keys, status on top, set-titles, mouse, base-index 1, escape-time 10, history 10000 | opinion | `conf.d/20-rjayroach.conf` |
| `mode-keys vi`, prefix `C-a`, `\|` `-` splits, `B`, `H` `J` `K` `L`, `P`, `R`, `S`, `W` | opinion | `conf.d/20-rjayroach.conf` |
| plugins: sensible, resurrect (`~hc` among its processes), continuum, vim-tmux-navigator, autoreload | opinion | `conf.d/20-rjayroach.conf` |
| `tmux-catppuccin.conf` (catppuccin, its options, the status line) | opinion | inlined in `conf.d/20-rjayroach.conf` |
| `sh/20-tools/tmux.sh`: `ta`, `tbp`, `tconf`, `tls`, `tsrc`, `trs`, `trw`, `tsp`, `tsw`, `tswv`, `tswh`, `tssh` | opinion | rjayroach/tmux's `sh/20-tools/rjayroach-tmux.sh` |
| `nvim/lua/plugins/vim-tmux-navigator.lua` | opinion | rjayroach/tmux (same path) |

Drop-in folder: `~/.config/tmux/conf.d/*.conf`. tpm reads the plugins of the files tmux.conf
sources (its `_sourced_files`, which expands the glob), checked by a test.

### nvim (anfs/nvim, built)

| Line or file | Kind | Where it is now |
| --- | --- | --- |
| `brew: [neovim, tree-sitter-cli]` | framework | anfs/nvim |
| `brew: ripgrep` | framework, Claude's choice (any search plugin, and agents, use it) | anfs/nvim, and rjayroach/nvim's own `brew:` (telescope) |
| `depends: [rust]`, `system: build-essential / gcc make` (avante's build) | opinion | rjayroach/nvim |
| `meta.fnox.wrap: nvim: [AVANTE_ANTHROPIC_API_KEY]` | opinion (avante's) | rjayroach/nvim |
| `post_install`: `Lazy! sync`, `TSInstallWait` | framework | anfs/nvim, and rjayroach/nvim's own |
| `init.lua`: lazy's bootstrap, `lazy.setup("plugins")`, `lua/filetypes/*.lua` | framework | anfs/nvim |
| (new) `init.lua` requires `lua/config/*.lua` in name order, before the plugins | framework | anfs/nvim |
| `lua/env.lua`, `nvim.env` (the settings mechanism) | framework | anfs/nvim (`nvim.env` lists none of its own now) |
| `nvim.env`'s `NVIM_AVANTE_MODEL` | opinion | rjayroach/nvim's README |
| `lua/options.lua` (indent 2, leader `,`, numbers, swapfile, save and quit keys, `gF`, tmux buffer keys, `.base` as YAML, LSP log off, `gl` `gw` `gW`) | opinion | rjayroach/nvim's `lua/config/20-rjayroach.lua` |
| `plugins/lsp.lua`: Mason, mason-lspconfig, lspconfig, the servers of `plugins/lsp/*.lua` | framework, Claude's choice (the extension point anfs/ruby, go, rust, elixir, ethereum, phoenix fill) | anfs/nvim, cmp's capabilities only when `cmp_nvim_lsp` is there |
| `plugins/lsp.lua`'s keys (`K`, `,ca`, `,gd`, `,gf`, `,gr`, `,rn`) | opinion | `lua/config/20-rjayroach.lua` |
| `plugins/treesitter.lua`: the parsers of `plugins/treesitter/*.lua`, highlighting | framework, Claude's choice (the same extension point) | anfs/nvim |
| `plugins/treesitter/default.lua` (the base parsers) | opinion | rjayroach/nvim's `plugins/treesitter/rjayroach.lua` |
| `plugins/lsp/lua.lua` (lua_ls) | opinion | rjayroach/nvim |
| `plugins/` catppuccin, lualine, oil, telescope, neo-tree, cmp, avante | opinion | rjayroach/nvim |
| `sh/20-tools/nvim.sh` (`EDITOR=nvim`, `nconf`, `vi`, `vid`, `vif`), `zsh/20-tools/nvim.zsh` (`viall`) | opinion | rjayroach/nvim's `rjayroach-nvim.sh` and `.zsh` |
| README's walkthrough of keys | opinion's | rjayroach/nvim's README |

Drop-in folders: `lua/config/`, `lua/plugins/`, `lua/plugins/lsp/`, `lua/plugins/treesitter/`,
`lua/filetypes/`. The language packages (ruby, go, rust, elixir, ethereum, phoenix, rails,
obsidian) keep their files: tool integrations of their own, for anyone.

### git (anfs/git, built; anfs/rjayroach-git and rjayroach/git moved)

| Line or file | Kind | Where it is now |
| --- | --- | --- |
| `brew: [git, gh, git-filter-repo]`, `git-account`, the setup steps, `meta.fnox.wrap: gh` | framework | anfs/git |
| `~/.config/git/ignore` (`.DS_Store`, `._*`, `.trash/`, `.ruby-lsp`, `.claude/settings.local.json`) | framework, Claude's choice (files tools write, not a taste) | anfs/git |
| (new) an include first in your `~/.config/git/config`, of `config.d.index`, which anfs/git writes: one include per `config.d/*.conf`, rebuilt after every ppm run (a ppm callback, as anfs/fnox's) | framework | anfs/git's `install.sh` |
| the setup step's and `git account`'s reads: `--includes` (an identity from `config.d` is found) | framework | anfs/git |
| rjayroach/git's `~/.config/git/config` (identity, `init.defaultBranch`, `pull.rebase`, `rebase.autoStash`, `updateRefs`, `rerere`, `fetch.prune`) | opinion | rjayroach/git's `config.d/20-rjayroach.conf`; `~/.config/git/config` becomes yours (where `git config --global` writes) |
| anfs/rjayroach-git: `gacp`, `gmv`, `gpl`, `git-status`, `git-reorg`, `gh-create-repos`; nvim's fugitive and gitsigns with their keys | opinion | rjayroach/git (same paths; `replaces: [anfs/rjayroach-git]` takes over the links); the extensions package is removed |

Drop-in folder: `~/.config/git/config.d/*.conf`. git includes no folder (no glob in
`include.path`), so the index is written by the framework; the main file cannot be the
framework's link, because `git config --global` writes it (it would write into the extensions
clone). Claude's choice, not confirmed by the person.

### ghostty (anfs/ghostty, built)

| Line or file | Kind | Where it is now |
| --- | --- | --- |
| `cask: [ghostty]` | framework | anfs/ghostty |
| `shell-integration-features = ssh-terminfo,ssh-env` | framework, Claude's choice (anfs/ssh's wrapper chains to it) | anfs/ghostty's `config` |
| (new) `config-file = ?config.d.index`, the index written as git's | framework | anfs/ghostty |
| `macos-option-as-alt`, `copy-on-select`, `clipboard-paste-protection`, `mouse-hide-while-typing`, `window-save-state`, `confirm-close-surface`, `scrollback-limit`, the commented theme and font | opinion | rjayroach/ghostty's `config.d/20-rjayroach.conf` |
| `sh/20-tools/ghostty.sh` (`set_bg`, `set_fg`, `reset_colors`, `tab_title`), `ghostty-ssh.sh` (per-host colour over ssh) | framework, Claude's choice (the package's feature) | anfs/ghostty |
| `sshg-profiles.conf` (prod red, staging amber, raspberry) | opinion-light: the feature's table | anfs/ghostty, Claude's choice; a person's own table is `$GHOSTTY_SSHG_PROFILES` |

Drop-in folder: `~/.config/ghostty/config.d/*.conf`. Layer person → common.

### zsh (anfs/zsh, built in part)

| Line or file | Kind | Where it is now |
| --- | --- | --- |
| `.zshenv`, `.zshrc` (XDG, PATH, Homebrew, the loader, compinit), the bands | framework | anfs/zsh |
| `10-lib/` completion, history (50000/10000, as oh-my-zsh), options, `zsrc`; `00-env/` fpath, PAGER | framework (what a framework would set) | anfs/zsh |
| `30-ui/prompt.zsh`, the keys loop, `ls` colours, `l` `la` `ll` `lsa` `lsar`, `grep`, `...`, `-`, `md`, `rd` | framework (oh-my-zsh's defaults) | anfs/zsh |
| `bindkey -v` (vi keys) | opinion | rjayroach/zsh's `30-ui/rjayroach.zsh` |
| `ag`, `zconf`, `lcd` | opinion | rjayroach/zsh's `30-ui/rjayroach.zsh` |

anfs/zsh stays layer person (anfs-k61py marked the shells person); see Listed.

### ssh, mise (already frameworks, unchanged)

- anfs/ssh: `Include config.d/*.conf` first in your own `~/.ssh/config` (recorded, undone by its
  remove; ssh's path, a declared exception of anfs-46eb9), `ssh-key`, the ssh hooks. No opinion.
  Content: rjayroach/ssh's `config.d/99-defaults.conf` (`ForwardAgent yes`) and
  `authorized_keys`; anfs/1password's `99-op.conf`, anfs/cloud-infrastructure-manager's
  `05-cim.conf`, anfs/pmm's `05-pmm.conf` (tools' fragments).
- anfs/mise: its activation and `mise.sh`'s aliases (`mi`, `mra`, `mtd`, `mui`, `mconf`: opinion,
  small; left); every tool's toml is a `conf.d/` file of its own package.

## Listed, not built

| Package | Layer | Framework | Opinion | Proposed |
| --- | --- | --- | --- | --- |
| anfs/cli | person | bat, fzf, htop, tree; fzf's key bindings | `.inputrc` (vi mode for readline), `ff`, `bata`, `tsa` and friends, `up` (caffeinate), `xt` | `.inputrc` has no drop-in (readline's `$include` takes one file): a framework `.inputrc` with `$include ~/.config/readline/inputrc.d/...` needs the index pattern again; the aliases to rjayroach/cli |
| anfs/bash | person | `.bash_profile`, `.bashrc` (the bands, as zsh) | none found in a skim | becomes common with zsh and cli |
| anfs/oh-my-zsh | person | oh-my-zsh, its update off, its cache | `ZSH_THEME=powerlevel10k`, `plugins=(ansible aws debian docker ...)`, `p10k.zsh`, `instant-prompt.zsh` | the theme and plugins as settings a band file sets before `10-lib/oh-my-zsh.zsh` reads them, p10k's file to rjayroach/oh-my-zsh |
| anfs/oh-my-bash | person | oh-my-bash, its cache, `OSH_CUSTOM` | `OSH_THEME` default, `plugins=(git ansible kubectl)`, `aliases=(ls)` | the same as oh-my-zsh |
| anfs/hammerspoon | person | Hammerspoon | the whole `init.lua` (window-moving keys) | `init.lua` loads `~/.hammerspoon/init.d/*.lua`; the keys to rjayroach/hammerspoon |
| anfs/ruby | common | mise's ruby, ruby-lsp, the nvim language files | `.gemrc` (`--no-document`), `pryrc`, `rubocop/config.yml` | the three dotfiles to rjayroach/ruby (rubocop and pry read one file each: no folder) |
| anfs/herdr-tui | anfs-extensions | herdr's TUI | `config.toml` (363 lines, mostly commented defaults) | read whether anything is set, then the same |
| anfs/claude, pi, opencode, chorus | anfs-extensions | adapters (`.local/lib/<tool>.d/`) | none: no harness settings are shipped (rjayroach/claude has the person's) | none |

## The proof (Spec 3)

Five temp HOMEs under the session's scratchpad, every XDG directory inside, each package's
`home/` linked file by file as ppm stows it (the first layer to place a path keeps it), and the
framework's hooks run where they write (anfs/git's and anfs/ghostty's `post_install`, and their
ppm callbacks after a removal). The plugins are APFS clones of this machine's
`~/.local/share/tmux/plugins` and `~/.local/share/nvim/lazy` (read, never written). Measured:
tmux on a private socket in the temp HOME (`show -g`, `show -gw`, `show -s`, `list-keys`, then
that server killed), nvim headless (lazy's plugins, the normal-mode maps, the leader, eight
options, the colorscheme), `git config -l` outside any repo with no system file, and `ghostty
+show-config`. The temp HOME's path reads `~` in every listing.

| Case | Packages |
| --- | --- |
| before | main: rjayroach/git, anfs/git, anfs/rjayroach-git, anfs/tmux, anfs/nvim, anfs/ruby, rails, obsidian, go, rust, anfs/ghostty |
| after | k0ski: rjayroach/git, tmux, nvim, ghostty over anfs/git, tmux, nvim, ghostty, and the same language packages |
| framework | k0ski: anfs/git, tmux, nvim, ghostty alone |
| removed | k0ski: framework and content installed, then the content's links taken out and the callbacks run |
| stock | no package: empty configs (`tmux.conf`, `init.lua`, ghostty's `config`), no git config |

| Compared | tmux (721 / 496 lines) | nvim (143 / 66) | git | ghostty |
| --- | --- | --- | --- | --- |
| before and after | identical | identical | the same eight values; after adds `include.path=config.d.index` and `include.path=config.d/20-rjayroach.conf` | identical |
| framework and removed | identical | identical | identical | identical |
| stock and framework | framework adds tpm only: `@plugin tmux-plugins/tpm` and its keys `I`, `U`, `M-u` | framework adds lazy.nvim, mason, mason-lspconfig, nvim-lspconfig, nvim-treesitter (the extension points); no map, option or leader | framework adds `include.path=config.d.index` | framework adds `shell-integration-features = ...ssh-env,ssh-terminfo...` |

So the person's effective configuration is unchanged; each framework alone is stock but for its
plugin manager (and git's include, ghostty's ssh integration); removing the content packages gives
exactly the framework back. rws/git (installed here, a copy of rjayroach/git's old file, shadowed
by it) was left out of both runs: see the item's log.

Tests (bats, temp HOME, `timeout`, `</dev/null`), all passing on the branches:
`packages/git/tests/config-d.bats` (8), `packages/tmux/tests/conf-d.bats` (4, tmux on a private
socket), `packages/nvim/tests/config-d.bats` (4, lazy stubbed), `packages/ghostty/tests/config-d.bats`
(3), `packages/zsh/tests/zsh.bats` (with a vi-keys case), and the existing ones touched:
`git/tests/account.bats`, `git/tests/onboard.bats`, `ghostty/tests/ssh-theme.bats`,
`fnox/tests/wraps.bats`, `bash/tests/portable.bats` (on copies of both branches side by side).
`ppm validate` in a temp HOME over copies of both branches: every package ok or warn, none fails;
anfs/tmux, nvim, git, ghostty `common`, rjayroach's five `person`.
