---
type: item
id: anfs-y7xwg
title: "anfs reads ppm's tracker and package.yml itself: through ppm list --json and --meta"
kind: plan
state: draft
unit: ppm
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T05:03:27+08:00"}
---

# anfs reads ppm's tracker and package.yml itself: through ppm list --json and --meta

## Spec

One tool keeps each kind (core AGENTS.md, "One tool keeps each kind"; anfs-860hm): packages are
ppm's, so its tracker (`$PPM_STATE_HOME/installed`) and a package's `package.yml` are read through
`ppm list --json` and `ppm list --meta <key>`, never as files. The ratchet (core's
`tests/ownership.sh`) lists these as debts with this item, 20 lines of `.ownership-allow`:

- kernel: `distro/bin/anfs` (the rpc declarations' tracker reads), `lib/anfs/` config.sh,
  kinds.sh (the register's cache stamp), onboard.sh, paths.sh (it defines `PPM_*_HOME`), rename.sh,
  report.sh, sections.sh, setup.sh, skill.sh, stacks.sh (state); cli.sh, onboard.sh, skill.sh,
  stacks.sh, tool.sh (package.yml parsed); rsm's facts.sh (package.yml versions from git history).
- extensions: `images/solana-dev/test.sh`, `packages/cli` (the `tsap` shell function), `packages/fnox`'s
  install.sh.

When this is done:

- When core or a package needs what ppm installed, or a package's metadata, it shall call ppm's
  commands; `.ownership-allow` shall have no `:ppm:` line.
- Where a read is a hot path (the kinds register, the rpc declarations), measure the command first;
  if it is too slow, ppm gains a cheaper read (a stamp, a cached list), not a file read elsewhere.

Some may be core's to keep (paths.sh setting the variable, tool.sh checking a manifest): say so
and move the declaration, rather than allowing it.

## Log

### 2026-12-24

- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): its `:ppm:` debts.
