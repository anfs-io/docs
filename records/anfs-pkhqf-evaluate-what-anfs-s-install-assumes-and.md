---
type: item
id: anfs-pkhqf
title: "Evaluate: what anfs's install assumes, and how careful installers check first (preflight)"
kind: idea
state: draft
unit_id: 4s0uotm6r0
needs: person
tags: [fleet, opening-night]
name: bottle
created_at: "2026-12-21T10:53:39+08:00"
generated: {by: claude-code, at: "2026-12-21T10:52:00+08:00"}
---

# Evaluate: what anfs's install assumes, and how careful installers check first (preflight)

The evaluation [anfs-j7g6q](anfs-j7g6q-preflight-what-a-machine-already-has-for.md) asked for.
The inventory, package by package, and the practice table are in
[the research](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.research.md). Everything below
is proposed (Claude, 2026-12-21).

## Spec

The person, 2026-12-21 (through anfs-j7g6q): "install.sh is copy, paste and go, and it does not
look at what the machine already has, before or after install." Asked: (1) an inventory of what
anfs's install does and assumes, package by package, and what it collides with on a machine that
already has things; (2) how careful installers check first and explain; then a recommendation for
the check contract, `anfs preflight` / `anfs check`, the output per audience, the first ten checks,
adoption for Tailscale and Docker, and whether install.sh shows a plan first. Focus: gaps and lift.

## Plan

### Verdict

