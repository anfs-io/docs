---
type: document
kind: research
created_at: "2026-12-23T11:30:28+08:00"
description: "The split is right in direction, wrong in order: make the layering true inside today's repos first (kinds register, stm's tools, the service PATH, mise on demand, the shell minimum), then the fleet tool, then repos and formulas"
generated: {by: claude-code, at: "2026-12-23T11:29:19+08:00"}
---

# Research: Three formulas: core (libraries, ppm, stm), anfs and fleet, each with an extensions repo

For [anfs-k61py](anfs-k61py-three-formulas-core-libraries-ppm-stm.md), with
[anfs-gu7u9](anfs-gu7u9-fleets-a-fleet-repo-per-owner-the.md). Read on 2026-12-23; nothing changed,
installed or run. Paths are from `~/spaces/anfs` (kernel, extensions and anfs are links to the
sources' clones); rjayroach's source is `~/.local/share/anfs/sources/rjayroach/anfs` (its secrets
and env files not opened). **[unverified]** marks what was not checked.

## What was read

anfs-k61py and anfs-gu7u9 whole; GLOSSARY.md (core, stack, contract, adapter, Fleets);
records/ux1njp9s30-old-names.md; the consumers' glossary (kernel/docs/concepts/glossary.md); kernel AGENTS.md
(layering, the kinds register, stacks); homebrew-tap/Formula/anfs.rb; kernel/install.sh;
kernel/distro (bin/anfs, bin/ppm, bin/stm, lib/anfs/{kinds,stacks,paths,service,shell,skill,setup}.sh,
lib/ppm/{installer,upgrade,anfs}.sh); every kernel/packages/*/package.yml and its sh snippets;
kernel/stacks/*; every extensions/packages/*/package.yml, its mise tomls and sh snippets; anfs/packages/dev;
rjayroach's packages; kernel/containers/ui/app.rb; runtime/go (grep only); this Mac's
~/.config/anfs, ~/.config/sh, ~/.local/state/ppm/installed and ~/Library/LaunchAgents/io.anfs.*.plist.

## Verdict

**The direction is right; the plan as written does it in the wrong order and in the wrong unit.**
Right: a random user should get anfs without nvim, tmux, mise and the person's password manager;
a fleet (RWS) should be installable without agents; the machine's own level (tailnet, secrets
backend, which organisations) deserves its own repo. Wrong:

- **"Formula" is not where the split lives.** Today's formula already *is* the proposed core:
  `bin/anfs`, `bin/ppm` and the whole library (anfs.rb:31-32). Every other tool is a ppm package
  installed from a source clone, never from a formula. So "the anfs formula" can only be core plus
  a wrapper plus `anfs setup` running a stack; "the fleet formula" likewise. The real work is
  moving packages between repos and making core stop naming the tools above it, and none of that
  needs a new formula until the end.
- **Core is not layer-clean today, in four places a three-layer rule would bite** (section 1).
  Splitting repos first would turn each into a cross-repo break; fixing them in place first makes
  the repo split a mechanical move.
- **The fleet tool does not exist yet.** Splitting the formulas around a tool with no commands is
  premature; the order below builds it as a package first.
