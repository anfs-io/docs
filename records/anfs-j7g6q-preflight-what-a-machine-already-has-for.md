---
type: item
id: anfs-j7g6q
title: "Preflight: what a machine already has, for developers, novices and the installer"
kind: idea
state: draft
unit_id: 4s0uotm6r0
tags: [fleet, opening-night]
name: dusk
created_at: "2026-12-21T10:44:10+08:00"
generated: {by: claude-code, at: "2026-12-21T10:44:03+08:00"}
---
# Preflight: what a machine already has, for developers, novices and the installer

The person, 2026-12-21, thinking of adoption: install.sh is copy, paste and go, and it does not
look at what the machine already has, before or after install. Today it handles one case
(Homebrew owned by another user: used without writing to it). The rest is unchecked: Docker beside
the podman we add, Tailscale already logged in to the person's own tailnet, a password manager we
do not install (Apple's, Google's) or none, and so on.

## Three audiences, one check (Claude, 2026-12-21, proposed)

| Audience | Wants | Sees |
|---|---|---|
| A developer | to know what is there, what we add, and why | everything, each with its reason ("Docker found; we add podman because ...; they coexist") |
| A non-technical person | it to work | only what needs their decision, in plain words |
| The system | to install correctly | machine-readable results the installer acts on (skip, adopt, stop) |

## Three kinds of finding

1. **Blocks the install:** cannot write where we must (Homebrew owned by another user without
   shared access, no admin rights for prerequisites), an unsupported OS or CPU, too little disk.
   The installer stops before it changes anything.
2. **Works now, causes trouble when operating:** Tailscale on the person's own tailnet (dvm's
   joins assume ours: adopt by switching accounts or sharing a node), our ports taken (47100 for
   the toolkit API, 47222 for NATS), Docker's socket beside podman's Docker-compatible one, the
   person's own dotfiles where ppm would link ours, another `mise` or `nvm` managing the same
   languages. The install goes on; each is an "adopt or change" choice, kept as a setting.
3. **Advice and choices:** Docker present; no password manager, or another one (1Password is a
   stack choice, not core's: check that core's secrets handling works with none, or with the
   system keychain); which stacks to install at all.

## The shape

- `anfs preflight` before install (install.sh runs it first) and the same checks afterwards as a
  doctor (`anfs check`), since a machine changes after install too.
- **Each package declares its own checks** (podman's knows Docker, stack's tailscale knows other
  tailnets, stack's 1password knows other password managers); core runs those of what is
  installed or about to be and names none (the layering rule; pieces as hooks in `anfs.d`).
- **Each package states in one line why it is installed:** the developer's "why", and docs.
- **What to do on a conflict is policy:** adopt, skip or replace, set per machine, with a safe
  default.

## Evaluation (started 2026-12-21)

An inventory of what our install assumes, package by package (what it installs, what it would
collide with), and how careful installers check first (`brew doctor`, rustup, the Determinate Nix
installer's planner, Docker Desktop against podman, devbox). Its item links here when filed.

Filed as [anfs-pkhqf](anfs-pkhqf-evaluate-what-anfs-s-install-assumes-and.md): the inventory, the practice and seven recommendations.
