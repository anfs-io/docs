---
type: item
id: anfs-vlxf0
title: "Evaluate: what anfs is before it is packaged: the product, machine management, and content"
kind: idea
state: draft
unit: setup
needs: person
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T11:42:34+08:00"}
---

# Evaluate: what anfs is before it is packaged: the product, machine management, and content

What anfs is, part by part, before [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md)
packages it. The inventory, the dependencies and the install shape are in
[the research](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.research.md). Everything below is
proposed (Claude, 2026-12-21).

## Spec

The person, 2026-12-21: packaging anfs as a Homebrew tap "reframes in my mind just what the heck is
ANFS". Some of it is really anfs (the core tools, the bus, devices, spaces); some grew from the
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
API and the ui, and the contracts adapters plug into (chorus and the harness adapters are its
extensions). Machine management (ppm, install.sh's Homebrew and mise setup, pmm, cim, tsm, vsm) is
a second product family that consumes anfs, and stack's shells, editors, languages, keys, password
managers and tailnet settings are content, a person's or an organisation's. The intuition is right,
with one correction: ppm is not a leftover, it is how all of the product is installed today (every
tool sources `$HOME/.local/lib/anfs`, extensions are ppm's links, PATH comes from stack's shell
package, the ui builds from the checkout). So the first work is not the tap but making core
relocatable and free of ppm and of stack; the tap then holds about 20 of some 100 definitions. bj4pp's
first slice (runtime on goreleaser, cosign, the anfsd .deb) does not depend on this and can go now.

### The table

| Part | Class | Today | Packaged |
|---|---|---|---|
| anfs, wsm, dsm, hrm, dvm, rsm, vrm, psm, iso, lib/anfs | product | ppm links into `~/.local` | formula `anfs`, prefix |
| nats, anfsd | product | ppm hook fetches pins into `~/.local/share` | nats-server (homebrew-core), formula `anfsd`; services per user |
| core/ui | product | built from the checkout by pcm | a published image, a vrm part |
| core's skills, stacks/system, images, isos, docs | product (definitions) | a cloned source | the built-in source, `share/anfs` |
| pcm (+ podman, varlock) | product for the ui; own product | ppm | in `anfs` (Q3) |
| chorus, harness adapters, project-eval | extension (stack) | ppm links, hooks into `~/.claude` | stack, opt in; chorus a formula later |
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
4. **Stack splits in three.** (a) `stack`: extensions (chorus, the harness adapters without the
   harness installs, builders' skills, the chorus stack, the services catalog for now); (b) a
   content source (shells, editors, languages, gh, ssh, password managers, agents to install,
   onboard-*), which the person's own source layers over; (c) `cim` with its images and containers.
   Recommendation: yes; names in rec 9.
5. **The tap and the .deb.** Tap: `anfs` (source-built, prefix only, `depends_on` bash, yq, git,
   gum, nats-server, podman, varlock; `caveats`: run `anfs setup`), `anfsd` (built from runtime's
   tag), later `ppm`, `pmm`, `chorus`. .deb: anfsd now (bj4pp rec 4); `anfs` when Debian's `yq`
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
