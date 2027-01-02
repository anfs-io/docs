---
type: item
id: anfs-vlxf0
title: "Evaluate: what anfs is before it is packaged: the product, machine management, and content"
kind: idea
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [opening-night]
name: locket
created_at: "2026-12-21T11:44:48+08:00"
generated: {by: claude-code, at: "2026-12-21T11:42:34+08:00"}
---

# Evaluate: what anfs is before it is packaged: the product, machine management, and content

What anfs is, part by part, before [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md)
packages it. The inventory, the dependencies and the install shape are in
[the research](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.research.md). Everything below is
proposed (Claude, 2026-12-21).

## Spec

The person, 2026-12-21: packaging anfs as a Homebrew tap "reframes in my mind just what the heck is
ANFS". Some of it is really anfs (the core tools, the bus, hosts, spaces); some grew from the
original ppm (Homebrew assumed, a way of doing dotfiles and linking into HOME); stack carries a lot
of content (gh, zsh, ssh, 1Password, Tailscale settings) with assumptions about the tools we use,
which "does not seem to make sense for something installed as a package"; the sources are core and
stack, a lot might go into Homebrew, stack maybe not; "it implies a lot of changes". Asked: an
inventory classified (product, machine management, content), what a packaged install looks like,
the boundary, repos and sources, the tap and .deb, system.yml and `anfs src`, layering, the order,
and what to decide before bj4pp's first slice. Comparisons: refer to earlier evaluations only.

## Plan

### The answer

