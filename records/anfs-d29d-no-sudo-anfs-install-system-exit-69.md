---
type: item
id: anfs-d29d
title: "no-sudo anfs install system: exit 69, misleading; exit 77 and the sudo ask must reach install.sh"
kind: bug
state: done
unit_id: 4s0uotm6r0
created_at: "2026-12-16T20:26:59+08:00"
closed_at: "2026-12-16T20:26:59+08:00"
generated: {by: claude-code, at: "2026-12-16T20:14:46+08:00"}
---

# no-sudo anfs install system: exit 69, misleading; exit 77 and the sudo ask must reach install.sh

## Spec

Found by anfs-khyn's lifecycle run 3 (remote loop, no sudo): `anfs install system` hit ppm's
"Installing system packages needs sudo; ask an admin to install: podman podman-compose uidmap passt
dbus-user-session nftables aardvark-dns", marked the core packages failed, went on to the next
kind and exited 69 with the misleading "psm is still not installed after the packages, and the
stack has skills". The 77 and the sudo request must reach `anfs install`'s and install.sh's exit.

## Log

### 2026-12-16

- state: ready → done (claude-code)
Fixed in core@ba0c00d (anfs 0.38.5). ppm already exits 77 there (pinned: ppm sudo-exit.bats).
`anfs install`: a tool exiting 77 is noted (`STACK_NEEDS_SUDO`); once that kind is recorded the
install stops with 77, the tool's own line, a summary and `anfs: installing <stack> needs sudo
(said above): have an admin run that, or run anfs install <stack> in a terminal; then run it
again`; no later kind runs. install.sh's `install_packages` passes 77 on with a warning to rerun
it, any other failure as before. AGENTS.md (Stacks) says so. Tests: stacks.bats 44/44 (new),
install-sources.bats (new), sudo-exit.bats 1/1.
