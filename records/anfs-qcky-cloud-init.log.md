---
status: Linux half done; macOS half not started
summary: user_data: on a machine runs as cloud-init's first boot from a NoCloud seed (an ISO 9660 CIDATA volume by bsdtar); debian-13 and fedora-44 are the distros' cloud images (the installer builds are -netinst); pmm exec passes argv (core 86e17ae: pmm 0.9.0, qemu 0.1.3, images 0.2.0)
started_at: "2026-12-15"
---

# Log: records/anfs-qcky-cloud-init.md, the Linux half (core 86e17ae)

Worked in a worktree (`~/work/cloud-init/core`, branch `cloud-init`) from core 45d2316, rebased
onto live-fixes' b45603c (pmm 0.8.0, qemu snapshots as qcow2 layers; so this is pmm 0.9.0) and
b82721e (anfs 0.30.0), fast-forwarded into main; not pushed; worktree and branch removed. anfs-dev needed no change (its `from: debian-13`
now builds on the cloud image). snapshot.sh untouched. The macOS (tart) half is not built.

## What was built

**user_data: on a machine** (pmm.yml or machine.yml: inline `#cloud-config`, a map, a path, or
`user-data.yaml` beside a machine.yml). `lib/pmm/cloudinit.sh`.
- A machine on a cloud image gets a seed at create: `$PMM_DATA_HOME/machines/<name>/seed/`
  (meta-data, user-data, network-config) and `seed.iso` (CIDATA, bsdtar), attached read-only at
  every up, with the disk given `bootindex=0`.
- pmm's login is the first of `users:` (sudo, locked password, the image's key); "default" is
  dropped; the document's top-level `ssh_authorized_keys` go to pmm's user.
- instance-id is `<flat name>-<build key>` (state.yml `seed:`); network-config is DHCP on `e*`.
- `up` waits for `cloud-init status --wait` and warns on an error.
- `validate`: header, YAML, shapes of users/packages/write_files/runcmd/bootcmd/mounts/
  ssh_authorized_keys; unknown keys and `system_info:` warn; user_data on an ISO image, a tart
  machine or a blank one is an error.

**Images**: `cloud_image.<arch>` in image.yml, pinned in core's `isos/isos.yml`
(`debian-13-generic@20261209-2687`, `fedora-cloud-base@44`). A cloud build: `qemu-img convert`
of the store's file, resized, booted with a seed, steps, finalize, and the key taken out at the
poweroff. `image test` and child builds attach a seed. core's `debian-13`, `fedora-44` (0.2.0)
are cloud images; `debian-13-netinst`, `fedora-44-netinst` (0.2.0) are the old ISO builds.

**`pmm exec <m> -- argv`** passes each word as given; `pmm shell <m> -- words` is a line.

**Docs**: `pmm help user-data`; the images, builds and definition topics; exec/shell/reset help;
`pmm init`'s starter (a commented user_data); core AGENTS.md; the pmm-images skill; the images'
READMEs.

## Tests

- `user-data.bats` (7), `image-cloud.bats` (5): parsing, validation, seed contents and label,
  argv, the iid across snapshot reset and rebuild, the build pipeline (stubs).
- machine.bats (exec argv), template.bats and image-validate.bats (the -netinst names, the cloud
  sums) updated. After the final rebase the pmm suite passes (153), and anfs iso.bats and registry.bats pass.
- `tests/e2e debian` (the plain machine e2e) passes on the cloud debian-13 after one fix to it:
  its child-build check read `== <step>` headers from stdout, which go only to the build log since
  cli/03 (it was failing on main already); it now reads the step lines.
- **Real boots**, `packages/pmm/tests/e2e-cloud-init debian|fedora` (isolated HOME, real ISO
  store; project `t09-<distro>`, machine `box`), both passed on arm64/hvf (debian again after the rebase) (debian again after the rebase): image build (~1 min)
  and test; first boot applied a user `tester` with its key and sudo, write_files, a runcmd
  marker, a tmpfs mount, a package (jq); the 9p volume; exec's argv
  (`<a b><$HOME><*><it's><>` unparsed); shell's line; user_data not again after down/up nor
  after a snapshot's reset; again (one new line) after a reset onto the build. Everything removed
  (rm, image rm, implode, the temp dir checked).
- Found by the boots: the copied UEFI vars boot the removable path by PCI address (fixed with
  `bootindex=0`); Debian's genericcloud kernel has no 9p (switched to `generic`);
  `system_info.default_user` leaves cloud-init "degraded" (switched to pmm's user in `users:`).

## Left

- The macOS half (BACKLOG): the tart subset over ssh, anfs-test-macos made plain, macOS 27 base.
- The cloud images downloaded stay in the ISO store (`~/.cache/anfs/isos/`):
  `debian-13-generic-arm64-20261209-2687.qcow2`, `Fedora-Cloud-Base-Generic-44-1.7.aarch64.qcow2`,
  and the unused `debian-13-genericcloud-arm64-20261209-2687.qcow2` (safe to delete).
- amd64 not booted (no amd64 host); its sums are pinned and checked.
- The person's `happy` is on the old core/debian-13 build (now `debian-13-netinst`'s content):
  it stays there until `pmm reset happy`, which would move it to the cloud image.

# Log: the macOS half (kernel 837a0479, anfs c4ea171), 2026-12-24

Worked in worktrees (`~/.local/share/anfs/work/pmm-qcky-{kernel,anfs}`, branch `pmm-qcky`) from
kernel 1a66d966 and anfs 3cf8a89, fast-forwarded into main; not pushed; worktrees and branches
removed. No real tart VM was started.

- cloudinit.sh's "macOS half": `PMM_TART_KEYS`, `tart_user_data_script` (a POSIX sh script over
  `TART_UD_LIB`'s `ud_*` functions; values base64 or `shq`-quoted), `tart_first_boot` (in
  `_up_tart`, after ssh answers as the image's user and before `_tart_link_volumes`; output in the
  machine's `user-data.log`; never fails the up), `tart_seed_make` (machine_create: state.yml
  `user_data: pending`). `user_data_problems` warns per skipped key on a tart machine.
- Docs: `pmm help user-data`, kernel AGENTS.md (the macOS half), the pmm-images skill.
- anfs: the image plain (no steps, user admin), the machine's user_data, test.sh (vanilla),
  README, AGENTS.md (the four macOS differences: the first two are the machine's user_data now).
- Tests: user-data.bats 3 tests (validate's warnings; the script under sh with stubs; the
  first-up flow, once, not after a snapshot's reset, again after a reset onto the build); the
  user-data, tart and provision suites pass but the one failing on main too (user-data.bats
  "validate: the header": the validate table's shape).
- An incident: the first draft of the script test ran with the host's PATH, and its `packages:
  [jq, ...]` ran the host's real `brew install jq` (jq 1.8.2 installed at 18:23; nothing else
  changed in the Cellar). The test now runs with stubs for sudo, brew and stat first, checks each
  stub is the one found, and `UD_BREWS` points away from /opt/homebrew. Undo on the host: `brew
  uninstall jq` (the person's).
