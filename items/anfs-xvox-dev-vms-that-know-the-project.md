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

## Sequencing (the person, 2026-12-16)

**Decided:** after cnfs's conversion to chorus, this is next, for LGAT's Solana work. Order:
0. **The VM bugs found by the Debian ui trial (anfs-c0gi's Log)** as a batch first: anfs-njkz,
   anfs-l64j, anfs-5if9, anfs-fn05, anfs-p81v, anfs-2y2l, anfs-zwoc. Two of them report success on
   failure (p81v, 2y2l): a dev VM must not be built on tools that lie about it.
1. **Solana on arm64 Linux:** the Mac's guests are arm64; check whether Agave ships aarch64 Linux
   releases or needs a source build (slow once, then baked into the image); x86 under emulation is
   too slow for `solana-test-validator`. Likely what sank the first attempt: confirm from its notes.
2. **Detection** (`meta: detect`, `Anchor.toml` → a solana package) and **an image per stack**
   (`from: debian-13` plus the packages; snapshots for the before-agent state). Linux guests only
   (a macOS guest has no containers). Budget memory/disk; forward 8899/8900 (and the tailnet trick,
   anfs-c0gi option B, for the phone).
3. **Credentials carried, not copied**, before any mainnet work: devnet/test keypairs may live in
   the guest; **mainnet keys never enter it**, above all with an agent inside (devvm's proxy model).

## Log

### 2026-12-16

- (claude-code) Done in core and stack main: anfs-p81v, anfs-bt32, anfs-2y2l, anfs-5if9,
  anfs-njkz, anfs-l64j, anfs-x8pq; anfs-fn05 fixed, not yet seen on a guest; anfs-zwoc open. The
  fresh-guest run (`~/scratch/vm-bugs`, no workarounds) got through the toolkit (no `._` files,
  `su -l -c anfs` found the tools, yq found) and then failed loudly and truthfully: core/nats and
  core/anfsd `failed` (no XDG_RUNTIME_DIR under su -l: fixed since in core 8866639), the step exit
  1. It went no further: mbp2's disk filled (311 MiB free) and qemu paused the guest
  (anfs-f73n); the guest was removed. Step 0's end-to-end check is still to do, on a host with
  room (~6 GiB for the guest).
- (claude-code) Step 0's end-to-end check passed after the disk was freed: a fresh `vm-bugs/bugs`
  (core/debian-13, `sources: host`, lingering, then `su -l pmm -c 'anfs install chorus -y'`, no
  other workaround) installed all 15 resources, exit 0: no `._` files, the tools and yq on a
  non-interactive login's PATH, the bus and anfsd running (`anfs bus status` all ok), the user's
  D-Bus started by core/podman (cgroup manager systemd), the ui built and running, its Overview
  "Bus connected" (anfs-zwoc, core 5de32be). The guest was removed.
