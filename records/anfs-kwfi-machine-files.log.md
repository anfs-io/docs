# Log: records/anfs-kwfi-machine-files.md (core 855a50f, pmm 0.2.0; anfs-dev 9d4e69c)

Branch `machines` in core, anfs-dev and docs; not pushed, not merged.

## Part 0: pmm on this Mac (the person's steps)

Diagnosis (nothing on this Mac was changed):

- `~/.ssh/config.d/05-pmm.conf` is a real file from 17 Oct, written by the pmm of that time (0.1.1),
  which kept its Host entries there. It holds one stale entry, `Host happy` (127.0.0.1:2222, user
  `pmm`, the debian-13 image's key path). `happy` is not running (`~/.local/state/pmm/run/happy`
  has no pid). pmm today writes the Host entries to `~/.local/state/pmm/ssh_config` and ships
  05-pmm.conf as a link holding one `Include ~/.local/state/pmm/ssh_config`, so the old file is a
  `conflict` to ppm and `ppm install core/pmm` stops on it.
- Installed pmm is 0.1.1 (`~/.local/state/ppm/installed/core/pmm.yml`), source 0.1.8 (now 0.2.0 on
  this branch). `~/.local/bin/pmm` links into the source, but `~/.local/lib/pmm` (one directory
  link since then) does not exist, so pmm cannot load its libraries; `pmm.sh` in
  `~/.config/sh/20-tools/` is missing too. Both come with the install. Nothing else is in the way
  (`~/.config/pmm/` holds only `machines/`).
