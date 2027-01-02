---
type: item
id: anfs-6do3
title: "pmm: an ISO image whose installer reads an answer file (Proxmox's auto-install)"
kind: task
state: done
closed_at: "2026-12-17T19:32:59+08:00"
unit_id: vyc5p2ov6a
created_at: "2026-12-17T14:05:30+08:00"
generated: {by: claude-code, at: "2026-12-17T14:05:18+08:00"}
---

# pmm: an ISO image whose installer reads an answer file (Proxmox's auto-install)

From anfs-whxu (the Proxmox lab, decided 2026-12-17): proposed pmm addition, see that item's research file for the detail.

Was needed from the person: a build and test on the Ryzen box (node2). Done 2026-12-17, below.

## Log

- 2026-12-17: first real build on node2 (Ryzen, Debian 13, kvm nested), four runs, four fixes:
  prepare-iso wrote its temp files beside the read-only ISO (`--tmp`, core ec7a7db, pmm 0.16.1);
  its output was captured as the ISO's path (to stderr, c58d266, 0.16.2); ssh sent the host's
  locale and perl's warnings leaked into test.sh (LANG/LC_* unset, db7551b, 0.16.3); the guest
  agent cannot run on a build or test boot (no channel: test.sh checks enabled, stack 3e9aec3).
  Then PASS: build 33e76569bfe09f40, installed in 130 s, built in 251 s, test.sh 14/14, no locale
  lines. Checked: DISK=vda, the locked root password (`!`), nested /dev/kvm in the guest, local
  and local-zfs. Not covered by bats yet: the four fixes (a follow-up). Next: the 3-node lab
  (anfs-whxu).

### 2026-12-17

Landed: core@264184f (core/pmm 0.16.0), stack@f9d594b (images/proxmox, the ISO pinned).
**Not built or booted** (this host is an arm64 M1: no amd64 KVM, no nesting); `pmm image validate
proxmox` passes (0 errors; the warning: an amd64 host builds it).

- **pmm's Proxmox route** (`lib/pmm/proxmox.sh`): `distro: proxmox`, `answer.toml` (`${VAR}`s as
  any answer file) and pmm's own `defaults/proxmox-first-boot.sh` rendered; `proxmox-auto-install-
  assistant validate-answer` and `prepare-iso --fetch-from iso --on-first-boot` (natively when
  installed, else in a throwaway podman or docker `debian:trixie` with Proxmox's repo, its
  archive key checked by sha512) make a derived ISO, cached in `~/.cache/pmm/proxmox/<key>.iso`
  (key: the ISO's pinned sum, the rendered answer, the rendered script). It boots as a CD
  (`-boot order=d -no-reboot`); answer.toml's `reboot-mode = "power-off"` ends the install. The
  first-boot script is in the build key. validate: amd64 only, answer.toml parses,
  `[first-boot] source = "from-iso"` required; an arm64 host, and no assistant or container
  runtime, are warnings.
- **The first boot** (`[first-boot]`, `network-online`): enterprise repositories off,
  pve-no-subscription and ceph-squid no-subscription on, `sudo` and `qemu-guest-agent`, the user
  `pmm` with the image's key and passwordless sudo, and `pmm-proxmox-net.service` (also run then):
  at every boot vmbr0 on DHCP over the first ethernet NIC, every other NIC on DHCP, the
  installer's pinned `.link` names removed. Added beyond the research: a machine's NICs differ
  from the build's (MACs, slots, names), so vmbr0's bridge-ports would name a NIC it lacks.
- **stack/images/proxmox**: `iso.amd64: proxmox@9.3-1` (stack's `proxmox` entry, release pinned
  `cc4fc97b...`, from Proxmox's SHA256SUMS), ZFS raid0 on `vda`, root's password locked
  (`root-password-hashed = "!"` unless `user.password_hash`), `provision/10-node.sh`, `test.sh`
  (PVE services, `pvesh get /version`, repos, vmbr0 dhcp, sudo, agent, `/dev/kvm`). Its README
  has the lab's `pmm.yml` (pve1-3, `nested: true`, `disks: [{name: osd, size: 64G}]`, `mgmt` nat
  and `ring` isolated with fixed addresses, `node.sh`), the cluster and Ceph commands.
- Tests (temp HOME, `ANFS_TESTS_PMM_PCM=1`, named files): image-build (the route with a stub
  assistant: ISO made, cached, booted as a CD; the key), image-validate (amd64 only, first-boot
  required, TOML), image-sources: pass. The qemu stub ends an install on `-no-reboot` too.

**To check on the first real build** (what could not be tried here): Proxmox's installer
accepting `root-password-hashed = "!"` (if refused: set `user.password_hash`); `reboot-mode`;
the disk being `vda`; the serial `install.log` (the installer draws on VGA: `--console` or a
VNC display to watch it); the first boot finishing within `timeouts.ssh` (900 s); vmbr0 coming
up on the lab's NICs; `pvecm add --use_ssh` needing root keys between nodes (README).

## Steps for the Ryzen Linux box (amd64, Debian 13)

1. Push first, from this Mac: core and stack (`anfs src push core stack`, or git push in each):
   the box installs from origin.
2. Tailscale: `curl -fsSL https://tailscale.com/install.sh | sh && sudo tailscale up --ssh`
   (or after step 3, `ppm install stack/tailscale`); check `tailscale status` from the Mac.
3. anfs: as the normal user, `wget -qO- https://raw.githubusercontent.com/anfs-io/system/refs/heads/main/install.sh | bash`;
   a new shell; `anfs src ls` (core, stack at the pushed commits).
4. `ppm install core/pmm core/pmm-network` (qemu, libvirt, the bridge helper); log out and in
   for the `kvm` and `libvirt` groups; `pmm network ls` shows no host problems.
5. Nested KVM for kvm_amd: `cat /sys/module/kvm_amd/parameters/nested` must be `1`; if not,
   `echo 'options kvm_amd nested=1' | sudo tee /etc/modprobe.d/kvm-amd.conf`, then
   `sudo modprobe -r kvm_amd && sudo modprobe kvm_amd` (no VM running) or reboot.
   SVM must be on in the BIOS (`grep -c svm /proc/cpuinfo` > 0).
6. podman for the assistant's container: core/system has it (else `ppm install core/podman`), or
   natively: Proxmox's repo and `sudo apt install proxmox-auto-install-assistant`.
7. Build and test: `pmm image validate proxmox`, `iso pull proxmox@9.3-1`,
   `pmm image build --test proxmox` (`-v`; `--console` if the installer hangs). Report the
   points above.
8. The lab: a directory with the README's `pmm.yml` and `node.sh`; `pmm validate`, `pmm up`,
   then `pvecm create/add` and `pvecm status` (Quorate: Yes, 3 nodes), Ceph, a `clean` snapshot.