We are closer than the item assumed: anfs already has a planner (anfs install's plan and confirm,
ppm's link planner that refuses before touching anything, `ppm install -n`), onboard's
detect/propose/apply with `--check` and JSON Lines, and a receipt in pieces (the bootstrap record,
each package's own records). What is missing is a check that runs before anything is installed,
a reason per package, and one place that puts them together. Four silent hazards matter more than
the rest: an Intel or Rosetta Homebrew at `/usr/local` is not seen (install dies after Homebrew's
own installer), stack/zsh's `~/.zshenv` sets ZDOTDIR so an existing `~/.zshrc` simply stops being
read, `tsm join` on a machine logged in to the person's own tailnet reconciles our config onto their
node, and stack/ssh appends its `Include` to the end of `~/.ssh/config`, inside the last Host block.
Lift the nix-installer's action model (do, undo, state) and rustup's "found yours: adopt?"; adopt no
tool.

### The table

| Area | They | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Plan before change | Homebrew, rustup, nix-installer print it and wait | anfs install prints and confirms; install.sh passes `-y` (setup) | small | lift | show the whole plan once, in install.sh, before the first sudo |
| Receipt and uninstall | nix-installer: one JSON receipt, uninstall reverts completed actions | bootstrap record + per-package records; `anfs implode --all` (setup, anfs-el2p) | small | lift | one readable receipt from the records we already keep |
| Check per thing, with a reason | brew doctor, flutter doctor, mise doctor | onboard's `_detect`; tsm doctor planned (anfs-4y7p) | medium | lift | the same shape for every package, not only onboard steps |
| Adopt what is there | rustup adopts Rust; stow `--adopt` | bash moves rc aside; git adopts ~/.gitconfig; pcm records an existing podman machine | medium | lift | zsh, cli, ssh, tailscale, 1password do not |
| Graded, machine-readable results | chezmoi ok..error, mise `--json` | JSON Lines items `{item,status,detail}` (cli unit) | small | lift | add a grade and a fix; the installer reads it |
| Coexist by selector | docker contexts, `tailscale switch` | `alias docker=podman`; join assumes one tailnet | medium | lift | a context and a switch, never an alias or a takeover |
| Nix-based envs (devbox, devenv) | install Nix themselves | mise | none | ignore | no check model to take |

### Ideas to lift

1. The action model: every change install.sh and ppm make is an action with a description, an
   undo and a state; `plan` prints them (text, `--json`); the applied plan is the receipt (setup).
2. rustup's adoption prompt: "found X at Y; we can use it / add ours beside it / stop" (setup).
3. mise's PATH-shadowing check, generalised: a tool we install is shadowed earlier on PATH (core).
4. Graded results with an inline fix and chezmoi's exit rule (1 only above warning) (cli).
5. Tailscale's fast user switching as the adoption path for a person's own tailnet (stack/tailscale).
6. Docker contexts as the coexistence path for Docker Desktop and OrbStack (core/podman).

### Our distinct ground, and where we are behind

Ours: install and remove are one model across brew, casks, mise, apt and links, with a per-package
record, and the link planner already refuses before it changes anything; onboarding is declared
by packages and run by a core that names none. Behind: no check before install (we find a conflict
by stopping in the middle), no "why" per package, no single receipt to show the person, and several
packages that take over a shared path (an alias, ZDOTDIR, ssh's IdentityAgent) where practice uses
a selector.

### Risks

A preflight that grows into a second installer (keep it read-only, and the checks in the packages);
false alarms that teach a novice to say yes to everything (grade carefully: advice is never asked);
checks that need network or sudo (a preflight never asks for sudo; it says what will). Core already
names fnox and 1Password in nats's bus.sh and pcm's runtime.sh/edges.sh: debt, not precedent.

**Needs the person:**

1. The check contract: a package declares its checks in `package.yml` under `meta.checks`
   (name, grade it can give, one line of why, the phase: before, after, both), implemented as a
   function in its `install.sh` (`check_<name>`, as onboard's `_detect` steps are), and a
   top-level `why:` line per package (the developer's reason, shown in plans and docs). Options:
   meta key + install.sh function / a hook directory `~/.local/lib/anfs.d/<package>/checks/` /
   both. Recommendation: meta key + install.sh function, because a check must run before the
   package is installed (anfs.d exists only after it is linked); anfs.d stays for runtime hooks.
2. One command or two: `anfs check` with `--before <stack|package...>` (preflight, run by
   install.sh against core/system and the shell package, from the source checkout) and with no
   argument after install (the doctor over what is installed). Recommendation: one command, two
   modes, no separate `anfs preflight` (no aliases in the foundation phase).
3. Output per audience: developer `-v` (every check, its grade, its why, what we add and why);
   novice default (only what needs a decision, in plain words, no tool names, the onboarding text
   rules); `--json` JSON Lines `{"item","grade":"ok|info|advice|trouble|blocks","why","fix","choice"}`
   with exit 0 ok/advice, 1 trouble, 69 blocks (the existing unsupported code).
   Recommendation: yes, as written.
4. The first ten checks (owner in brackets): (1) Homebrew prefixes incl. `/usr/local` and a
   second (Rosetta) one [core/ppm]; (2) OS version, CPU, free disk [core/anfs]; (3) every link
   target ppm would make that is a plain file or a foreign link, with the file named [core/ppm,
   from `anfs_link_plan`]; (4) existing `~/.zshrc`/`~/.zprofile` the ZDOTDIR move would stop
   reading [stack/zsh]; (5) ports 47100, 47222, 47223, 9292 in use [core/anfs, core/nats, core/ui
   via pcm]; (6) Docker Desktop / OrbStack / colima, and a `docker-compose` that `podman compose`
   would pick [core/podman]; (7) version managers beside mise (nvm, asdf, pyenv, rbenv) and tools
   shadowed on PATH [core/ppm]; (8) Tailscale: installed variant (App Store / Standalone /
   tailscaled) and the tailnet logged in [stack/tailscale, the start of `tsm doctor`, anfs-4y7p];
   (9) `~/.ssh/config` ending inside a Host/Match block, and an ssh agent already set
   (`IdentityAgent`, `SSH_AUTH_SOCK`) [stack/ssh, stack/1password]; (10) apps a cask would refuse
   (1Password.app, Tailscale.app not installed by brew) [core/ppm, generic over `cask:`].
   Recommendation: these ten, in this order.
5. Tailscale adoption, when the machine is on another tailnet: never reconcile onto it; offer
   (a) add our tailnet as a second account (`tailscale switch`), (b) share this one node into
   ours, (c) skip. Kept as a per-machine setting (`TSM_ADOPT=switch|share|skip`, default ask, and
   skip with no terminal). Recommendation: yes; and `tsm join` refuses `cmd_set` when the logged-in
   tailnet is not the config's (a bug-sized fix, item proposed below).
6. Docker adoption: drop `alias docker=podman`; when Docker or OrbStack is present, add a
   `podman` docker context instead and leave theirs active; when absent, keep today's behaviour;
   pin `podman compose` to podman-compose for pcm (`PODMAN_COMPOSE_PROVIDER`). Recommendation: yes.
7. Should install.sh show a plan first (Nix-installer style)? Options: (a) a plan, then RETURN
   at a terminal, `-y` and no TTY say so and go on; (b) also a JSON plan (`--plan`) and the
   receipt written as the plan with states. Recommendation: (a) now, from preflight's results and
   anfs install's existing plan without `-y`; (b) once the action model (lift 1) exists.

### Follow-ups proposed (not filed)

- plan, setup: `anfs check` and the check contract (recommendations 1-4).
- bug, setup: Homebrew at `/usr/local` not detected (`PPM_BREW_PREFIXES`).
- bug, stacks: stack/zsh's ZDOTDIR silently drops an existing `~/.zshrc` (move aside or source it, as bash does).
- bug, stacks: stack/ssh's `Include` appended inside the last Host block (insert it first).
- bug, stacks: `tsm join` reconciles onto another tailnet (recommendation 5).
- idea, stacks: podman beside Docker by a context, not an alias (recommendation 6).
- task, setup: install.sh shows the plan before the first change (recommendation 7a).

### Sources

In [the research](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.research.md), all read 2026-12-21.

**Decided:** (the person, 2026-12-21) Intel Macs are not supported (Apple drops them in macOS 28);
anfs on macOS is Apple silicon only. A Homebrew at `/usr/local` on Apple silicon (a Rosetta copy)
is a finding to report, not a prefix to support.

**Decided:** (the person, 2026-12-21) the rest of these recommendations are deferred; nothing is
filed from them for now.

A Homebrew path and where preflight goes with it: [anfs-bj4pp](anfs-bj4pp-evaluate-goreleaser-a-homebrew-tap.md) (checks in `anfs setup`, the same after either path).

What anfs is, part by part, before it is packaged: [anfs-vlxf0](anfs-vlxf0-evaluate-what-anfs-is-before-it-is.md).
