---
status: review
objective: Where pushing images lives, and to which kinds of repository, for pmm and pcm
---

# 05 — Push: exploration

The person (2026-12-14): explore push, including the backend repositories we might push to. The
options so far are in `../02-review/plan.md`, "Push: open" (A: pmm push with per-provider plugins;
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
