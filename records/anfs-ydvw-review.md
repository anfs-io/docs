---
type: item
id: anfs-ydvw
title: "review pmm"
kind: plan
state: draft
unit_id: vyc5p2ov6a
name: glade
created_at: "2026-12-13T05:04:48+08:00"
objective: "Re-evaluate pmm's place in anfs now that it is a general tool, not the test boxes' engine — what it is for, a machine file in a format a dev/ops person already knows, test-only assumptions moved out of images and pmm, and ppm vm/ppm container retired for pmm.yml and compose.yml"
---

# Plan 02: review pmm

## Why

pmm grew out of the test boxes. 2026-10-01: `ppm vm` and the `anfs-test-macos` image, built by pim,
to run install.sh against the host's working trees (the round trips). 2026-10-12/13: pmm split from
pim and took the images. 2026-10-19: the boxes and round trips moved to anfs-dev. 2026-12-12: pmm.yml
(machines/01) treated pmm as a general tool. The test job's assumptions are still in the images and
the workflow.

## The person's direction (2026-12-13)

1. **Testing is one use case, not a special one** — as voice became one more application on the
   internet. pmm is for any machine a person wants; the test boxes are pmm machines like any other.
2. **A machine file in a known convention**, Compose's or cloud-init's, so it looks familiar.
3. **`ppm vm` and `ppm container` go**, in favour of `pmm.yml` and `compose.yml` (pcm).

## Test-shaped assumptions found

| Where | What | For the test job because |
| --- | --- | --- |
| anfs-test-macos image | `/src` via `/etc/synthetic.conf` → `/Volumes/My Shared Files` | one path for Linux boxes and the Mac; source lists split on spaces |
| anfs-test-macos image | users `owner/owner`, `other`, `admin/admin` | the sudo prompt and the non-owner Homebrew path are tested |
| anfs-test-macos image | vanilla on purpose (no Homebrew, no CLT) | install.sh's whole path |
| anfs-dev | `ppm vm`, `ppm container`, `roundtrip*`, `harness` | wrappers over pmm and pcm for the round trips |
| pmm | no guest mount path: `/mnt/<tag>` (qemu), `/Volumes/My Shared Files/<tag>` (tart) | the image's link hid it |
| pmm | machines found in sources' catalogs (`<source>/machines/`), pmm.yml added on top | the boxes were catalog entries |

Platform facts, not assumptions (keep): tart snapshots recreate the VM; shut down from inside before
cloning; ssh re-parses `pmm exec`'s command line; sudo's per-tty timeout over ssh.

Found on 2026-12-13 driving the VM: the guest caches a shared file's old content when the host
rewrites it in place (a new name works); `pmm exec` arguments go through the guest's login shell
(quote-mangling: run a script from a share instead).

## Decided (the person, 2026-12-13)

- **Agreed**: questions 2–8 as recommended below (a Compose-shaped `pmm.yml` with cloud-init for the
  guest; shares at guest paths; plain images; `ppm vm`/`ppm container` retired; agents driving
  machines; secrets left to onboarding; catalogs with `extends:` later).
