---
type: unit
id: machine-images
objective: "Machine images are pmm's, as container images are pcm's — one tool, an image directory that holds everything that defines it, and provisioning open to any provisioner"
state: idea
v1_status: "pending"
---

Brings VM images into line with the rest of the toolkit. Today `pim` builds and `pmm` runs, the
scripts and answer file an image is built with live in pim's library, and provisioning is shell
over ssh and nothing else. After this unit:

- `pmm` is the one tool for machines; `pmm image ...` manages what they run from, as `pcm image`
  does for containers. pim is gone.
- An image directory is complete: answer file, provision steps, files, test, README. Nothing a
  build runs is hidden in a library except the finalize step.
- A provision step is run by a provisioner, an executable on a small contract. `sh` and `anfs`
  ship; anything else (ansible) is a file another package stows.

There is no backwards compatibility: no migration of pim's builds, no forwarding stub. The
installs that exist are this Mac and a few Debian hosts that can be rebuilt.

## Decisions

- **`pmm image`, not a separate tool.** The rule across the toolkit: one tool per runtime, its
  main object is the running thing, `image` is the group for what it runs from. The split cost
  three things that disappear inside one tool: pmm sourcing four pim libraries under a "no `cmd_`
  function" rule, holds as a cross-tool protocol, and `pmm create` shelling out to `pim build`.
- **`pmm image` is the reference API**, not a port of pim's. `pcm image` follows it when it is
  written. One list instead of `list` and `builds`; `test` instead of `verify`, which read like
  `validate`; `run <image>` for a machine from an image and `up <machine>` for a defined one.
- **Settings for images are `PMM_IMAGE_*`**; what machines read too stays `PMM_*`.
- **The model does not change.** An image is built once and any number of machines run from it,
  each on the build it was created from (the AMI/instance model).
- **One tool, one directory in a source.** Images and networks move under `machines/`
  (`machines/images/`, `machines/networks/`). It frees the name `images` at the top level, which
  containers need as much as machines do, and pcm gets the same layout (`containers/images/`).
  *Reversed 2026-12-17 by the person ([anfs-vkaq](../items/anfs-vkaq-ansible-as-anfs-s-host-layer-a-shared.md)): images are a top-level kind again,
  `images/`, still built by pmm; the move is a slice of that item's plan.*
- **`export`, not `publish`.** Writing a build as one standalone qcow2 is `pmm image export`.
  "Publish" is the deploy tool's word for putting an image on a target (`deploy` unit).
- **Packer is not used.** Evaluated and rejected for local builds: its qemu builder types a boot
  command over VNC, has no overlay chain or content-hash cache, and adds HCL as a second
  definition language. Packer builds per platform natively; it is not a build-once tool.
- **Template variables stay in `image.yml`.** With the defaults moved into each shipped image's
  `vars:`, nothing is hidden, and no schema file is needed. `.env.schema` is reserved for the day
  an image needs a secret.
- **A provisioner is chosen by the step's extension**, and a step nothing provides fails
  `validate`. Same idea as a `package.yml` key with no handler: declaring something and silently
  doing nothing is the outcome to rule out.

## Out of Scope

- Putting an image anywhere but this machine (`deploy` unit).
- Installing an image resource onto hardware over the network (`metal` unit).
- Root images that start from a distro's cloud qcow2 instead of an ISO install. The installer is
  75% of a build (111 s of 151 s for Debian on Apple silicon); worth a plan of its own once this
  unit lands, since it is a new root type.
- Converting the qemu and tart backends to executables on a contract. Do it when a third backend
  arrives.
- Reproducible package sets (snapshot.debian.org). The build key says "same inputs", not "same
  bytes"; noted, not addressed.

## Plans

1. `01-fold-pim-into-pmm` — commands, libraries, data, tests; pim's package removed
2. `02-image-definition` — the image directory is complete; ISO ids; `show` prints the plan; `new`
3. `03-provisioners` — the contract; `sh` and `anfs` behind it
4. `04-iso-commands` — one `iso` command group, defined once, in every tool that uses ISOs

Each plan leaves the bats suites and `packages/pmm/tests/e2e` passing. 02 and 03 both change the
image directory; 02 does the layout, 03 the dispatch.

## Completion Criteria

