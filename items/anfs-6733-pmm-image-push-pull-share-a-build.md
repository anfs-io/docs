---
type: item
id: anfs-6733
title: "pmm image push/pull: share a build between hosts over the tailnet"
kind: plan
state: ready
unit: machines
after: [anfs-j9p7]
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T17:42:26+08:00"}
---

# pmm image push/pull: share a build between hosts over the tailnet

## Spec

The person, 2026-12-16. Images (stack/machines/images/solana-dev, rails-dev: anfs-j9p7) are
definitions; a build is a qcow2 in `$PMM_DATA_HOME/images/<name>/<arch>/` with its ssh key in
`$PMM_DATA_HOME/keys/` and its record (key, tested_key, exports). Each host builds its own
(solana-dev ~2 h). `pmm image export` writes one standalone qcow2; there is no import, so a copied
file is not a build on the other host.

**Decided:** (the person, 2026-12-16) the tailnet first; later back ends Cloudflare R2 (images for
others: ~10 GB free, no egress fees; the website's account, anfs-mu2l) and an RWS-hosted registry
(a tenant service on the tailnet). GitHub's free tiers were weighed: private Packages and LFS too
small for multi-GB images; public Packages only for generic images; release assets (2 GB per
file) possible but likely needing parts.

- `pmm image push <image> <host>` / `pmm image pull <image> <host>`: export (with its `from:`
  chain, compressed), copy over ssh on the tailnet (rsync, resumable), **import** on the other side:
  the build, its key and its record, verified (checksum; the definition's key must match the
  receiver's definition, else refuse or mark stale); `--arch` (both Macs and the Pis are arm64).
- `pmm image import <file>` as the primitive the transports use.
- A transport interface so R2 (S3 API) and an RWS registry (OCI, e.g. oras) plug in later as
  back ends, without changing push/pull's shape.
- Then anfs-j9p7's end-to-end test builds once on Sapphire and mbp2 pulls.
