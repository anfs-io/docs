---
type: item
id: anfs-01kgg
title: "install.sh's packages reach anfs setup as steps: none is installed"
kind: bug
state: draft
unit_id: platform
name: teak
created_at: "2026-12-31T15:31:04+08:00"
generated: {by: claude, at: "2026-12-31T15:31:06+08:00"}
---

# install.sh's packages reach anfs setup as steps: none is installed

## What

install.sh (kernel) passes the packages it is given (`install.sh ... <package...>`, `_ANFS_INSTALL_PACKAGES`) to `anfs setup` as arguments, which setup takes as steps (`anfs setup [STEP...]`: steps only, no install), so no package named is installed. setup's `--install` is the install's list, but it is an onboard question's option, declared by a source's package: on a fresh machine (before setup clones the kernel) `anfs setup --install x` is an unknown option (64). `--dev` passes `--install` (the clone is there by then, cushion anfs-qu6ti); the formula path is unchanged, its test (install-brew.bats, main's) asserting `anfs setup acme/extra`.

Fix: setup declares `--install` itself (not only through onboard_options), install.sh passes the packages as `--install a,b`, the test changed with it.
