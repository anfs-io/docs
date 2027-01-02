---
type: item
id: anfs-lgdqk
title: "A developers' package implode keeps: standalone tools for when anfs is gone or broken, sweep first"
kind: plan
state: draft
unit_id: cwhv6gnfe2
created_at: "2026-12-24T11:05:12+08:00"
blocked_by_ids: [anfs-g3v89]
needs: person
tags: [fleet]
name: tugboat
generated: {by: claude-code, at: "2026-12-24T11:03:39+08:00"}
---

# A developers' package implode keeps: standalone tools for when anfs is gone or broken, sweep first

**Decided:** (the person, 2026-12-25) a developer package of its own, apart from anfs/tool. It
depends on nothing of anfs's framework and holds only what must work when anfs is gone, broken or
half-installed. The flow: install the core formula (the tap), which brings ppm; `ppm install
<the package>`; the developer then has standalone tools, sweep first. The package is on implode's
keep list (`meta.implode: keep`, like tsm and ssh), so they still have the tools after an implode.
anfs/tool (`anfs tool new|check`, `anfs callback list`, the anfs-tool skill) stays separate. Its
commands need core's libraries, so they could not be the ones that work after an implode.

**Decided:** (the person, 2026-12-25) sweep becomes `anfs sweep`: a report by default, plus
`--clean` and `--restore`. It is a top-level anfs command that only this package ships. A
developer gets it by installing the package; a user's anfs does not have it, and that is fine.

## Evaluation (Claude, 2026-12-25)

Read only. I read the kernel's local `implode` branch (`git log main..implode`): `sweep.sh`,
`distro/lib/ppm/keep.sh`, implode and `_implode_bootstrap` in `distro/bin/anfs`, `install.sh`,
`tests/layering.sh` and `packages/tsm`. I also read the tap's `anfs-core.rb` and `anfs.rb`,
`packages/tool` and `anfs source -h`, and the anfs source's `tests/LIFECYCLE.md` and
`lifecycle.bash`. Items: anfs-ignk0, anfs-g3v89, anfs-d95zx, anfs-khyn and anfs-jtecu. I also
searched the store for work done by hand, with the items it found cited below. Nothing was run.

### What survives an implode today (the facts the design rests on)

- A plain `anfs implode` keeps every formula install.sh added. That is anfs-core (anfs, ppm,
  stm and core's library in Homebrew's prefix), the door (anfs or anfs-fleet), jq, yq, bash and
  git. It also keeps Homebrew and mise's installs. `--all` takes what the bootstrap record lists:
  install.sh records `formulas anfs-core` plus the door, and `--all` runs `brew uninstall` on
  them. When anfs installed Homebrew itself, `--all` runs Homebrew's own uninstaller instead.
  So the person's form, "implode takes everything except the core formula and the keep list;
  `--all` takes everything", is today's behaviour, with one difference: today the door is
  kept too (Q2).
