---
type: document
kind: findings
created_at: "2026-12-14T13:12:32+08:00"
description: Where pushing images lives and which repositories it reaches, from the facts (researched 2026-12-14)
---

# 05 — Push: findings

Researched 2026-12-14 (web sources below, each read that day). No code.

Context read first: this plan, `anfs-ydvw-review.md` ("Push: open"), `../units/machines.md`, the
resources unit's "Decided" (pcm and pmm share commands where the meaning is the same), core
AGENTS.md's pmm sections (images, `export`, tart), `../units/vsm.md`, `../units/secrets.md`, and two units
02's options did not name: **`../units/deploy.md`** (pdm: targets, providers, `publish`, already
decided) and **`../units/machine-images.md`** ("`export`, not `publish`: publish is the deploy tool's
word").

## The repositories

"OCI artifact" means a manifest whose layers are not a container filesystem (a qcow2, a tart VM),
pushed with `oras`, `podman artifact` or `tart push`.

### OCI registries

| Registry | Stores | Auth, and where credentials come from | What pushes | OCI artifact | VM disk import from it |
| --- | --- | --- | --- | --- | --- |
| **GHCR** | images, artifacts, tart VMs (Cirrus Labs publish theirs here) | PAT with `write:packages`; static: fnox value | podman, oras, tart | yes [2][3] | none of the clouds; KubeVirt, Ironic |
| **Docker Hub** | images, artifacts | user + access token; static: fnox | podman, oras, tart | yes (ORAS >= 0.15) [4] | as GHCR |
| **Harbor** | images, artifacts (OCI since 2.0, 2020) | user or robot account; static: fnox | podman, oras, tart | yes [2][5] | as GHCR |
| **`registry:2`** (CNCF distribution; a pcm container) | anything OCI | none on the shared network, or htpasswd | podman, oras, tart | yes [6] | as GHCR; the cheap local cache |
| **ECR** | images, artifacts | 12 h token from AWS credentials (`aws ecr get-login-password` or the `ecr-login` credential helper); podman reads `credHelpers`, not `credsStore` [7] | podman, oras, tart | yes [8]; repository must exist first | none (AWS imports from S3 or EBS) |
| **GAR** (Artifact Registry, Docker format) | images, OCI artifacts | short-lived token from gcloud (`gcloud auth configure-docker` helper) | podman, oras, tart | yes (OCI Distribution 1.1) [9] | none (GCP imports from GCS) |

One generic client covers every row. The only per-provider part is the short-lived token for ECR
and GAR, already solved outside us by credential helpers, which podman [7][10], oras and tart [1]
all read from the auth file. A cloud's package (stack/aws, a stack/gcloud) ships its helper and
the `credHelpers` line; pmm and pcm never see AWS.

### VM stores

| Store | Stores | Auth, where from | What pushes | Takes an OCI ref? | Import path for a pmm build |
| --- | --- | --- | --- | --- | --- |
| **Proxmox VE** template | VM with `template: 1` | API token or ssh as root to the node; fnox | `qm`/`pvesh`, or the API | No for VMs: 9.1's "Pull from OCI Registry" makes LXC templates only (tech preview) [11][12] | qcow2/raw/vmdk into a storage with the `import` content type (upload or `download-url`), then `qm set --scsi0 <st>:0,import-from=<st>:import/x.qcow2`, `qm template` [13]; deploy/02 already chose scp + `qm importdisk` |
| **AWS AMI** | EBS snapshot + AMI | IAM; VM Import also needs the `vmimport` role [14] | `aws ec2 import-image`/`import-snapshot` (from S3), or coldsnap (EBS direct APIs: no S3, no role) then `register-image` [15] | No | VM Import: raw, VMDK, VHD/VHDX, OVA; not qcow2; not arm64 [16]. coldsnap writes raw to a snapshot, any arch |
| **GCP image** | Compute Engine image | service account / gcloud | `gcloud compute images create --source-uri gs://...` [17] | No | `disk.raw` (1 GB multiple, MBR or hybrid GPT) in `tar --format=oldgnu -Sz`, in GCS. The import service is deprecated for `compute migration image-imports` [18]; the raw path needs neither |
| **Hetzner Cloud** snapshot | snapshot | `HCLOUD_TOKEN`; fnox | no upload API: temp server in rescue, write disk, snapshot (`hcloud-upload-image`, third-party) [19][20] | No | raw/qcow2 at a URL or local; costs a server-hour |
| **DigitalOcean** custom image | custom image | API token; fnox | `POST /v2/images {url, region, distribution}` [21] | No | a plain HTTP(S) URL ending in the file name; raw/qcow2/vhdx/vdi/vmdk, gz/bz2, < 100 GB [21] |

Consumers that do pull a VM disk from a registry: KubeVirt (containerDisk; CDI) [22], OpenStack
Ironic (`oci://` image_source, experimental) [23]. None of the clouds above, nor Proxmox.

### Plain storage

| Store | Stores | Auth | What pushes | Role |
| --- | --- | --- | --- | --- |
| **S3 / any object store** | any file | access key; fnox | `aws s3 cp`, rclone | the staging area AWS, GCP, DO require; a provider's step, not a push target |
| **A file share** | files | the share's | cp, rsync | `pmm image export`'s output, copied |

## Answers

- **tart push is already OCI**: `tart push <vm> <ref>...`; `tart login` (Keychain), docker credential
  helpers, or `TART_REGISTRY_USERNAME/PASSWORD` (+ `_HOSTNAME`) [1]. Only tart pulls it. pmm's tart
  build is `pmm-image-<name>-<key>` in tart's store: push is one call.
- **qcow2 as an OCI artifact works on every registry, but no cloud and not Proxmox imports from
  one.** A registry is the store and hand-off, never the last hop.
- **`podman artifact`** (5.4+, experimental) could replace oras [24], but on macOS it copies through
  the podman VM. oras (static binary) is the better client for pmm.
- **Size**: tart chunks its disk. A qcow2 is one layer: fine on GHCR, Hub, Harbor, ECR (52 GB; 200 GB
  from Aug 2026 [25]); DO's registry caps a layer at 5 GB. Compress before push.
- **Per-provider code**: registry tokens in credential helpers (cloud packages); image stores in
  pdm providers (`core/pdm-proxmox`, as `deploy.md` decided) — A's packaging, in the deploy tool.
- **pcm**: a built service's image is its `image:` (`localhost/anfs-ui:dev`); push is
  `podman push <local> <dest>`. Per container-images, an app's repo publishes its own image (CI);
  `pcm push` is for pcm-built images without CI.
- **A pulled VM image needs a way in**: pmm images are key-only, the private key never pushed; a
  pulled build needs first-boot keys (cloud-init; tart: the macOS subset). So `pmm image pull`
  depends on the cloud-init plan.

## Recommendation: C, reconciled with the deploy unit

02 described the cloud side as "OpenTofu or a later deploy tool"; that tool is designed
(`deploy.md`, pdm) with a provider contract and `publish`. So:

1. **Registries in pmm and pcm** (docker's model), generic, no per-provider code: `tart push`,
   `oras` for qcow2, `podman push`/`pull`.
2. **Image stores are pdm's `publish`**, a provider per cloud in its package, taking a registry ref
   or a `pmm image export`, converting (qemu-img), staging (S3/GCS/URL), importing. Proxmox first.
3. **Object storage is a provider's staging step.**

Not A: credentials, remote failure modes and SDKs in pmm, and pcm would need plugins for registries
that need none. Not B alone: registry push is one client call and needs what pmm knows (build key,
arch, `from:` chain).

**Conflict to fix in `deploy.md`**: "a registry is a target… cannot belong to pmm or to pcm".
Under C pdm's providers consume registry refs. "`export`, not `publish`" still stands.

## Commands it implies

```
pmm image push <image> <ref> [--arch A]
pmm image pull <ref> [--name N]
pmm image export <image> [--format qcow2|raw|vmdk] [-o path]
pcm push <service> [<ref>]
pcm pull [<service>]
pdm publish <image> --to <target>
```

- qemu: export (flatten `from:`) → `oras push <ref> disk.qcow2:application/vnd.anfs.pmm.disk.qcow2
  --artifact-type application/vnd.anfs.pmm.image.v1` with annotations (name, build key, arch,
  distro, user, source). Two arches: an OCI index.
- tart: `tart push pmm-image-<name>-<key> <ref>`.
- pull into `$PMM_DATA_HOME/images/<name>/<arch>/` under the annotated key, listed FROM `<ref>`;
  and `from: <ref>` in `image.yml`.
- push refuses an untested build without `-f`.

| What | Lives | Example |
| --- | --- | --- |
| Registry short-lived tokens | credential helper in the cloud's package | stack/aws: `docker-credential-ecr-login` |
| Static registry tokens | fnox values → login store | `GHCR_TOKEN` |
| Publish to an image store | pdm provider in the cloud's package | `core/pdm-proxmox`; later AWS (coldsnap or S3+vmimport), GCP, DO, Hetzner |
| Staging | inside that provider | |
| In pmm or pcm | none | |

## Decisions for the person

1. C as refined; `deploy.md`'s "a registry is a target" changed.
2. oras as pmm's qcow2 client (new dependency of core/pmm).
3. Credentials: (a) `podman login`/`tart login` once, or (b) `docker-credential-fnox` from
   stack/fnox. Recommended (a) now, (b) later.
4. Default destinations `PMM_IMAGE_REGISTRY`/`PCM_REGISTRY`; tag `<arch>-<build key>` + `latest`.
5. anfs media types recorded in core AGENTS.md.
6. Order: pmm push/pull after cloud-init; pcm push/pull and a local `registry:2` any time.

## Sources (read 2026-12-14)

1. https://tart.run/quick-start/
2. https://oras.land/docs/compatible_oci_registries
3. https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry
4. https://docs.docker.com/docker-hub/repos/manage/hub-images/oci-artifacts/
5. https://goharbor.io/blog/harbor-2.0/ (2020-05); https://goharbor.io/docs/main/administration/user-defined-oci-artifact/
6. https://github.com/distribution/distribution/releases; https://opencontainers.org/posts/blog/2024-03-13-image-and-distribution-1-1/
7. https://docs.aws.amazon.com/AmazonECR/latest/userguide/Podman.html
8. https://aws.amazon.com/blogs/containers/oci-artifact-support-in-amazon-ecr
9. https://docs.cloud.google.com/artifact-registry/docs/supported-formats
10. https://man.archlinux.org/man/containers-auth.json.5
11. https://www.virtualizationhowto.com/2025/11/proxmox-ve-9-1-launches-with-oci-image-support-vtpm-snapshots-and-big-sdn-upgrades/
12. https://lists.proxmox.com/pipermail/pve-devel/2025-October/075883.html
13. https://lore.proxmox.com/all/20250408142239.3527806-1-d.csapak@proxmox.com; https://www.pulumi.com/registry/packages/proxmoxve/api-docs/download/file
14. https://docs.aws.amazon.com/vm-import/latest/userguide/required-permissions.html
15. https://github.com/awslabs/coldsnap; https://docs.aws.amazon.com/AWSEC2/latest/APIReference/API_RegisterImage.html
16. https://docs.aws.amazon.com/vm-import/latest/userguide/prerequisites.html
17. https://docs.cloud.google.com/compute/docs/import/import-existing-image
18. https://docs.cloud.google.com/sdk/gcloud/reference/compute/images/import; https://docs.cloud.google.com/sdk/gcloud/reference/compute/migration/image-imports/create
19. https://apricote.github.io/hcloud-upload-image; https://pkg.go.dev/github.com/apricote/hcloud-upload-image/hcloudimages
20. https://docs.fedoraproject.org/ca/fedora-coreos/provisioning-hetzner/
21. https://docs.digitalocean.com/products/custom-images/how-to/upload; https://docs.digitalocean.com/products/custom-images/reference/api/
22. https://docs.okd.io/latest/virt/creating_vms_advanced/creating_vms_cli/virt-creating-vms-from-container-disks.html; https://github.com/kubevirt/containerized-data-importer/blob/main/doc/image-from-registry.md
23. https://docs.openstack.org/ironic/2026.1/admin/oci-container-registry.html
24. https://docs.podman.io/en/v5.8.0/markdown/podman-artifact.1.html
25. https://aws.amazon.com/about-aws/whats-new/2026/08/amazon-ecr-image-layers/ (title only); https://docs.aws.amazon.com/AmazonECR/latest/userguide/service_limits.html

Not confirmed: a GHCR per-layer limit; Hetzner's changelog (not read directly); coldsnap →
register-image → boot end to end.

Closed done by the coordinator (2026-12-24, triage of the ready items): exploration: Decided 2026-12-14 (findings, no code); push built another way (anfs-6733 done).
