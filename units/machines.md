---
type: unit
id: machines
objective: "A machine is defined in a file anywhere (a project's pmm.yml, found as Vagrant finds a Vagrantfile), started, shown and provisioned by pmm from the command line, on qemu or tart, with a screen when wanted"
state: active
---

# machines

The person used Vagrant a lot: good features, awkward in Ruby; UTM, VirtualBox and the like are
GUI-first. pmm already has Vagrant's model (images; machines with `image:`, `shares:`, profiles;
`up down shell exec snapshot reset remove`; networks; qemu and tart) but finds machine resources
only in anfs sources (`<source>/machines/<name>/machine.yml`) and `$PMM_MACHINES_HOME`.

The first use: clean machines to try onboarding on (ROADMAP order 4, before setup/06), and the herdr
reboot test (remote-agents/01) in a macOS VM.

## Decisions (with the person, 2026-12-12)

1. **A `pmm.yml` anywhere**, found from the current directory upwards, or named with `-f`. Several
   machines per file (`machines:`), each with the keys a source's `machine.yml` has.
2. **A source's machines are the catalog; a file's are local.** Identity is the file plus the name:
   two projects may each have a `mac`.
3. **A screen when wanted**: `gui:` in the file or a flag (a window, or VNC), tart first.
4. **Provisioning** on the first `up`, and `pmm provision` to run it again, through pmm's
   provisioners (machine-images/03).
5. **Not now**: VMs and containers in one file (pcm with pmm, Compose-like): `../items/anfs-9mr4-boxes.md` is
   where that meets.

## Plans

1. `01-machine-files` (draft 2026-12-12) — pmm working on this Mac again; `pmm.yml` discovery,
   identity, relative shares, `gui`, `provision`; the herdr reboot test as its first real use.
   Built (core 855a50f, pmm 0.2.0).
2. `02-review` (review, 2026-12-13) — pmm's place: testing is one use case; a Compose-shaped
   machine file with cloud-init for the guest; shares at guest paths; plain images; `ppm vm`/`ppm
   container` retired; agents driving machines.
3. `03-cli-parity` (ready, 2026-12-14) — pcm and pmm share every command whose meaning is the same:
   `list`/`ps`, `snapshot` as a group in both, flags, columns and `from`.
   Built (core c2ab284, pcm 0.5.0, pmm 0.2.1); three questions open in its log.
4. `04-cli-open` (draft) — the five commands still to decide: `logs`, `run`, `provision`, `init`,
   `network`.
5. `05-push` (decided 2026-12-14) — option C: `pmm image push|pull` (oras; tart push) and `pcm
   push|pull` to OCI registries; a cloud's image store is pdm's `publish`. pcm's side can be
   planned any time; pmm's after cloud-init.