anfs, the product, is the agent-native workspace: sources and the catalog read in place, spaces
(wsm), records (dsm, hrm, dvm, rsm, vrm), skills (psm), events, the bus (nats, anfsd), the toolkit
API and the ui, and the contracts adapters plug into (agm and the harness adapters are its
extensions). Machine management (ppm, install.sh's Homebrew and mise setup, pmm, cim, tsm, vsm) is
a second product family that consumes anfs, and stack's shells, editors, languages, keys, password
managers and tailnet settings are content, a person's or an organisation's. The intuition is right,
with one correction: ppm is not a leftover, it is how all of the product is installed today (every
tool sources `$HOME/.local/lib/anfs`, extensions are ppm's links, PATH comes from stack's shell
package, the ui builds from the checkout). So the first work is not the tap but making core
relocatable and free of ppm and of stack; the tap then holds about 20 of some 100 resources. bj4pp's
first slice (runtime on goreleaser, cosign, the anfsd .deb) does not depend on this and can go now.

### The table

| Part | Class | Today | Packaged |
|---|---|---|---|
| anfs, wsm, dsm, hrm, dvm, rsm, vrm, psm, iso, lib/anfs | product | ppm links into `~/.local` | formula `anfs`, prefix |
| nats, anfsd | product | ppm hook fetches pins into `~/.local/share` | nats-server (homebrew-core), formula `anfsd`; services per user |
| core/ui | product | built from the checkout by pcm | a published image, a vrm part |
| core's skills, stacks/system, images, isos, docs | product (resources) | a cloned source | the built-in source, `share/anfs` |
| pcm (+ podman, varlock) | product for the ui; own product | ppm | in `anfs` (Q3) |
| agm, harness adapters, project-eval | extension (stack) | ppm links, hooks into `~/.claude` | stack, opt in; agm a formula later |
| ppm, install.sh, stacks' `packages:` | machine, own product | the installer of everything | formula `ppm`, optional, consumes anfs |
| pmm, qemu, pmm-network, core images | machine, own product | ppm | own formula later |
| cim, cim-lab, dnsmasq, netboot, proxmox, truenas, router | machine, own product | stack | its own repo |
| tsm, vsm, fnox, ovm, small utilities | machine tools | stack | stay in stack's machine side |
| shells, editors, terminals, languages, gh, ssh-key, 1Password, Bitwarden, harness installs, apps, services catalog | content | stack, default source | a content source, opt in |
| onboard-* stacks, node `latest`, `alias docker=podman` | content inside core | core | out of core |

**Needs the person:**

1. **The boundary.** anfs is the product row set above; machine management is a family that
   consumes it; stack's content is content. Options: (a) this; (b) anfs stays "a machine
   reproducible from git" (the README's first line) and the tap ships all of it. Recommendation: (a),
   and the README's first paragraph says so.
2. **ppm leaves the product.** No product tool needs ppm to run or be found; ppm (with
   install.sh, its Homebrew/mise wrapping and dotfile links) becomes `anfs-io/ppm`, its own formula,
   using core's `link.sh` through `lib/anfs`. Stacks keep `packages:`, handled when ppm is
   installed. Options: (a) its own repo; (b) stays in core's repo, outside the formula.
   Recommendation: (a), after step 2 of rec 8 (no compat window).
3. **pcm in the product.** Options: (a) in `anfs`, with podman and varlock as dependencies (the ui
   and the containers kind are the product's); (b) its own formula, and the ui becomes optional.
   Recommendation: (a); pmm is (b).
4. **Stack splits in three.** (a) `stack`: extensions (agm, the harness adapters without the
   harness installs, developers' skills, the services catalog for now); (b) a
   content source (shells, editors, languages, gh, ssh, password managers, agents to install,
   onboard-*), which the person's own source layers over; (c) `cim` with its images and containers.
   Recommendation: yes; names in rec 9.
5. **The tap and the .deb.** Tap: `anfs` (source-built, prefix only, `depends_on` bash, yq, git,
   gum, nats-server, podman, varlock; `caveats`: run `anfs setup`), `anfsd` (built from runtime's
   tag), later `ppm`, `pmm`, `agm`. .deb: anfsd now (bj4pp rec 4); `anfs` when Debian's `yq`
   question is settled (Debian ships a different yq, *unsure* which). This reverses bj4pp rec 5
   (a bootstrap) to (b): the formula is the product, upgraded by `brew upgrade`, and anfsd leaves
   the pins on brewed hosts. Recommendation: yes.
6. **system.yml and `anfs src`.** Core stops being a clone for users: a built-in source read from
   `$(brew --prefix)/opt/anfs/share/anfs`, never pulled; `anfs src update` updates content sources
   and says "core comes with anfs <v>: brew upgrade anfs" for it. system.yml ships in the prefix
   and lists only core; stack and the content source are offered by `anfs setup`, not defaulted.
   Developers keep checkouts: a linked `core` shadows the built-in one and the tools run from it
   (today's `--sources`); `anfs doctor` says which one runs. Edge (anfs-lje1i) is a checkout or
   `--HEAD`. Recommendation: yes.
7. **The layering rule** gains two lines: core needs nothing ppm makes (no `$HOME/.local/lib` path,
   no extension found only through ppm's links), and core names no content (onboard-*, the shell
   package in install.sh, node's version, the docker alias). `tests/layering.sh` checks both.
   Machine tools and content consume the product, never the reverse. Recommendation: yes.
8. **Order of work.** (1) bj4pp slice 1 now (runtime goreleaser, cosign, attestation, anfsd .deb;
   vrm verifies). (2) Relocatable core: bins find `lib/anfs` from their own path; extension dirs a
   search path (prefix, then `~/.local/lib/<tool>.d`). (3) `anfs shell init <shell>` replaces the
   dependency on stack's rc. (4) The built-in source, `anfs setup` (state, services at `opt/`
   paths, skills from the prefix, the shell line). (5) The ui image as a vrm part. (6) The tap's
   `anfs` and `anfsd` formulas; install.sh shrinks (bj4pp rec 7). (7) ppm out (rec 2); onboard-*
   and core's content move out. (8) Stack splits (rec 4). Recommendation: yes.
9. **Before bj4pp's first slice**, decide only: rec 5's reversal (anfsd a source formula, so
   goreleaser builds archives and the .deb, no `brews:`), and that the .deb's anfsd is
   `/usr/bin/anfsd` with the user unit in `/usr/lib/systemd/user/`. The rest waits for step 2.
   Also name the content source (proposed `anfs-io/setup`) and cim's repo (`anfs-io/cim`).
   Recommendation: unpause slice 1 with those two answers.

### Follow-ups proposed (not filed)

- plan, setup: relocatable core and `anfs shell init` (rec 8 steps 2-3).
- plan, setup: the built-in source and `anfs setup` (rec 6, rec 8 step 4).
- task, setup: the ui image published by vrm (rec 8 step 5).
- plan, ppm: ppm to its own repo and formula (rec 2).
- plan, stacks: stack split into extensions, content and cim (rec 4).
- task, audit: layering checks for HOME paths and content names in core (rec 7).

### Comparisons

From earlier items only: anfs-5s1n (chezmoi, yadm, home-manager: the tool from a package manager,
the person's setup from git), anfs-pkhqf (Brewfile, devbox, mise), anfs-08jy (oh-my-zsh as an
optional layer). Omakub is not in anfs-5s1n; one line in the research.

### Sources

In [the research](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.research.md), all read 2026-12-21.

**Decided:** (the person, 2026-12-21) the boundary has three parts: the product (anfs itself), the
machine family that consumes it, and content.

**Decided:** (the person, 2026-12-21) the ui becomes the `anfs-ui` gem, with a formula in the tap
built from it; it reaches the tools through the Ruby SDK (the `exec:` pipe to `anfs rpc` on a
host) and runs as a user service. pcm is then no longer part of the product: it joins the machine
family, beside pmm. Open: a container image from the gem for servers; the gem's repo (Claude: its
own, released as a part of anfs); how the gem finds plugins from installed packages (with core
running from any install location, rec 8).

**Decided:** (the person, 2026-12-21) the `anfs-ui` gem lives in its own repo.

**Decided:** (the person, 2026-12-21) Homebrew is the install path on macOS and Linux alike, and the
consistency comes from it: the tap's formulae declare their dependencies (`depends_on
"nats-server"`, not core's pinned NATS binaries); the .deb is deferred entirely, built or not,
until later.

The person's lean, not decided (2026-12-21): ppm goes back to being the person's own package
manager, the one built before anfs, in its own repo; anfs is one of its packages, installed through
the tap, and anyone may use ppm the same way. Outline in the conversation of 2026-12-21; to be
settled before the split moves ppm.

### Progress: the split (2026-12-21, paused before the ui gem and the VMs)

On branch `split` of each repo, never merged, nothing pushed; new repos local with no remote.

- **core** (`~/work/split-core`, rebased on main 892f882): `969af42` core runs from any install
  location (lib/anfs from the command's own path, `<tree>/bin`, `install.env`, the home-lib and
  content layering rules); `00dfc42` ppm out of core, `anfs setup` (and `--undo`), `anfs shell
  init`, install.sh through Homebrew (refuse Intel and Rosetta, Homebrew, `brew install
  anfs-io/tap/anfs`, `anfs setup`), stacks/system the product list, system.yml core only, NATS from
  PATH when brewed, PPM_FPATH renamed ANFS_FPATH, implode undoes setup. AGENTS.md "Where core runs
  from" says how. Named bats files pass (setup, install, system, rpc, registry, listener, work,
  tool, cd, bash, conf, hooks, isolation, xdg, src-rename, nats, anfsd, podman); onboard.bats test
  3 fails as it does on main. Layering clean.
- **stack** (`~/work/split-stack`, on main 01aa3f5): `c5e07e4` every stack command on core's ext
  preamble (lib/anfs through the anfs on PATH), the harness hooks likewise, stack/zsh's and
  stack/bash's rc eval `anfs shell init`. Left: git/tests/account.bats (11), oh-my-zsh.bats (1) and
  `chorus.bats` (3) fail where main passes: tests that stub `anfs` on PATH, which the ext preamble
  now resolves lib/anfs through.
- **ppm** (`~/work/split-ppm`, new): `28f4820` packages/ppm as core had it, finding lib/anfs
  through the anfs on PATH; its implode removes its link, never its source. Its 24 files pass
  against split core (ANFS_TEST_CORE). Whether ppm is the person's own package manager is not
  settled: nothing here assumes either way.
- **tap** (`~/work/split-homebrew-tap`, new): `cacd574` `Formula/anfs.rb`, core's tarball run in
  place from libexec, `install.env` at the opt path, the product's commands in bin, dsm's ui plugin
  at `share/anfs/ui/plugins/dsm`, nothing under $HOME; depends_on bash, git, gum, jq, nats,
  nats-server, node, sqlite, yq (gh recommended); arm64 only on macOS. `brew style` clean. The
  formula's layout was laid out by hand in a temp prefix: `anfs setup --no-services` linked
  sources/core and wrote only the rc line; no `~/.local/bin` or `~/.local/lib`.
- **Not started** (the person's pause): the anfs-ui gem (a draft in `~/work/split-anfs-ui`, not
  committed, untested), the machine-family formulae, a ppm package of anfs, content out of core,
  the VMs (`~/scratch/split-deb/pmm.yml` written, never booted).

Proposals, none decided:

1. The content source's name, for node, the onboard-* stacks and the docker alias.
2. The machine family's repo (pcm, pmm, pmm-network, qemu, podman, varlock, images), and cim's.
3. The stack split: which stack packages are content.
4. A kind registration contract, so core stops naming ppm, pcm, pmm, psm and wsm (ANFS_TOOLS) and
   reading ppm's state.
5. ANFS_WORK for an install that is not a checkout.
6. The ui's plugins (the coordinator's design, as built in the draft): the plugin path
   (ANFS_UI_PLUGINS, ANFS_UI_PLUGIN_PATH, `$XDG_DATA_HOME/anfs/ui/plugins/`,
   `$(brew --prefix)/share/anfs/ui/plugins/`, first of a name wins), one subfolder a plugin, its
   plugin.yml's `anfs-ui:` requirement, an incompatible one skipped with a warning.
7. Stack tests that stub `anfs`: a stub that is a tree (`packages/anfs/home/.local/bin/anfs`
   beside lib/anfs), or an override such as ANFS_LIB_DIR for the ext preamble.

Cut-over of this Mac (for the person, with a rollback), not done: `brew tap` the real tap, `brew
install anfs`, remove ppm's links of the product, make `sources/core` the checkout (it overrides),
`anfs setup`, `anfs hooks install` (the hooks path moved), add stack to user.yml; rollback is
`brew uninstall anfs` and `ppm install core/anfs` from main.

## First VM run: Debian 13 arm64, Homebrew on Linux (2026-12-21)

`bash /src/core/install.sh --tap /tap` from the local tap: exit 0. `brew install anfs-io/tap/anfs`
put 1,139 files in the Cellar; `anfs setup` wrote state, the toolkit API's sockets, NATS 2.15.4
from Homebrew, anfsd, the skills and one line in `~/.bashrc`; systemd user units run NATS, anfsd
and the API's two sockets; `anfs bus status` is all ok. Found:

1. Homebrew's own `brew shellenv` line is not added to the shell, so a new shell has anfs but not
   `yq` and the other dependencies (added by hand in the VM to go on). `anfs setup` (or `anfs
   shell init`) should put Homebrew's environment first when anfs was installed by it.
2. anfsd still comes from the pins into `~/.local/bin/anfsd` (v0.50.0), the one file in
   `~/.local/bin`: it needs its own formula (anfs-bj4pp's slice) to leave HOME.
3. `anfs bus status` reports podman `away`: pcm is no longer in the product, so the bus should not
   expect podman.
4. `anfs setup` links the skills to the versioned Cellar path
   (`Cellar/anfs/0.51.0-dev.1/libexec/skills/...`), so they break at the first `brew upgrade`;
   they should go through `opt/anfs`, as `sources/core` already does.
5. ppm (split-ppm) carries no copy of core's library: it loads core's `lib/anfs` (link.sh and the
   rest) through the `anfs` on PATH, so ppm needs anfs installed. If ppm becomes the person's own
   tool independent of anfs (the lean), what it uses from core must move with it or stay a
   declared dependency. Its README still describes `~/.local/lib/anfs` as its link.

**Decided:** (the person, 2026-12-21) one tap, anfs-io's, offers everything: the `anfs` product,
`anfs-ui`, ppm, and the machine family (pcm, pmm, cim, pdm, tsm and the rest), each its own formula
carrying its code and its ui plugin (into the plugin path). ppm stays in anfs-io's tap and depends
on anfs. Open: the formulae's names (homebrew-core already has `pdm`, Python's package manager,
whose command is also `pdm`).

**Decided:** (the person, 2026-12-21) the machine family's formulae are named `anfs-<tool>`
(`anfs-pmm`, `anfs-pcm`, ...); `anfs` and `anfs-ui` keep theirs; commands keep their names. pdm gets a
new command name before it ships (homebrew-core's `pdm` is Python's). Open: which tools are anfs's
core, its extensions, or helpers outside anfs (the conversation of 2026-12-21).

**Decided:** (the person, 2026-12-21) the extensions are separate formulae (`anfs-pcm`, `anfs-pmm`,
`anfs-chorus`, ...), so nobody installs the lot to get one. No formula ships definitions, not even a
tool's basics: definitions come from sources cloned into the user's home, as now (setup clones
them, and `anfs src update` keeps them current). Open: the source layout for definitions against
opinionated setup, and which definition types a source or an organisation's template supports
(the conversation of 2026-12-21).

**Decided:** (the person, 2026-12-21) build the tap up in rings, one at a time, each tried by hand in
the Debian VM before the next: ring 0 is core (the `anfs` formula, psm included: skills are core's
harness-neutral contract); ring 1 adds `anfs-pcm` and where its definitions come from (a source
cloned into home, never the formula), and runs a container in the VM; ring 2 is `anfs-agents`: our
side of each harness (adapters, firstmate), installing no agent, each adapter active only when its
harness is present. pmm waits for node2 (no nested VMs on this Mac). A formula is one installable
choice (a release unit with its own dependencies): core is one, each extension its own.

**Decided:** (the person, 2026-12-21) ppm is the installer, and stays as it is for now (not a
formula; kept in view):
1. The machine bootstrap (Xcode tools, Homebrew, mise, the checks before them) is ppm's, not
   anfs's: core's install.sh moves to ppm. anfs is installed by `brew install` of the tap and
   `anfs setup`; anfs writes nothing into the user's shell config (setup prints the optional line
   for completion and helpers); the user's shell is theirs, for the person ppm's.
2. The person installs anfs with `ppm install anfs`: a ppm package that taps, brew-installs and
   runs `anfs setup`. The VMs are bootstrapped with ppm and install anfs through it, so the
   person's whole stack keeps being exercised while anfs is installed as any user would.
3. Each tool in stack is weighed one at a time: a user's thing stays a ppm package (tailscale and
   tsm, Neovim, the shells, the helpers); a tool that is about anfs or significantly enhances it
   becomes an `anfs-<tool>` formula (pcm, pmm and the like).

**Decided:** (the person, 2026-12-21) the rings, relabelled: ring 0 is ppm as it stands (the
installer, with the machine bootstrap); ring 1 is anfs core (the `anfs` formula and `anfs
setup`); ring 2 is what becomes anfs's extensions (`anfs-<tool>` formulae: pcm, pmm and the like);
everything else stays ppm's packages. Earlier lines' "ring 0/1/2" mean the old labels.

### Progress: rings 0 and 1 (2026-12-21)

On the `split` branches, never merged, nothing pushed.

- **ppm** (`~/work/split-ppm`): `e27d128` install.sh moves here from core: the checks (not root;
  Apple silicon, not Rosetta; Debian, Fedora), Homebrew's prerequisites, Homebrew and, when it
  installed Homebrew, Homebrew's shell line in the rc its installer names; yq, mise (bash on
  macOS); anfs's formula (ppm runs on its library); ppm's sources in the list (`ppm`, `stack`;
  `--sources DIR` links them, never core); `ppm install ppm`; GitHub's keys; `--repo`; the login
  shell's package; packages named. `packages/anfs`: taps anfs-io/tap, `brew install
  anfs-io/tap/anfs`, `anfs setup`; remove runs `setup --undo` and keeps the formula. ppm reads
  no packages from anfs's own tree (install.env, or the tree lib/anfs is from). `ffd866d` ppm's
  libraries from beside the command (found in the VM). ppm 0.51.0; its 24 test files pass
  against split core (install.bats new).
- **core** (`~/work/split-core`): `912e653` no install.sh; `anfs setup` writes nothing into the
  shell's config and prints the optional `eval "$(anfs shell init <shell>)"`; links into an
  installed tree go through its opt root (`anfs_install_path`: the skills); `anfs src update`
  links an installed anfs's core, never clones it; `anfs bus status` shows podman only with pcm.
  Kept of the stopped agent's 11 files: anfs_install_path, the podman row; discarded: the catalog
  step in setup, ANFS_INSTALL_SHARE/ADD, pcm installed apart (ring 2). anfs, anfsd
  0.51.0-dev.2. Named bats files pass (setup, link, definition, sources, src-*, xdg, conf, tool,
  system, cd, bash, hooks, isolation, bus, psm skills); onboard.bats test 3 fails as on main.
  Layering clean, no new allow lines.
- **tap**: `dfdd3d4` the caveats say setup writes no shell config.
- **stack**: unchanged (stack/bash's and stack/zsh's rc already eval `anfs shell init`).

## Second VM run: Debian 13 arm64, bootstrapped by ppm (2026-12-21)

`split-deb/deb` recreated from core/debian-13 with the split ppm worktree at /src/ppm. `bash
/src/ppm/install.sh --tap /tap --sources /src`: exit 0 (Homebrew, its line in `~/.bashrc`,
yq and mise, anfs 0.51.0-dev.2 from the local tap, sources ppm and stack linked, ppm/ppm,
stack/cli and stack/bash, which moved the distro's `.bashrc` aside). `ppm install anfs`: exit 0.
In a new login shell: `anfs --version` 0.51.0-dev.2, `dsm --version` 0.51.0-dev.1, `wsm ls`
empty, `anfs bus status` all ok (no podman row; notify unavailable: no notify-send), systemd
user units anfs-nats, anfsd, anfs-rpc and anfs-rpc-write active.

Shell config: `~/.bashrc` and `~/.bash_profile` are stack/bash's links (ppm); its `.bashrc` runs
`brew shellenv` and `eval "$(anfs shell init bash)"`. `~/.bashrc.pre-ppm` is Debian's skel
plus Homebrew's line (ppm's install.sh, as Homebrew's installer asks); `~/.profile` is the
skel's. anfs wrote none of it.

Links anfs left in HOME: `~/.agents/skills/{anfs-bug-report,anfs-interactions,dsm}` (to
`opt/anfs/libexec/skills/...`), `sources/core` (to `opt/anfs/libexec`), the systemd units'
wants links, and `~/.local/bin/anfsd` (the pinned v0.50.0: still needs its own formula,
anfs-bj4pp's slice). The rest are ppm's links into /src/ppm and /src/stack.

Found: `ppm install anfs` shows none of `anfs setup`'s table (the hook's output goes to ppm's
run log).

Proposals (Claude, 2026-12-21), none decided:

1. ppm's install.sh brews anfs's formula itself, before ppm can run (ppm runs on lib/anfs through
   the anfs on PATH); `ppm install anfs` then only taps (a no-op) and sets up. Instead: ppm
   carries what it uses of core's library.
2. The `anfs` package lives in ppm's repo, not stack's: a stack package named `anfs` would be a
   term of core's layering check, which names every stack package.
3. ppm's installer adds its default sources (`ppm`, `stack`) to the person's list. The person's
   own repo's `user.yml` (linked over it by `--repo`) must list `ppm` and `stack` too.
4. ppm no longer reads core's packages/: the machine family (pcm, pmm, podman, qemu, node) is
   not installable by ppm until ring 2's formulae, and stack packages that depend on core's
   (firstmate on node, pmm-installers on pmm) wait for it.
5. `anfs setup`'s output shown through `ppm install anfs` (ppm prints a hook's output, or the
   package runs setup outside the run's log).
6. pmm's anfs provisioner still runs core's install.sh (`host-sources/core/install.sh`): it
   becomes ppm's install.sh in ring 2.
7. Docs left for a sweep: core AGENTS.md's install.sh paragraphs (sources, onboarding, the
   bootstrap set), docs/ and the per-package READMEs that name install.sh.

**Decided:** (the person, 2026-12-21) an `anfs-lib` formula, from core's repo and release, installs
only the shared library (`lib/anfs`); `anfs`, ppm and the extensions depend on it, so ppm installs
and removes `anfs` like any other package with no cycle and no copy (proposal 1 of the rings 0
and 1 run is replaced by this).

### Progress: anfs-lib, paused (2026-12-21)

Paused by the coordinator before any commit (the person is weighing ppm back inside core, which
may make anfs-lib unnecessary). Nothing committed, the VM not booted; the work is uncommitted in
the `split` worktrees:

- **core** (`~/work/split-core`, 16 paths): `anfs-lib` (packages/anfs/home/.local/bin/anfs-lib,
  bin/anfs-lib), the locator: prints `<dir>/lib/anfs` beside its `<dir>/bin/anfs-lib`, links
  followed, bash 3.2; the first on PATH is the active core's (a checkout's bin first wins). The
  template's ext preamble is `_anfs_lib=$(anfs-lib)`. lib/anfs no longer reaches the tree by a
  path relative to itself (onboard.sh `_ob_own_yml`, tool.sh's columns.yml and tool check's link,
  git-hooks/run without `cd -P`): through ANFS_CORE_DIR, so a tree whose lib/anfs is a link
  works. `anfs` lists no `lib` from packages. AGENTS.md "Where core runs from" says the one way.
  anfs 0.51.0-dev.3. New anfs-lib.bats (9 ok); work, bash, tool, hooks, setup, src-rename pass;
  onboard.bats: test 3 fails as before, test 19 failed once (not yet rerun: ppm changed mid-run).
  Layering clean, no allow lines.
- **tap** (`~/work/split-homebrew-tap`): `Formula/anfs-lib.rb` (lib/anfs into libexec/lib,
  anfs-lib into libexec/bin and bin; depends bash, yq); `anfs.rb` depends on it, replaces its
  tree's lib/anfs with a link to `opt/anfs-lib/libexec/lib/anfs`, links no bin/anfs-lib; README.
  Not `brew style`d. `~/scratch/split-tools/mktap` builds anfs-lib from the same tarball.
- **ppm** (`~/work/split-ppm`, 17 paths): ppm's preamble through anfs-lib; install.sh brews
  `anfs-io/tap/anfs-lib` (not anfs) and writes the source list through anfs-lib's library
  (`anfs_src`: list, add, update, own; a temp script so bash.sh can re-exec under bash 5), never
  runs `anfs`; packages/anfs declares `brew: [anfs-io/tap/anfs]`, setup in post_install,
  `setup --undo` in pre_remove (so `ppm remove anfs` uninstalls the formula ppm installed);
  ppm's package declares anfs-lib; tests link anfs-lib only. ppm 0.52.0, packages/anfs 0.2.0.
  install.bats 6 ok; 13 of the 24 files run, all ok, before the pause.
- **stack** (`~/work/split-stack`, 34 paths): every ext preamble, the claude and `chorus` (now agm) hooks'
  `_anfs_lib_from_path`, firstmate's and rpi-imager's ANFS_WORK line through anfs-lib; the test
  helpers link anfs-lib. Not working yet: account.bats (11), `chorus` brief.bats (6), check.bats
  (13) and oh-my-zsh.bats (1) fail, not investigated; package versions not bumped.

Proposals (Claude, 2026-12-21), none decided:

1. `anfs-lib` the command name (anfs's package seam would read it as `anfs lib`: hidden).
2. With anfs-lib alone a tool runs in no tree (ANFS_CORE_DIR empty): no shipped anfs.env
   defaults (HOMEBREW_NO_AUTO_UPDATE) or system list for ppm; ppm.env could carry them.
3. ppm's installer writes anfs's source list through the library (no `ppm src`); after it, a
   machine without anfs edits user.yml or installs anfs.

**Decided:** (the person, 2026-12-21) ppm is part of anfs core again, as its package installer,
taking its root as a parameter; this replaces the anfs-lib decision, and anfs-lib is dropped.
1. Extensions (pcm, pmm, cim, `chorus` (now agm), tsm, the harness packages) ship as packages from an
   anfs-io source and install with `anfs package ...` (the verb stays, for now), not as formulae;
   the `anfs-<tool>` and `anfs-agents` formulae are dropped.
2. Extensions follow the best practice of Homebrew tools with plugins (gh extensions, krew, asdf
   and mise plugins): confined to one anfs-owned folder with one bin on PATH, never linked into
   the rest of HOME; Homebrew dependencies shown before they are installed; list, show and a
   remove that removes everything.
3. The person's own packages (nvim, tmux, the shells, the helpers) move out of stack into a repo
   of the person's; nobody who does not use ppm for their dotfiles meets them.
4. The shell loader lives in core's library, taking the root as a parameter; anfs, ppm and the
   person's dotfiles use it.

**Decided:** (the person, 2026-12-21) the command stays `anfs package`, with no separate name
(`apm` is Microsoft's Agent Package Manager); the format is named, as the anfs package format.
ppm is described as a personal package manager built on the anfs package format.

### Progress: the keepers, on main (2026-12-21)

What was worth keeping from the split was rewritten on main. The split itself (core's and stack's
`split` branches and their worktrees, `~/work/split-ppm`, the tap's branch) is superseded and the
person deletes it: anfs-lib, anfs setup, ppm out of core and the install.sh through Homebrew are
not on main.

- **core@2245b47**:
  - The shell loader in core's library: lib/anfs/shell.sh, `anfs_shell_load <root> <shell>
    [band...]`. It sources `<root>/{sh,<shell>}/<band>/*` in band order. With no band given it
    loads 00-env in every shell and all of ANFS_SHELL_BANDS in an interactive one. The band
    order is written once; core/anfs's pre-commit check reads it from there.
  - `anfs shell init <zsh|bash>` prints the line an rc evals. It covers ANFS_SHELL, Homebrew's
    environment where the shell has none, ~/.local/bin, ANFS_LIB from anfs's settings, and the
    loader over ~/.config.
  - install.sh writes nothing into the shell config. It no longer installs the login shell's
    package (`--no-shell` and ANFS_INSTALL_SHELL are gone), and it prints the optional
    `eval "$(anfs shell init <shell>)"` line.
  - Every tool finds lib/anfs one way: ANFS_LIB if set, else ~/.local/lib/anfs. That covers
    the preamble, the entry points, the git hook runner and its pieces, pcm's edges, pmm's
    provisioners, the package hooks and ppm's packages.sh.
  - The services read ANFS_LIB from anfs.env: anfsd and NATS through service.sh, the API's
    listener through listener.sh. A tool's run never exports it from the settings.
  - The library reaches the rest of core's tree only through ANFS_CORE_DIR: onboard's own
    package.yml, tool's columns.yml, the bus library through anfs_lib_dir.
  - `anfs bus status` shows the podman row only when pcm is installed.
  - AGENTS.md "Where the library is" says how, and that the installed anfs becomes the
    fallback once distro/ exists.
- **stack@fddf121**:
  - The rc files no longer loop over the bands. .zshrc and .bashrc eval `anfs shell init`;
    without anfs they source the library's shell.sh, and they warn if neither is there. zsrc
    reloads through the loader.
  - Every stack tool, the claude and `chorus` (now agm) hooks and settings, and the bitwarden,
    node-exporter and truenas hooks find the library through ANFS_LIB. None looks beside
    itself or in a sibling core.
- Not done:
  - The machine bootstrap in install.sh waits for distro/ and the tap.
  - Skills through a stable path: nothing to do on main. Skills already link through
    sources/core, and no versioned tree exists yet.
- Tests:
  - Core passes shell (new, 9), work, bash, hooks, tool, the src-* files, install-*, conf,
    service, listener, events, skill, definition, anfsd bus (with a new no-pcm test), inbox,
    agents, psm skills, rpc and report.
  - Stack passes zsh, bash, portable, `chorus` (`chorus`, check, brief, hooks, claude), claude
    hook and settings, bitwarden, node-exporter, oh-my-zsh, tsm and others.
  - Failures already present on main: onboard 3, settings 1/4/5, upgrade-leftovers 4/5,
    system 7, pcm-local-env 5, cim (iproute2, GNU stat), pikvm, ventoy 3/4. portable test 4
    (the cc alias) fails on main as well.
  - layering.sh is clean, with no allow lines.
  - The temp-HOME proof passed: `chorus check` (now agm's guard; main blocked, a worktree let
    through), `chorus brief`, the hook (pre-edit deny, session-start), `chorus show` and lint.
  - The live check on this Mac passed: a new zsh and a new bash login shell (anfs, dsm list,
    wsm ls, completions), anfs bus status, `chorus brief`.

Proposals (Claude, 2026-12-21), none decided:

1. `anfs setup` comes with distro/. Main has none; install.sh prints the line.
2. install.sh prints the line with the full path (`$HOME/.local/bin/anfs`), because
   ~/.local/bin may not be on PATH yet on macOS.
3. The loader's default bands keep 80-user and 90-local.
4. stack/images rails-dev and solana-dev get no shell package from install.sh any more. Add
   stack/bash to their packages (not edited).
5. A changed ANFS_LIB takes effect after `ppm install core/anfs core/nats core/anfsd`, which
   rewrites the units, and a new shell.

### Proposal: the distro step, the engine/CLI line (Claude, 2026-12-21)

Proposals 1 to 3 are superseded by the person's decision below (ppm stays whole in distro/; the
rename to `anfs package`, its inventory of 213 files and ~1638 lines, and the per-host move of
`~/.local/state/ppm` are not to be done; the person's layer is `rjm`, a later step). Proposal 4 is
revised in "Progress: the distro step". The original text:

1. **The engine** is everything `anfs package` needs to install from the anfs package format, in
   `distro/lib/anfs/package/`: list, show, deps, path, install, remove, prune, upgrade, software,
   category, check, implode; the trackers and `by:`; the hooks' API (`install_dep`,
   `user_message`, ...); the protected list it honours; its extension point (helpers packages
   add for their hooks, such as stack/ruby's `install_gem`). `anfs package` runs it.
2. **stack/ppm** is the `ppm` command, depending on anfs: everything `anfs package` does under its
   own name, plus the dotfile layer that is a person's, not the product's: `ppm file` (add, claim,
   reset, protect, unprotect), `ppm move`, `ppm cd` and its shell function.
3. **The consequence (layering):** once stack has packages/ppm, `ppm` is a stack term, so core's
   code names it nowhere (about 1600 lines today). Messages say `anfs package install ...`;
   `depends: [ppm]` goes; ppm's variables, settings (ppm.env into anfs.env), state
   (`~/.local/state/ppm` to `~/.local/state/anfs/package`, moved once on each host) and extension
   directory (`~/.local/lib/ppm.d/<pkg>` to `~/.local/lib/anfs.d/<pkg>/package`) are renamed; the
   toolkit API's `ppm.*` methods become `anfs.package.*`, so the ui and the vendored Ruby SDK
   follow (regenerated in anfs-io/sdk).
4. **Sources follow a ref** (item 6): a source entry in user.yml or system.yml takes
   `ref: <branch or tag pattern>`; core's shipped entry is `ref: release` (the newest `v*` tag,
   checked out detached), a developer's user.yml says `ref: main`. `anfs src update` fetches, then
   checks out what the ref names. `meta.anfs.min` is checked against the installed anfs's version
   at `anfs package install`.

**Decided:** (the person, 2026-12-21) ppm stays in anfs under its own name, moved into `distro/`
as the engine and command (no rename to `anfs package`, no ppm package in stack); this replaces
"ppm becomes a stack package". The person's own layer is a new stack package, `rjm`: a personal
package manager on the anfs package format, depending on anfs, installing into HOME, where anfs's
extensions install into their own folder. The same engine; the difference is the root.

### Progress: the distro step (Claude, 2026-12-21)

Merged on this Mac's main (not pushed): core@5bda822, stack@75bd1c3, homebrew-tap@c229231 (its
first commit, local main). Worktrees removed. Found: anfs-xk18t (cnfs's `cnfs` and rjayroach's
`pjm` still name `~/.local/lib/anfs`).

- **core/distro/**: `bin/anfs`, `bin/ppm`, `lib/anfs/`, `lib/ppm/`, moved (git mv) from
  packages/anfs and packages/ppm, which keep what goes in the home (settings, shell helpers, the
  hook pieces, anfs work, iso). ppm keeps its name.
- **The lookup**, in every entry script of core and stack, the harness hooks and settings, the git
  hook runner: `ANFS_LIB` when set, else `<prefix>/lib/anfs` beside the `anfs` on PATH, links
  followed until a prefix has one; `distro/bin/{anfs,ppm}` take their own path. No prefix is
  written anywhere. `~/.local/lib/anfs` and `~/.local/lib/ppm` are gone. anfs runs its own ppm;
  the hook runner and the launchd/systemd units name the installed library's `bin/anfs`.
- **`anfs setup`** (lib/anfs/setup.sh): what install.sh did after the prerequisites. `--sources`,
  `--repo`, `--as`, `--base`, `--dev` (this Mac's shape: `~/.local/bin/{anfs,ppm}` linked to the
  core checkout's `distro/bin`, `ANFS_LIB` in anfs.local.env).
- **install.sh**: the prerequisites as before, `brew install anfs-io/tap/anfs` (`--tap <dir>` taps
  a local copy first), then `anfs setup`. No shell config written.
- **The tap**: `Formula/anfs.rb` installs distro/ only (`bin.install`, `lib.install`, the release
  in `lib/anfs/VERSION`, so `$(brew --prefix)/lib/anfs` is the library); README.
- **The version**: `anfs --version`/`ppm --version` read `lib/anfs/VERSION`, else
  `releases/anfs/release.yml`. `ppm install` refuses a package whose `meta.anfs.min` is newer
  than the installed anfs, before anything changes.

Tests (named files and their neighbours, temp HOME): core's anfs, ppm, pmm (not e2e), pcm,
anfsd, nats, dsm, dvm, hrm, psm, rsm, vrm, wsm, podman suites green but the known ones (onboard 3,
settings 1/4/5, upgrade-leftovers 4/5, pcm-local-env 5) and runner 7 (31 bare `!` on main
already); system 7 now passes. Stack's touched packages green but what fails on main too
(1password and bitwarden vsm-plugin 1, obsidian docs 23 and init 13, ventoy 3/4, vsm files 2 and
init 13, portable 4, git onboard 14 of 25). Layering clean, no new allow lines (two install.sh
entries paid off).

The VM (distro-deb/deb, Debian 13 arm64, left running): `bash /src/core/install.sh --tap /tap
--sources /src` from a fresh disk, exit 0: Homebrew, yq and mise, the tap, `brew install
anfs-io/tap/anfs` (`/home/linuxbrew/.linuxbrew/Cellar/anfs/0.51.0-dev.2`), `anfs setup`: core and
stack linked, core/ppm and core/anfs, `anfs install system` (podman from apt, the skills linked).
Then `anfs --version`/`ppm --version` 0.51.0-dev.2, `anfs src ls`, `anfs src show core`, `anfs
package list` (9 packages), the rpc sockets active, `wsm ls`, `dsm --version`, completion for
anfs, ppm, dsm, wsm; `anfs package install core/vrm` and `remove`; core/pcm is the system stack's
(remove keeps it, said); `ppm install core/nats core/anfsd`: `anfs bus status` ok, anfs-nats and
anfsd units running. The first run found psm's hook needing `~/.local/bin` on PATH: `anfs setup`
puts it there for its run.

This Mac: rehearsed in a temp HOME first (the old install, then the switch), then the merge and the
switch in one command: core ff, `~/.local/bin/{anfs,ppm}` to core's `distro/bin`, stack ff,
`ANFS_LIB` in anfs.local.env, the repos on the old runner (core, stack, anfs-dev, events, runtime)
moved; then `ppm install -r core/ppm core/anfs` (the stale lib links gone, the rpc plist names
distro/bin/anfs). A new zsh and a new bash login shell: `anfs --version`, `dsm list`, `wsm ls`,
completion, `anfs bus status`, `chorus brief`, `ppm ls`.

#### Proposal: a source follows the release (revises 4)

None decided. The existing `ref:` (`anfs src set-ref`) is enough, no new key: `anfs setup` sets
`ref: v<version>` on core when the installed anfs is a release, and leaves it on the default
branch for a pre-release or `--dev`. A machine following main (this Mac) is a `--dev` machine.
`brew upgrade anfs-io/tap/anfs` then `anfs src set-ref core v<new>` moves both; a later step can
make `anfs src update` follow the formula's version by itself.


### Progress: extensions in their own folder (Claude, 2026-12-21)

On core main: 32c83e3 (the package root), 6ab1efa (a file another program reads, and what apt
pulled in, both found by the VM), 987d907 (anfs.env's documented default is the home). ppm keeps
its name and is the engine; its root is a parameter, `ANFS_PACKAGE_ROOT` (lib/anfs/paths.sh;
AGENTS.md "The package root"). `anfs setup` on a new machine writes
`ANFS_PACKAGE_ROOT=~/.local/share/anfs/extensions` into anfs.local.env before it installs core's
base; on a machine whose packages are already in the home it keeps the old layout, and says so.
Unset (this Mac) is the home, as before.

Tests (each file alone, temp HOME, XDG inside, PCM_* unset, `ANFS_TEST_UNSET=CLAUDE`): the new
`packages/ppm/tests/root.bats` 8/8; every ppm file but e2e; anfs's setup, setup-repo-layer,
setup-user-alias, system, xdg, stacks, shell, conf, config, settings, hooks, service, listener,
onboard, rpc, rpc-declared, pins, tool, bash, work, sources, isolation, anfs-work, shell-lib,
shell-events, cd, upgrade-leftovers, pcm-local-env, runner, callbacks, src-update, install-brew,
src-rename, src-show, affected, skill, report, manifest, link, files; anfsd's bus, inbox, agents,
anfsd; nats; dvm bus; pcm toolkit, packages, up, machine, sources; podman; psm and wsm; stack's
`chorus` claude/hooks/brief/check, claude settings/hook, zsh, bash, herdr install, obsidian
install, ruby default-gems, node-exporter, fnox wraps, oh-my-zsh, bitwarden (against this core).
Failing, as on main: settings 1/4/5, onboard 3, upgrade-leftovers 4/5, pcm-local-env 5, runner
7, config 17 (also fails on main here), work 13 (also on main). Layering clean, no new allow
lines.

The VM (extroot-deb/deb under ~/scratch/extroot-deb, Debian 13 arm64, fresh disk, left running;
tap from the branch by ~/scratch/extroot-tools/mktap; logs install.log, proof.log there):
`install.sh --tap /tap --sources /src` exit 0, `anfs setup` saying `packages root
~/.local/share/anfs/extensions`; no `~/.local/bin` at all; node, dsm, wsm, psm from a new shell.
`anfs package install core/pcm` without a terminal: "Software to install first: apt: podman
podman-compose uidmap passt dbus-user-session nftables aardvark-dns / brew:
dmno-dev/tap/varlock", exit 77, nothing installed; with `-y`: installed, its files only in the
folder (and `~/.config/containers/containers.conf.d/50-anfs.conf`, a link to the folder's, where
podman reads it: a container resolves host.containers.internal to 169.254.1.3); `pcm --version`
0.51.0-dev.2 from a new shell; `anfs package list`, `show`. `anfs package remove core/pcm`
without a terminal lists what goes ("And what only they brought: core/podman core/varlock",
the apt packages, "and 43 it installed with them", the brew formula), exit 77; with `-y`: the
folder's `find` and dpkg's installed list as before; the home's `find` as before but podman's
own `~/.local/share/containers` (its storage, from the container run: DATA, never removed).

This Mac (not migrated): rehearsed in a temp HOME (core installed the old way, then
~/scratch/extroot-tools/switch-root.sh; ~/scratch/extroot-tools/rehearse-switch.sh,
rehearse-2.txt). After the merge, new zsh and bash login shells: `anfs --version` and `ppm
--version` 0.51.0-dev.2, `dsm list`, `wsm ls`, completion (anfs, ppm, dsm, wsm),
`anfs bus status` (all ok but `link sapphire`, down before this), `chorus brief`, `ppm ls` (59 packages, in
the home), `anfs config get ANFS_PACKAGE_ROOT` = the home; `chorus check` and `dsm lint` as
before.

#### Proposal: the package root's layout (Claude)

None decided. Taken as the plain reading:

1. The folder is laid out like a home (`<root>/.local/bin`, `.local/lib`, `.config`), so a
   package needs no change and the lookups are one rule (home first, then the root). Shipped
   config is `<root>/.config/<tool>/<tool>.env`; the person's `<tool>.local.env` stays in
   `~/.config/<tool>` (anfs config set writes there).
2. The records are the root's (`<root>/.local/state/ppm`), so the folder is whole: delete it and
   nothing claims to be installed.
3. The bin reaches PATH through `anfs shell init` (after `~/.local/bin`, so yours wins) and the
   services' units (`anfs_service_path`: the rpc listener, nats, anfsd).
4. A file another program reads at a fixed place in the home (`PPM_HOME_PLACES`: ssh's
   config.d, podman's containers.conf.d, mise's conf.d, systemd's and launchd's) is linked from
   the home to the root's copy and recorded (`home:`). The alternative, a `home: true` on the
   package.yml entry, is more explicit but changes the format wsm shares.
5. Under a root a remove also takes what only it brought (a dependency nobody else asks for),
   and the distro's packages its install pulled in, each only when removing it takes nothing
   else. Units a hook enabled and `/etc/subuid` are the hook's to undo, as before.
6. The system stack no longer installs pcm, podman or varlock: `anfs package install core/pcm`.
7. The person's layer (`anfs setup --repo`) installs into the home (its own run with the root
   set to `~`) until rjm; `ppm file` is refused under a root (64).
8. Follow-up for stack: hooks that write `$HOME/.local/bin` should use `$BIN_DIR` (ppm sets it to
   the root's bin); stack/claude's hook and agm's fall back to `~/.local/bin/{wsm,dsm}` after
   PATH, which is fine.
9. The stack plan's own software step (`anfs install core/system`) still installs without the
   new ask: `anfs setup` is the consent there.

#### Proposal: this Mac's switch-over (Claude)

None decided; for the person to run when it suits (core's layers only; stack's after the stack
sweep in 8, since stack/claude's settings name `~/.local/lib/wsm.d/claude/hook`):

1. `bash ~/scratch/extroot-tools/rehearse-switch.sh` (a temp HOME, nothing of yours touched).
2. `bash ~/scratch/extroot-tools/switch-root.sh -n`, then without `-n`: for each `core/*`, the
   home's links go, it is installed under `~/.local/share/anfs/extensions` with `-c -s` (no hook,
   no software), its record keeps who asked and what software it brought; then
   `ANFS_PACKAGE_ROOT=~/.local/share/anfs/extensions` is written and core/anfs, core/nats and
   core/anfsd are installed again there (`-r`: the units' PATH and pinned binaries; the bus
   restarts).
3. A new shell: `anfs --version`, `ppm ls`, `anfs bus status`, `chorus brief`.

**Decided:** the person, 2026-12-22: no `rjm` (nor any separate personal package manager). A
person's packages live in their own account's `<user>/.anfs` like any organisation's resources
(GitHub's users and organisations share one namespace; anfs-pydub): for the person,
`rjayroach/.anfs` with their nvim and tmux layers and personal packages, over stack's by source
priority; a clean install is `anfs src add rjayroach` and an install (a personal stack, if wanted).
ppm stays the engine, as decided. Noted with it, not decided:
- what anyone else could use goes to stack, not a personal `.anfs`;
- open: the priority between a person's source and an organisation's when one must win (a
  security setting on a joined host);
- a person's packages never go in an organisation's `.anfs`; their person record does;
- open: whether a personal `.anfs` is public or private;
- with no "personal" tool beside it, `anfs package` alone could later replace the ppm name (not
  proposed now).

## Log

### 2026-12-24

- extensions@032fc1a: anfs/beads deleted, superseded by dsm (the person, 2026-12-25); it was never installed, and nothing named it but dsm's FORMAT.md comparison and the 0.51 release notes, kept as the record
