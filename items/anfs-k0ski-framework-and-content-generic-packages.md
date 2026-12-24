---
type: item
id: anfs-k0ski
title: "Framework and content: generic packages set up drop-in folders, opinions move to an example source"
kind: plan
state: ready
unit: shell-frameworks
after: [anfs-k61py]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T22:29:28+08:00"}
---

# Framework and content: generic packages set up drop-in folders, opinions move to an example source

After the 0.51.0 release.

**Decided:** (the person, 2026-12-23: "that's exactly the shape that I was looking for") the
generic packages split what sets up a program (the framework) from what personalises it (the
content). The framework packages install the program and its plugin manager and set a convention
for where configuration goes; the person's content moves to a public example source they
maintain, use themselves, and others can adopt or fork; what is private by nature goes to a
private source (anfs-e1qgw's pattern).

## Why

The generic packages carry the person's opinions: `anfs/tmux`'s `tmux.conf` sets `prefix C-a` and
sources catppuccin; `anfs/nvim` ships their plugin choices (oil, neo-tree, telescope, catppuccin,
lualine). A person who installs the generic package gets someone else's setup, and a person who
layers their own over it collides: `rjayroach/anfs` overlays a file `anfs/anfs` owns (the
layered-package conflict found during anfs-k61py).

## The shape

1. A framework package (`anfs/tmux`, `anfs/nvim`, `anfs/zsh`, `anfs/git`, `anfs/ssh`, and each
   other package with the same pattern) installs the program and its plugin manager and makes a
   drop-in folder its main file loads, with stock behaviour and no opinions. Already this way:
   mise (`conf.d`), the shell's numbered folders (`00-env`, `10-lib`, `20-tools`, `30-ui`),
   lazy.nvim's `lua/plugins/`. To add: tmux's `tmux.conf` sourcing `~/.config/tmux/conf.d/*.conf`;
   nvim's `lua/config/`; git's `include.path` to `~/.config/git/config.d/`; ssh's `Include
   ~/.ssh/config.d/*` (ssh's own path: a declared exception, anfs-46eb9).
2. The content is packages of a public example source (the person's, e.g. `rjayroach`'s), each
   depending on its framework package and writing only into its drop-in folder
   (`rjayroach/tmux` writes `conf.d/20-rjayroach.conf`): the prefix, the theme, the plugins, the
   aliases, the keybindings.
3. One file, one owner: the framework owns the main file, the content package its own files, so no
   package overlays another's (the layered conflicts end).
4. The rules hold: removing a content package returns the program to stock (kernel AGENTS.md
   "Every change to the machine is shown and reversible"); the framework packages are the `common`
   layer, the content the `person` layer (`ppm validate` knows both).
5. Adoption: `anfs organization add rjayroach`, then `ppm install rjayroach/tmux`; to make it
   theirs, a person forks it and it becomes their organisation.
6. Public and private: rjayroach's fnox (its secrets file), host, ssh hosts, tsm and pjm are
   private by nature: a private source of the organisation; tmux, nvim, zsh, the git aliases and
   the theme public.

## Spec

1. An inventory of the generic packages (extensions, kernel): for each, framework or opinion, line
   by line; the drop-in folder it gets.
2. Each framework package changed: its main file loads the folder; its opinions removed.
3. The person's opinions moved into the example source's packages, one per program; the person's
   machine ends up exactly as before (a before and after diff of the effective config: `tmux
   show -g`, nvim's `:Lazy` list, `git config -l`).
4. The public and private split of the person's packages, the private ones into a private source.
5. Tests: each framework package alone gives stock behaviour (bats, temp HOME); a content package
   on top changes it; removing the content package restores stock.
6. The consumers' docs: a page on the pattern (a framework package, your content, the example
   source to start from).

## Log

### 2026-12-23

- state: draft → ready (claude-code)

### 2026-12-24

- Built (claude-code), on branch `k0ski`: extensions `56aa9be` (worktree `~/work/k0ski-extensions`),
  rjayroach's source `5289365` (`~/work/k0ski-rjayroach`). Nothing merged, pushed or installed.
- The inventory (Spec 1) and the proof (Spec 3):
  [the findings](anfs-k0ski-framework-and-content-generic-packages.findings.md).
- Framework (Spec 2), layer `common`: anfs/tmux (`tmux.conf` declares tpm, reads
  `conf.d/*.conf`, runs tpm), anfs/nvim (`init.lua` requires `lua/config/*.lua` before lazy's
  plugins; `lsp.lua` and `treesitter.lua` stay, keyless), anfs/git (one include first in your
  own `~/.config/git/config`, of `config.d.index`, which it writes after every ppm run; recorded
  and taken back on remove, as anfs/ssh's Include), anfs/ghostty (the same index through
  `config-file`). anfs/zsh loses `bindkey -v`, `ag`, `zconf`, `lcd`. anfs/ssh and anfs/mise were
  frameworks already.
- Content (Spec 3), layer `person`, each `depends:` on its framework by full name and writes only
  into its folders: rjayroach/tmux, rjayroach/nvim (with avante's fnox key and the walkthrough
  README), rjayroach/git (its old `~/.config/git/config` is now `config.d/20-rjayroach.conf`, and
  anfs/rjayroach-git is folded in: `replaces: [anfs/rjayroach-git]`, the extensions package
  removed), rjayroach/ghostty, rjayroach/zsh.
- The proof: before and after identical for tmux (721 lines), nvim (143) and ghostty; git the
  same eight values plus its two include lines; each framework alone is stock but for its plugin
  manager; removing the content gives the framework back exactly. Tests and `ppm validate`
  pass (the findings list them).
- Fixed on the way: `bash/tests/portable.bats`'s gacp case linked anfs/git, which has had no gacp
  since anfs-k61py (it failed on main); it links rjayroach/git's now.
- Claude's choice, not confirmed by the person: (1) git and Ghostty include no folder, so their
  framework writes an index of `config.d/` (`config.d.index`) after every ppm run, from a ppm
  callback (anfs/fnox's pattern); git's main file stays the person's, because `git config
  --global` writes it. (2) anfs/nvim keeps `lsp.lua` and `treesitter.lua` (Mason, lspconfig,
  nvim-treesitter): the language packages' extension point; their keys moved out. (3) ripgrep
  and the global `ignore` stay in the frameworks. (4) Ghostty's ssh integration, the per-host
  colours and `sshg-profiles.conf` stay in anfs/ghostty. (5) `EDITOR=nvim` is content. (6) Content
  packages share the framework's name (rjayroach/tmux beside anfs/tmux): a bare `ppm install tmux`
  installs both layers where rjayroach resolves `auto`, as on this machine.
- Not done: Spec 4 (a private source) and Spec 6 (the consumers' page); bash, cli, oh-my-zsh,
  oh-my-bash, hammerspoon, ruby's dotfiles and herdr-tui are listed in the findings, not split.

**Needs the person:**

1. Before installing on this machine: rws/git (installed, a copy of rjayroach/git's old file)
   ships `~/.config/git/config`. Once rjayroach/git no longer does, rws/git's link takes the
   path, and anfs/git's include would be written through it into the rws clone. Remove rws/git
   (`ppm remove rws/git`), or give it `config.d/20-rws.conf`, first; then `ppm install git tmux
   nvim ghostty zsh` brings both layers of each.
2. rjayroach's packages that are private by nature, to move to a private source of the
   organisation (left where they are): fnox (its `secrets.toml`, not opened), host (the
   Brewfiles, `reminders-to-md`), ssh (`authorized_keys`, `ForwardAgent`), tsm (tailscale's
   config and its fnox file), pjm (its questions, `never-send`, config); likely vsm too (its
   accounts and vaults). Public: tmux, nvim, git, ghostty, zsh, agents, claude.
3. anfs/zsh, anfs/bash and anfs/cli are marked `person` (anfs-k61py: "the shells"); with their
   opinions out they are frameworks. Mark them `common` (cli's aliases and `.inputrc`'s vi mode
   then move to rjayroach), or keep them `person`?
4. The six choices above.
5. Follow-ups outside this branch: anfs/git's setup step `publish` still keeps a loose
   `~/.config/git/config` as the person's `<org>/git` package (it could keep
   `config.d/20-<org>.conf` instead); kernel's AGENTS.md names "anfs/nvim's `viall`" (rjayroach/nvim's
   now).

**Decided:** (the person, 2026-12-24) on the choices: lsp and treesitter stay in the nvim
framework without their keys; ripgrep's and git's ignore files stay in the frameworks; the ssh
colours are the person's (they move from anfs/ghostty to rjayroach/ghostty); `EDITOR=nvim` is the
person's (content, as built); content packages share the framework's name (priority layers them:
`ppm install tmux` installs anfs/tmux and rjayroach/tmux). zsh, bash and cli are marked `common`
(a layer mark: they stay in anfs-io/stack). Still open: the index file approach for git and
ghostty.

**Decided:** (the person, 2026-12-25) the split stands, but the content does not go to a personal repository the person maintains: it is published in anfs itself as a reference, the person's own working config that also shows others what can be customised and how, to start from and change. Only what is specific to the person's infrastructure stays out of it (host names, internal addresses and hosts in ssh, the tailnet, anything internal), in a small private repository of the person's that overrides the reference. Personal but harmless values are fine in public (git's user email). Secret stores: the reference names no vault paths or item references of the person's; it gets a placeholder example, and the real one stays in the private override (rjayroach's fnox secrets file is never read by an agent). Ready for an agent.
