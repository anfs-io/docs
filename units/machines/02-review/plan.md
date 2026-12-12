---
objective: Re-evaluate pmm's place in anfs now that it is a general tool, not the test boxes' engine — what it is for, a machine file in a format a dev/ops person already knows, test-only assumptions moved out of images and pmm, and ppm vm/ppm container retired for pmm.yml and compose.yml
status: review, started 2026-12-13 with the person; decisions to settle before building (and before setup/06 onboarding, which will lean on it)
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

## Questions, with recommendations

1. **What pmm is for, and where it stops.**
   - In: the person's dev and test VMs (Vagrant's job), throwaway clean machines, backplane VMs on a
     dev host.
   - Out: real hosts (cim/metal), production (Ansible's), containers (pcm).
   - Recommended: say so in pmm's help and core AGENTS.md; `stacks/04-boxes` is where machines and
     containers meet.

2. **The file's convention.** Options:
   - **Compose-shaped** (`machines:` as Compose's `services:`; `image`, `volumes` short syntax
     `./:/work:ro`, `ports`, `environment`, `profiles`, `depends_on`, `x-` extensions). Familiar to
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

3. **Shares mount where the file says.** `./:/work`, `${ANFS_SOURCES_HOME}/core:/src/core:ro`. Each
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

## Next

Settle 1–8 with the person; then plans: `03-compose-format` (2, 3, 8), `04-cloud-init` (2, 4),
`05-agent-driving` (6), `06-retire-ppm-vm` (5, in anfs-dev).
