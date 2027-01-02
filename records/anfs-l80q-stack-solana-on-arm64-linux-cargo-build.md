---
type: item
id: anfs-l80q
title: "stack/solana on arm64 Linux: cargo-build-sbf, anchor via avm on a source-built Agave, txtx"
kind: task
state: done
unit_id: vyc5p2ov6a
created_at: "2026-12-16T07:41:04+08:00"
closed_at: "2026-12-16T08:15:12+08:00"
generated: {by: claude-code, at: "2026-12-16T07:41:04+08:00"}
---

# stack/solana on arm64 Linux: cargo-build-sbf, anchor via avm on a source-built Agave, txtx

## Spec

From LGAT's solana-spike on Sapphire (2026-12-16; stack/solana 0.1.6 built Agave 4.5.0 + Anchor
1.2.2 from source on arm64, ~2 h; part of anfs-xvox's dev VMs):
1. Agave 4.x's cargo-install-all no longer installs cargo-build-sbf, so `anchor build` can't find it:
   install it in the package.
2. avm's `anchor` wrapper insists on installing Anchor's recommended Solana (4.1.2) from a download
   with no arm64 build, and fails on the missing `active_release/version.yml`: write version.yml for
   the source build (and/or document `[toolchain] solana_version` in Anchor.toml);
   `~/.avm/bin/anchor-1.2.2` works directly.
3. txtx-cli 0.5.2's EVM add-on needs Foundry (`forge build`) and its submodule: make txtx optional
   (its own package) or declare Foundry; or deploy with anchor.
4. Pin versions (latest-stable unpinned makes the 2 h build unrepeatable); an image per stack
   (anfs-xvox step 2) so the build happens once.

## Log

### 2026-12-16

- state: ready → done (claude-code): stack/solana 0.2.0: Agave 4.1.2 (Anchor 1.2's recommended Solana in avm's map, so avm's anchor needs no [toolchain] solana_version), cargo-build-sbf 4.1.0 and Anchor 1.2.2 pinned in package.yml's meta.solana (SOLANA_{AGAVE,SBF,ANCHOR}_VERSION override; latest resolves); the arm64 source build in agave-install's layout (releases/<v>/solana-release/{bin,version.yml}, active_release linked) so agave-install init and avm find it; cargo-build-sbf/cargo-test-sbf into the release's bin; avm at the Anchor tag; ~/.avm/bin on PATH. txtx split into stack/txtx 0.1.0 (pinned 0.5.2), its arm64 build given a no-op forge when there is no Foundry. Stubbed tests in packages/{solana,txtx}/tests/install.bats. stack@bd43daa, stack@20a4602. The real build is proven on Sapphire (anfs-xvox's Log).