- After a plain implode, a kept package still has core's library. tsm finds `lib/anfs`
  beside `command -v anfs`. After `--all` it does not, and tsm exits 69 ("the anfs library is
  missing"). The same happens after `sweep.sh --clean`, which uninstalls the tap's formulas,
  anfs-core included (Q3).
- What kept means. A kept package's links become real copies before the sources go, its
  software stays and no hook of its runs. Its record moves to
  `~/.local/state/ppm/kept/<org>/<pkg>.yml`, with each copy's cksum. A reinstall adopts the
  copies. No ppm command removes a kept package once ppm's state is gone (ppm README, "Kept by
  Implode"), and after `--all` there is no ppm at all. So the package needs its own uninstall.
- `anfs <name>` is any `anfs-<name>` in `~/.local/bin` (core AGENTS.md, "From packages"). It
  is listed under "From packages" by its file name, and its own `--help` answers `anfs help
  <name>`. So `anfs sweep` is the file `~/.local/bin/anfs-sweep`. Kept, that file becomes a copy.
  After a plain implode, `anfs sweep` runs through the kept formula's `anfs`. After `--all`,
  `anfs-sweep` runs directly, provided it is standalone.
- Writing outside XDG. Today's sweep moves things aside into `~/anfs-sweep-<stamp>/`, and
  implode `--force` saves into `~/anfs-implode/`. Both are outside XDG, which anfs-46eb9's rule
  forbids.

### 1. What a developer needs when anfs is gone, broken or half-installed

| Candidate | What it does | Must it survive? | How often | Real or speculative |
| --- | --- | --- | --- | --- |
| sweep (`anfs sweep`) | Reports what anfs left; `--clean` moves it aside; `--restore` puts it back | Yes. It runs after implode, or after `--all` when nothing of anfs answers | Every implode, and every clean-install trial (node2, sg-main and this Mac: anfs-d95zx, anfs-z16l3) | Real. Done by hand three times: anfs-8hpd (a `find -L` for dangling links), `records/g6mundki3q-implode-eval.md` (190 links into the old ppm layout) and anfs-zzez3 (the XDG audit). Then sweep.sh's report on this Mac found 424 (anfs-ignk0) |
| Its own uninstall | Takes the package's copies and its kept record, nothing else | Yes. ppm can be gone (after `--all`, or after sweep's `--clean`) | Once per machine, when the developer is done | Real by construction: kept packages have no other way out |
| Claude Code hooks left pointing at nothing | Takes anfs's entries out of `~/.claude/settings.json` | Yes, and sweep already does it (with jq) | After each implode or removal | Real: anfs-ig07, anfs-hqzm, anfs-ov2uo (jq run by hand) |
| Uninstalling the formula and the tap | `brew uninstall`, `brew untap` | Already in sweep's `--clean`, and in `implode --all` | Rare | Never done by hand (this Mac runs from the checkout); sweep covers it |
| Snapshot and diff, before and after | Proves an install and implode changed nothing else | Yes. The "before" comes before anfs exists | So far only in VMs | Real in VMs: lifecycle's `LC_STATE_SCRIPT` and `lc_diff_state` (anfs-khyn), and the roundtrips (anfs-el2p). Never on a real machine. Speculative here: waits |
| Diagnostics when anfs is broken | Collects versions, paths and logs without anfs | Yes, if it existed | No case found | Speculative. `anfs bug diag` exists while anfs works, and `anfs bug` is moving to `agm message` (anfs-k3ehi, anfs-tu6kr, anfs-ebmdf). Waits |
| Reinstall | Puts anfs back | No. After a plain implode, the kept formula's `anfs setup` does it; after `--all`, `curl get.anfs.io` does | Each trial | Real (anfs-jw4h and anfs-d7ro: install.sh run over the top), but it is install.sh's job (anfs-g3v89 recommendation 3: upgrade an old formula first) |
| Install from local clones or a branch | Uses `install.sh --tap <path> --sources <dir>` | No. install.sh already has it, and implode deletes the clones anyway | Test machines | Real in VMs (anfs-vlxf0, anfs-k61py T7, the implode bed). The steps done by hand (`brew trust`, `brew shellenv`) are install.sh's to fix |
| Saving unsaved work before a wipe | Runs the unsaved-work scan; `--force` tars each repository | No. It runs before the implode, with anfs present: it is implode's | Each implode | Real (anfs-3q9b4; anfs-g3v89 phase 1) |
| Backing up and restoring settings | `cp -a` or `tar` before a risky change | No. It is done before the change, while anfs is present | Occasionally | Real by hand (anfs-ov2uo, anfs-jw4h, k61py-before), each time a one-off. Not a tool |
| Dangling links on a live machine | Finds and relinks `~/.local/bin` links that point nowhere | No. That is ppm's job (`ppm validate installed`, anfs-f1sx) | Often | Real (anfs-ycgo, anfs-fzo46, anfs-b619). On a live install, sweep reports everything, as it should |
| A rescue harness (mise's claude binary, a dead-man timer) | Restarts an agent session from outside anfs | It was for `--host`, which was dropped | — | Speculative now, and harness-specific. Dropped |

### 2. Constraints for the package

- Plain bash. It must run under macOS's `/bin/bash` 3.2 and Linux bash, with no core
  library and no yq. jq is optional, used only where sweep uses it now. Each command has its own
  small help (sweep's usage block is the model). It accepts the flags `anfs` passes on (`-d`,
  `--trace`, `--json`) and ignores the ones it does not use. `anfs tool validate` holds tools to
  core's CLI standards, so it needs to know a standalone command is exempt (a mark in
  package.yml).
- A package like any other. It has a package.yml and links into `~/.local/bin` (and a
  `~/.local/lib/<name>/` if it ever needs one), and ppm installs and removes it. It has no
  dependencies and no hooks: a kept package's hooks do not run at implode anyway. Its marks are
  `meta: {implode: keep, layer: common}`; `common` means "for either way in", and with no
  dependencies validate passes.
- On the keep list. Implode turns its links into copies, and a reinstall adopts them. The
  sweep does not report it: sweep reads the kept records.
- Its own uninstall. It removes the files its kept record lists, but only those whose cksum
  still matches; a changed one is named and left. Then it removes the record. When ppm still has
  the package installed (not kept), the uninstall points to `ppm remove` instead. It is reversible
  and removes only what the package put there.
- XDG only. sweep's aside goes to `$XDG_STATE_HOME/<name>/sweep-<stamp>/`, which sweep never
  moves. `--restore` reads from there, and the uninstall refuses while an aside is still there,
  naming it. Implode's `~/anfs-implode/` breaks the same rule; that is anfs-g3v89's to fix.
- A machine that never had the package. Keep sweep fetchable with curl, from the package's
  own file (`anfs-sweep` is one file). sweep.sh's URL then moves from the kernel's root to that
  file.