- **Two decisions contradict each other**: anfs-gu7u9 ("his own packages ... rjayroach/.anfs go
  onto any machine") and anfs-k61py ("rjayroach ... needs no `.anfs` of his own: his agents' parts
  go"). Where the person's AGENTS.md, CLAUDE.md, git identity and tsm/vsm layers live after the
  move is not decided (section 7).
- **dvm is missing from both items.** dvm already models a machine's identity per organisation:
  its tailnet node, ssh host key, bus key and bus joins (kernel/packages/dvm/README.md:22-60) —
  most of what a fleet node entry proposes, and federation, which anfs-gu7u9 puts at the fleet
  level. Without deciding dvm's fate the fleet repo becomes a second record of the same facts.

## 1. Is the split right? Where it breaks

**Dependencies that point the wrong way (core naming the layer above):**

| Where | What | Why it matters for core = libs + ppm + stm |
| --- | --- | --- |
| distro/lib/anfs/kinds:30-37 | the kinds register lists containers/pcm, machines+images/pmm, skills/psm, spaces/wsm, isos/iso | core's own file names five anfs tools; fleet's `fleet -h` would list them |
| distro/lib/anfs/stacks.sh:35-47, 85-86 | `STACK_KINDS="packages skills containers machines"`, `stack_tool` a case over ppm/psm/pcm/pmm | stm is not "agnostic" (the plan's premise): it hard-codes four tools |
| stacks.sh:669-676, 732-748 | `pcm machine supported`; status verbs `pcm up/stop`, `pmm up/stop` | stm calls anfs tools by name |
| distro/lib/anfs/paths.sh:156 | `ANFS_TOOLS="ppm pcm pmm psm wsm stm"` (install and implode order) | `anfs source install` and implode iterate anfs's tools from core |
| distro/lib/ppm/upgrade.sh:537-544 | ppm upgrade runs `psm __adopt` | guarded (only when psm is installed), so a naming debt, not a dependency |
| kernel/stacks/onboard-full/stack.yml | `packages: [anfs/git, anfs/ssh, anfs/vsm]` (.layering-allow:193-195) | core's default setup profile installs a password manager, a fleet concern |
| homebrew-tap/Formula/anfs.rb:31 vs distro/lib/anfs/setup.sh:181 | the formula installs `anfs` and `ppm` only; setup runs `$ANFS_DISTRO_BIN/stm install system` | **a bug now**: stm moved into distro/ today (f8084b7); the next brew install's `anfs setup` fails. Fix before any release |

The mechanism to fix the first three already exists: a package declares its kinds in
`meta.kinds` (kernel AGENTS.md, "The kinds register"). What is missing is (a) a kind's stack verbs
in its declaration (install, remove, and the status verbs: `up`/`stop`), so stm dispatches through
the register, and (b) a register per wrapper, so a kind known before its tool is installed (`anfs
catalog list` needs "no tool installed") still has a home: core's file keeps `packages` and
`stacks`, anfs's wrapper ships the rest, fleet's ships `nodes` (or whatever the fleet's kind is).

**Tools both layers need** (the plan's rule "moves into core when needed" applies now, not later):

- **iso.** cim (fleet extensions) → ventoy → iso (extensions/packages/cloud-infrastructure-manager/package.yml:12,
  extensions/packages/ventoy/package.yml: `depends: [iso]`, ventoy's bin sources `lib/anfs/iso.sh`).
  pmm (anfs) needs it too. iso is core's.
- **git and ssh.** anfs needs a git identity and a key to push (agents commit; onboard-full asks
  "your keys and GitHub"); fleet needs ssh for Ansible and cim (cim depends on ssh). git depends on
  ssh (extensions/packages/git). Neither belongs to one layer above core.
- **The machine's identity and tailnet facts.** dvm (anfs) reads a tailnet adapter at
  `~/.local/lib/dvm.d/*/tailnet` (dvm:379-390) that tsm provides (kernel/packages/tsm/package.yml:17-19).
  With tsm in fleet extensions, a fleet extension provides an anfs contract: siblings coupled. The
  ui's "Open on your phone" reads `tsm serve list` (containers/ui/app.rb:74-76). The node's
  identity is what the fleet node entry holds; it belongs in a contract core defines.
- **service.sh, pins.sh, onboard.sh.** Used by fleet-side packages (bitwarden, node-exporter: services;
  git, ssh, vsm, bitwarden: onboarding steps) and anfs-side (anfsd, nats). Library: core. Fine as planned.

**Things in anfs that need fleet extensions today:** cim's labs run on pmm (anfs-j0v8; cim
README.md:194-208, `pmm exec`), while anfs-k61py says fleets have no VMs: a lab is anfs-side work
that uses cim, so cim's lab commands need anfs/pmm as an optional dependency, not a fleet one. And
the agents stack (kernel/stacks/agents) does not name herdr, which is now agm's only session host
(decided) and lives in extensions (extensions/packages/herdr/package.yml:15): an anfs install that
can run agents must bring herdr, so herdr moves into anfs proper (its stack), not anfs extensions.

**A name in core that names a layer above, by design:** the master command is called `anfs`, the
org is `anfs`, the default source is `anfs/anfs`, a package is `anfs/anfs` (kernel/packages/anfs)
and the proposed fleet-extensions package is `anfs` too. **The last one collides**: packages of
one name across organisations are layers of each other (rjayroach's tsm, package.yml: "Same
package name, higher priority repo"), so a fleet-extensions `anfs` package in org anfs is the same
address as kernel's anfs/anfs. It needs another name (section 8).

## 2. Every package placed

Core = library, ppm, stm, plus what both layers need. "Moves" = differs from anfs-k61py.

| Package (today's repo) | Plan | Recommended | Why |
| --- | --- | --- | --- |
| distro/lib (all of it) | core | core | keep the whole library in core for now: inert files; splitting it needs a library search path across two prefixes (Homebrew merges lib/anfs from two kegs, a checkout does not) |
| anfs, ppm, stm (kernel) | core | core | as planned; `anfs` package's onboard steps split: core's (sources, repo) and each wrapper's |
| iso (kernel) | anfs | **core** | pmm and ventoy/cim both need it |
| tsm (kernel) | fleet ext | fleet ext | after the tailnet facts become a core contract (dvm's adapter, the ui's serve list) |
| dvm (kernel) | (not placed) | **split** | identity → the fleet node entry (core contract); joins (spaces shared with a hub) stay anfs |
| hrm (kernel) | anfs | anfs | a fleet node's operator may be an hrm handle; references only, no dependency |
| psm, wsm, dsm, cxm, rsm, vrm, agm (kernel) | anfs | anfs | as planned |
| anfsd, nats (kernel) | anfs | anfs | as planned; nats federation is configured from the fleet entry (read, not owned) |
| pcm, podman, varlock, pmm, pmm-network, qemu (kernel) | anfs | anfs | as planned |
| node (kernel) | anfs | anfs, **rewritten** | only psm/wsm's outside skills need npx (skill.sh:94-98, wsm:2001); brew `node`, not mise; drop `npm:bats` (a builder's, anfs/dev) and the `clp` clasp alias (node.sh:4, the person's) |
| dev (anfs/anfs) | anfs | anfs | builder's; it depends on go (mise): fine, a builder has mise |
| herdr (ext) | anfs | **anfs proper** (kernel side) | agm's only session host (decided); the agents stack must name it, which core may not if it is an extension |
| herdr-app, herdr-tui, firstmate, claude, pi, opencode, antigravity, hermes, omlx, orca, beads, chorus (ext) | anfs ext | anfs ext | harnesses and agent things; chorus depends on anfs/dsm |
| tmux (ext) | fleet ext | fleet ext | drop its `.local/lib/agm.d/tmux` link (tmux/package.yml:7,12) with agm's tmux adapter (decided) |
| nvim, zsh, oh-my-zsh, bash, oh-my-bash, cli, ghostty, hammerspoon, mosh, obsidian, network-tools, nfs, remotefs, rpi-imager, node-exporter (ext) | fleet ext | fleet ext | the person's or the machine's |
| ruby, python, rust, go, elixir, phoenix, rails, ethereum, solana, surfpool, txtx (ext) | fleet ext (implied) | fleet ext | languages are a developer's (with mise); anfs needs none of them (section 3) |
| fnox, 1password, bitwarden, vsm (ext) | fleet ext | fleet ext | but onboard-full (core) installs vsm: move that profile out of core |
| ansible, cim, pikvm, ventoy, pim, pmm-installers, gam (ext) | fleet ext | fleet ext | pmm-installers depends on pmm: it is anfs ext, not fleet; pim: undecided (RWS's blueprints, or anfs's?) |
| git, ssh (ext) | fleet ext (ssh implied) | **core** packages | both layers need them (section 1) |
| op (ext) | — | **drop** | an empty `home/` with no package.yml (renamed anfs/1password; ppm upgrade's tidy knows it) |
| an `anfs` package (new, fleet ext) | fleet ext | fleet ext, **another name** | collides with anfs/anfs; it is "install the anfs layer on this node": a stack (anfs/system, anfs/agents) named in the node entry may be enough, no package at all |
| rjayroach: agents, claude, anfs, git, ssh, tsm, vsm, fnox, host, pjm, ethereum | → .fleet | → rjayroach's source renamed `.fleet` | see section 7 |

## 3. mise and the language runtimes

**What actually needs a runtime or mise today:**

- **Core and anfs tools: none.** Every tool is bash (18 executables, all `#!/usr/bin/env bash`);
  they need bash 5, jq, yq, git, gum (anfs package), sqlite3 (dsm). ppm needs mise only when a
  package it installs ships a `.config/mise/*.toml` (installer.sh:834-852: fails then, with a message).
- **node**: psm's and wsm's outside skills go through `npx skills` (skill.sh:82-98); source skills
  are linked live and need no node. anfs/node installs node through mise (node/home/.config/mise/conf.d/node.toml).
- **anfsd and nats**: pinned release binaries (anfsd/package.yml, pins.yml; lib/anfs/pins.sh). No
  runtime. runtime/go names none of mise, fnox, tailscale or 1Password.
- **The ui**: a container (kernel/containers/ui); Ruby and the sdk are inside its image
  (containers/ui/vendor/anfs-sdk). Host Ruby is a builder's (bundle exec puma).
- **Python**: nowhere in core or anfs. Only fleet ext (ansible, gam, firstmate, pmm-installers).
- **Harnesses** (anfs ext): claude, pi and opencode are installed by mise
  (`claude = "latest"`, `pi = "1"`, `opencode = "2"`); firstmate by mise's github: and npm: backends.

**So anfs can be free of mise, and the formula's `depends_on "mise"` (anfs.rb:21) is only there
for packages above it.** Two couplings remain, and the first is the real one:

1. **anfsd's PATH is whatever the installing shell had.** `anfs_service_path` returns `$PATH`
   (paths.sh:146-150), written into the plist. On this Mac io.anfs.anfsd.plist's PATH holds
   `~/.local/share/mise/installs/{ruby,node,claude,pi,opencode,fnox,go}/...`, solana's, cargo's and
   **`~/.claude/rm-guard/<hash>`, a Claude Code session's directory**. anfsd's children (agm, the
   harnesses, podman) resolve through it: anfsd's stability today depends on mise's layout and on
   which agent session last installed it. Fix: a service PATH composed deterministically (the
   package root's bin, ~/.local/bin, Homebrew's bin, the system's) plus what packages declare
   (`meta.service_path` or a setting: policy is configuration), never the caller's `$PATH`.
2. **The ppm package activates mise in every shell** (kernel/packages/ppm/home/.config/sh/00-env/mise.sh,
   20-tools/mise.sh) and lists mise in its brew (ppm/package.yml). Move both into a `mise` package
   in fleet ext.

**What replaces mise where a runtime is truly needed:**

- **node for npx**: Homebrew's `node` (brew: in anfs/node) on both macOS and Linux (the install is
  Homebrew on Linux too: install.sh). Optional, as now: psm warns and skips without it.
- **Harnesses**: their vendors' channels: Claude Code's native installer or the `claude-code` cask;
  opencode's Homebrew formula; pi through npm on Homebrew's node [unverified: each harness's
  supported channels and Linux coverage]. A harness package may keep a mise toml; then:
- **ppm installs mise on demand**: when a package it installs has a mise toml and mise is absent,
  ppm installs it (brew) and records it in `installed_deps`, instead of failing. The formula drops
  `depends_on "mise"`; a fleet node that installs the person's packages gets mise through them.
- **A pinned vendored runtime** (pins.sh, as anfsd and nats) is the pattern for any future tool
  that needs one; **a container** (as the ui) for an app. Neither is needed today.

## 4. The shell layer

**What anfs needs on a fresh user's machine** is already small: `anfs shell init <shell>` prints
Homebrew's shellenv, `~/.local/bin` on PATH, ANFS_LIB (a checkout only) and the band loader
(lib/anfs/shell.sh), and install.sh writes no rc file (install.sh:25-26). Plus, from packages: the
10-lib helpers (anfs-shell.sh: `anfs_complete`, `os`, `load_conf`), and one 20-tools snippet per
tool (completion, and wrappers that reload the shell after an install: ppm.sh, stm.sh).

**Gaps** (a fresh user without the person's zsh package):

- **zsh completion does nothing**: `anfs_complete` returns when `PPM_FPATH` is unset
  (anfs-shell.sh:27), and only extensions' zsh package sets it and puts it on fpath
  (extensions/packages/zsh/home/.config/zsh/00-env/zsh.zsh:8-10) and runs compinit. Core's shell init
  should set PPM_FPATH and fpath itself (and a compinit when none ran) [the compinit order: to check].
- **The reload after install** calls `zsrc`, the zsh package's (ppm.sh's `_ppm_shell_reload`); none
  without it. A core fallback (re-run the loader) is enough.
- **mise's activation and aliases** are in core's ppm package (section 3): move to fleet ext.

**What is the person's (fleet ext)**: the rc files (zsh, bash, oh-my-*), the 30-ui, 80-user and
90-local bands' contents, cli's aliases, ghostty's, the languages' 00-env (ruby, go, solana,
claude's 00-env), mise. The band order and the loader stay core's (ADR anfs-001). Optional
simplification: the 18 kernel snippets that only call `anfs_complete <tool>` could be one loop in
core's init over the kinds register's tools.

## 5. Tailscale, 1Password, fnox, ssh

They fit the fleet layer: they are the machine's (tailnet membership, secrets backend, keys).
**What in anfs depends on them today:**

- **Tailscale**: dvm's tailnet adapter (tsm provides `dvm.d/tsm`), the ui's tailnet line (`tsm serve
  list`, app.rb:74), and the bus's leaf links across machines (in practice over the tailnet). All
  soft: each degrades. Needs the core contract of section 1.
- **fnox**: harnesses declare `meta.fnox.wrap` (pi, opencode; also git, nvim, cim). That is the
  adapter pattern done right: fnox reads data the harness declares; the harness does not depend on
  fnox. The decided "API key how-to" stands on it: fine.
- **1Password / Bitwarden / vsm**: only through onboard-full (core) and onboard.sh's comments
  (.layering-allow:46-47). Move the profile.
- **ssh**: git depends on it (both layers): core (section 2).
- anfsd: none (runtime/go greps clean). Its only coupling is the PATH of section 3.

## 6. Two thin wrappers over a master-tool library

**Feasible after anfs-x11ls**: anfs's commands are already mostly generic (bin/anfs: organization,
source, catalog, setup, shell, log, config, completion, help, implode), the Tools section is
generated from the kinds register, and "From packages" runs `anfs-<name>` executables. What is
anfs's own: event, notify, bug, rpc.

**The contract a wrapper fills** (proposal):

1. Its name (`CLI_TOOL`), version source, and the prefix of its extension executables
   (`anfs-<x>`, `fleet-<x>`).
2. Its kinds register file (core's kinds plus its own), and which installed declarations it shows
   (a `meta.kinds[].under:` or the declaring package's layer), so `fleet -h` never lists psm.
3. Its setup steps (a package's `onboard:` as today) and its default profile stack.
4. Its implode scope (the stacks it owns) and its install order (replacing `ANFS_TOOLS`).
5. Shared, not per wrapper: sources, organisations, paths (`~/.local/share/anfs/sources`,
   `~/.config/anfs`, the ANFS_* variables), the log, the event spool. One machine state, two doors.

**The case against two wrappers**: x11ls already makes `anfs -h` show only what is installed. A
fleet-only node (RWS) with core plus the fleet tool would show `anfs` with packages, stacks and
fleet's kind: everything the wrapper buys except the name. Two front doors to one state
(`fleet source add` = `anfs source add`) is a support cost. Recommendation: build the contract so
a wrapper is a page, ship `anfs` on it first, and add `fleet` when the fleet tool has commands
(question 3).

## 7. Risks, order, this Mac, what to drop

**Risks**, biggest first:

1. **This Mac's live services and links point into the source labels.** io.anfs.{anfsd,nats,bitwarden,node-exporter}.plist
   set `ANFS_LIB=.../sources/anfs/kernel/distro/lib/anfs`; 87 links under ~/.config, ~/.local and
   ~/.claude point into `sources/anfs/kernel`, 131 into `sources/anfs/extensions`, 14 into
   rjayroach's; ~/spaces/anfs/{kernel,extensions,anfs} are links to the clones;
   ~/.config/anfs/anfs.env is a link into rjayroach's anfs package. A label rename that is not
   done by a command (relinking, rewriting the plists, restarting the services) breaks anfsd and
   every shell at once. Labels and addresses: the tracker is keyed by `<org>/<name>`
   (~/.local/state/ppm/installed/anfs/*.yml), so moving packages between sources of org **anfs**
   changes no address; a new organisation for fleet ext would change all 54.
2. anfsd's PATH (section 3): unrelated to the split, but the split will reinstall anfsd and capture
   whatever shell runs it.
3. The person's agent instructions (~/.config/agents/AGENTS.md, ~/.claude/CLAUDE.md, from
   rjayroach/agents and rjayroach/claude) disappear if "his agents' parts go" literally.
4. herdr on Linux (anfs-zx2g6): agents on Debian wait on it once tmux's adapter goes.
5. The words: "core" changes meaning (today the glossary's core is all of anfs/kernel; old-names.md
   says the core source is `sources/core` while the label is `kernel`); "anfs" means six things.

**Order** (each step reversible, the Mac working after each):

1. Fix the formula (install stm; anfs.rb:31). Release-blocking now.
2. The service PATH: deterministic, plus declared additions; reinstall anfsd and nats from a clean
   shell; check the plists.
3. The kinds register per layer and stm's verbs through it (stacks.sh, paths.sh:156, kinds:30-37);
   tests in place. No repo moves.
4. mise on demand in ppm; the formula drops mise; mise's snippets to a fleet-ext `mise` package;
   anfs/node to Homebrew's node. On this Mac: nothing changes (mise is already installed).
5. The shell minimum in core's init (PPM_FPATH, fpath, reload fallback).
6. iso, git and ssh to core; onboard-full out of core; the tailnet facts contract in core; dvm's
   identity vs joins decided.
7. The fleet tool as a package in extensions (join, node list/show, the node entry, machine.yml as
   a link), with its kind declared; rjayroach's source gains the fleet entry.
8. Only now the repos: fleet ext and anfs ext split out of extensions, by `ppm move`/wsm's repo
   move (history kept), sources of org anfs; core and anfs split of kernel last, if at all.
9. Formulas last: `anfs` wrapper and `fleet` wrapper on core's library, a tap entry each.

**Drop**: extensions/packages/op (empty); node's `clp` alias and `npm:bats`; tmux's agm.d link and
agm's tmux adapter (decided); the formula's mise dependency; onboard-full from core;
`anfs_service_path`'s use of `$PATH`.

## 8. Tool names for the split

From the person (2026-12-23): the first tools were "personal" (README.md:306-308: "Personal
Container Manager", "Personal Skills Manager"; pcm/README.md:3), which no longer fits a reliable
agent-native service. Proposals only (domain-modeling: the person settles; nothing written to a
glossary). Neither glossary defines a tool name; old-names.md has no tool renames.

**Cost of a rename, measured** (`rg -L -w`, kernel + extensions + anfs + docs): ppm 6033 mentions,
107 `PPM_*` variables; pcm 5286, 75; pmm 4110, 53; psm 1559, 18; wsm 4871, 10; dsm 2681, 14; agm
1527, 20; tsm 690, 17; dvm 282, 13; iso 1276, 2; others under 400 and 10. Plus: the package
addresses (`anfs/pcm` in trackers, stacks, `depends:`), the RPC method names and the sdk's
generated classes (containers/ui/vendor/anfs-sdk/.../tools/*.rb), completions, skills, and muscle
memory. **An alias carries the command cheaply** (a second link in ~/.local/bin; the noun forms
`anfs package|container|machine|skill` already exist); variables need a release reading both
prefixes; package addresses need ppm's `replaces:` (as anfs/dev's). A rename of ppm or pcm is the
most expensive change in this plan.

**A cheap alternative for the four P tools**: keep the letters, re-read **P as "portable"**: ppm
(packages on macOS and Linux), pcm (containers, podman's, on either), pmm (machines on qemu or
tart), psm (skills that move between harnesses: exactly what `npx skills` and psm's links do). Cost:
the four descriptions, README.md:306-308, pcm/README.md:3. One letter, one meaning.

| Tool | Layer | What it does | Fits? | Options | Recommend |
| --- | --- | --- | --- | --- | --- |
| ppm | core | packages: software and dotfiles linked into place, with their hooks | letters yes, "personal" no | P = portable; P = package ("the package manager"); rename `pkm` | keep, P = portable |
| stm | core | stacks: resources of any kind applied together | yes | — | keep |
| iso | core (moved) | the ISO catalog and store | yes | — | keep |
| pcm | anfs | containers: podman compose services with their config | letters yes | P = podman ("podman compose manager", literally what it wraps); P = portable; rename `ccm` | keep, P = podman (or portable, for one rule) |
| pmm | anfs | virtual machines from images, on qemu or tart | letters yes; "machine" now means a VM (decided) | P = portable; rename `vmm` (a FreeBSD kernel module's name) | keep, P = portable |
| psm | anfs | agent skills, linked live or through npx | weakest: "personal skills" | P = portable; rename `skm` | keep, P = portable; `skm` only if a rename is wanted anyway |
| wsm, dsm, agm, cxm, rsm, vrm, hrm | anfs | spaces; docs stores; agents; context; reports; releases; people | yes (the person) | — | keep |
| dvm | anfs | devices: identity and joins to hubs | overlaps fleet nodes | keep for joins; identity to the fleet tool | keep, narrowed (question) |
| anfsd, nats | anfs | the daemon; the bus | yes | — | keep |
| tsm | fleet ext | Tailscale: joins and serves from config | vendor-named, honest | `tnm` (tailnet manager), vendor-neutral | keep (one vendor, decided) |
| vsm, cim, ovm, pim | fleet ext | vaults; a cloud site; Obsidian vaults; blueprints | yes | — | keep |
| the fleet tool | fleet | fleet nodes: join, the node entry, what runs on each | — | `fleet` (the wrapper is the tool); `fnm` (taken: Fast Node Manager, a common node version manager); `flm` | `fleet`; check Homebrew and PATH collisions first [unverified: JetBrains Fleet's launcher and fleetdm's binaries] |
| `anfs` wrapper | anfs | the master command for agents' machines | yes, but "anfs" is six things | keep | keep; rename the colliding package instead |
| `fleet` wrapper | fleet | the master command for a fleet's nodes | — | the same command as the fleet tool | one command, not two |
| core formula | core | the library, ppm, stm | "core" is Homebrew's own tap (homebrew/core) | `anfs-core`; keep `anfs` for core and name the other two | `anfs-core` |
| fleet ext's `anfs` package | fleet ext | puts the anfs layer on a node | collides with anfs/anfs | `anfs-layer`; none (the node entry names stacks) | none: a node entry's `stacks:` |

## Recommendations

1. Treat the split as layering work inside today's repos first; move repos and add formulas last
   (section 7's order).
2. Fix the formula now: it does not install stm, and `anfs setup` runs it (anfs.rb:31, setup.sh:181).
3. Make anfsd's service PATH deterministic, never the installing shell's (paths.sh:146-150); it
   holds mise's directories and a Claude session's rm-guard directory on this Mac.
4. Make the kinds register per layer and route stm through it (verbs declared), removing core's
   naming of pcm, pmm, psm, wsm, iso.
5. Drop `depends_on "mise"`: ppm installs mise on demand for a package that ships a mise toml;
   mise's activation moves to a fleet-ext `mise` package; anfs/node uses Homebrew's node.
6. Put iso, git and ssh in core; move onboard-full (vsm) out of core.
7. Define the machine's identity and tailnet facts as a core contract; tsm provides it from fleet
   ext; dvm keeps joins and reads identity from the fleet node entry.
8. Move herdr into anfs proper (the agents stack), not anfs extensions.
9. Keep every split repo a source of organisation anfs: no package address changes.
10. Keep rjayroach an organisation whose source is renamed `.fleet` (packages plus the fleet's
    entries), rather than a second mechanism; decide where his agent instructions go.
11. Core's shell init sets PPM_FPATH, fpath and a reload fallback; the rest of the shell is fleet ext.
12. Build the master-tool contract (section 6); ship `fleet` only when the fleet tool has commands.
13. Names: keep the P tools, re-read P as "portable" (pcm possibly "podman"); `anfs-core` for the
    core formula; no fleet-ext package named `anfs`.

## Questions for the person

1. The order: layering inside today's repos first, repos and formulas last (section 7), rather than
   the three formulas first?
2. Three formulas, or one formula (core with the `anfs` command) plus the fleet tool as a package,
   with formulas added only when fleet is an entry point of its own?
3. Two wrappers, or one `anfs` master command whose Tools section shows what is installed (x11ls),
   with `fleet` added as a wrapper later?
4. rjayroach: anfs-gu7u9 keeps his packages in rjayroach/.anfs, anfs-k61py says he needs no `.anfs`
   and "his agents' parts go". Is it one source renamed `.fleet` holding his packages and the fleet's
   entries? And do ~/.config/agents/AGENTS.md and ~/.claude/CLAUDE.md stay his (in that source)?
5. dvm: does the fleet node entry take over a device's identity (tailnet node, ssh host key, bus
   key), leaving dvm the joins, or does dvm stay as it is beside the fleet?
6. iso, git and ssh into core now (both layers need them)?
7. herdr into anfs proper, in the agents stack?
8. cim's labs (pmm VMs, anfs-j0v8): anfs-side work that uses cim, with pmm optional for cim?
9. pim and pmm-installers: anfs ext or fleet ext?
10. mise on demand in ppm and Homebrew's node for psm, so anfs has no mise: yes?
11. anfsd's service PATH: a fixed one plus what packages declare, as a setting?
12. Keep every new repo a source of organisation anfs (addresses unchanged)?
13. The four P tools: keep the letters with P as "portable" (pcm perhaps "podman"), or rename any
    (psm → `skm`)?
14. The fleet tool's name: `fleet`, one command that is also the wrapper?
15. The core formula's name: `anfs-core`, given Homebrew's own homebrew/core?
16. The fleet-ext `anfs` package: drop it in favour of a node entry's `stacks:`, or rename it?
17. "core" and "stack (the layer)" in the builders' glossary change meaning: settle the new layer
    words (core, anfs, anfs extensions, fleet, fleet extensions) through domain-modeling before
    any rename?
