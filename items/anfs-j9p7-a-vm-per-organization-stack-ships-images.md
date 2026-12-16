---
type: item
id: anfs-j9p7
title: "A VM per organization: stack ships images, an organization's source ships machines"
kind: plan
state: draft
unit: machines
after: [anfs-xe2c]
created: 2026-12-16
generated: {by: claude-code, at: "2026-12-16T15:47:34+08:00"}
---

# A VM per organization: stack ships images, an organization's source ships machines

## Spec

The person's idea, 2026-12-16. Each organization works in its own VMs, with its toolchain baked
in, isolated from the others (projects, credentials, agents), each a machine on the tailnet and an
onboarding test of its own.

- **stack ships images by capability** (`stack/machines/images/solana-dev`, `rails-dev`: `from:
  debian-13` plus packages, built once; solana-dev today is only in mbp2's pmm config).
- **An organization's source ships machines** (`lgat/machines/solana/machine.yml`: `image:
  solana-dev`, size, ports, volumes; lgat has solana and rails, cnfs has rails). `pmm up
  lgat/solana` works from any Mac, the source inactive there (after anfs-xe2c).
- **The organization's source is what goes inside**, by convention: a machine defined in lgat's
  source installs lgat's source in the guest (the `anfs` provisioner's `sources:` overrides).
- Detection (anfs-xvox step 2, `ppm detect`) checks or suggests a machine's image and packages;
  it does not replace declared images (a Solana toolchain takes ~2 h to build on arm64).

**Decided:** (the person, 2026-12-16) the person's own source goes in no VM. The Macs are the
person's, the Raspberry Pis are RWS's; everyone else gets a VM of their own. An organization VM
carries core, stack and its organization's source only.
**Decided:** (the person, 2026-12-16) git identity and the like live in each organization's source
(always the goal; the layering confused it); never taken from the host's dotfiles. Whether any of
it is ever carried in from the host is deferred. Agent and API credentials: the proxy (after).
**Decided:** (the person, 2026-12-16) a machine from a source is named `<source>-<name>`
(`lgat-solana`, `cnfs-rails`) unless its machine.yml sets `name:` (pmm's "a name is one
machine": the name is the disk, snapshots and state, so two sources' `rails` must not collide).

Costs: memory (solana-dev wants 12 GB: Sapphire runs a couple, a laptop one); images built per
host (or shared later).
