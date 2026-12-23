---
type: item
id: anfs-k0ski
title: "Framework and content: generic packages set up drop-in folders, opinions move to an example source"
kind: plan
state: ready
unit: shell-frameworks
after: [anfs-k61py]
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
