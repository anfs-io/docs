---
type: item
id: anfs-kwfi
title: "machine files"
kind: plan
state: done
unit: machines
alias: [machines/01]
created: 2026-12-12
objective: "pmm runs machines defined in a pmm.yml anywhere (found upwards from the current directory, or -f), several per file, identified by file and name, with shares relative to the file, a screen on tart (window or VNC) and provisioning on first up; pmm works on this Mac again first"
v1_status: "built 2026-12-12, merged (core 855a50f, pmm 0.2.0; anfs-dev 9d4e69c); ROADMAP order 4"
---

# Plan 01: machine files

The unit: `units/machines.md`. pmm: core `packages/pmm` (0.1.8; this Mac has 0.1.1 installed,
"outdated", and its libraries missing). Read core's AGENTS.md and pmm's README first; the
`pmm-images` skill has the image side.

## 0. pmm working on this Mac (the person, with the agent's instructions)

- `~/.ssh/config.d/05-pmm.conf` is a plain file (17 Oct), where core/pmm links its own, so
  `ppm install core/pmm` stops on the conflict. Find what the old file holds against the package's,
  say what to do (likely: move it aside, `ppm install -f core/pmm`), and the person does it.
- tart 2.37 is installed (brew, declared). The `anfs-test-macos` image (anfs-dev) is tart's vanilla
  Tahoe: a ~25 GB pull on first build, the person's step.

## 1. Finding the file

- `pmm.yml` in the current directory or the nearest parent (stop at `$HOME` or `/`); `-f <path>` (a
  global option) names one; `PMM_FILE` likewise. None found: today's behaviour, unchanged.
- In a project, a bare machine name means the file's machine first, then the catalog (sources,
  `$PMM_MACHINES_HOME`). Say which, under `-d`.

## 2. The format

```yaml
# pmm.yml
machines:
  mac:
    image: anfs-test-macos
    profile: medium
    shares: [".:/work"]        # relative to this file's directory; ~ and ${ANFS_SOURCES_HOME} as today
    gui: window                # window | vnc | none (the default)
    provision:
      - sh: provision/mac.sh   # relative to this file
  deb:
    image: debian-13
    provision:
      - ansible: site.yml
```

- Each machine takes exactly the keys a source's `machine.yml` takes (read `settings.sh` and the
  machine docs; one parser for both), plus `gui:` and `provision:` if those are new.
- `pmm validate` (no name, in a project) checks the file; `up` validates first, as today.
- `pmm init [<image>]` writes a starter `pmm.yml` with one machine (commented keys).

## 3. Identity and state

- A file's machine is `<project>/<name>`, where `<project>` is a short id of the file's absolute path
  (the directory's name plus a hash, so two projects named `app` differ). State lives under
  `$PMM_DATA_HOME/machines/<project>/<name>/`, beside the catalog's.
- `pmm ps` and `pmm list` gain `from` (`source/<alias>`, `local`, or the file's path); `--json` too
  (update core's key table). `-a` in a project lists all; without it, the project's first.
- Moving or deleting the project's directory: `pmm list` shows the machine `orphan`, and `remove`
  still works by its full name.
- ssh: the Host entries pmm writes (`$PMM_STATE_HOME/ssh_config`) name file machines so they don't
  clash (`<name>.<project>` or similar).

## 4. A screen

- tart: `gui: window` drops `--no-graphics` (`tart.sh`'s `_tart_run`) so tart opens its window;
  `gui: vnc` runs `tart run --vnc` and pmm prints the `vnc://` address (`pmm show` and `pmm up`'s
  summary), `open` opens it on macOS. `up`/`run` take `--gui` / `--vnc` to override the file.
- qemu: `vnc` (`-vnc` on localhost, a free port) if it is small; else an error naming tart only, and
  an open question.
- The anfs-test-macos image: Screen Sharing in the guest is a later option (survives a guest reboot
  without the host's tart window); note it in the image's README, not built here.

## 5. Provisioning

- `provision:` steps run once, after the first successful `up` (recorded in the machine's state), as
  an image's provision steps do but in the machine, through pmm's provisioners
  (machine-images/03: `sh`, `anfs`, ansible if present). Paths relative to the file.
- `pmm provision <machine>` runs them again; `up --provision` likewise.

## 6. Tests

New bats for each part (discovery and `-f`, the format and validation, identity and state paths,
`from`, relative shares, tart's arguments for `gui` (the `tart` stub records them), provisioning
once and again), with the existing stubs in `packages/pmm/tests/stubs`, a temp HOME and every XDG
variable inside it. Run only the files touched or added, each with `timeout 400 bats <file>
</dev/null`. Never the e2e scripts, the round trips, or anything that boots a VM or pulls an image.

## Verification (the person)

1. Part 0, then `pmm --help` works.
2. `pmm image build anfs-test-macos` (the 25 GB pull).
3. In a scratch directory: `pmm init anfs-test-macos`, `gui: window`, `pmm up`: a window with the
   macOS desktop; `pmm ps` shows `from`; `pmm shell mac`.
4. The herdr test (remote-agents/01): in the VM, install anfs from `/work` or the sources share, then
   herdr, herdr-app, the app; an agent with keys; reboot the guest; does the resumed pi have keys?
5. `pmm down`, `pmm remove mac`.

## Decided (the person, 2026-12-12)

1. The file is `pmm.yml`.
2. Images stay in sources and `~/.config/pmm`; no inline images.
3. qemu gets VNC on localhost if it is small; else tart only, noted.
4. Tests: the agent runs only the stubbed bats files it touches or adds (timeout 400), never e2e,
   round trips, a VM boot or an image pull (an exception to the ROADMAP's pmm/pcm test hold, for
   this plan).