6. `06-lookup` (2026-12-15) — one lookup library (`resolve.sh` takes `catalog.sh`) and one rule:
   local origin first, the higher source wins (ppm's layering its own), a dependency in the same
   or a lower source (pcm's `x-pcm.depends_on` now too). Built: log.md.
7. `07-machine-file` (2026-12-15) — `pmm.yml` in Compose's terms; networks as Compose's (project's own,
   `external: true`), out of sources; pcm's project files (`compose.yml` found upward, `pcm init`,
   `-a`, `<project>/<name>`). Built (core 43d1cad, pmm 0.5.0, pcm 0.10.0): log.md.
8. `08-commands` (2026-12-15) — `pmm logs`, pcm `provision` → `bind`/`unbind` (and the hooks, no
   alias); space.yml's unused features dropped (`depends:`, `files:`, `ref:`, directory and
   platform links; a stack's `spaces:`), `machines:`/`containers:` as references, never started.
   Built (core, pcm 0.11.0, pmm 0.6.0, wsm 0.17.0, anfs 0.25.0; stack; cnfs rails 0.1.7): log.md.
9. `09-cloud-init` (Linux half done 2026-12-15) — `user_data:`: a NoCloud seed for qemu guests
   (an ISO 9660 CIDATA volume by bsdtar), a subset over ssh for macOS (not built: BACKLOG); plain
   images (core's `debian-13`/`fedora-44` are the distros' cloud images, the installer builds
   `-netinst`); `pmm exec` passes argv. Built (core 86e17ae, pmm 0.9.0, qemu 0.1.3): log.md.
10. `10-retire-ppm-vm` (draft) — anfs-dev's round trips on a `pmm.yml` and a `compose.yml`;
    `ppm vm`/`ppm container` gone. Then `setup/07`.

**Decided 2026-12-15** (04, the resources review's 3/4/6 and networks, wsm-spaces' 4 and 5): the
pmm plans, in order: (1) one lookup library; (2) the machine file in Compose's terms, networks,
and pcm's project files (`compose.yml` found upward, `pcm init`, `-a`); (3) the commands (`pmm
logs`, pcm `provision` → `bind`/`unbind`, `pmm init`), with space.yml's unused features dropped
and its `machines:`/`containers:` stanzas; (4) cloud-init; (5) `ppm vm`/`ppm container` retired;
then `setup/07`.

**Decided 2026-12-15 (the person): pmm's machine-size key is `size:`, not `profile:`**, so
Compose's `profiles:` (a service started only when its profile is asked for) keeps its meaning in
a `pmm.yml` (not built; an unknown key until then). Built in core 3fc21a7 (pmm 0.7.0): `size:` in
a machine resource or `pmm.yml` entry, `machine.size` in an image, `pmm run --size`, the files
`machines/sizes.yml` in a source and `$PMM_MACHINES_HOME/sizes.yml` (the local origin), `pmm show`'s
`Size` (`size` in `--json`). A clean break, as 07's: `profile:` and `machine.profile` are validate
errors naming the new key, a `profiles.yml` is not read (a size only it defines fails validate
saying to rename it). One exception: a run machine's record (`state.yml` `settings:`, which pmm
wrote) from before 0.7 keeps its `profile:` and is still read. stack's file is
`machines/sizes.yml` (stack 2f0d62b).

Later, from 02 and the resources review: sizes as pmm's YAML settings (`sizes.yml` shipped,
`sizes.local.yml` beside it; named `profiles.yml`/`profiles.local.yml` before the rename); the machine file's format (Compose's key names, `extends:`,
project networks); cloud-init; agents driving machines; `space.yml` `containers:`/`machines:`;
`ppm vm`/`ppm container` retired.

## Completion Criteria

- In a directory with a `pmm.yml`, `pmm up` starts its machines and `pmm ps` shows where each came
  from; `pmm up mac --gui` on tart opens its screen.
- The onboarding test (setup/06) runs on a clean machine from a `pmm.yml`.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-qcky](../items/anfs-qcky-cloud-init.md) plan, ready: cloud-init
- [anfs-ewjz8](../items/anfs-ewjz8-fleet-upgrades-a-release-on-the-bus.md) plan, ready: Fleet upgrades: a release on the bus, staggered across nodes, each node's state in the fleet ui
- [anfs-ydvw](../items/anfs-ydvw-review.md) plan, draft: review pmm
- [anfs-49dn](../items/anfs-49dn-pcm-projects-what-07-left.md) idea, draft: pcm projects: what 07 left
- [anfs-iu9f](../items/anfs-iu9f-space-yml-s-map-form-still-used-so-kept.md) idea, draft: space.yml's `skills:` map form: still used, so kept by machines/08
- [anfs-p53b](../items/anfs-p53b-pmm-after-machines-09.md) task, draft: pmm, after machines/09
- [anfs-v6r5](../items/anfs-v6r5-machines-09-s-macos-half-user-data-on.md) idea, draft: machines/09's macOS half: user_data on tart machines
- [anfs-xvox](../items/anfs-xvox-dev-vms-that-know-the-project.md) idea, draft: Dev VMs that know the project: credentials carried in, tooling detected
- [anfs-f73n](../items/anfs-f73n-pmm-a-guest-paused-on-io-error-host-disk.md) bug, draft: pmm: a guest paused on io-error (host disk full) hangs provision and ssh silently
- [anfs-pib0](../items/anfs-pib0-an-image-per-stack-the-anfs-step-s-build.md) idea, draft: an image per stack: the anfs step's build key follows its packages, not every source's commit
- [anfs-tm7e](../items/anfs-tm7e-a-pmm-machines-skill-define-and-run-vms.md) idea, draft: A pmm-machines skill: define and run VMs (pmm.yml), beside pmm-images
- [anfs-xau0](../items/anfs-xau0-catalog-vocabulary-d-the-roles-kind-pmm.md) plan, draft: Catalog vocabulary (d): the roles/ kind, pmm's .yml Ansible provisioner, cim's roles moved
- [anfs-6zwvq](../items/anfs-6zwvq-pmm-network-install-refuses-a-project-s.md) bug, draft: pmm network install refuses a project's own network: a dns change needs a machine started
- [anfs-1n1n1](../items/anfs-1n1n1-pmm-s-hypervisor-seam-a-driver-per.md) task, draft: pmm's hypervisor seam: a driver per engine (QEMU, tart) inside pmm, at its next engine change
- [anfs-epnzw](../items/anfs-epnzw-pmm-trusts-a-stale-pid-after-reboot-down.md) bug, draft: pmm trusts a stale pid after reboot, down's limits fixed, pcm can't start one service
- [anfs-kwfi](../items/anfs-kwfi-machine-files.md) plan, done: machine files
- [anfs-sx8k](../items/anfs-sx8k-cli-parity.md) plan, done: pcm and pmm: the commands they share
- [anfs-zbtf](../items/anfs-zbtf-push.md) plan, done: Push: exploration
- [anfs-1il8](../items/anfs-1il8-lookup.md) plan, done: One lookup library
- [anfs-arsm](../items/anfs-arsm-commands.md) plan, done: The commands, and space.yml's stanzas
- [anfs-ghi1](../items/anfs-ghi1-machine-file.md) plan, done: The machine file in Compose's terms; pcm's project files
- [anfs-fys2](../items/anfs-fys2-is-is-is.md) task, done: `profile:` is `size:`, `pmm run --profile` is `--size`, `machines/profiles.yml` is…
- [anfs-w4lb](../items/anfs-w4lb-wsm-5-fails-on-main.md) bug, done: wsm `skills.bats` 5 fails on main
- [anfs-yk9k](../items/anfs-yk9k-partly-done.md) idea, done: Partly done
- [anfs-6p3i](../items/anfs-6p3i-pmm-anfs-provisioner-sources-host-writes.md) bug, done: pmm anfs provisioner (sources: host) writes user.list as a file; a source's anfs layer shipping…
- [anfs-7dsj](../items/anfs-7dsj-macos-machines-don-t-grow-apfs-after.md) bug, done: macOS machines don't grow APFS after disk: grows the tart disk
- [anfs-is1v](../items/anfs-is1v-pmm-hides-tart-list-s-failure-snapshots.md) bug, done: pmm hides tart list's failure: snapshots vanish while a tart machine runs
- [anfs-njkz](../items/anfs-njkz-pmm-push-from-macos-copies-appledouble.md) bug, done: pmm push from macOS copies AppleDouble ._ files into the guest
- [anfs-zf0q](../items/anfs-zf0q-pmm-snapshot-list-doesn-t-see-a-project.md) bug, done: pmm snapshot list doesn't see a project tart machine's snapshots
- [anfs-bc22](../items/anfs-bc22-a-from-image-ignores-build-disk.md) bug, done: a from: image ignores build.disk
- [anfs-i7hy](../items/anfs-i7hy-pmm-volumes-guest-user-can-t-write-a-9p.md) bug, done: pmm volumes: guest user can't write a 9p share (uid mismatch)
- [anfs-l80q](../items/anfs-l80q-stack-solana-on-arm64-linux-cargo-build.md) task, done: stack/solana on arm64 Linux: cargo-build-sbf, anchor via avm on a source-built Agave, txtx
- [anfs-rztt](../items/anfs-rztt-pmm-shell-with-quoted-words-hint-at-pmm.md) idea, done: pmm shell -- with quoted words: hint at pmm exec
- [anfs-j9p7](../items/anfs-j9p7-a-vm-per-organization-stack-ships-images.md) plan, done: A VM per organization: stack ships images, an organization's source ships machines
- [anfs-xe2c](../items/anfs-xe2c-sources-as-yaml-every-source-cloned-only.md) plan, done: Sources as YAML: every source cloned, only the active ones installed
- [anfs-rqum](../items/anfs-rqum-anfs-dev-anfs-hooks-read-the-sources-via.md) task, done: anfs-dev anfs-hooks: read the sources via anfs src list --json, not the .list files
- [anfs-t01n](../items/anfs-t01n-stack-git-onboard-publish-set-the-user.md) task, done: stack/git onboard publish: set the user entry's url in user.yml, not awk on user.list
- [anfs-6733](../items/anfs-6733-pmm-image-push-pull-share-a-build.md) plan, done: pmm image push/pull: share a build between hosts over the tailnet
- [anfs-0hby](../items/anfs-0hby-pmm-extra-disks-per-machine-for-ceph-and.md) task, done: pmm: extra disks per machine (for Ceph and ZFS in the Proxmox lab)
- [anfs-6do3](../items/anfs-6do3-pmm-an-iso-image-whose-installer-reads.md) task, done: pmm: an ISO image whose installer reads an answer file (Proxmox's auto-install)
- [anfs-mh3b](../items/anfs-mh3b-pmm-nested-virtualization-as-a-machine.md) task, done: pmm: nested virtualization as a machine setting (QEMU -cpu host, kvm nested)
- [anfs-dh36x](../items/anfs-dh36x-pmm-a-network-s-dns-off-libvirt-s.md) task, done: pmm: a network's DNS off (libvirt's dnsmasq DHCP only), so the site's DNS can hold the gateway's :53
- [anfs-e1qgw](../items/anfs-e1qgw-the-fleet-in-the-organisation-s-sources.md) plan, done: The fleet in the organisation's sources: .anfs by default, nodes a kind, private sources
- [anfs-8hfoj](../items/anfs-8hfoj-pmm-s-staged-check-of-a-machine-names-it.md) bug, done: pmm's staged check of a machine names it by its temp copy (.dir4-<name>): every commit of it fails
- [anfs-zmv5e](../items/anfs-zmv5e-pmm-volumes-a-host-path-from-any-paths.md) bug, done: pmm volumes: a host path from any paths-register variable; an unknown one refused, named
- [anfs-vevwm](../items/anfs-vevwm-pmm-a-network-kind-open-libvirt-forward.md) task, done: pmm: a network kind open (libvirt forward mode open), and changing an installed network's kind
- [anfs-dk9y](../items/anfs-dk9y-cli-open.md) plan, dropped: The open commands
- [anfs-hps9](../items/anfs-hps9-retire-ppm-vm.md) plan, dropped: Retire ppm vm and ppm container
<!-- /dsm:items -->