- Layering: confirmed, but it depends on the repository, not on the mark. `tests/layering.sh`
  scans every tracked non-doc file in the kernel repo, whatever a package's `meta.layer` says
  (tsm is `fleet-extensions` and is still scanned). So in kernel, sweep's stack names (claude,
  opencode, pi, codex, cim, ovm, vsm, remotefs and others) stay `.layering-allow` lines that never
  go. In anfs/extensions, which may name the stack and core, layering does not apply: sweep names
  what it must, with no debt. That answers anfs-ignk0's Needs-the-person (1) without the
  build-time generation its option (b) would need. The tool's own list of sources names the anfs
  organisation's extensions, so `ppm install anfs/<name>` after the core formula and `anfs setup`
  finds it (Q4).

### 3. The name

The package holds the developer's standalone commands that implode keeps, `anfs sweep` first.
Candidates:

1. anfs/lifeboat: what you still have when the ship is gone. It is distinct on PATH and in
   `ppm list`, and the name carries the rule for what may go in: only what must work without anfs.
2. anfs/rescue: plain, but it promises repair, and nothing in it repairs anything.
3. anfs/sweep: named for its one command, which is honest under YAGNI. A second command would
   force a rename.

The developers' glossary entry, if Q5 is yes: lifeboat: the developers' package that implode
keeps. Its commands are plain bash on no library of anfs, for when anfs is gone, broken or
half-installed (`anfs sweep` first). Avoid: rescue kit, survivor, standalone tools. Decided:
anfs-lgdqk.

### 4. Recommendation

- First version: `anfs sweep` as decided, moved from the kernel's `implode` branch into
  extensions' `packages/<name>/home/.local/bin/anfs-sweep`. Its report, `--clean` and `--restore`
  stay as built (with the tests from `sweep.bats`, under `/bin/bash` 3.2). Its asides move under
  XDG state. It gets `--uninstall`, the package's own way out, and the curl form from the
  package's file. Nothing else.
- Waits until a real case appears: snapshot and diff (lift lifecycle's state script when this
  Mac's own implode needs the proof), and diagnostics with anfs broken.
- Belongs elsewhere: reinstall and installing from local clones (install.sh), saving unsaved
  work (implode's scan), dangling links on a live machine (ppm, anfs-f1sx). anfs/tool stays
  anfs/tool: on core and not kept, because after an implode its commands have no sources or
  installed packages to work on.
- The coordinator's question (the formula kept): with the formula kept, a package on core's
  library works after a plain implode, as tsm does. But every real candidate above is needed in
  the cases where the formula may be gone: after `--all`, after sweep's own `--clean`, or when an
  install failed or a formula broke. One on core's library would fail there, as tsm does with exit
  69. Keeping anfs/tool would add nothing after an implode. So the package stays standalone and
  apart from anfs/tool (Q1).

**Waiting on:** anfs-g3v89. `meta.implode: keep` is on the unmerged `implode` branch, and its
merge waits for the REST grammar's standard switches. sweep's own item, anfs-ignk0, becomes this
item's first version.

**Needs the person:**

1. The package is plain bash, using no library of anfs, and stays separate from anfs/tool.
   anfs/tool stays on core and is not kept. Every command in the package is one needed when the
   formula itself may be gone (after `--all`, after `--clean`, or after a failed install).
   Claude recommends yes.
2. Plain implode keeps the door formula as well as anfs-core, as it does today. Then `anfs setup`
   reinstalls the same layer (the door is only its setup file), and `--all` takes them all.
   Claude recommends yes.
3. While a kept record exists, `anfs sweep --clean` leaves anfs-core and the door in place. The
   kept packages, tsm among them, run on core's library, so the report says the `brew uninstall`
   line instead of running it. Claude recommends yes.
4. The package lives in anfs/extensions, where it may name the stack. Layering does not apply
   there, anfs-ignk0's question (1) is answered with no `.layering-allow` debt, and sweep.sh's curl
   URL moves to the package's file. Claude recommends yes.
5. The name is anfs/lifeboat, with the developers' glossary entry above; the alternatives are
   anfs/rescue and anfs/sweep. Claude recommends yes.
6. The first version is `anfs sweep` (report, `--clean`, `--restore`) with its asides under XDG
   state, plus `anfs sweep --uninstall` for the package's own way out. Snapshot and diagnostics
   wait for a real case. Claude recommends yes.

**Decided:** (the person, 2026-12-25) questions 1 to 4 as recommended: plain bash, separate from anfs/tool; plain implode keeps the door formula and anfs-core, `--all` takes them all; `anfs sweep --clean` leaves anfs-core and the door while a kept record exists; the package lives in anfs/extensions. Question 5: not anfs/lifeboat; "developer or dev" (the person). Question 6 explained, open.