- **Scope (question 1), the person's**: pmm is to machines what pcm is to containers, and pcm what
  podman/Compose is: **build, run, push**.
  - **Images are for production too**, not only throwaway machines: `pmm image` builds images that
    are converted and pushed to where they run (Proxmox, AWS, an OCI registry), as docker pushes to
    Docker Hub or any compliant registry. Configuring them (Ansible, at build time and/or in their
    lifetime) is provisioning, in Packer's terms: pmm's provisioners at build, other tools after.
  - **pmm runs machines locally only.** Running them on AWS, Proxmox or a cluster is another tool's
    job (unlike a Vagrantfile's providers). Where pushing goes is open (below).
  - Wrapping Packer was considered earlier and declined: pmm wraps qemu and tart, as pcm wraps
    podman. Still the choice.
  - core AGENTS.md's "Out of scope: deploying to hypervisors or clouds ... ends at a tested build or
    an exported qcow2" stays until push is decided.

### Push: open (the person, 2026-12-13: "not yet entirely sure where it goes")

Pushing is needed; where it lives is not settled. Options:

- **A. pmm push, targets as plugins** contributed by provider packages (stack/aws stowing
  `~/.config/pmm/registries/aws`, as vsm's backends and pmm's provisioners). A package per cloud
  (GCP, DigitalOcean, Hetzner...), each also the home of that cloud's CLI and credentials.
- **B. A dedicated tool for moving artifacts** (images and containers) to registries and clouds.
- **C. Split by kind of destination** (recommended):
  - **OCI registries in pmm and pcm themselves**: `push`/`pull` to any compliant registry (GHCR,
    Harbor, ECR, a local one) is one generic implementation, no per-provider code: `podman push`,
    `tart push`, a qcow2 as an OCI artifact (`oras`). That is docker's model exactly: docker pushes
    to registries, never to AWS. pcm gets the same, for parity.
  - **A cloud's own image store** (an AMI, a GCP image, a Hetzner snapshot, a Proxmox template) is
    deployment: done by whatever manages that cloud (OpenTofu, which cim already runs, or a later
    deploy tool), taking the image from the registry or from `pmm image export`. Per-cloud code
    lives where that cloud's credentials and SDK already are.
  - pmm's boundary is then: build, run locally, export, push to a registry.
- Until decided: nothing built; `export` (qcow2 today; raw, vmdk, tart's .tvm as needed) is the
  hand-off.

## Questions, with recommendations

1. **What pmm is for, and where it stops.** Decided above: build, run locally, push. Out: running
   machines anywhere but here (another tool), real hosts (cim/metal), containers (pcm).

2. **The file's convention.** Options:
   - **Compose-shaped** (`machines:` as Compose's `services:`; `image`, `volumes` short syntax
     `anfs-ydvw-review.md:/work:ro`, `ports`, `environment`, `profiles`, `depends_on`, `x-` extensions). Familiar to
     every dev; gives a guest path for shares for free.
   - **cloud-init** (`#cloud-config`: `users`, `ssh_authorized_keys`, `packages`, `write_files`,
     `runcmd`). The standard for what happens *inside* a VM at first boot (Lima, Multipass, every
     cloud). It describes the guest, not the machine (no image, cpus, shares).
   - **Lima's YAML** (`images`, `mounts: [{location, mountPoint, writable}]`, `provision`). Known to
     fewer people.
   - Recommended: **both, each for its half.** The machine in a Compose-shaped `pmm.yml` (what to run,
     sizes, shares with guest paths, ports, which ones start together); the guest's first boot in
     cloud-init (`user_data:` inline or `user-data.yaml` beside it). qemu guests run cloud-init
     natively (a NoCloud seed); macOS guests don't have it, so pmm applies a documented subset over
     ssh (users, keys, write_files, runcmd, and brew in place of packages). `provision:` stays for
     anything beyond.
   - Open: compose.yml's own file name and keys for machines (`compose.yml` with `x-pmm`), so one
     file holds containers and VMs? Recommended: not now; pmm.yml mirrors Compose, and stacks/04
     decides whether they merge.

3. **Shares mount where the file says.** `anfs-ydvw-review.md:/work`, `${ANFS_SOURCES_HOME}/core:/src/core:ro`. Each
   backend makes it true: qemu mounts at the path (fstab or cloud-init `mounts`); tart mounts under
   `My Shared Files` and pmm links (or `synthetic.conf`, which needs a reboot) to the path after boot.
   Recommended: yes; the anfs-test-macos image stops doing it.

4. **Images are plain; test specifics move to the test machine files.** A base macOS image, a base
   Debian, Fedora. Users and passwords, `/src`, "vanilla on purpose" become the test machines'
   `user_data` and shares, in anfs-dev (`machines/anfs-test-macos/pmm.yml` or its successor).
   Recommended: yes.

5. **`ppm vm` and `ppm container` go.** The round trips become: a `pmm.yml` (macOS) and a
   `compose.yml` (Linux boxes, pcm) in anfs-dev, plus the round-trip script calling `pmm up`/`pcm up`,
   `exec`, `reset`. Recommended: yes, after 2–4, in one plan; `harness` (podman alone, so a broken pcm
   can't break its own test) stays or goes with it — to decide then.

6. **Agents drive machines.** For subagents to install and check in a VM without the person:
   - `pmm exec` that passes argv without the guest shell re-parsing it (a script over stdin, or
     `exec -- <argv>` quoted by pmm);
   - logs out of the guest: a writable share (`/work`) and `pmm logs <machine>` (the guest's
     anfs.log, install output);
   - sudo for test users non-interactively (an askpass from `user_data`, test machines only);
   - snapshot/reset as the agent's undo.
   Recommended: yes; small, and onboarding's testing needs it.

7. **Secrets in a VM** (onboarding): the person's vault account signed in inside the guest, or a dev
   service account token passed in. Recommended: left to setup/06; pmm only offers `environment:` and
   files.

8. **Catalog vs file.** Sources keep `machines/` as a catalog of named machines others can use
   (`pmm up anfs-dev/anfs-test-macos`); a project's pmm.yml can `extends:` one (Compose's `extends`).
   Recommended: keep both; `extends` later.

## The macOS base image is a release behind (the person, 2026-12-13)

The host runs macOS 27; anfs-test-macos builds on `ghcr.io/cirruslabs/macos-tahoe-vanilla:latest`
(macOS 26: the guest reports 26.6.2). A test of anfs on "a fresh Mac" should be the current release.
**The person's step, by hand**, when plan 04 (plain images) is built:
- a Cirrus Labs vanilla image for macOS 27, if one is published (`tart pull`), and `base:` pointed
  at it; or
- from Apple's restore image: `tart create --from-ipsw latest <name>`, then the Setup Assistant in
  tart's window (account, Remote Login on), the result kept as a local base (or pushed to a
  registry: see Push).
Then `pmm image build` and the test machine on it. Keep the 26 base until 27 has passed a run.

## Next

Plans, in order: `03-compose-format` (2, 3, 8), `04-cloud-init` (2, 4), `05-agent-driving` (6),
`06-retire-ppm-vm` (5, in anfs-dev). Push: when decided (above).
(Renumbered 2026-12-14, after the resources review: see `../units/machines.md`, "Plans".)

Closed done by the coordinator (2026-12-24, triage of the ready items): Decided 2026-12-13; its plans written and built or filed (qcky, zbtf, 6733).

## Log

### 2026-12-29

- name: none → glade
- state: done → draft (claude)
- Reopened before 0.52.0 (the person, 2026-12-29): closed with no reason; pmm's test-era assumptions still matter for fleet.

### 2026-12-24

- state: ready → done (claude-code)
