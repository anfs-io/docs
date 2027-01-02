---
type: item
id: anfs-pib0
title: "an image per stack: the anfs step's build key follows its packages, not every source's commit"
kind: idea
state: draft
unit_id: vyc5p2ov6a
name: wolf
created_at: "2026-12-16T08:15:58+08:00"
generated: {by: claude-code, at: "2026-12-16T08:15:48+08:00"}
---

# an image per stack: the anfs step's build key follows its packages, not every source's commit

## Spec

Found preparing anfs-xvox step 2 (an image per stack, e.g. `from: debian-13` plus stack/solana,
a two-hour build on linux-arm64). pmm already makes such an image: a child of `debian-13` with
`build: {disk: 80G}` (anfs-bc22) and one `anfs` step (`packages: [stack/solana]`). What is
missing is its cache key. The `anfs` provisioner's `fingerprint` (core
`lib/pmm/provisioners/anfs`) names:
- `sources: host`: the step and every host source's commit plus a hash of its uncommitted
  changes. Any commit in any source (core, stack, lgat, a docs edit) makes the image stale, and the
  next machine made on it rebuilds for two hours.
- `sources: pushed`: the step only. The key never moves: a new stack/solana (new pins) reaches the
  image only by `pmm image build -f`, and nothing says the build is behind.

Expected: the key follows what the step installs, the packages named and their dependency closure
at the versions their sources have (`ppm`'s resolve and each layer's `package.yml` version; for
`host`, plus those packages' directories' tree hashes, so an uncommitted change in one counts),
not the sources' commits. Then `pmm image list` says `stale` exactly when a package the image
installs changed, and a machine for a project is up in seconds otherwise. Same question for
`repo:` (its `user.list`). Needs a `ppm` query that prints a package closure with versions
(`ppm install -n --json` may already be it).
