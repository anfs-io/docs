---
type: document
kind: research
created_at: "2026-12-21T11:44:48+08:00"
description: "Of anfs's 72 packages, 15 containers and 10 images, about 20 are the product; ppm installs all of the product into HOME today, so packaging it means making core relocatable and free of ppm and of stack's shells first"
generated: {by: claude-code, at: "2026-12-21T11:42:38+08:00"}
---

# Research: Evaluate: what anfs is before it is packaged: the product, machine management, and content

For [anfs-vlxf0](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.md). Read from the live checkouts,
2026-12-21: core and stack AGENTS.md and READMEs, core/install.sh, every `package.yml`,
`container.yml`, `image.yml` and `stack.yml` in core and stack, `~/.config/anfs/system.yml`,
`core/.layering-allow`, the bins' first lines, core/anfsd's and stack/claude's and stack/chorus's
install.sh, core/containers/ui's compose.yml, and the rjayroach source's package list. The
baselines are [anfs-pkhqf](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.md) (what install
assumes, package by package), [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) (the
tap and goreleaser) and [anfs-5s1n](anfs-5s1n-evaluate-chezmoi-as-the-dotfile-engine.md) (chezmoi,
yadm, home-manager).

## Classes

- **(a) product**: what someone installs to use anfs (sources and the catalog read in place, spaces,
  records, skills, events, the bus, anfsd, the ui, dispatch). **(a2)**: an extension of the product
  that lives in stack today (an adapter behind a core contract, or a tool built on core's API).
- **(b) machine and environment management**: making a machine (packages, dotfile links, Homebrew
  and mise wrapping, containers, VMs, a site). "Own product" says whether it stands on its own.
- **(c) opinionated content**: a person's or an organisation's chosen setup.

## Core (anfs-io/system)

| Definition | Class | Evidence | Needs (b)/(c) today |
|---|---|---|---|
| packages/anfs (anfs, anfs-work, anfs-hooks, iso; lib/anfs) | a | the sources, the catalog, stacks, rpc, events, records, link.sh, onboard | `depends: [ppm]`; linked by ppm into `~/.local/{bin,lib}`; shell integration in `~/.config/sh` bands, read only by stack/bash or stack/zsh's rc; onboard.sh names vsm, bitwarden (layering debts) |
| packages/ppm | b, own product | "Install and link packages": brew/cask/mise/apt keys, `home/` links, claim/protect, layers | brew `yq mise bash`; it is the installer of everything in this table |
| packages/wsm | a | spaces linked into `~/spaces`, a space's repos and skills | ppm's links; link.sh |
| packages/dsm, hrm, dvm | a | docs stores; people; devices and joins to hubs | ppm's links; dsm has a ui plugin (`meta.ui`) pcm mounts |
| packages/rsm, vrm | a (builders') | reports; releases across repos | ppm's links; vrm's pins step writes into core's checkout |
| packages/psm | a | skills linked live into `~/.agents/skills` and each harness's folder | `depends: [node]` (npx skills); links point into source checkouts |
| packages/pcm | a for the ui, b as a general container manager (own product) | compose services, schema, `depends_on`; runs core/ui | podman, varlock; fnox named in runtime.sh/edges.sh (debt) |
| packages/nats | a | the bus, user service on 127.0.0.1:47222 | pinned binary fetched by a ppm hook; service by `anfs_service_load`; fnox/1Password in bus.sh (debt) |
| packages/anfsd (anfs-bus, anfs-agents, anfs-inbox) | a | runtime's daemon, pinned into `~/.local/share/anfsd/<version>/` | ppm hook fetches the pin; service written per user |
| containers/ui | a | the dashboard; `depends: [nats, anfsd]`; plugins from installed packages | built locally from the checkout (compose `build:`, `.:/app:ro`, mounts `sources/core/docs`); needs pcm and podman |
| packages/podman | b (a dependency of pcm) with c | brew podman, podman-compose; Linux rootless setup | `alias docker=podman` in every shell (an opinion; pkhqf rec 6) |
| packages/varlock | b (dependency of pcm) | `.env` against `.env.schema` | brew tap dmno-dev |
| packages/node | c | `node = "latest"` global via mise | psm's npx; a global language choice |
| packages/pmm, qemu, pmm-network | b, own product | VMs from images on qemu/tart; Linux networks (root) | brew tart, qemu |
| images/debian-13, fedora-44 (+ netinst) | b | pmm's base images | pmm |
| stacks/system | a | the product as a stack: anfs, ppm, pcm, psm, wsm, dsm, podman, node, varlock + 3 skills | includes ppm, podman, node |
| stacks/onboard-full, onboard-minimal | c | name stack/git, stack/ssh, stack/vsm | core naming stack content (debt list: vsm, 1password, bitwarden) |
| skills/* (anfs-bug-report, anfs-interactions, anfs-tool, anfs-ui-page, dsm, dvm, hrm, orient, releases) | a | the tools' own skills | psm links into checkouts |
| skills/pcm-containers, pmm-images | b | skills for pcm and pmm | as above |
| install.sh | b | Homebrew, yq, mise, clone, link, the login shell's package, `anfs install system -y` | installs `stack/<shell>` (only its rc puts brew and `~/.local/bin` on PATH); appends GitHub to known_hosts |

## Stack (anfs-io/stack)

| Definition | Class | Evidence |
|---|---|---|
| chorus (package, stack, skill) | a2 | the workflow over dsm (guard, brief, hooks); the chorus stack is the product's scale-up (nats, anfsd, ui running) |
| claude, opencode, pi (adapters part) | a2 | `meta.agent`, `meta.skills` folders, wsm.d/claude adapter, hooks merged into `~/.claude/settings.json` |
| claude, opencode, pi (installing the harness via mise) | c | which harness, installed how |
| firstmate, herdr, herdr-tui, herdr-app, hermes, antigravity, orca, omlx, beads | c | agents and agent tools someone chose (firstmate writes a trust entry in `~/.claude.json`) |
| tailscale (tsm) | b, own product (tool) + c (the tailnet's config, tags) | joins a host to a tailnet from config; dvm's hubs assume one |
| vsm, fnox | b, own product | secrets per directory; core works without them (pkhqf) |
| 1password, bitwarden, op | c | a password manager and its ssh agent (`99-op.conf` IdentityAgent for every host) |
| ssh (ssh-key), git (git-account, gh) | c (with a small b tool each) | keys, identity, GitHub as the host; onboard-* depend on them |
| bash, zsh, oh-my-bash, oh-my-zsh, cli, tmux, nvim, ghostty, hammerspoon, mosh | c | shells, prompt, editor, terminal (anfs-08jy already split oh-my-zsh off plain zsh) |
| ruby, rails, python, go, rust, elixir, phoenix, ethereum, solana, surfpool, txtx, ansible, gam | c | languages and toolchains via mise |
| obsidian (ovm) | b tool + c | vaults linked by wsm |
| network-tools, nfs, remotefs, rpi-imager, ventoy, pikvm, node-exporter | b utilities (each a small tool) + c | a lab's and a person's utilities |
| cloud-infrastructure-manager (cim), pmm-installers, stacks/cim-lab | b, own product | a site's cloud from metal up; Linux |
| containers/postgres, valkey, traefik, telemetry, openbao, authentik, cloudflared | c (an organisation's service catalog), b where pcm edges use them | shared services pcm runs |
| containers/gitlab, glitchtip, n8n, penpot, dockge | c | chosen apps |
| containers/dnsmasq, netboot; images/proxmox, truenas, router, app-host | b (cim's) | a lab site |
| images/rails-dev, solana-dev | c | development VMs |
| skills/project-eval, ux-design, ruby-ui, chorus-hello | a2 / c | builders' skills |

The person's own source (rjayroach: agents, anfs, claude, ethereum, fnox, git, host, pjm, ssh,
tailscale, tmuxinator, vsm, and spaces) is (c) by definition: layers over stack's packages of the
same name.

## Where the product leans on (b) and (c) today

1. **Every tool's library is a HOME path.** 17 core bins and 15 stack bins test or source
   `$HOME/.local/lib/anfs/paths.sh`; only ppm's links put it there. A tool installed into a prefix
   cannot start. (paths.sh itself already derives `ANFS_LIB_DIR` from `BASH_SOURCE`.)
2. **Extension points are ppm's links**: `~/.local/lib/<tool>.d/<package>/` (anfs.d, wsm.d/claude,
   ppm.d), and the ui's plugins are found from installed packages' `meta.ui.plugin`.
3. **PATH and the shell come from stack**: install.sh installs `stack/bash` or `stack/zsh` because
   only their rc runs `brew shellenv` and reads core's `~/.config/sh` bands (completions, in-shell
   events, `_anfs_cd`).
4. **Core names content**: onboard-* stacks (stack/git, ssh, vsm), onboard.sh (vsm, bitwarden),
   nats's bus.sh and pcm (fnox, 1Password): 293 lines of `.layering-allow`, all anfs-6g8un.
5. **Runtimes are fetched by ppm hooks** (nats, anfsd pins into `~/.local/share`), and services
   written per user by `anfs_service_load` pointing at those paths.
6. **The ui needs the checkout**: it is built from `sources/core/containers/ui` and mounts
   `sources/core/docs`; no published image.
7. **Updating the product is a git pull**: `anfs src update` fast-forwards checkouts, and every
   command auto-updates stale sources (`GITSRC_UPDATE_TTL`, a day); tools and skills are links into
   the checkouts, so a merge is live at once (the brief-common rule "do not break it").
8. **The defaults pull all of stack**: `system.yml` lists `stack` and `core`; a fresh host clones
   72 packages' worth of content to use 20.
9. **Skills and hooks point into checkouts**: psm links `~/.agents/skills/<name>` (and
   `~/.claude/skills`, a link to it here) to source directories; chorus's and claude's hooks merged
   into `~/.claude/settings.json` run `~/.local/lib/chorus/...`, itself a link into stack.
10. **System software assumed**: Homebrew always (install.sh installs it), mise for node and the
    harnesses, podman for the ui, gum for prompts.

## A package-managed install of (a)

| Where | What |
|---|---|
| Formula `anfs` (prefix) | `libexec/lib/{anfs,wsm,dsm,hrm,dvm,rsm,vrm,psm,pcm}`, bin wrappers for each tool, `share/anfs/` = core's definitions read as a built-in source (skills, stacks, images, isos, docs, the ui's source), `depends_on` bash, yq, git, gum, sqlite (Linux), nats-server (homebrew-core) |
| Formula `anfsd` | built from runtime's tag (Go, a build dependency), per bj4pp's source-formula reasoning; replaces the pin for brewed hosts |
| Container image | `ghcr.io/anfs-io/ui:<version>`, a vrm part; developers keep the local build |
| Per user (`anfs setup`, idempotent, rerun after an upgrade) | XDG state and data, `user.yml`, the rpc listener, nats and anfsd user services pointing at `$(brew --prefix)/opt/<f>/` (stable across upgrades), NATS users, skills linked from `opt/anfs/share`, the shell line (`eval "$(anfs shell init zsh)"`, as mise and brew do), harness adapters (stack's, through their own setup) |
| Not in the formula | ppm, pmm, qemu, cim, stack's content; podman/varlock only if pcm stays in it (recommendation 3) |

Homebrew rules that shape this (docs.brew.sh/Formula-Cookbook, read 2026-12-21): writes outside
the prefix are blocked by the sandbox; `post_install` is replaced by `post_install_steps` under the
same sandbox; `libexec` is the formula's private tree; state belongs in `var` or, per user, in the
user's XDG dirs; `caveats` is for telling the person what to run. So all of the per-user row is
`anfs setup`, never the formula.

Developers keep checkouts: a linked source (`anfs src add <dir> core`, today's `--sources`) shadows
the built-in core, and the tools run from the checkout. One host runs one or the other, and `anfs
doctor` (pkhqf's `anfs check`) says which.

## Earlier comparisons that bear on the boundary (no new research)

- **chezmoi, yadm, home-manager** (anfs-5s1n): chezmoi and yadm are one binary from a package
  manager plus one repo of the person's (one source of truth by design); home-manager composes
  sources but costs Nix and a read-only store. The lesson for the boundary: the tool comes from the
  package manager and the person's setup from git; neither ships a person's shell.
- **Homebrew bundle** (anfs-pkhqf): a Brewfile declares packages and services, not dotfiles; `brew
  bundle check` is the "machine matches its declaration" half. ppm's `brew:` keys are this, with
  links added.
- **devbox** (anfs-pkhqf): installs Nix itself; nothing to lift.
- **oh-my-zsh** (anfs-08jy): already an optional layer on plain stack/zsh: the same split at a
  small scale.
- **mise**: anfs uses it (pkhqf, its doctor); it is distributed as a binary and keeps the person's
  config separate: the shape proposed for anfs.
- **Omakub**: not in anfs-5s1n or any earlier item. Read before the change of brief: its README
  calls it "an opinionated take", a script and repo of configs, not a package; it is marked
  "Retired" and the repo archived 2026-08-30 (github.com/basecamp/omakub, read 2026-12-21). An
  opinionated setup ships as a script over a repo, the place stack's content goes.

## Sources

- ~/.local/share/anfs/sources/{core,stack,rjayroach}, read 2026-12-21 (files above).
- ~/.config/anfs/system.yml; core/.layering-allow.
- https://docs.brew.sh/Formula-Cookbook; https://docs.brew.sh/Brew-Bundle-and-Brewfile;
  https://github.com/basecamp/omakub; all read 2026-12-21.
- anfs-5s1n, anfs-pkhqf, anfs-bj4pp, anfs-08jy, anfs-lje1i (this store).
