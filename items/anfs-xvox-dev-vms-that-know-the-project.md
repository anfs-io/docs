---
type: item
id: anfs-xvox
title: "Dev VMs that know the project: credentials carried in, tooling detected"
kind: idea
state: draft
unit: machines
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T02:20:55+08:00"}
---

# Dev VMs that know the project: credentials carried in, tooling detected

## Spec

**The person's idea, 2026-12-16,** after devvm (devvm.dev: MIT, a CLI over Lima, one VM per
project; heard on Syntax). Not designed.

What devvm does (its docs, 2026-12-16):
- **Credentials never enter the VM.** Agent logins (`devvm agent login claude|codex`) and secrets
  (`devvm secret set|use`) live on the host; the VM gets placeholders and a per-VM proxy injects
  the real values into requests to the allowed hosts (api.anthropic.com, github.com). Agent
  settings are copied in each launch with secrets redacted; skills mounted read-only; git identity
  copied; `.git` hooks and config locked against the VM; network tiers (allowlist by default).
- **Detection.** A new VM gets the toolchains the folder's files call for (package.json,
  pyproject.toml, Cargo.toml, go.mod, version files, devcontainer.json, Nix on request), as
  shared read-only tools run by mise.

For anfs (pmm projects already mount a folder and the host's sources, and provision with steps):
1. **Detection as package metadata.** A package says what it is for: `meta: {detect: [Gemfile,
   .ruby-version]}` (stack/ruby), `[config/application.rb]` (stack/rails), `[Anchor.toml]` (a
   solana package), `[package.json]` (stack/node). `ppm detect [dir]` lists what a folder calls
   for (`ppm list --all --meta detect`, then globs); mise's `.tool-versions`/`mise.toml` too.
   Then a pmm machine for a project (`pmm.yml`, or `pmm run --project .`) installs them through
   the `anfs` provisioner (`packages:`), and the same works on the host and in a container.
   Use cases: LGAT's Solana VM (tried, failed: the first test), LGAT's Rails backend.
2. **Credentials carried, not copied.** Short of devvm's proxy: forward what can be forwarded (the
   ssh agent; `fnox` resolving on the host and passing values per command); the proxy model
   (placeholders in the guest, injection at the edge for the hosts allowed) is the safe design for
   agents and fits pcm's edges and vsm's names. A plan of its own (secrets unit) when we get there.
3. **Images per stack.** A detected set can become an image (`from: debian-13` plus the
   packages), built once, so a project's machine is up in seconds; snapshots (which devvm lacks)
   for the before-agent state.

Compare when designing: devvm's devcontainer.json support (a standard others read), its
read-only shared toolchains, and its network allowlist for agents.
