---
type: item
id: anfs-6733
title: "pmm image push/pull: share a build between hosts over the tailnet"
kind: plan
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T17:42:27+08:00"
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

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code): core d682453, core/pmm 0.13.0.
  - `pmm image export` writes `<out>.manifest.yml` (0600) beside the qcow2: image, id, arch, build
    key, **definition key** (`def_key`: build_key with the parent's definition key in place of its
    build's, so it needs no build; null when the build is stale), tested_key, sha256 of the qcow2
    and the UEFI vars, the root image's ssh key. An export already there for the key is reused.
  - `pmm image import <file|manifest> [-f] [-n] [--name] [--arch] [--move]`: verified (checksums,
    arch, definition key; an ISO root's key must match this host's), then `<key>.qcow2` + meta.yml
    with `imported:`. A differing or missing definition is refused (65); `-f` imports it stale.
    An imported build is current while its definition key is: `image build` / a machine's `up`
    do not build its parents.
  - `pmm image push|pull <image> <host> [-n] [--arch]`: export -c + transport put / transport get
    + import. ssh: `rsync -t --partial --compress` over `$PMM_SSH` into the far side's
    `$PMM_CACHE_HOME/inbox`, `pmm image import --move` there (pull: `pmm --json image export -c`
    there, copied back); a push the far side already has copies nothing. Transport =
    `xfer_<t>_put` / `xfer_<t>_get`; `s3://` (R2) and `oci://` (RWS registry, oras) are
    documented stubs (69).
  - Tests: `packages/pmm/tests/image-transfer.bats` (5, a second HOME behind
    `tests/stubs/fake-remote-ssh`, real rsync and qemu-img), plus image-build.bats and
    image-sources.bats: all pass. Docs: AGENTS.md (Images), `pmm help images`, pmm-images skill.
- **Sapphire → mbp2** (both on core/pmm 0.13.0, stack at the same commit so solana-dev's
  definition key agrees; mbp2's tailnet name is `roberts-macbook-pro`; mbp2 needs Remote Login,
  or Tailscale SSH, for Sapphire to reach it):
  - on Sapphire: `pmm image push -n solana-dev roberts-macbook-pro`, then
    `pmm image push solana-dev roberts-macbook-pro`
  - or on mbp2: `pmm image pull solana-dev <Sapphire's tailnet name>` (Sapphire was not in mbp2's
    `tailscale status` on 2026-12-16: check `tailscale status` there for its name)
  - then on mbp2: `pmm image show solana-dev` (state built, imported) and `pmm run solana-dev --rm`.
- Left: anfs-j9p7's end-to-end (build on Sapphire, mbp2 pulls) is the person's run; no real
  transfer was made here.
