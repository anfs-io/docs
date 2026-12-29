---
type: item
id: anfs-k0ski
title: "Framework and content: generic packages set up drop-in folders, opinions move to an example source"
kind: plan
state: ready
unit_id: shell-frameworks
blocked_by_ids: [anfs-k61py]
needs: person
tags: [opening-night]
name: buffet
created_at: "2026-12-23T22:29:42+08:00"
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

### 2026-12-24

- Bug found and fixed (kernel@16ada1d5): ppm install --reinstall -c ran the remove half's hooks (pre_remove, remove_<os>, post_remove); the switch-over's reinstall deleted the person's oh-my-zsh and oh-my-bash clones through their post_remove. -c now runs no hook in either half, and -n -c plans no hook line; packages/ppm/tests/config-only.bats covers it.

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

### 2026-12-25

- Built (claude-code) on branch `k0ski`, rebased on today's mains; nothing pushed, installed or
  merged. Extensions (worktree `~/.local/share/anfs/work/k0ski-extensions`), the framework side
  9b8ef30..67ff4c8: the first build (tmux, nvim, git, ghostty, zsh), then cli (its tools, batcat's
  name, fzf's bindings), oh-my-zsh and oh-my-bash (their templates' theme, plugins and aliases unless
  the 00-env band sets them), hammerspoon (init.lua runs init.d/*.lua), ruby (no dotfiles),
  herdr-tui (no config); the ssh colours out of ghostty; zsh, bash, cli, oh-my-zsh, oh-my-bash,
  hammerspoon common; anfs/zsh's early hook is `~/.config/zsh/.early.zsh` (the pre-commit hook's
  bands refuse a snippet at zsh/'s top); fnox's, vsm's and pde.md's examples name a placeholder vault
  (`my-dev`), not the person's. The framework packages name no content package.
- The reference side, 94243bf on the same branch, not merged (the person names it): eleven packages
  `anfs/reference-<program>` (tmux, nvim, git, ghostty, zsh, cli, oh-my-zsh, oh-my-bash,
  hammerspoon, ruby, herdr-tui), layer person, each depending on its framework and writing only
  into its drop-in folders (or owning the one file a program reads: .inputrc, .gemrc, pryrc,
  RuboCop's, herdr's config.toml); drop-in files `20-reference`, yours `30-<you>`. reference-git
  replaces anfs/rjayroach-git. The stack `reference-config` (the nine the person runs; not
  `reference`: kernel's layering ratchet takes a stack's name as a term, 80 new hits on the word).
  `docs/reference.md`: the packages, your own over them, the private source for what is yours, and a
  placeholder secrets.toml written from scratch.
- The override, rjayroach's source (worktree `~/.local/share/anfs/work/k0ski-rjayroach`), ab0b18e
  on its main 2642be1, not merged: rjayroach/git goes (its settings are reference-git's, value for
  value); the README says the source is the private override. The first build's content packages are
  kept on `k0ski-content-v1`. Left in it: ssh, tsm, fnox (not opened), vsm, pjm, host, core (anfs.env,
  not opened), agents-conf and claude, ethereum.
- Tests, each in a temp HOME under the scratchpad (bats by path, timeout, `</dev/null`): every
  touched package's suite and a new one for each reference package, cli and hammerspoon: all pass.
  oh-my-zsh's and oh-my-bash's alias test (failing on main: gmv and gpl left anfs/git in anfs-k61py)
  links reference-git and passes. Kernel's `ppm validate` suite over the branch: no new fail (two
  fail on main alike, from the temp HOME's paths). ownership.sh and calls.sh: 0 hits; layering.sh
  on kernel with this branch as the stack: 0 hits; on extensions itself it fails on main and the
  branch alike (packages naming themselves). `anfs tool validate`: no new fail; the new packages ok.
- The proof (temp HOMEs, the plugins APFS clones of this Mac's, read only): main as installed
  against framework + reference + override: tmux (721 lines), nvim (143) and ghostty identical, git
  the same eight values plus the two include lines. Against this Mac itself: nvim's 32 plugins the
  lockfile's exactly (inside tmux: vim-tmux-navigator's `cond`); git the XDG file's eight values
  (`~/.gitconfig`, a hand file with the same name and email, and Homebrew's system file are not
  packages'); `tmux show -g`, `-gw`, `-s`, `list-keys` differ in two lines, both the running
  server's environment, not its config (`editor nvim`, from EDITOR, and continuum's save in
  `status-right`, added only when it is the one server). Framework alone is stock but tpm, lazy and
  the extension points, git's include and Ghostty's ssh integration; the reference removed gives
  the framework back exactly.
- The proof's own tmux: a config's blocking `run` (tpm) deadlocks tmux 3.8 at a server's start
  when continuum calls back; the proof starts the server with no config and sources it.

**Needs the person:**

1. The framework side is not merged, though asked: the person's live links point into the
   extensions clone's main, so merging is the switch-over. At 67ff4c8, 25 of them dangle (nvim's
   options and plugin specs, tmux's catppuccin file and aliases, p10k.zsh and the instant prompt,
   .inputrc, rjayroach-git's, ghostty-ssh.sh, the ruby dotfiles) and 14 change (tmux.conf,
   init.lua, .zshrc, ghostty's config...): tmux, nvim, the prompt and the keys go stock at once.
   When ready: `git -C ~/.local/share/anfs/sources/anfs/extensions merge --ff-only 67ff4c8` (or
   the whole branch once the reference is named), then `ppm remove anfs/rjayroach-git rjayroach/git
   rws/git`, `ppm install -r tmux nvim git ghostty zsh cli oh-my-zsh oh-my-bash ruby`, `stm install
   reference-config`, `ppm install anfs/reference-ghostty`.
2. The reference's name and home. Recommended: as built, packages in extensions, `anfs/reference-<program>`
   and the stack `reference-config`. An address never names a source, so a separate public
   source of anfs (anfs-io/reference) gives the same addresses, is cloned on every machine and
   needs a repository made; extensions has the person-layer precedent (anfs/rjayroach-git) and
   `ppm validate` keeps common from depending on them. Another organisation would let the packages
   share the frameworks' names, but needs an account of its own. Other names: `example-`,
   `starter-`.
3. agents-conf and claude (the person's instructions, public-safe), ethereum (a 00-env band file)
   and host's Brewfiles stay in rjayroach's source: no framework has a drop-in for them. Move any to
   the reference?
4. `ForwardAgent yes` for every host and `authorized_keys` stay private (what they trust is the
   person's machines); `Host box` (an internal address) is a hand line in `~/.ssh/config`, in no
   package: move it to rjayroach/ssh's `config.d/`?
5. Still open from before: the index file for git and Ghostty; anfs/git's `publish` step keeping
   the whole `~/.config/git/config`; kernel's AGENTS.md naming "anfs/nvim's `viall`"
   (anfs/reference-nvim's now); the consumers' page (Spec 6: docs/reference.md is extensions');
   authentik's README and cim's tests in extensions carry internal addresses.

**Decided:** (the person, 2026-12-25) yes to all: the reference is `anfs/reference-<program>` packages in extensions and the stack `reference-config`; the switch-over now, in one step run by Claude (merge the framework side, the reference and the override together, install the reference stack and the override in the same go, then the before and after diff on this Mac); agents-conf, claude and ethereum stay in the person's private source for now; `Host box` moves into rjayroach/ssh, private.

The switch-over, on this Mac (Claude, the person's go above). Both branches were rebased on that
day's main (extensions 866e8ef: a conflict in docs/pde.md's vsm lines, kept main's new lines with
`my-dev`; rjayroach 7e0924c, agents-conf's new sections as they are), the suites run again (239
tests of the touched packages and every reference-*, all ok), and `Host box` moved into
rjayroach/ssh 0.1.2 as `config.d/30-hosts.conf` (rjayroach b1f5441). Rehearsed first in a temp HOME
on local clones (install main's set, fast-forward, the steps below, then the rollback), then run:
- `git merge --ff-only k0ski`: extensions 866e8ef..d67e344 (d4193a8 a2ad372 a6d3f83 4ab2db6 the
  framework, d67e344 the reference), rjayroach 7e0924c..b1f5441 (39d66c9 the override, b1f5441 Host
  box); both exit 0. Not pushed.
- `ppm remove -y rjayroach/git anfs/rjayroach-git` (gone); `ppm install -c -y --reinstall` tmux nvim
  zsh bash cli oh-my-zsh oh-my-bash ruby rjayroach/ssh; `ppm install -c -y` the nine
  anfs/reference-* (the stack's eight and reference-ghostty); `ppm install -y --reinstall -s` git
  ghostty ssh (their hooks: the include, the indexes, the callbacks); `stm install -y
  anfs/reference-config` (recorded, all present); the `Host box` lines out of `~/.ssh/config`;
  `tmux source-file` on the running server (no restart).
- Found and fixed at once: `-c` with `--reinstall` still runs the remove half's post_remove, so
  anfs/oh-my-zsh's and oh-my-bash's took their checkouts (`~/.local/share/omz`, `omb`) and new zsh
  shells came up with no oh-my-zsh for about two minutes; `ppm install -y --reinstall -s
  anfs/oh-my-zsh anfs/oh-my-bash` cloned them again at their pins. A ppm bug (to file): -c should
  skip every hook of a reinstall. The source-file also expanded catppuccin's cpu and battery modules
  into status-right (`-agF` on a second load; the plugins are not installed): set back to the
  server's value.
- Before and after (read only; no secret printed): tmux `show -g`, `-gw`, `-s` and the keys (721
  lines), nvim's 32 plugins and lazy-lock.json byte for byte, zsh's prompt, theme, plugins and
  aliases, `ssh -G` for box, github.com and another host: identical. git: the same 8 values, now
  from `config.d/20-reference.conf`, plus `include.path=config.d.index` and that file's include.
  Ghostty: the same 12 values plus its 2 `config-file` lines. `ppm validate installed` exit 0, no
  finding. Seven links dangled before and still do, none of them ppm's records:
  `~/.local/bin/anfs-{container,machine,package,skills,space,vault}-manager` (kernel's renamed
  tools) and `md-remove-space` (anfs/obsidian's).
- Rollback (not needed): `stm remove -y anfs/reference-config`, `ppm remove -y` the nine
  references, `git -C <clone> reset --keep 866e8ef` and `7e0924c`, `ppm install -c -y --reinstall`
  main's set with anfs/rjayroach-git and rjayroach/git, `ppm install -y --reinstall -s anfs/git
  anfs/ghostty anfs/ssh`, then `~/.ssh/config` from its copy (rehearsed in the temp HOME; with the
  oh-my-zsh step above now known, without `-c` for those two).
