---
type: item
id: anfs-qu6ti
title: "install.sh --dev: brew only for prerequisites, the kernel at main, tools linked from the clone"
kind: task
state: draft
unit_id: platform
name: cushion
created_at: "2026-12-31T14:37:29+08:00"
epic_id: anfs-az85u
generated: {by: claude, at: "2026-12-31T14:37:29+08:00"}
---

# install.sh --dev: brew only for prerequisites, the kernel at main, tools linked from the clone

## What (badger Q10, piece 1)

`install.sh --dev` (the curl line's script, kernel `install.sh`): a fresh machine like this Mac, on main.
- Brew only for what anfs runs on (bash on macOS, yq, jq, git; mise through anfs/mise when a package needs it): Homebrew installed when missing, as today; no anfs formula, no tap.
- The kernel cloned at main into its source path (`~/.local/share/anfs/sources/anfs/kernel`, the paths register's), `anfs`, ppm and the rest linked into `~/.local/bin` from the clone, as this Mac has them.
- `anfs setup --dev` run from the clone: the other sources at main, the base packages, the door's layer (agents by default, `--fleet`), the person's org.
- After: `anfs source pull` (and `ppm install` where a package needs it) brings what is pushed; `anfs implode` then the curl line again starts clean. `anfs doctor` and `anfs version` say "dev, on main at <sha>".
- Without `--dev`: unchanged (the formula at the release: what Melissa gets).
Tests with fakes (brew, git, the network): `--dev` installs no formula, clones at main, links from the clone, runs the clone's setup; implode after it leaves the machine as before.
