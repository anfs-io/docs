---
type: item
id: anfs-qu6ti
title: "install.sh --dev: brew only for prerequisites, the kernel at main, tools linked from the clone"
kind: task
state: done
unit_id: i1bzyccu4i
name: cushion
created_at: "2026-12-31T14:37:29+08:00"
epic_id: anfs-az85u
closed_at: "2026-12-31T16:46:38+08:00"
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

## Log

### 2027-01-01

- fixed: job cushion-fix, kernel 349a9c1e (report 9b14d9a3): anfs setup puts its own distro/bin on PATH for its run, so install.sh --dev finishes on a new host; install-dev.bats 7/7 (fix suite skipped for load)

### 2026-12-31

- state: draft → done (claude): install.sh --dev built and merged (kernel 7f6c1310)
- Built and merged: install.sh --dev (kernel 2e0a611f, 7f6c1310), not pushed
  - Built (kernel 2e0a611f, 7f6c1310; job cushion-dev, merged ff-only, not pushed). `install.sh --dev`: none of anfs's formulas, no tap; what anfs runs on read from the tap's formulas (the door's and the anfs-io/tap ones it depends on: depends_on, the OS's block; --tap's checkout, else raw.githubusercontent.com/anfs-io/homebrew-tap at main), those Homebrew has not brewed and recorded (formulas=, so implode --all takes them); the kernel cloned at main into its source path (anfs_path_reply source, roots.sh and the register downloaded with the bootstrap libraries) or --sources DIR's; then the clone's `anfs setup --dev --door <agents|fleet|core>` with --repo, --as, --sources and the packages (--install) passed on. Without --dev unchanged.
  - `anfs setup --door NAME`: one door's layer file (a checkout has every one's); a name no file has stops before anything. `anfs version` and `anfs doctor` are no commands: `anfs --version` says `anfs 0.52.0 (dev, on main at <sha>)` from a checkout, `anfs validate`'s summary ends `(dev, on main at <sha>)`, `anfs installation validate` has an `anfs install` row. ANFS_TOOL_HOMES checks the updater's logs and ~/.local/lib/anfs too, so implode --all leaves the home as it was (the e2e test: a Mac home identical before and after).
  - Tests: packages/core/tests/install-dev.bats 6 of 6 (fakes brew, git, curl; the last runs the real setup --dev and implode --all on a copy of the checkout), install-brew, setup (two --door tests; the clone test fixed to follow VERSION, failing on main), version, bash-floor, validate ok; tests/ownership.sh, layering.sh, calls.sh exit 0. The fix suite (--changed main): the same 52 tests in 34 files fail on main and on the branch, by name. validate.bats's terminal test flakes under load (the summary's " in Ns"), on main too.
  - Filed anfs-01kgg: install.sh's packages reach anfs setup as steps without --dev (setup's --install is declared only by the onboard questions, unknown before the kernel is cloned).
  - The person's line on Sapphire, after `anfs source push anfs/kernel`: `curl -fsSL https://raw.githubusercontent.com/anfs-io/system/refs/heads/main/install.sh | bash -s -- --dev` (add `--fleet` for the fleet door).
