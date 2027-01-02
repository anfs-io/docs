---
type: item
id: anfs-zbtf
title: "Push: exploration"
kind: plan
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-14T09:52:10+08:00"
closed_at: "2026-12-24T17:42:40+08:00"
objective: "Where pushing images lives, and to which kinds of repository, for pmm and pcm"
---

# 05 — Push: exploration

The person (2026-12-14): explore push, including the backend repositories we might push to. The
options so far are in `anfs-ydvw-review.md`, "Push: open" (A: pmm push with per-provider plugins;
B: a separate tool; C, recommended: OCI registries in pmm and pcm, a cloud's image store is
deployment).

## To find out

- **The repositories**, for each: what it stores (a container image, a VM disk, a tart image), how
  it authenticates (where its credentials come from: vsm/fnox), what pushes to it (podman, tart,
  oras, the cloud's CLI or API), and whether an OCI artifact is accepted:
  - OCI registries: GHCR, Docker Hub, Harbor, a local `registry:2` (a pcm container), ECR, GAR;
  - VM stores: a Proxmox template, an AMI, a GCP image, a Hetzner snapshot, DigitalOcean;
  - plain storage: S3 or any object store, a file share.
- **tart's own push** (OCI already) and qcow2 as an OCI artifact (`oras`): can a Proxmox or a cloud
  import pull one directly?
- **Who holds per-provider code** if any is needed: provider packages (like vsm's backends), cim's
  OpenTofu, or a deploy tool.
- **pcm's side**: a service whose compose builds an image; what its push names.

## Output

A table of repositories against these questions, a recommendation among A, B and C (or another),
and the commands it implies (`pmm image push`, `pcm push`). No code.

## Decided (the person, 2026-12-14)

All six of `anfs-zbtf-push.findings.md`'s decisions, as recommended:

1. **Option C, reconciled with pdm.** Registries are pmm's and pcm's. A cloud's image store is
   pdm's `publish`, with one provider per cloud in its package, Proxmox first. `deploy.md` is
   changed: a registry is not a target.
2. **oras is pmm's client for qcow2** (a new dependency of core/pmm).
3. **Credentials:** a one-time `podman login`/`tart login` now; a `docker-credential-fnox` helper
   from stack/fnox later, when an agent or a second registry needs it.
4. **Defaults:** `PMM_IMAGE_REGISTRY` and `PCM_REGISTRY`, tagged `<arch>-<build key>` plus
   `latest`.
5. **The anfs media types** (`application/vnd.anfs.pmm.*`) are written into core AGENTS.md.
6. **Order:** `pmm image push|pull` after cloud-init (a pulled image needs keys at first boot);
   `pcm push|pull` and a local `registry:2` service any time.

## Log

### 2026-12-24

- state: ready → done (claude-code)
