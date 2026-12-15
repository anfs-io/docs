---
status: decided 2026-12-15 with the person; not started (after 08)
objective: A machine's first boot described in cloud-init (`user_data:`), run natively by qemu guests (a NoCloud seed) and as a documented subset over ssh on macOS guests; images become plain and the test specifics move to the test machines' files
---

# 09 — cloud-init

The fourth of the pmm plans (`../../machines.md`, decided 2026-12-15). Draft; the full spec after 08.

## Context

- `../02-review/plan.md`, questions 2 (both conventions, each for its half), 4 (plain images),
  6 (agents driving machines) and "The macOS base image is a release behind".
- `../05-push/plan.md`: `pmm image push|pull` waits for this (a pulled image needs keys at first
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
  definitions; ssh key injection moves from the image build to first boot (so a pushed image is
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
