---
type: item
id: anfs-xvox
title: "Dev VMs that know the project: credentials carried in, tooling detected"
kind: idea
state: draft
unit_id: vyc5p2ov6a
tags: [security]
name: biscuit
created_at: "2026-12-16T02:20:55+08:00"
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

**Decided:** after cnfs's conversion to format 2, this is next, for LGAT's Solana work. Order:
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

- (claude-code) **Step 1's blockers fixed on mbp2, unpushed** (core@7ec1437, stack@20a4602):
  anfs-eokn (ppm install exits 1 on a failed package: ppm 0.12.1), anfs-i7hy (a machine with
  volumes gives its user the host's uid at first boot: pmm 0.10.0), anfs-bc22 (a `from:` image's
  `build.disk` grows its overlay: pmm 0.10.1), anfs-l80q (stack/solana 0.2.0 pinned: Agave 4.1.2,
  cargo-build-sbf 4.1.0, Anchor 1.2.2, in agave-install's layout with version.yml; stack/txtx
  0.1.0). Verified here: a `from: debian-13` child with `build.disk: 30G` built in 20 s with a
  30G root, and a machine on it with `./work:/workspace` came up as uid 501 and wrote the
  volume. The real Solana build was not run here. Agave is 4.1.2, not the spike's 4.5.0: it is
  Anchor 1.2's recommended Solana (avm's anchor-solana-map), so avm's `anchor` proxy finds the
  version it wants active and needs no `[toolchain] solana_version`; a project that pins another
  needs that Agave built (`SOLANA_AGAVE_VERSION=<v> ppm install -r stack/solana`).

  **Proof for sapphire-main, after the push** (fresh VM, nothing by hand):

  ```sh
  anfs src update && ppm upgrade          # core >= 7ec1437, stack >= 20a4602; ppm 0.12.1, pmm 0.10.1
  mkdir -p ~/scratch/solana-proof/{work,provision} && cd ~/scratch/solana-proof
  printf 'sources: host\npackages: [stack/solana]\n' > provision/solana.anfs
  cat > pmm.yml <<'YML'
  name: solana-proof
  machines:
    sol:
      image: debian-13
      cpus: 8
      memory: 12288
      disk: 80G
      volumes: ["./work:/workspace"]
      provision:
        - anfs: provision/solana.anfs
  YML
  pmm validate && time pmm up sol; echo "exit $?"   # ~2 h; 0, and nonzero if a package fails
  pmm exec sol -- bash -lc 'id -u; touch /workspace/.p && rm /workspace/.p && echo writable; df -h /'
  pmm exec sol -- bash -lc 'solana --version; cargo-build-sbf --version; avm --version; anchor --version; cat ~/.local/share/solana/install/active_release/version.yml; agave-install list'
  pmm exec sol -- bash -lc 'cd /workspace && anchor init demo --no-install --no-git && cd demo && anchor build && ls -l target/deploy'
  ```

  Expect uid 501, solana-cli 4.1.2, cargo-build-sbf 4.1.0, anchor-cli 1.2.2 through the plain
  `anchor` (the proxy, ~/.avm/bin), version.yml `channel: v4.1.2`, and `target/deploy/demo.so`
  on the host in `work/demo`. Then the image, for reuse (pmm supports it now: `from:` plus
  `build.disk` plus an `anfs` step; local, not in a source, until anfs-pib0):

  ```sh
  d=~/.config/pmm/machines/images/solana-dev; mkdir -p $d/provision
  printf 'sources: pushed\npackages: [stack/solana]\n' > $d/provision/50-solana.anfs
  cat > $d/image.yml <<'YML'
  description: debian-13 with stack/solana (Agave 4.1.2, cargo-build-sbf 4.1.0, Anchor 1.2.2)
  from: debian-13
  build: {cpus: 8, memory: 12288, disk: 80G}
  machine: {size: large}
  YML
  pmm image validate solana-dev && time pmm image build solana-dev   # ~2 h, once
  cd ~/scratch/solana-proof && yq -i '.machines.sol2 = {"image": "solana-dev", "disk": "80G", "volumes": ["./work:/workspace"]}' pmm.yml
  time pmm up sol2      # seconds; the user becomes uid 501 at first boot, its home chowned
  pmm exec sol2 -- bash -lc 'cd /workspace/demo && anchor build && echo ok'
  pmm remove -y sol     # when done; sol2 and the image stay for LGAT
  ```

  `sources: pushed` for the image: its key is then the step file alone (stable), where `host`
  would make it stale at any commit in any source; neither follows stack/solana's version, so a
  new pin needs `pmm image build -f solana-dev` (anfs-pib0, filed: the key should follow the
  packages).

  **What LGAT's `lgat/machines/lgat-solana/machine.yml` should change** (LGAT's session owns it):
  drop every `bash -ic` (plain `bash -lc`, or a step: stack/bash 0.3.0); drop the uid workaround
  and recreate the machine (`pmm remove`, `pmm up`: the uid is set at first boot only, pmm 0.10);
  replace the hand-written Solana steps (TMPDIR off /tmp, jq, `cargo install cargo-build-sbf`,
  calling `~/.avm/bin/anchor-1.2.2`) with one `anfs` step `{sources: host, packages:
  [stack/solana]}` (`stack/txtx` only if runbooks are wanted), or `image: solana-dev` once built;
  `disk: 80G`; keep the volumes and the socat forwards to 10.0.2.2:8899/8900 (surfpool on the
  host); no `[toolchain] solana_version` in Anchor.toml (or `"4.1.2"`); the spike's
  releases/4.5.0 can go.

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
- 2026-12-16: **Proof passed on Sapphire** (sapphire-main; logs in its ~/scratch/solana-proof/): fresh `pmm up sol` 0 in 20m44s, uid 501 and /workspace writable, 79G root; after stack/solana 0.2.1 (env band, anfs-bmyo) and 0.2.2 (agave-install config.yml, anfs-geo0): solana-cli 4.1.2, cargo-build-sbf 4.1.0, anchor 1.2.2 via avm under plain `bash -lc`, `agave-install list` 4.1.2 (current); `anchor build` of a demo 0 in 4m59s (demo.so on the host). Image `local/solana-dev` (arm64 6add8f578717) built 0 in 20m14s; `pmm up sol2` on it 0 in **19 s**, `anchor build` there 0 in 5m17s. sol removed; sol2 and the image kept for LGAT. The image is local to Sapphire (~/.config/pmm) until anfs-pib0 (its key and a source home).
- 2026-12-16: **LGAT switched** (solana-spike): lgat-solana on `image: solana-dev` (lgat@42c073c), `anchor build` of LGAT's chain 0 in 175 s with plain `anchor` on /workspace, uid 501, roles on surfpool ok, snapshot `baseline`. lgat@42c073c is on Sapphire, not pushed (pushes go through sapphire-main).