- `ppm install -f` would move the old file into ppm's backup and put it back at `ppm remove
  core/pmm`: a stale Host entry returning later. Deleting it is the better step: nothing in it is
  needed (the state file replaces it).
- `~/.ssh/config` includes `config.d/*`, so the new fragment is read.
- tart's OCI cache already has `ghcr.io/cirruslabs/macos-tahoe-vanilla:latest` (pulled two months
  ago), so `pmm image build anfs-test-macos` may skip the 25 GB pull. There are also four old local
  tart VMs, `ppm-macos*` (not pmm's; tart lists ~115 GB, clones may share blocks): yours to keep
  or `tart delete`.

Steps:

1. `rm ~/.ssh/config.d/05-pmm.conf` (or move it out of `config.d/` to keep it).
2. `ppm install core/pmm` (from the source as it is: main has 0.1.8; this branch's 0.2.0 after the
   merge). Check: `ls -l ~/.ssh/config.d/05-pmm.conf ~/.local/lib/pmm` are links, `pmm --version`.
3. `pmm list`: `happy` (qemu, debian-13, from Oct) is there, stopped; `pmm remove happy` if you no
   longer want it.

## What was built (core, pmm 0.2.0)

- **Finding the file** (`lib/pmm/project.sh`): `pmm.yml` in the current directory or the nearest
  parent, short of `$HOME` and `/` (neither is looked at); `pmm -f <file|dir> <command>` (a global
  option, taken before the command in `bin/pmm`) or `PMM_FILE`. A missing `-f` file is exit 1. No
  file: pmm as before. Loaded with the machines' catalog (`load_machines`).
- **One parser**: a file's machine is `@/<project>/<name>` to `mach_q`/`mach_yml` (settings.sh),
  beside `source/name` and `-/<name>`; everything that reads a setting, `validate_machine`
  included, reads all three alike. `PMM_KEYS` gains `gui` and `provision` (so a source's
  `machine.yml` takes them too). `pmm validate` in a project checks the file's shape (parses, a
  map, only `machines:`, a map of names) and each machine; `up` validates first as before.
- **`pmm init [image] [--name N]`**: `./pmm.yml` (or at `-f`) with one machine, every other key
  commented; 73 when a file is there; image default `debian-13`, name default the image's name.
- **Identity**: `<project>` is `<dir name, lowercased, [a-z0-9_.-], ≤24>-<8 hex of sha256 of the
  physical path>`. The machine is `<project>/<name>` wherever a name is a directory (`mdir`,
  `run_dir`, `snap_dir`: `$PMM_DATA_HOME/machines/<project>/<name>/`), `<name>.<project>`
  (`mach_flat`) where it must be one word: tart VM `pmm-<name>.<project>`, QMP/agent sockets, the
  ssh `Host`, a libvirt reservation. `state.yml` records `file:` and `project:`. Every loop over
  made or running machines goes through `mach_made` / `mach_run_names` (both depths): list, ps,
  implode, `holders_of` (snapshots `<project>/<name>@<snap>`), networks, ssh config, `free_port`,
  completion, `pre_remove`.
- **Resolution**: in a project a plain name is the file's machine first, then the catalog's;
  `-d` prints which. `<project>/<name>` works from anywhere. `up`, `down`, `provision`,
  `validate` with no machine act on the file's machines.
- **`list` and `ps`**: a `FROM`/`from` column (`source/<alias>`, `local`, the file's path; null for
  run machines and gone definitions). In a project only its machines; `-a` all, the project's
  first. `orphan` (and `running, orphan`) for a file's machine whose file is gone, moved (another
  project id now) or no longer defines it; `remove <project>/<name>` removes it, `up` refuses it.
  core AGENTS.md's key table updated.
- **Shares**: a relative PATH in a file's machine is from the file's directory (`.` is the
  directory, its name the default tag); `--share` on the command line stays relative to the
  current directory. Catalog `machine.yml` shares unchanged.
- **A screen**: `gui: window|vnc|none`. tart: window drops `--no-graphics` (`_tart_run`, via
  `TART_GUI`), vnc is `tart run --vnc` and prints `vnc://<ip>`; qemu: the existing display code
  (window: qemu's own, foreground; vnc: 127.0.0.1, `vnc://127.0.0.1:<port>`). `up`/`run` take
  `--gui` / `--vnc` for one run (`--gui` on qemu: a window where the host has a screen, else VNC,
  as `--display` was). The address is kept in `run/<name>/screen`; `pmm show` prints it.
- **Provisioning**: `provision: [{<provisioner>: <path>}]`, paths from the file's directory (a
  catalog machine's: its definition directory). Run after the first successful `up` (when pmm has
  a login), recorded as `provisioned:` in state.yml; again by `pmm provision [machine...]` and `up
  --provision`. Same provisioners and contract as image steps (`prov_call` takes `PROV_BIN`, the
  step's key, instead of the extension); env: `ANFS_IMAGE_*` from the machine's record,
  `ANFS_IMAGE_DIR` the machine's directory, `ANFS_IMAGE_FILES` empty, plus `ANFS_MACHINE_NAME`.
  qemu through `guest_ssh_qemu`, tart through the stock account's sudo and the askpass helper
  (taken out after, whichever way the steps end). Log: `$PMM_STATE_HOME/logs/machine-<flat>/
  provision.log`. `validate`: each step a one-key map of a string path, the provisioner found,
  its `check` passing, the file there. A failing step fails `up` and nothing is recorded.
- Docs: `pmm help` (projects, `gui:`, `provision:`, `-f`), command help for up/list/ps/validate/
  init/provision, completion (the project's names read as text, `<project>/<name>` of made ones),
  pmm.env's `PMM_DISPLAY` comment, core AGENTS.md (pmm section, a "Projects" subsection, the key
  table). anfs-dev: the anfs-test-macos README notes `gui:` and Screen Sharing as a later option.

## Tests

Each `ANFS_TESTS_PMM_PCM=1 timeout 400 bats <file> </dev/null` (the helper skips pmm suites
without it), stubs only, temp HOME with every XDG variable inside:

- `packages/pmm/tests/project.bats` (new): 13 tests, 13 passed. Discovery and `-f`/`PMM_FILE`,
  `$HOME` stop, project ids, the format and validation (same errors as a machine.yml), init,
  identity and state paths, plain-name resolution and `-d`, `from` and `-a` in list and ps,
  orphans after a move and removal by full name, relative shares (qemu argv, tart `--dir`), tart
  `gui` arguments from the tart stub's log (window, vnc, flags overriding), qemu vnc,
  provisioning once, not again, again with `--provision` and `pmm provision`, a failing step, on
  tart through the askpass helper, no-machine forms, completion.
- `packages/pmm/tests/media.bats` (touched: `--display` → `--gui`): 7 tests, 7 passed.
- `packages/pmm/tests/sources.bats` (touched: list's header has FROM): 7 tests, 7 passed. Test 5
  ("install: source/ ...") failed before this change too (checked on main's tree in a temp
  copy): it called `cmd_install acme/` without `-y`, which asks; now `cli_call install -y acme/`.

Not run (per the rules: not touched), though the change reaches them: machine.bats, tart.bats,
holds.bats, network.bats, provision.bats, snapshot paths in machine.bats, and anfs's
registry.bats / isolation.bats / runner.bats. Worth one run before the merge.

## Deviations and choices made

- **`--display` is now `--gui`** (plus `--vnc`), on `up` and `run`: the plan named `--gui`/`--vnc`,
  and `--display` meant what `--gui` means; keeping both would be two flags for one thing.
  `PMM_DISPLAY` still decides `--gui`'s kind on qemu.
- **`.:/work` in the plan's example**: shares keep today's syntax, `PATH[:tag][:ro]`, so the tag
  would be `/work`. `pmm init` writes `.:work` (qemu `/mnt/work`, tart `/Volumes/My Shared
  Files/work`). A guest mount path is not a setting today (open question 1).
- **`pmm init`'s machine is named after the image** (as `pmm run` names one), `--name` to choose:
  Verification step 3 is `pmm init anfs-test-macos --name mac` for `pmm shell mac` to work.
- **`-a` without a project is accepted and changes nothing**; in a project, `list`/`ps` without it
  show only the project's machines, `-a` everything with the project's first.
- **tart vnc**: pmm prints `vnc://<ip>` and does not run `open` itself, expecting tart's `--vnc`
  to open Screen Sharing on the host (unverified here: no VM was booted); `open vnc://<ip>` if not.
- **qemu `gui:`** reuses the existing display code: `window` is qemu's window in the foreground
  (`up` returns when it closes, so it is for one machine at a time and skips provisioning), `vnc`
  needs nothing new.
- **Provisioning re-runs after `pmm reset`** onto a build (a new disk, so the record is new);
  reset to a snapshot keeps the snapshot's record. Steps added to the file later run at the next
  `up` of a machine not yet recorded as provisioned only; after that, `pmm provision`.
- pmm has no README; its documentation is `pmm help` and core AGENTS.md, both updated.

## Open questions (the person's)

1. Shares at a guest path (`.:/work` mounted at `/work`), rather than a tag under `/mnt` or
   `/Volumes/My Shared Files`? Not built.
2. Readers of `pmm list --json` that may run inside a project (anfs-dev's `ppm vm`, `anfs work`)
   see only that project's machines unless they pass `-a`. Not changed in anfs-dev; add `-a` there?
3. A catalog machine named exactly like a project id (`app-1a2b3c4d`) would share a data directory
   with that project's machines; the hash makes it unlikely and nothing refuses it.

## Verification (the person)

1. Part 0's steps above, then `pmm --help` works (after the merge, `ppm install core/pmm` again
   for 0.2.0).
2. `pmm image build anfs-test-macos` (the base may already be in tart's cache).
3. In a scratch directory: `pmm init anfs-test-macos --name mac`, set `gui: window`, `pmm up`: a
   window with the macOS desktop; `pmm ps` shows `from`; `pmm shell mac`.
4. The herdr test (remote-agents/01): with `shares: [".:work"]` the directory is at
   `/Volumes/My Shared Files/work` in the guest; install anfs from there or the sources share,
   then herdr, herdr-app, the app; an agent with keys; reboot the guest; does the resumed pi have
   keys? (Note what the screen does across the guest's reboot, with `gui: window` and `vnc`.)
5. `pmm down`, `pmm remove mac`.