- No `pim` command, package, library directory or state directory exists after
  `ppm install core/anfs` on a fresh machine; `grep -rw pim` over core and stack finds only history.
- `pmm image build debian-13 && pmm run debian-13` works on macOS (hvf) and Linux (kvm).
- `machines/images/debian-13/` and `machines/images/fedora-44/` contain every file their builds read except
  `finalize.sh`; `pmm image show debian-13` lists each with its path.
- A provisioner stowed by a test fixture package runs a step in a build, and changing a file its
  `fingerprint` names changes the build key.
- `pmm image list --json` is documented in CLAUDE.md's key table, and `anfs iso`, `pmm iso` and
  `ventoy iso` are the same commands.
- `packages/anfs/tests/roundtrip` and `roundtrip-macos` pass.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-470l](../items/anfs-470l-app-host-a-debian-13-child-with-docker.md) task, ready: app-host: a debian-13 child with Docker Engine for Kamal
- [anfs-ug4q](../items/anfs-ug4q-lab-a-truenas-scale-vm-as-the-lab-s-nas.md) plan, ready: Lab: a TrueNAS SCALE VM as the lab's NAS (shared storage for migration)
- [anfs-wvhe](../items/anfs-wvhe-pmm-drive-an-interactive-installer-keys.md) plan, ready: pmm: drive an interactive installer (keys plus screen/serial matching)
- [anfs-zi1pp](../items/anfs-zi1pp-pmm-0-18-live-snapshot-a-nested-kvm.md) task, ready: pmm 0.18 live snapshot: a nested-KVM guest (pve2) spun at 520% CPU after it
- [anfs-067x](../items/anfs-067x-pmm-image-export-push-of-an-installer.md) idea, draft: pmm image export/push of an installer image: its install state and the ssh key
- [anfs-7rg7](../items/anfs-7rg7-lab-stage-2-ceph-on-the-three-proxmox.md) plan, draft: Lab stage 2: Ceph on the three Proxmox nodes (mons, OSDs, a pool, HA test)
- [anfs-a5mu](../items/anfs-a5mu-pmm-installers-the-generic-steps-kind.md) plan, draft: pmm installers: the generic steps kind (QMP keys, OCR and serial waits), then record
- [anfs-whxu](../items/anfs-whxu-survey-dev-service-vm-images-that-don-t.md) plan, draft: Survey: dev-service VM images that don't containerize well (exercise pmm images usefully)
- [anfs-yqaf1](../items/anfs-yqaf1-pmm-isolated-networks-advertise-dns-and.md) bug, draft: pmm: isolated networks advertise DNS and a gateway; guests with DHCP on every NIC take them
- [anfs-w6iv](../items/anfs-w6iv-fold-pim-into-pmm.md) plan, done: Fold pim into pmm
- [anfs-je3g](../items/anfs-je3g-image-definition.md) plan, done: The image directory is complete
- [anfs-ygzm](../items/anfs-ygzm-provisioners.md) plan, done: Provisioners
- [anfs-j98f](../items/anfs-j98f-iso-commands.md) plan, done: One `iso` command group
- [anfs-3oay](../items/anfs-3oay-pmm-installer-kinds-the-seam-the-serial.md) plan, done: pmm installer kinds: the seam, the serial console socket, validate
- [anfs-3tqo](../items/anfs-3tqo-stack-stacks-cim-lab-the-lab-host-s.md) task, done: stack: stacks/cim-lab, the lab host's software (G9)
- [anfs-74nh](../items/anfs-74nh-pmm-a-project-s-snapshot-snapshot-create.md) plan, done: pmm: a project's snapshot (snapshot create --all, reset --all) (G4)
- [anfs-7j2wl](../items/anfs-7j2wl-pmm-a-made-machine-s-interfaces-follow.md) task, done: pmm: a made machine's interfaces follow its networks: at up (added, removed, address moved)
- [anfs-dre3](../items/anfs-dre3-cim-yq-prints-default-output-is-now-auto.md) task, done: cim: yq prints 'default output is now auto' 4x per run; pass -oy
- [anfs-fv7k](../items/anfs-fv7k-stack-router-a-pmm-image-from-debian-13.md) task, done: stack/router: a pmm image from debian-13 (nftables, keepalived, FRR), exported qcow2
- [anfs-fxou](../items/anfs-fxou-catalog-vocabulary-c-images-promoted-to.md) plan, done: Catalog vocabulary (c): images promoted to a top-level images/ kind
- [anfs-j00a](../items/anfs-j00a-stack-pmm-installers-with-the-truenas.md) task, done: stack/pmm-installers with the truenas kind; stack/truenas image (27.0.x)
- [anfs-cbec](../items/anfs-cbec-pmm-optional.md) plan, dropped: pmm is not part of the default install
- [anfs-f2jt](../items/anfs-f2jt-pmm-out-of-the-default-install-pcm-stays.md) task, dropped: pmm out of the default install (pcm stays, for the dashboard)
- [anfs-1o1r](../items/anfs-1o1r-zero-to-hero-2-backplane-vm-with-proxy.md) task, dropped: Zero to hero 2: backplane VM with proxy DHCP and netboot.xyz
- [anfs-3uoq](../items/anfs-3uoq-cim-in-the-virtual-lab-real-discovery-a.md) plan, dropped: cim in the virtual lab: real discovery, a qemu out-of-band adapter, answers by MAC
- [anfs-8wr6](../items/anfs-8wr6-zero-to-hero-3-answer-server-per-node.md) task, dropped: Zero to hero 3: answer server, per-node installer answers by MAC
- [anfs-iar5](../items/anfs-iar5-cim-lab-create-restore-up-down-reset.md) plan, dropped: cim lab: create, restore, up, down, reset, verify, status; lab.yml (G1)
- [anfs-irvx](../items/anfs-irvx-cim-backplane-no-host-wide-unprivileged.md) task, dropped: cim backplane: no host-wide unprivileged_port_start=53; give the service its ports
- [anfs-j0v8](../items/anfs-j0v8-recreate-node2-s-proxmox-lab-from-a-bare.md) plan, dropped: cim lab: a lab is a cim site on virtual metal, restored from its git repo on a bare amd64 box
- [anfs-jcqz](../items/anfs-jcqz-lab-vyos-as-the-lab-s-router-an.md) plan, dropped: Lab: VyOS as the lab's router (an automated install, cim's vyos kind)
- [anfs-k1ur](../items/anfs-k1ur-rws-production-cluster-what-the-lab-must.md) task, dropped: RWS production cluster: what the lab must reach (spec, with the person)
- [anfs-k4dd](../items/anfs-k4dd-zero-to-hero-1-pmm-blank-machines-that.md) task, dropped: Zero to hero 1: pmm blank machines that netboot (boot: network)
- [anfs-o02v](../items/anfs-o02v-cim-the-metal-provider-seam-metal-pmm.md) plan, dropped: cim: the metal provider seam, metal/pmm its first provider (G2)
- [anfs-p7hn](../items/anfs-p7hn-zero-to-hero-7-the-lab-as-a-cim-site.md) task, dropped: Zero to hero 7: the lab as a cim site, discover to cluster apply (cim's e2e)
- [anfs-pj692](../items/anfs-pj692-cim-truenas-kind-set-the-nas-s.md) task, dropped: cim truenas kind: set the NAS's interfaces (static compute and storage addresses)
- [anfs-q58r](../items/anfs-q58r-cim-site-benchmark-fio-for-disks-and.md) plan, dropped: cim site benchmark: fio for disks and pools, iperf3 between nodes on each network, one report
- [anfs-th2b](../items/anfs-th2b-zero-to-hero-6-proxmox-ve-installed-over.md) task, dropped: Zero to hero 6: Proxmox VE installed over PXE, unattended
- [anfs-v7oe](../items/anfs-v7oe-zero-to-hero-4-cim-out-of-band-interface.md) task, dropped: Zero to hero 4: cim out-of-band interface (pikvm first, no behaviour change)
- [anfs-xawn](../items/anfs-xawn-cim-node-names-in-the-hosts-layer.md) plan, dropped: cim: node names in the hosts layer (hostname, /etc/hosts, pvecm updatecerts) (G5)
- [anfs-yyys](../items/anfs-yyys-zero-to-hero-5-power-emulators-over-pmm.md) task, dropped: Zero to hero 5: power emulators over pmm (Wake-on-LAN listener, Redfish)
<!-- /dsm:items -->
