---
type: item
id: anfs-qcky
title: "cloud-init"
kind: plan
state: ready
unit: machines
alias: [whistle, machines/09]
created: 2026-12-15
objective: "A machine's first boot described in cloud-init (`user_data:`), run natively by qemu guests (a NoCloud seed) and as a documented subset over ssh on macOS guests; images become plain and the test specifics move to the test machines' files"
v1_status: "Linux half done 2026-12-15 (core 86e17ae, pmm 0.9.0, qemu 0.1.3; log.md); macOS half built 2026-12-24 (kernel 837a0479, anfs c4ea171), its real tart run the person's"
needs: person
---

# 09 — cloud-init

The fourth of the pmm plans (`../units/machines.md`, decided 2026-12-15). Draft; the full spec after 08.

## Context

- `anfs-ydvw-review.md`, questions 2 (both conventions, each for its half), 4 (plain images),
  6 (agents driving machines) and "The macOS base image is a release behind".
- `anfs-zbtf-push.md`: `pmm image push|pull` waits for this (a pulled image needs keys at first
  boot).
- core `machines/images/debian-13`, `fedora-44` (preseed/kickstart, provision steps);
  anfs-dev's `anfs-test-macos` image; `lib/pmm/provisioners/`.

## Scope

- **`user_data:`** on a machine (inline `#cloud-config`, or a `user-data.yaml` beside the file):
  users, `ssh_authorized_keys`, `packages`, `write_files`, `runcmd`, `mounts`.
- **qemu guests**: a NoCloud seed (a `cidata` ISO or vfat image) attached at create; the images
  ship cloud-init (Debian's and Fedora's cloud images, or cloud-init added to the preseed/kickstart
  builds).
- **macOS guests (tart)**: no cloud-init; pmm applies a documented subset over ssh after first boot
  (users, keys, `write_files`, `runcmd`; `packages` through brew), and says which keys it skipped.
- **Plain images**: the anfs-test-macos image stops making users, `/src` and "vanilla on purpose";
  those become the test machine's `user_data` and volumes in anfs-dev.
- **Agents driving machines** (02's question 6): `pmm exec` passing argv without the guest shell
  re-parsing it; a writable share for logs; sudo for test users from `user_data` (test machines
  only).

## What it changes

- pmm: a seed per machine, re-made on `reset`? (open), `validate` of `user_data`; the images'
  resources; ssh key injection moves from the image build to first boot (so a pushed image is
  generic: 05-push).
- anfs-dev: the test machine's file, the round trips' assumptions about users and `/src`.

## Decided (the person, 2026-12-15)

"All as recommended", every open point below:

1. **The distros' cloud images for machines**; the installer (preseed/kickstart) builds stay for
   exported and hardware images (ventoy, cim).
2. **`user_data` runs on first boot only** (cloud-init's rule); `pmm provision` reruns pmm's own
   steps.
3. **macOS: a subset over ssh** (a user, an ssh key, a script).
4. **The macOS 27 base image is the person's step, by hand, before this plan** (02's "The macOS
   base image is a release behind").

## Decisions made building the Linux half (2026-12-15)

1. **The seed is an ISO 9660 volume labelled `CIDATA`, written by bsdtar** (`--format iso9660`):
   macOS ships bsdtar and core/qemu already declares libarchive-tools/bsdtar on Linux, so no new
   install (no xorriso, genisoimage, mtools). Kept beside it: `seed/{meta-data,user-data,
   network-config}`, readable. Attached read-only at every `up`.
2. **pmm's login comes from the seed, not the image**: pmm's user is the first of `users:`
   (passwordless sudo, locked password, the image's key and the document's top-level
   `ssh_authorized_keys`). Not `system_info.default_user`: cloud-init 24.2 deprecates it in
   user-data and the boot ends "degraded". A cloud build's poweroff takes the key out of the
   image (`ssh_poweroff_unkey`); every boot pmm makes (build, child build, `image test`, machine)
   gets a seed. So the images are generic (05-push).
3. **instance-id = `<name>.<project>-<build key>`**, recorded in state.yml (`seed:`): create and a
   reset onto the build run user_data; a snapshot's reset keeps the disk's instance and does not
   (the seed is written again from the recorded id). `up` waits for `cloud-init status --wait`.
4. **Image naming**: core's `debian-13` and `fedora-44` are the cloud images (what machines and
   `from:` children use); the installer builds are `debian-13-netinst` and `fedora-44-netinst`
   (exports, ventoy, cim). anfs-dev's `from: debian-13` moves to the cloud image unchanged.
5. **Pinning**: `cloud_image.<arch>: <id>@<release>` in image.yml, the same catalog as ISOs
   (core `isos/isos.yml`: `debian-13-generic@20261209-2687`, `fedora-cloud-base@44` respin 1.7).
   Debian publishes only SHA512SUMS, which the catalog cannot read: its sha256 are pinned by hand
   after checking the files against SHA512SUMS. Debian's `generic`, not `genericcloud`: the
   cloud kernel has no 9p (`CONFIG_NET_9P` unset), which pmm's volumes are.
6. **`pmm exec` passes argv** (each word quoted for the guest's shell); `pmm shell -- words` stays
   a line the guest's shell parses (anfs-dev's round trips use `shell X -- 'bash -s'`).
7. **The disk gets `bootindex=0`** on a cloud-rooted machine: the copied UEFI vars find the
   removable path by PCI address, which moves when other `-device`s come first.

## Open points (for the person)

1. **Cloud images or installer builds** for Debian/Fedora: base on the distros' cloud images
   (cloud-init built in, fast, no preseed) and keep preseed/kickstart only for bare-metal-like
   installs, or add cloud-init to today's builds? Recommended: cloud images for machines; the
   installer builds stay for ventoy/cim.
2. **When `user_data` runs again**: only on first boot (cloud-init's rule; `pmm reset` to a fresh
   disk runs it again), or also on `pmm provision`? Recommended: first boot only; `provision` is
   pmm's steps.
3. **The macOS subset**: is users + keys + `write_files` + `runcmd` + brew enough for the onboarding
   test, and who supplies the first admin password (tart's vanilla image has `admin/admin`)?
4. **The macOS 27 base** (02's by-hand step): before or with this plan?

## The macOS half (2026-12-24)

Built, with no real VM (kernel 837a0479, anfs c4ea171; the log's last section):

- **pmm**: `user_data:` on a tart machine is applied by pmm over ssh at its first up (create, a
  reset onto the build; not a snapshot's reset), as root through the stock account's sudo, before
  the volumes are linked: `users` (sysadminctl; `groups: admin` an admin, `plain_text_passwd` else
  a random one; let in by ssh), `ssh_authorized_keys`, `write_files`, `packages` (the guest's
  Homebrew, as its owner; none: skipped) and `runcmd`. pmm's login is the first of `users:`, with
  the image's key (open point 3: the first admin password is the stock image's `admin/admin`,
  `user.bootstrap`, which runs it). Other keys are skipped and `validate` warns about each.
- **anfs**: `images/anfs-test-macos` is plain (no steps, 0.3.0); `machines/anfs-test-macos`
  (0.3.0) holds the test users, sudo's timestamp, `/etc/gitconfig` and `/src`
  (`/etc/synthetic.conf`, realized at once by `apfs.util -t`) as its `user_data`.
- **Tests**: user-data.bats (the script under sh with macOS's account tools, sudo and brew
  stubbed; the first-up flow on the tart stub).

**Needs the person:** the real tart run on this Mac: `pmm image build anfs-test-macos` (a new
build: the image changed), then `tests/roundtrip-macos`. What it proves that no stub can:
sysadminctl as root over ssh makes `owner` an admin who logs in with the key; `apfs.util -t` makes
`/src` without a reboot, so the volumes link under it; `user-data.log` shows every step ok. Rec:
run it; if `/src` is missing until a reboot, add `power_state` (a reboot) to the subset rather than
back into the image.
