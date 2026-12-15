# Backlog

Ideas captured on 2026-10-13, not yet units. Each has the note that came with it and what it
touches. `ROADMAP.md` holds the master checklist (what is next, in order); an item moves there when it
gets a unit.

- **One bus, after remote-agents/03** (2026-12-15; `units/remote-agents/03-one-bus/log.md`):
  - **Needs the person:** release runtime v0.5.0, then pin it. Tag and release runtime; then
    core/anfsd's `pins.yml` gets its four sums (`packages/anfsd/tests/pins --print`) and a version
    bump. Until then core pins v0.4.0, which has no host extension, sourcing or foreign guard, so
    the live test needs `ANFSD_BIN`.
  - **Needs the person:** this Mac's runtime clone is behind. It does not have agents/04a, 06b or
    06c (anfsd's notify, the inbox, the lander: 470ec5a and dc510d3 are not here), although core's
    anfsd.env and `anfs bus status` already use them. Those commits are probably unpushed on the
    other Mac. Push them, then rebase runtime's main (with the one-bus commits) onto them before
    the v0.5.0 tag.
    - anfsd's 06c notifier then needs the same foreign-host guard as dispatch and the sink
      (`Event.Foreign(cfg.Host)`), or a hub notifies of a leaf's events twice: once through
      chorus-notify and once through anfsd.
  - The leaf's `deny_imports`/`deny_exports: ["anfs.>"]` are defensive only: the embedded test
    passed without them. nats-server takes no per-user `permissions` on a leafnode user, so a
    leaf's credentials give it the hub's account. A separate account per leaf, with exports of
    `$JS.<domain>.API`, would narrow that; revisit with a third host or a host not the person's.
  - `chorus notify` on a leaf reads the hub's stream through the hub. While the hub is down there
    are no notifications, not even of the leaf's own events: they come when the hub is back.
    Falling back to the leaf's own `ANFS` would need a second consumer and a dedup across the two.
  - The two-server test lives only in the session's scratchpad (`two-hosts.sh`): it spans core,
    stack and runtime, and no repo's test runner holds all three. A home for it, for example
    anfs-dev's e2e scripts, would let it run before a release.
  - Linux: notify-send and the systemd units are written and unit-tested, not run on a Linux host
    (the VM phase).
  - Found while testing (not this plan's): core's `packages/anfsd/tests/inbox.bats` test 9 ("the
    toolkit API: ... refused under --grant read") fails on main 86e17ae, before this change too.
    `ppm/tests/exit-trap.bats` 1 times out under a full parallel run and passes alone.
- **machines/09's macOS half: user_data on tart machines** (the Linux half done 2026-12-15, core
  86e17ae; `units/machines/09-cloud-init/log.md`). Today `user_data:` on a tart machine is a
  validate error ("not applied on a tart (macOS) machine yet"). Left:
  - pmm applies a documented subset over ssh after a tart machine's first boot (decision 3: users,
    `ssh_authorized_keys`, `write_files`, `runcmd`; `packages` through brew), once per instance
    (the same instance-id rule: create and a reset onto the build, not a snapshot's reset), and
    says which keys it skipped. Open: who supplies the first admin password (tart's vanilla
    `admin/admin`).
  - anfs-dev's `anfs-test-macos` made plain: its users, `/src` and "vanilla on purpose" move to
    the test machine's `user_data` and volumes (anfs-dev's machine file).
  - The macOS 27 base image: the person's step, by hand, first (decision 4).
- **pmm, after machines/09** (2026-12-15):
  - a writable share for an agent's logs out of a machine (09's scope, not built: volumes are 9p
    and writable unless `:ro`, so it may be only documentation);
  - `pmm run --user-data <file>` (only pmm.yml/machine.yml take it now);
  - `pmm show` has no seed field (instance-id, seed path): left out while live-fixes changed
    show;
  - the ISO catalog cannot read SHA512SUMS, so Debian's cloud image sums are pinned by hand (and
    `iso catalog update debian-13-generic` finds releases but no sums);
  - snapshot.sh does not copy a machine's seed: `mach_seed` writes it again from the recorded
    instance-id at the next up (works; a snapshot could keep it instead);
  - the plain `tests/e2e debian` now runs on the cloud image; `debian-13-netinst`/`fedora-44-netinst`
    have no real-boot run of their own since the rename (same definitions as before);
  - amd64 cloud images not booted (no amd64 host).

- ~~**pmm show lists fewer snapshots than `pmm snapshot ls`**~~ **Done, not reproduced** (2026-12-15,
  found in the VM phase): for vm-mac/mac after its adoption under the new project name, `pmm show`
  listed `anfs-plain` only; `pmm snapshot ls` and tart both had `anfs-plain` and `clean`. Both read
  one function (`mach_snapshots`: tart's VM list for a tart machine), no record; after the fix
  `pmm show vm-mac/mac` lists all three (anfs-base, anfs-plain, clean), the record is intact, no
  repair needed. The log has the 15:19:45 show and the 15:20:02 `snapshot ls` with nothing between
  them; neither is in the person's shell history (an agent's, read with a cut-off?). What could
  leave a snapshot behind is fixed: `mach_rename` (the adoption) renames the tart VM and its
  snapshots all or none, putting back what it moved when one fails (pmm 0.8.0; project.bats tests
  show and snapshot ls agree after adoption, and the failed rename).

- ~~**pmm snapshots on qemu as cheap as on tart**~~ **Done** (pmm 0.8.0; core AGENTS.md "Snapshots
  cost nothing on either backend", snapshot.sh's header): qcow2 layers, not internal snapshots
  (those live in the disk a reset onto a newer build replaces). Create moves the disk to a frozen
  layer and goes on over a new overlay; reset to one is a new overlay; remove drops a layer only
  when nothing stands on it (no rebase, no broken chain); full-copy snapshots become layers by a
  move. Tested on real qcow2 disks (`tests/snapshot-qcow2.bats`, qemu-img and qemu-io); not booted
  yet: the next VM-phase run on Linux should snapshot, reset and remove on a running machine.
  The ask was (the person, 2026-12-15: parity between macOS and
  Linux): on tart a snapshot is a `tart clone` (APFS copy-on-write: instant, stores only changes);
  on qemu it is a full copy of `disk.qcow2` (slow, the disk's full size each). Use qcow2's own
  copy-on-write: a snapshot freezes the current disk as a backing file and the machine continues on
  a new overlay (`qemu-img create -f qcow2 -b <frozen> -F qcow2`), reset makes a fresh overlay on the
  snapshot's file; or internal snapshots (`qemu-img snapshot -c/-a`). Keep the commands and their
  output as they are; `snapshot remove` must not break a chain other snapshots stand on (rebase or
  refuse). Tests on Linux in a VM (the VM phase).

- ~~**vsm's Bitwarden providers need fnox ≥ 1.53.0**~~ **Done for stack/bitwarden** (stack
  99e0485, bitwarden 0.4.0): package.yml's `meta.fnox.min: 1.53.0` (a reader: `ppm list --meta
  fnox.min --json`); `bitwarden status` has a `fnox` key (the version on PATH) and, when older, the
  note `older than 1.53.0: ppm upgrade fnox` and a warning naming it; the README has the mise
  cache line. Left: **vsm's warning** (`vsm status`'s `providers` check could read `ppm list
  --meta fnox.min --json` for the backends in use and compare `fnox --version`; not done:
  another agent was changing stack/vsm on `live-fixes`). Was (the person's live test, 2026-12-15): a
  `bitwarden` provider with `collection` (decision 6's provider per vault) fails on fnox 1.52 with
  `unknown option '--collectionid'` (fnox passed it to `bw get`); fixed in fnox 1.53.0 (jdx/fnox#1376,
  released 2026-12-15). Declare the minimum in stack/bitwarden (or fnox's package), and have
  `vsm status`/`bitwarden status` warn on an older fnox. mise's cached version list hid 1.53 for a
  while (`MISE_FETCH_REMOTE_VERSIONS_CACHE=0 mise upgrade fnox`).

- **Done: vsm init's default-account question** (the person's live test 2026-12-15: "Default account
  (personal bitwarden)" read as naming the new account; the default moved to Bitwarden): vsm 0.9.0
  says why it asks, then a pick through core's `anfs_choose` (gum's picker, else a numbered list
  taking the number, the name or its start), each account with its type and address, the first an
  account there before; the name question says it names the new account and which are taken; the
  plan's `DEFAULT account <name>: used when a command names none (was <name>)`. anfs 0.29.0: gum's
  picker narrows as you type past 5 choices (`CLI_GUM_CHOOSE_MAX`), for every tool.
  - **rpi-imager's profile choice** is its own numbered list (`read -r -p "Choose [1-N]"`): to
    `anfs_choose` when rpi-imager moves onto cli.sh (stack AGENTS.md: "Not yet"). No other stack
    tool asks to choose among fixed options by typed text (opm's questions are free-text names).

- **No one command brings a machine up to its sources** (the person, 2026-12-15, the other Mac
  after `anfs src update`: "the shell is broken"). `ppm upgrade` updates the software packages
  brought in, not packages whose source moved; `ppm list` shows those as `outdated`, and each needs
  `ppm install -r`, core/anfs first; stacks need `anfs install <stack>` again; moved libraries
  (core/nats's bus.sh) need their package reinstalled. Wanted: one command (e.g. `ppm upgrade`
  also re-installing `outdated` packages in dependency order, or `anfs update` = src update + that +
  the installed stacks), and `anfs src update` saying "N packages outdated: <command>" at its end.
  **Needs the person:** the command's name and whether `src update` runs it itself.

## Toolkit

- **The base and the `chorus` stack: what is left** (chorus decision 20, built 2026-12-15:
  cce5b7b, af71f22; `units/chorus.md`):
  - **Onboarding may ask whether to scale up** (later, with setup/06's VM work): "more than one
    machine, or agents working for you?" → `anfs install chorus`. Not before the onboarding revisit.
  - **Dispatch, the inbox and approvals still ship in core/anfsd** (`anfs-agents`, `anfs-inbox`),
    so they come with the chorus stack but are not stack/chorus's yet. Moving them is chorus plan
    05 (decision 16): `anfs-agents` and `anfs-inbox` to stack/chorus; anfsd's dispatcher, inbox
    and notifier off unless chorus is installed; `dispatch:`, `land:`, `approvals:`, `notify:`
    read by chorus, not wsm; `anfs interaction` and its skill; wsm's harness settings. Not a
    move to make by hand: anfsd (runtime) and their tests change with it.
  - **anfsd's first start on a machine with history**: the shipper ships every month file from
    its start (verified, runtime `internal/spool`: no cursor is offset 0), but the dispatcher's,
    the report sink's and the notifier's consumers are made (deliver new) concurrently with it, so
    old events may reach them as new: each matching dispatch rule rejects them as `stale` (a
    `run.rejected` each), the notifier may count old `approval.requested`. Verify on a machine
    with a long log; if so, make those consumers start after the shipper's first catch-up (or
    from anfsd's first start time). runtime's.
  - **A package or skill a stack's manifest drops keeps the stack's claim** (`by: stack:<id>`)
    until `anfs remove`: stacks.sh lets go only of containers and machines a manifest no longer
    declares (`_stack_let_go_dropped`, core/system's core/ui). For packages it would mean `ppm
    remove --by` at install time; decide whether an install may remove.
  - ~~Checked, no action: the dashboard started on the base with no reader file~~ Superseded
    (core 45d2316, below): the ui no longer starts without the bus.
  - **Done: core/ui depends on the bus** (core 45d2316: pcm 0.14.0, ui 0.5.0, core/system 0.2.1;
    the person 2026-12-15): `container.yml` `depends:` is new in pcm (packages, as package.yml's
    `depends:`; the dependency rule; `lib/pcm/packages.sh`). `pcm up`/`install`/`run` have ppm
    install them first with the claim `container:<id>` (before validate, so core/nats's reader
    file is there to mount); `pcm remove` and `pcm implode` let go. core/ui `depends: [nats,
    anfsd]`; its reader mount is a plain required volume again, and pcm 0.13's optional
    `x-pcm.mounts` `source:` is removed (only the ui used it). The ui's states: "Bus broken"
    (password missing or unreadable: `ppm install -r core/nats`) and unreachable ("is it running?
    anfs bus status"); neither names chorus. Checked in a throwaway Debian container (base from
    `install.sh --sources`, then `pcm up ui` alone): core/nats and core/anfsd installed, claimed
    `container:core/ui`, the reader file made, the ui started, `pcm show ui` lists them; a second
    up runs no ppm install; `pcm remove -y ui` removed both. Left:
    - **`ppm install` / `anfs install` of the ui alone** do not exist as routes: ppm installs
      packages and anfs stacks, so a container is installed by `pcm up|install` or a stack's
      `containers:` (both covered). A one-container stack is the way to `anfs install` it.
    - **The ui's container was gone by `pcm remove`** in the box ("containers none" right after
      `pcm up ui` said started): likely it exited at once in the nested box (the Linux NATS reach
      below, or rootless podman in the box). Not looked into; check with `pcm logs ui` on a real
      Debian host.
    - **`pcm show`'s `packages` is as written**, not resolved or with each one's state; and `pcm
      list --json` has no `depends`. Add both if the ui wants to show them.
    - ~~**`anfs events validate`** still says "69 naming anfs install chorus"~~: it stays in the
      base, and names core/anfsd now (below; core b82721e).
  - **The dashboard cannot reach NATS on Linux** (the box, 2026-12-15: Debian 13, podman 5.4,
    pasta): `ANFS_UI_BUS_URL` is `nats://host.containers.internal:47222`, which resolves to
    169.254.1.2 (pasta's map to the host), and NATS listens on 127.0.0.1 only: "Connection
    refused", the ui says "Bus unreachable". On macOS the podman machine forwards to the Mac's
    loopback, so it works there. Seen in a nested box (the outer podman's /etc/hosts entry removed
    to get the inner podman's own); confirm on a real Debian host or VM. Fixes: NATS also on the
    address pasta maps (`listen` on the host's address is wider than loopback), pasta's
    `--map-host-loopback` for the ui's network, or the ui on the host network.
  - **`anfs bus status` says `notify fail` on Linux** ("anfsd has written no notify.json (an anfsd
    before agents/06c)") with the pinned release v0.4.0 (core/anfsd's pins.yml): the release may
    predate 06c, or the notifier writes nothing without a desktop session (the box had none).
    Check which, and pin a newer anfsd if it is the release.
  - **`anfs events validate` stays in the base** as an optional path: it needs only anfsd's
    binary as the validator, not the bus. Move it to anfsd's package (`anfs-events`?) only if a
    second validator command appears. **Done** (core b82721e, anfs 0.30.0, anfsd 0.5.1; decided
    in units/chorus.md decision 20's notes): it no longer names `anfs install chorus` (core's
    code names no stack of another source) but `next: ppm install core/anfsd`; core/anfsd's `anfs
    bus|agents|inbox` say `ppm install -r core/nats`; system.bats holds core's code to it.
  - **`anfs report wait` needs no bus path** (the person asked for "the bus when running, else
    polling"): it follows the log files, which on a host are never behind the bus, and the
    recorder writes what others publish into the same files (`.bus.jsonl`). A bus path would add a
    NATS client to bash for nothing; revisit with several machines (M8) only if a remote's events
    stop reaching the files.
  - **Pre-existing**: core/anfsd's `inbox.bats` test 48 ("the toolkit API: ... refused under
    --grant read") fails on main 73fe8e0 too (`$STUB/anfsd.calls` differs). Not this change's.

- **Done** (core 33e3f28, anfs 0.27.0; the lead's request 2026-12-15, after a lead agent wrote
  `git fetch; git rev-list --count origin/main..main` per repo because `anfs src ls` could not
  answer): `anfs src show <source>` (detail.sh: list, URL, path and link target, branch, upstream,
  ahead, behind, last fetch, changes, last commit, provides, counts per kind; `--json` typed);
  `anfs src ls` is `SOURCE STATUS BRANCH AHEAD BEHIND FETCHED` in 80 columns (url, list,
  provides, upstream, fetched, path in `--json`/`--columns`; no key removed), `next: anfs src
  show`; `--fetch` on both (git fetch of every clone at once, nothing pulled: a flag of the read
  commands, not `update`'s job nor a verb; a failure warns and exits 1). detail.sh has a number
  shape (`key#`). The rule "ask anfs's tools before your own commands; a gap goes here" is in
  core AGENTS.md ("What This Is") and the anfs-tool skill (section 0). Left:
  - ~~The list's `ahead`/`behind` are strings in `--json`~~ **Done** (core b82721e, anfs 0.30.0):
    table.sh's typed keys, `key#` a number and `key?` a boolean in `--json` only (the key's name
    everywhere else; a value not of the type is 70); `src list` declares `ahead#`/`behind#`. The
    shape is unchanged. Readers checked: vsm reads only `.list`/`.source`; the ui's Sources kind
    shows neither (and `cell` is `to_s`); src-show.bats now checks the types.
  - core/ui's Sources kind shows neither branch, behind nor fetched (kinds.rb columns).
  - ~~`anfs tool check anfs` fails `errors` and `json`~~ **Done** (core b82721e): it passes but
    for its documented skips (claims; src show's and iso catalog show's detail rows in an empty
    HOME).
  - `anfs tool check core/anfsd` fails for `anfs-bus` and `anfs-inbox` (and likely `anfs-agents`):
    in the check's empty HOME there is no core/nats, so the bare help and an unknown command exit
    69 (`no ~/.local/lib/anfs.d/nats/bus.sh`) where 0 and 64 are wanted, and the help is 96-98
    wide. Not this change's (the exit was 69 before; only its words changed): check for bus.sh
    after `cli_wants_help`/the line is read, or let the check link core/nats beside core/anfsd.

- **Done** (core 73fe8e0, anfs 0.26.0; anfs-dev e16c6c6, dev 0.1.24; `units/setup/07`):
  `install.sh --sources DIR` links the sources it would clone from `DIR/<alias>`; a source whose
  directory is a link is never cloned or pulled (`gitsrc_linked`), so a local `--repo` is not pulled
  either; the round trips and `ppm container|vm install` run it, nothing pre-linked. Left:
  - ~~**core/ui fails on a fresh install**~~ **Done** (cce5b7b, anfs 0.28.0, core/system 0.2.0,
    pcm 0.13.0, ui 0.4.0; stack af71f22; chorus decision 20): core/system no longer has core/ui
    (the base runs no background process; the `chorus` stack runs it), and the ui's reader mount
    was made optional (pcm 0.13's `x-pcm.mounts` `source:`, "Bus off"; replaced by core 45d2316:
    the ui depends on the bus).
    A fresh Debian install in a container ends `complete`, core/system `installed`. Was:
    core/system started core/ui, whose compose.yml mounted `${HOME}/.local/state/nats/users/reader`,
    which only core/nats makes: core/system `partial`, install.sh non-zero.
  - **The person's `~/scratch/vm-mac/install-anfs*.sh`** still pre-link `/src` and write `user.list`:
    `bash /src/core/install.sh --sources /src [--repo /src/rjayroach]` replaces that.
  - ~~`anfs src add <local path>` links the source only at the next `anfs src update`~~ **Done**
    (core b82721e): it links at once (`gitsrc_link_local`; added again, linked again), lists a
    relative path whole, and refuses one that is not a directory (1). A git URL is still cloned
    by `src update` (the summary no longer says "and clone it").
  - pcm: two `pcm run` of one project at once collide (`pod_<project>` already exists, podman
    compose's traceback); `pcm remove` with no service named is a usage error in a project
    directory, though `up`/`down`/`validate` act on the project.

- **Done** (core 3fc21a7, pmm 0.7.0; stack 2f0d62b; the person's decision 2026-12-15: rename the
  size key; `units/machines.md`): `profile:` is `size:`, `pmm run --profile` is `--size`,
  `machines/profiles.yml` is `machines/sizes.yml` (a source's and `$PMM_MACHINES_HOME`'s),
  `machine.profile` in an image is `machine.size`; the old names are validate errors naming the
  new (a run machine's record from before 0.7 keeps `profile:`, still read). `profiles:` stays
  free for Compose's meaning, not built. The person's `~/scratch/vm-mac/pmm.yml` (`profile:
  medium`) must be edited by hand to `size: medium`. Was:
  ~~**Compose's `profiles:` in pmm.yml: the person's question**~~ (2026-12-15, machines/07): pmm.yml
  takes Compose's machine keys but not `profiles:` (Compose's: a service started only when its
  profile is asked for), which would clash with pmm's `profile:` (a size: small, medium...) and
  `pmm run --profile`. Keep it out, or take it under another name (`x-` or a renamed size key)?
  Deferred; nothing reads it today (an unknown key, a validate error).

- **space.yml's `skills:` map form: still used, so kept by machines/08** (2026-12-15): the plan
  listed it among the features to drop, but decision 3 drops only what the search shows unused,
  and three spaces still use `{repo, skills}` (all `mattpocock/skills`; wsm-spaces review R6:
  migrate them to addresses, then deprecate the form). Those spaces are the person's to edit.

- **Done** (cnfs `f71ab31`, rails 0.1.8; test 1 checks the sections and the group's -h now):
  ~~**cnfs: `cnfs.bats` 1 fails on main**~~ (2026-12-15, seen by machines/08 at cnfs dc565d2, the file
  alone under `env -i`, a temp HOME, `ANFS_TEST_LIB` at core's lib): "help lists the commands"
  expects `template <list|apply>` in the help (line 58). The same on the branch; not looked into.
  (Without `ANFS_TEST_LIB` every cnfs test skips: the runner must pass it.)

- **pcm projects: what 07 left** (2026-12-15, machines/07): a project's snapshots and `reset` are
  refused (its data is podman's named volumes, which `snapshot create` does not copy); a project is
  only reachable from its directory (or `-f`): `pcm ps -a` elsewhere shows its containers as
  `<project>/<service>` with FROM `project`, but `pcm down <project>` there does not find it (pmm
  finds a project's machines anywhere by their records; pcm keeps none for a project). A project
  and a catalog service of one name are one compose project (Compose's rule, `-p <name>`): pcm
  refuses to start the second, as for two sources' definitions. Completion does not offer a
  project's services yet.

- **Done** (core `375a7ed`, anfs 0.25.2; the test called `cmd_list` directly, which has no `--table`: `cli_call list`, a stale test. edges 8-13, manifest 8, 9, 21, bind 3 (was provision 3), run 11 and toolkit 3 done too, see their entries; pcm's whole suite passes with `ANFS_TESTS_PMM_PCM=1` at core `c4f4e69`): ~~**pcm `anfs/tests/pcm-local-env.bats` 2 still fails on main**~~ (2026-12-15, seen again by
  machines/07 at core 6ca4f4b, the file alone): `run cmd_list` directly, status not 0 (already
  noted below, "pcm/anfs tests failing on main before machines/03"). The pcm and pmm suites at
  6ca4f4b otherwise fail only where already noted: pmm `image-validate.bats` 2, pcm `edges.bats`
  8-13, `manifest.bats` 8, 9, 21, `provision.bats` 3, `run.bats` 11, `toolkit.bats` 3. Not
  looked into (manifest 8/9, provision 3, run 11 are not in this file before: they fail on main,
  the same with 07's changes).

- **Partly done** (core 3fc21a7, anfs 0.25.3): psm is on the library: `lib/anfs/skill.sh`'s
  `_anfs_skill_by_name` and `_anfs_skill_in_source` are `anfs_find skills` with
  `ANFS_RESOLVE_MARKER=SKILL.md ANFS_NAME_NEST=false` set per call (`_anfs_skill_find`), so wsm's
  process-wide `space.yml` marker no longer matters (skill.sh already saves and restores the
  loaded kind around its calls). **iso is not moved; what blocks it, precisely:**
  1. its lookup is of entries (`id:`) inside one file per origin (`isos/isos.yml`, the local
     `~/.config/anfs/isos.yml`), with the first file holding the id winning
     (`_anfs_iso_catalog_of`, `_anfs_iso_sources`' `ANFS_ISO_ID_SOURCE`): `anfs_find` matches
     directories (`<kdir>/<name>/<marker>`). The library would need an entries mode (a file name
     per kind and a yq key), or iso keeps its entry lookup and moves only the origin list;
  2. the origin list would map (`anfs_sources isos local "$ANFS_CONFIG_HOME"`: each KDIR's
     `isos.yml` is exactly the catalog files, local first), but iso.sh runs inside pmm (image
     validate and build, machine media) and ventoy, whose loaded kind is their own (one kind per
     process): iso would have to save and restore `ANFS_SRC_*` around each call, as skill.sh's
     `_anfs_skill_keep_sources` does, or take the library's state per call;
  3. the local file's move to `~/.config/iso/` (decided 2026-12-15, not built) changes the local
     origin's directory: do both together.
  Was: **psm and iso onto the one lookup library** (2026-12-15, machines/06-lookup): both already
  follow the rule (local first where there is one, the first origin with the name wins) but in
  their own code. psm's `_anfs_skill_by_name` (lib/anfs/skill.sh) loops over `anfs_sources
  skills` itself; moving it to `anfs_find`/`anfs_id` needs the marker passed per call, since
  wsm (which calls skill.sh) sets `ANFS_RESOLVE_MARKER=space.yml` globally. iso's catalog is
  entries in one `isos/isos.yml` per source plus `~/.config/anfs/isos.yml`, not directories: a
  file-entry lookup the library does not have (and the local file moves to `~/.config/iso/`,
  decided 2026-12-15). Also: pcm's `validate.bats`/`sources.bats` were changed by 06 and not run
  (pcm's suites off): run them when the suites come back.

- **Done** (core `375a7ed`, anfs 0.25.2; as guessed: Homebrew's node puts an npx in /opt/homebrew/bin, which the test's `grep -v mise|node` kept, so the real skills CLI ran and tried GitHub; the test's PATH now has no npx at all, a stale test): ~~**wsm `skills.bats` 5 fails on main**~~ (2026-12-15, found by machines/06-lookup at core 41b7ff0,
  the file alone under `env -i` with a temp HOME/XDG): "no npx: a warning, not a failure; a space
  without skills never asks for it" (line 99, `[ "$status" -eq 0 ]`). Not looked into; perhaps the
  test's PATH still finds an npx (mise's).

- **Upstream (fnox): the Bitwarden session in bw's argv** (2026-12-15, vsm/05): fnox 1.52's
  `bitwarden` provider runs `bw get … --session <key>`, so the session key is in bw's argv
  (visible in `ps` to the user's processes) for the call's length, though it also passes it as
  `BW_SESSION` in bw's environment, which bw reads by itself. Report to fnox (jdx/fnox): drop
  `--session`, keep the environment. Nothing to do on our side; vsm's plugin passes it in the
  environment only.

- **Done** (core `41b7ff0`, anfs 0.23.1; a tool's name counts as written, case-sensitive, or in
  backticks; a word that is a package's `title:` is a product's name): ~~**anfs tool check's
  onboard rule takes a product's name for a tool's**~~ (2026-12-15, vsm/05):
  stack/bitwarden ships a tool named `bitwarden`, so every onboarding question that says
  "Bitwarden" fails `anfs tool check bitwarden` (`onboard: ... names bitwarden`; core's
  `lib/anfs/tool.sh` `_tc_onboard`, a case-insensitive word match). The product's name is what a
  newcomer should read. Core's to decide: skip a tool named after the package's `title`, or match
  the tool's name case-sensitively. Left failing (not changed: core's helpers were out of vsm/05).

- **vsm/05's leftovers (Bitwarden)** (2026-12-15): (1) onboarding's apply step is still a stub
  (`bitwarden login`, `apikey set`, `unlock` by hand), and how the client secret reaches it at
  apply is setup/06's open question 1; (2) one Bitwarden session at a time (fnox reads one
  `BW_SESSION`): unlocking a second profile locks the first; (3) not tried live: bw's prompt on
  `bw unlock --raw` / `bw login --raw` inside `$(...)` (bw prompts on stderr, as its documented
  `export BW_SESSION=$(bw unlock --raw)` relies on), fnox's keychain entry on Linux's Secret
  Service and macOS asking once after a fnox upgrade (a new binary), `bw create org-collection`
  on the Free plan (two collections) and its maker's `manage`, an item moved between two
  collections showing in both until the edit lands; (4) the agent locks whenever it starts,
  so a crash restart (KeepAlive) or a `ppm install bitwarden` again locks a live session.

- **anfs onboard's apply walk, for a newcomer** (2026-12-14, setup/06's UX pass): `--collect` is
  written for a newcomer now (intro, parts, labels, the answers said back), but applying
  (`anfs onboard`, `--answers FILE`) still prints `== <step>: <summary>` lines and the
  STEP/PACKAGE/STATUS table with ids, and steps' own proposals (`onboard_propose`, ssh-keygen's,
  gh's) are technical. Next pass: the same parts and plain lines when applying, the table under
  `-v` or `--check`. Also: `anfs onboard --help` is 83 lines with core and stack as sources (each
  question is an option); `anfs tool check` measures it with no sources (56), so it passes.

- **stack/op is stack/1password** (2026-12-14, the person's decision: a package is named after its
  product; core 40cd4af ppm 0.7.1 anfs 0.16.3, stack f51c925 1password 0.6.0). No tool turns a
  package name into an identifier or checks it against a pattern; core ppm's `names.bats` covers
  a name that starts with a digit. Left: **rjayroach/packages/tailscale** `depends: [op]` and
  **rws/stacks/backplane** `stack/op` (outside this change's repos: change both to 1password,
  else they fail to resolve); each machine switches with `ppm install -y stack/1password && ppm
  remove -y stack/op` (that order keeps the casks). opm's sshd drop-in keeps its name
  (`50-ppm-op.conf`) and `PPM_OP_SKIP_SSHD` its own.

- **Done** (ppm/02-software, ppm 0.8.0): ~~ppm upgrade wants --json for anfsd~~: `ppm upgrade -n
  --json` is `{"packages": [...], "software": [...]}`, the rows of `ppm list` and `ppm software
  list`; anfsd's daily check can read it (or `ppm software list --status=outdated --json`).

- **anfs-ui: a Software kind** (2026-12-14, ppm/02-software): `ppm software list --json` is ready
  for the ui, but a kind is a `Kind.new` with every status's meaning (`containers/ui/lib/anfs/
  kinds.rb`, held by kinds_spec to core AGENTS.md's keys table), not one line: not added. Its
  first column is not `source/name` (`sourced: false`), `packages` is a list (tags), statuses
  current/outdated/missing/pinned/unknown. `ppm list`'s new `latest` key is not in the Packages
  kind's columns either.

- **herdr's upgrade_check could say it is current** (2026-12-14, ppm/02-software): `ppm software
  list` takes an `upgrade_check` line whose `<from>` is its `<to>` as `current`; herdr prints
  nothing when current, so its row is `stack/herdr current` with no version. Printing `herdr-core
  <have> <have>` would show the version (stack, herdr's install.sh).

- **runner.bats' bare `!` check fails on main** (2026-12-14, seen in ppm/02-software): log.bats
  287, pins.bats 70-84, report.bats 781, skill.bats 181-213, ~~tool.bats 162-163~~ (done, core
  3fc21a7), login-shell.bats 105/139, wsm skills.bats 375 start a line with `! `. Each may hide a
  check that never held (tool.bats' did). **Done**: the rest in core 375a7ed; runner.bats passes
  at 3fc21a7. upgrade.bats' were fixed there (`not`). Again 2026-12-15: system.bats 119 and pcm
  packages.bats 84, 168 (`not`, core b82721e; each check holds).

- **Done** (stack `990fac5`, cim 0.5.0; `notes/cim-eval.md` "Done"): **cim's detail views** (2026-12-14, cli/08 left it out by decision): stack cim's show, info and
  one-object status are not on `lib/anfs/detail.sh` (`Name:` first, lists as sections, `--json`
  from the same calls; AGENTS.md "Detail views and --json"). Move them when cim is next worked on;
  its tests leak ssh-agents (below), so run only the files it changes, with care.

- **anfs tool check's detail-json and detail-text always skip** (2026-12-14, cli/08): the check's
  HOME is empty, so no tool has a list row to show. A fixture per tool (a package, a container, a
  machine definition in the temp HOME) would let the rows run; until then the registry test and
  each tool's own show tests hold the rule.

- **Done** (stack `990fac5`, cim 0.5.0): **cim's --json after cli/09** (2026-12-15, cli/09): cim was left out of the conversion (the
  person's decision), but it calls core's `anfs_result`. So `cim site show --json`, `status`,
  `device ...` and `site key` now print `{"result":{...}}` lines with untyped values, and an
  empty value is null. cim's tests that read `.site`, `.device` and so on will fail until cim
  moves its shows to lib/anfs/detail.sh (cli/08's cim line) and its actions to the helpers.
  Not run (cim's tests are excluded).

- **Actions that print their own lines under --json** (2026-12-15, cli/09): these print text on
  stdout where the JSON Lines should be.
  - ~~`anfs onboard -n` prints its plan as text~~ **Done** (core b82721e): log.sh's
    `anfs_json_action` (a run of a command declared a list that only acts); the plan's lines are
    `info`, each step an `item` (`would run`, `done`, `skipped`), then the summary. The applying
    walk (no `-n`) still prints its `== step` lines as text before its table under `--json`.
  - ppm `install -n`'s link plan; `remove`'s `Warning: pre_remove failed` / `Aborted` echo
    lines; installer's `WARNING! stowing`.
  - `anfs remove <stack>` lets its children's stdout through, where `install` sends it to stderr.
  The check can only run `-n` commands with no arguments. A fixture HOME per tool (the
  detail-json item above) would let it run an action with arguments.

- **anfs-ui's rpc_spec not run for cli/09** (2026-12-15): the new example ("shows an action's
  JSON lines ... as the lines a person reads") and `Anfs::RPC.line` were checked only with `ruby
  -c` and by hand. The gems are not installed on the Mac where cli/09 ran. Run `bundle exec
  rspec spec/anfs/rpc_spec.rb && bundle exec rubocop` in the dev image.

- **Done** (iso: core `375a7ed`, anfs 0.25.2, code: `iso ls`'s SIZE was `ls -lh`'s, `18B` on macOS and `18` on GNU; the B is dropped. remotefs: stack `625903f`, remotefs 0.3.1, a stale test: the help's command list has had summaries only since cli/03; also add's and cd's summaries, which ran on mid-sentence and had a literal `\n`, are one line): ~~**Failing on main, found during cli/09**~~ (2026-12-15): core `iso.bats` 29 ("iso ls: an older
  release is outdated ...": the first `iso ls` row) and stack `remotefs.bats` 1 ("help lists the
  commands": `mount, up [-a] [label...]` is not in the help). Both fail with main's own lib.
  `onboard.bats` 23 failed once under load and passed alone.

- **anfs tool check over today's tools** (2026-12-14, cli/07 step 5 and 4b; `anfs tool check` on
  every package with a bin in core, stack and anfs-dev; fixed there: the `-h` global-flags line,
  `config list`'s flexible column, core/anfs's description, core's settings via the Internal
  heading). What is left, by rule:
  - *description not quoted* (now a SHOULD, a `warn`): core anfsd, pcm, pmm, wsm; stack
    ~~cloud-infrastructure-manager~~ (done, cim 0.5.0), firstmate, obsidian, pikvm, remotefs, rpi-imager, ruby,
    tailscale, ventoy. Quote each when next touched. (*calls*, ppm, git, ssh, vsm: done in
    setup/06, 2026-12-14.)
  - *settings*: anfs-agents (`ANFS_AGENTS_GRACE`, no .env), anfs-work (`ANFS_WORK_TMP`, no .env);
    stack chorus (`CHORUS_AGENT`, `CHORUS_NOW`, no chorus.env), ~~cim (17 internal `CIM_*`)~~ (done, cim 0.5.0), tsm
    (`TSM_CACHE`, `TSM_CONFIG`), ventoy (`VENTOY_REL`), remotefs (`REMOTEFS_CONFIG`), rpi-imager.
    Each one: a setting line, or a `# NAME: why` line under its `.env`'s `# --- Internal ---`
    heading.
  - ~~*E1*: core `lib/anfs/sources.sh` has five `echo "Error: ..."`~~ (done, core b82721e: and
    resolve.sh's two; `_gitsrc_fail`/`_gitsrc_err`, anfs_fail when log.sh is loaded).
  - *help width (H2)*: `--help` of ~~opm 89~~ (done, stack 2f0d62b, 1password 0.7.3), pikvm 94, remotefs 106, gem-local 95: their epilogue or
    settings paragraph, not wrapped at 80.
  - *command help (H1)*: `pmm run -h` 27 lines (25); ~~`cim device define --help` 62 (60)~~ (done, cim 0.5.0).
  - *not cli.sh tools*: stack firstmate, rpi-imager (also no tests), ruby's bip39. Port them, or
    name them in `package.yml`'s `meta.scripts: [name]` (the check then skips them).

- **Partly done** (core 3fc21a7): pmm-runtime.bats 6: the test sourced pmm's libraries but not
  `project.sh`, where 07 put `mach_flat` (the Host line was `Host ` and an error); it sources it
  now. runner.bats (7 by name: "no test line starts with a bare !") is not pmm's: tool.bats' two
  lines are `not` now (and one was a check that always passed: the generated plain tool's tests do
  say "installed", in a comment; it looks for an install test now); the others' were made `not`
  by core 375a7ed, and runner.bats passes at 3fc21a7. exit-trap.bats not looked into. Was:
  **Three core tests fail on main in a temp HOME/XDG run of `tests/all`** (2026-12-14, found by
  cli/07, core 55262f2 and after): runner.bats 7 (bare `!` test lines in log.bats 287, pins.bats
  70-84, wsm skills.bats 375), pmm-runtime.bats 6 (`ssh_config_write`: no `Host web1`), ppm
  exit-trap.bats 1 (a 60 s timeout; passes run alone with the person's HOME). Not looked into.

- **Done** (core 3fc21a7: the test's three expected messages brought to what validate says now;
  nothing in pmm was wrong): ~~**pmm `image-validate.bats` 2 fails on main**~~ (2026-12-14, found by cli/03 phase 3): "iso: an
  id per declared arch..." expects `iso.arm64: the catalog entry 'loose' pins no sha256` and pmm
  validate no longer says it. Not looked into.

- **Done** (core `375a7ed`, anfs 0.25.2; the provider sources `~/.local/lib/anfs/bash.sh` and died under a temp HOME: the test gives it a HOME with the checkout's lib, as logs.bats does; stale test): ~~**pcm `edges.bats` 8-13 fail on main**~~ (2026-12-14, found by cli/03 phase 3, with
  `ANFS_TESTS_PMM_PCM=1`): the cloudflare-tunnel tests. Not looked into.

- **Help rows one column too wide** (2026-12-14, cli/03 phase 4): a list's `--help` has the
  library's `[PATTERN]…  Only rows whose <key> matches one of these globs (node*)` row at 81-82
  columns when the first key is long (anfs list, psm list, pcm ps, vsm status, every `config list`);
  `ppm install --help`'s `<PACKAGE-SPEC>…` row is 81. Not looked into (the label column, or how
  the wrap counts `…`). `cim device define --help` is 61 lines (limit 60).

- **stack ventoy.bats 3 and 4 fail on main** (2026-12-14, found by cli/03, with core's lib before
  and after it): `ventoy ls --json` rows no longer match the expected objects (`"iso":null,...`,
  `"iso":"local/arch","status":"not on disk",...`); iso's list keys moved under it.

- **ppm: a resource handler's seed counts as installed** (resources/04 gap 4, what 05-records left):
  `meta_add_resource` writes a tracker with no `version` before the install writes the real one.
  If the install dies between, `meta_is_installed` counts it, `ppm list` shows `?`. by.sh already
  treats a seed as nobody's; `meta_is_installed` could require `version`.

- **psm's npx `version` reads an unverified key** (resources/05-records): `skillFolderHash`, else
  `version`, of `~/.agents/.skill-lock.json`'s entry. No lock file existed on rjayroach's Mac to
  check against; confirm with a real `npx skills add -g` and adjust `_rec_ref`.

- **Claude Code's claude.ai-synced skills land in the shared `~/.agents/skills`** (2026-12-14,
  found by resources/03-skills): on rjayroach's Mac `~/.claude/skills` is a link to
  `~/.agents/skills`, so Claude Code's `~/.claude/skills/synced/` (and `.trash/`) is
  `~/.agents/skills/synced/`, where pi (which discovers `SKILL.md` recursively) and opencode read
  too. Decide whether that link should stay; psm no longer needs it (it links into each harness's
  declared folder and skips one that is the shared folder).

- **A dangling `~/.agents/skills/hello`** on rjayroach's Mac points into
  `~/.local/share/ppm/ai/packages/skills/...` (pre-anfs ppm). Not psm's or npx's: add it to
  resources/02-cleanup's residue list, or remove it by hand.

- **Done** (core `375a7ed`, anfs 0.25.2: manifest's resize test expects 77, the contract since setup/01; toolkit's runner is a script (pcm execs it); pcm-local-env uses `cli_call list`; all stale tests): ~~**pcm/anfs tests failing on main before machines/03**~~ (2026-12-14, core 7473942, seen again at
  c2ab284): `packages/pcm/tests/manifest.bats` 20 ("machine resize: running containers and no
  terminal, without -y: nothing done") expects 1 and gets another status; `toolkit.bats` 3
  ("macOS: compose runs with the grant's token in its environment") runs `compose_run a/ui`, which
  exits 127 (command not found: the `showenv` RUNNER, or varlock, is not there under the test);
  `packages/anfs/tests/pcm-local-env.bats` 2 runs `cmd_list` directly rather than `cli_call list`,
  and fails. pcm's suites are off by default (ANFS_TESTS_PMM_PCM), so nobody saw them.

- **pcm's run, logs and provision say an unknown service is 64** (`cli_usage_err`), where every
  other pcm command and pmm say 1 (`service 'x' not found`, machines/03). Left for
  machines/04-cli-open, which owns those rows.

- **Rename the `stack` source** (anfs-io/stack): with `stacks/` a resource, `stack/ruby` and
  `stacks/` read alike. Later; live with it until then (2026-10-19).

- **CLAUDE.md becomes AGENTS.md** in every repo. Do it when the `machine-images` branch is
  merged (agents are editing CLAUDE.md on it now). Check first that every agent in use reads
  AGENTS.md on its own; if one does not, leave a CLAUDE.md that only imports it.

- **The pre-commit hook and a pathspec commit** (`git commit -- <path>`): the version bump lands
  in the commit, but the index keeps the old `package.yml`, so the file shows as staged and
  modified. Seen 2026-10-19 in core. The hook should `git add` what it changed only when the
  commit is not pathspec-limited, or re-stage after.

- **anfs-dev's git hooks out of `~/.config`** (from `units/config.md`, plan 05's audit,
  2026-10-21): hook code is shipped under `~/.config/git/ppm-hooks` (code, not config), and
  `ppm install anfs-dev/dev` sets `core.hooksPath` in every source's `.git/config` as a side
  effect. Move the hooks to `~/.local/lib/anfs-dev/hooks`; set `hooksPath` only from `anfs hooks
  install` (and `anfs work new`). An anfs-dev job.

- **Runs file reports by event** (from agents/02d's "Out of scope", 2026-10-24): inside a
  dispatched run, `anfs report new` cannot write its record in STATE (outside the sandbox). The
  run emits `report.filed` into its own spool instead; anfsd ingests and stamps it, and a consumer
  records it (the review's projection, `AGENT-NATIVE-REVIEW.md` 4.2), replacing `anfs report
  new`'s STATE write when it runs inside a run. A plan in `units/agents` after 02d.

- **Partly done** (stack `42f2d43`: the first part; the agents are stopped, so bats no longer hangs and the second part is not needed): **stack cim's suite leaks ssh-agents and hangs bats** (part of the dev loop's test selection,
  `dev-process/README.md` Thread 2). The suite is Linux-only: on macOS it fails (`ip is required
  (iproute2)`, `stat -c`). Its tests start `ssh-agent -a <tmp>/sites/<site>/agent.sock` and never
  stop them. Each agent holds its test's output file (fd 4), so bats never exits. It has hung twice:
  for an hour on 2026-12-11, and for about 10 minutes on 2026-12-12. The second time, the
  shell-frameworks/02 build agent ran stack's whole suite, because its brief didn't point at the
  working agreements, which say not to run cim. That was fixed by killing the agents by hand. The
  fix has three parts:
  - the tests kill their agents in `teardown` (`ssh-agent -k`, or kill the recorded pid);
  - the agents start with their descriptors closed (`3>&- 4>&-`);
  - the suite skips with a reason off Linux.

  Test selection's per-suite platform and limit would have made either hang a quick skip or a named
  failure.

- **stack/zsh's `30-ui` aliases for bash** (`ll`, `lsar`, `ag`, ...; shell-frameworks/02's open
  question 1, deferred 2026-12-12): they stay zsh-only, because a `sh/` file shipped by stack/zsh
  reaches bash only with stack/zsh installed. Move them to a package both shells have (stack/cli),
  or to stack/bash too.

- **Done** (core `0449385`, ppm 0.2.15, branch `fresh-install`): **a user layer installed after
  the core layer stopped on the core layer's link** (2026-12-13, the Mac VM: rjayroach/anfs,
  brought by core packages' bare `depends: [anfs]`, met core/anfs's `.config/anfs/anfs.env`,
  "stowed to a different package", and ppm aborted every package). A link that is the same path
  of another layer of the same package now follows the skip list's rule across runs: a lower
  layer's is replaced (no `-f`) and dropped from its tracker, a higher layer's is left. A real file
  in the way is still a conflict.

- **Done** (core `26c80e3`, pcm 0.4.4, branch `fresh-install`): **pcm on a Mac VM** downloaded and
  created the podman machine, then failed twice with "krunkit exited unexpectedly". It now checks
  `kern.hv_support` first and exits 69 with one line; `pcm machine supported` asks alone.

- **Done** (core `ab685fb`, anfs 0.3.5, branch `fresh-install`): **`anfs install` on a Mac VM**
  failed on its containers. `pcm machine supported` 69 makes them a warning with a hint (`pcm up
  core/ui` on a host that has virtualization); the install ends 0, the stack `partial`. What a kind
  failed to install gets no `status:` (no second `pcm up`).

- **Done** (core `f1a82ba`, anfs 0.3.6, ppm 0.2.16, branch `repo-alias`): **install.sh --repo and
  a repo whose user.list does not name itself `user`** (2026-12-13, confirmed in the Mac VM: the
  `user` source dropped off the list once rjayroach's `user.list` was linked, the repo was cloned
  again as `rjayroach`, and `anfs install system` stopped on core/anfs's `anfs.env`, which was
  `user/anfs`'s). `--repo` (and `anfs onboard --repo`) now adds the repo under the alias its own
  list gives it (`gitsrc_add_own`, `anfs src __own`), found by URL (ssh and https alike), origin
  or path; `user` with a warning when it names none. Which source is yours: `gitsrc_own_repo`
  (ppm: `ppm_user_repo`, the default of `ppm file claim`). Open in stack: `stack/git`'s
  onboard steps still use `$PPM_USER_REPO_ALIAS` for `ppm file add <alias>/git` and the publish
  rewrite; they should use `$(ppm_user_repo)`.

- **Done** (core `96f1c10`, core/podman 0.1.4, branch `repo-alias`): **every login shell started
  the podman machine** (`sh/20-tools/podman.sh`), which on a Mac VM printed `Error:
  podman-machine-default: VM does not exist` at every login. Removed: `pcm up` creates and starts
  it when a container needs it.
- **ppm's order for a layered name both named and depended on**: `ppm install core/anfs core/pcm`
  (the system stack) installs core/anfs, then core/ppm, then rjayroach/anfs (the bare dependency's
  other layer): the layers of one name are not next to each other, highest first, as
  `resolve_deps` says. ppm 0.2.15's cross-run rule makes it harmless. Worth putting the layers of a
  name together anyway.

- **Done** (core `375a7ed`, anfs 0.25.2, now manifest.bats 21: 77 expected): ~~**pcm `manifest.bats` test 20**~~ ("machine resize: running containers and no terminal, without
  -y: nothing done") fails on main (seen 2026-12-13 with `ANFS_TESTS_PMM_PCM=1`), before and after
  pcm 0.4.4.

- **Done** (core `0f664be`, anfs 0.3.4, branch `stack-tools-order`): **install.sh failed on a
  fresh machine** (2026-12-13, a tart macOS VM): `anfs install system -y` was 69, "pcm is not
  installed, and the stack has containers", because `stack_install` checked every kind's tool
  before anything ran, and `system` installs core/pcm in its own packages and has `containers:
  [core/ui]` (core `6ac190b`). A tool the stack's packages (its own or its stacks') provide now
  passes the pre-check and is checked, and its kind's state read, once the packages have run; a
  tool neither installed nor provided is still 69 before anything runs.

- **Done** (core `d60a790`, ppm 0.2.14, anfs 0.3.3, branch `ppm-layered-deps`): a bare dependency
  is now every layer of the name (`anfs_resolve`), and a dependency installed and current in every
  layer is left as is (`-r` installs it again). Kept below for the record.
  **ppm: a dependency on a layered package installs only its lowest layer** (2026-12-12, to file
  with `anfs report --package core/ppm`: filing failed here because `gh` had no login in a
  non-interactive shell). After core `80a0eb0` gave seven core packages `depends: [anfs]`,
  `ppm install pcm` reinstalled core/anfs alone. Its stow check found `.config/anfs/anfs.env` linked
  to rjayroach/anfs (the user layer) and aborted everything. `ppm install anfs` by name handles
  both layers. The workaround is `-s`. Probably the same for any bare dependency on a package a user
  source layers (stack/1password depends on ssh; rjayroach has ssh). Expected: a dependency counts as
  satisfied when it's installed, or is reinstalled the way `ppm install <name>` does it.

- **bash, from shell-frameworks/03's log** (2026-12-12):
  - With oh-my-bash, its `grep` and `ls` aliases are expanded into every function defined after
    them (bash fixes aliases at definition). Harmless today. A rule that functions call
    `command grep`?
  - Plain bash keeps bash's default history (`~/.bash_history`, 500 lines), while zsh's is in
    `$XDG_STATE_HOME`. stack/bash could own its history the way stack/zsh does.
  - oh-my-bash adds about 60 ms to a start. Settings that skip `tput`, or fewer libs, not tried.
  - oh-my-bash's `l`/`ll`/`lsa` differ in flags from zsh's (with the deferred 30-ui aliases item).

- **Done** (core `375a7ed`, anfs 0.25.2; the column: macOS's `ls -h` says `18B`, GNU's `18`; code): ~~**core's `iso.bats` test 29 fails on main**~~ (found by resources/02-cleanup, 2026-12-13): "iso
  ls: an older release is outdated, the newest verified; ..." expects the SIZE column as `18`
  (bytes) and `iso ls` prints `18B`. Either the table's size formatting changed under the test,
  or the test is right and the column should be bytes in the piped form. Not looked into further.

- **stack/containers/telemetry/README.md names `~/.config/pcm/registry.yml`** (its
  `network_attached_services`, to join `dev-net`): pre-anfs pcm's file, which no code in core or
  stack reads now (resources/02-cleanup's residue.md). The README's way onto the network needs
  rewriting against today's pcm.

## chorus

- **chorus report: what is left** (workflow/01-report, built 2026-12-15: stack 95f45f6, chorus
  0.5.0; its log.md; the second round: chorus 0.6.0, below):
  - **The daily timer waits for the person**: `chorus timer install` (18:00, tech and summary).
    Untested: Claude Code's login from a launchd agent (`claude -p` with no terminal); the first
    timed run's `~/.local/state/chorus/timer.log` will say.
    **Needs the person:** `chorus timer install`.
  - **`ppm upgrade stack/chorus`** (or `ppm install stack/chorus`): ppm still records 0.2.2 and has
    not linked `~/.config/chorus/chorus.env` (the code runs through the package's links already).
    **Needs the person:** `ppm upgrade stack/chorus` (agents do not run ppm on the live machine).
  - ~~**direction's facts are too large for a week**~~ **Done** (chorus 0.6.0, workflow/01-report
    "Second round"): trimmed to the milestones (600 KB → 40 KB for 2026-12-08 → 15 Dec).
  - **Claims are checked mechanically only** (commits, versions, plans, internals): the first real
    summary overstated one cause ("failed on most Macs"). A judge pass (a second, cheap model run
    over facts and report) is the next step, if wanted.
  - ~~**What waits on the person is phrase-matched**~~ **Done** (chorus 0.6.0): the marker
    `**Needs the person:**` (the chorus skill, method.md), the phrases as a fallback.
  - ~~**Sources are this machine's governed repos and the docs**~~ **Done** (chorus 0.6.0): a
    project file's `report: {repos: [...]}`, read-only; project anfs reads cnfs and events.
    runtime is still not cloned here (a source `missing`).
  - **Stale plan statuses mislead direction** (2026-12-15, the first direction report): secrets/02,
    secrets/03 and machines/01 say "branch ... not merged", but no such branch is left in stack;
    the report repeated it ("still on unmerged branches"). Bring those statuses up to date; a
    check that a status's "not merged" branch exists would catch it.
  - **direction's unit matching takes plain words**: M8's "without prompts" names the prompts
    unit. Harmless (3 commits); a milestone's units could be listed in DELIVERABLE.md if it grows.
  - **cli.sh has no nested groups** (`report timer install` dispatches `cmd_report_timer`), so the
    timer is `chorus timer`; when the workflow package exists it is that package's.
  - ~~**chorus's older multi-line command summaries lose their details**~~ **Done** (chorus
    0.6.0): a blank line after each first line; `help.bats` holds the rule.
- **An agent's `chorus skip`: refused for now, open** (2026-12-11, chorus 0.1.1). `skip new`
  refuses with 77 when `CHORUS_AGENT` is set (the adapters set it). Open: whether that is the
  rule for good, or an agent may ask through the person's inbox (agents/04's approvals) instead
  of telling the person in the conversation; and that it guards a willing agent only (unsetting
  the variable gets past it).
- **ppm: `remove` does nothing when the package's directory is gone from its source** (2026-12-12,
  to file with `anfs report --package core/ppm`). secrets/03 deleted rjayroach's nvim and pi layers;
  `ppm remove -y rjayroach/nvim rjayroach/pi` printed "About to remove: …", exited 0, and left the
  trackers and the links (`~/.config/fnox/nvim.toml`, `pi.toml`, dangling). Workaround used: put the
  directories back from git, `ppm remove`, delete them again. Expected: remove works from the
  tracker's `files:` alone (it lists every link), or says why it can't and exits non-zero.
- **`ppm install stack/chorus` says "manages no project" when one is declared** (2026-12-11):
  `install.sh`'s message is unconditional; it should say so only when `chorus project list` is
  empty.
- **Nothing parses a package's `package.yml` before ppm does**: chorus 0.1.0 shipped one that was
  not YAML (`cd12759`). A check in stack's tests or the validator (dev-process Thread 2).
- **What the first managed unit showed** (shell-frameworks/01's log, 2026-12-12), for chorus 03 and
  04:
  - **The guard sees Edit and Write only.** A write through Bash (heredocs, small scripts, `git mv`)
    on a governed repo's default branch is not checked. That argues for 03's git check, which
    covers the change, not the tool.
  - **The brief names the main source, not the job's worktree of it.** In `~/work/<job>/stack` it
    pointed at `~/spaces/anfs-dev/docs`. The plan, log and status the job changes are in
    `~/work/<job>/docs`, so the main copy kept saying `ready`. The brief should name the job's
    copy when there is one (06 jobs).
  - **Where findings go conflicts.** The skill says the backlog; a job that may touch only its
    log and status can't. Pick one: the log's open questions, moved to the backlog at merge (what
    happened here), or the job may append to the backlog.

## Now units

- pmm out of the default install (pcm stays, for the dashboard): `machine-images` plan 05.
- Our own linker instead of GNU stow; per-platform files under `stow:`; `anfs mv`: `units/linker.md`.
- Worktrees for parallel jobs (`~/work`, `anfs work`): `dev-source` plans 02 and 03.
- The tools' command lines alike (psm groups, `wsm repo`, one list shape): `units/cli.md`.
- Profiles for more than one machine (hosts, roles, software): `units/profiles.md`.

## Sources

- pvm left core as stack's `ovm` (`units/ovm.md`).

- `anfs-admin` (`anfs-io/admin-anfs`, private): anfs.io's own infrastructure. The website, the
  demo cloud instances, anything not public. Nothing of the toolkit lives there.
- **Tests failing on main (2026-10-22):** stack `op/tests/ssh-hook.bats` 25, 31, 34, 35 and
  `tailscale/tests/tsm.bats` 61; user `pjm/tests/pjm.bats` 12 ("dispatch sends only what is
  ready"). Found by linker/02 and ovm/01; not caused by them.
- **anfs-dev after linker/02:** `roundtrip-macos`'s bootstrap parse check lists the new `lib/anfs`
  files (`manifest.sh`, `files.sh`, `platform.sh`); `move.sh` still uses stow and `PPM_GROUP_ID`
  (goes with `linker/05-move`).
- **Port clash (2026-10-22):** `cnfs/gemstash` and `core/ui` both publish host port 9292
  (`pcm validate` warns). Pick another port for one of them.
- **pcm's own suite** has not run since config/04 changed `packages/pcm/tests/helper.bash` and
  `edges.bats`: `ANFS_TESTS_PMM_PCM=1 packages/anfs/tests/all pcm` (for the person; see "Last").
- **`anfs config list --all`** treats any `~/.config/<d>/<d>.env` as an installed tool; an unrelated
  file of that shape would be listed. Accepted for now (2026-10-22); could read installed packages
  instead.


- Done (core `375a7ed`, anfs 0.25.2, both stale tests, now manifest 21 and toolkit 3): ~~pcm suite (`ANFS_TESTS_PMM_PCM=1`), two old failures found in pcm/01-run:~~ `manifest.bats` 55
  expects exit 1 but a confirm without a terminal returns 77 since setup/01; `toolkit.bats` 83
  uses a shell function as the compose runner, which pcm can't `exec`. One-line fixes each.
- `units/container-images.md` plan 01 still proposes `pcm run <image>`; decided against
  2026-10-22 (`units/pcm.md`): edit that draft when the unit is refreshed.

- psm: every skill is `partial`: none reaches the antigravity and antigravity-cli agents (Claude
  Code, OpenCode and Pi have them). So `anfs report check`'s skill row fails here, accurately.
  Find out whether the skills CLI supports those agent ids or psm should stop listing them.
- `anfs report status` for a GitHub issue closed without a `Fixed in` comment says `fixed`;
  `closed` may be truer (not planned is not fixed). Decide on first real GitHub use.

- stack obsidian `init.bats`' sync test failed once in a full ovm-02 run (passed alone and in two
  more full runs). Flaky; not tracked down.
- apex: `ovm validate` gives 254 findings in 257 documents (123 missing `id`, 112 no
  frontmatter, 19 `type`): the person's call whether to fix the documents or loosen `required:`.

## r-20261022-1 pcm show/ps: 'Exited (0) 292 years ago' when podman has no FinishedAt

Status: fixed in core 0c3fe35 (2026-10-22)

Package: `core/pcm`

`pcm show authentik` (and `podman ps -a` from a terminal) shows its containers as `Exited (0) 292 years ago`.

Root cause: podman recorded the containers as exited but never set FinishedAt (`podman inspect authentik_server_1` gives `started=2026-10-11 23:32:25 … finished=0001-01-01 00:00:00 +0000 UTC`), most likely because they stopped with the podman machine rather than through `pcm down`. podman builds its Status string from that zero time. pcm prints the string as is.

Suggested fix: when `.State.FinishedAt` is the zero time, pcm shows the state alone (`exited`), or `exited (unclean)`, and doesn't pass podman's Status string through. This applies everywhere pcm prints container status (show, ps, list).

### What was expected

A sensible status for a container that exited without a recorded finish time

### What happened

Exited (0) 292 years ago

### Steps to reproduce

Stop the podman machine while a service is running; pcm show <service>

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 32e4bdf | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 018c496 | unpushed |
| core | 2cbc7f9 | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.2.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

## r-20261022-2 pcm provision/deprovision: run a service's provision hooks for a consumer that isn't a pcm definition

Status: fixed in core b7be10b (2026-10-22)

Package: `core/pcm`

Feature request (pcm). Provision hooks only run when another pcm definition lists the service under `x-pcm.depends_on`. A consumer that is not a pcm definition can't use them. For example, a Rails app run on the host by the `partitia` tool needs an authentik OIDC client, a glitchtip DSN or a postgres database. Running `./provision` directly bypasses varlock and pcm's environment (PCM_PROJECT, PCM_SERVICE…), and the hooks aren't meant to be run that way.

Requested public commands:

- `pcm provision <service> [key=value...]`: start the service if it isn't running, wait until it's healthy (PCM_HEALTH_TIMEOUT), then run its provision hook under varlock exactly as `up` does for a dependent. Print the hook's KEY=VALUE lines on stdout. With --json, print them as an object. Set PCM_DEPENDENT to a caller-supplied name (e.g. `--as partitia/shop`) or something like `external`.
- `pcm deprovision <service> [key=value...]`: run the deprovision hook with the same args and env. If the service isn't running, say what was left in place, as `remove` does.

Exit non-zero if the service has no provision/deprovision hook. The partitia `pt services` command would be the first consumer; the stack authentik and glitchtip definitions would gain hooks for it.

### What was expected

A public pcm command to provision/deprovision for an external consumer

### What happened

Hooks only run via x-pcm.depends_on

### Steps to reproduce

n/a (feature request)

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 32e4bdf | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 018c496 | unpushed |
| core | 2cbc7f9 | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.2.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

## r-20261022-3 pcm remove: 'Error: image name or ID must be specified' for a definition with no built images

Status: fixed in core b2656a8 (2026-10-22)

Package: `core/pcm`

### What was expected

pcm remove completes without an error line when there are no built images to delete

### What happened

Prints 'Error: image name or ID must be specified' mid-output; the remove still completes

### Steps to reproduce

Local definition using a stock image (busybox:1.37, no build:) with x-pcm.depends_on glitchtip; pcm up it; pcm remove -y it

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 32e4bdf | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 5f6d56a | dirty, unpushed |
| core | b7be10b | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.3.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-22T17:12:57-0400 pcm[67643] start: 67643-1792703577 down postgres
2026-10-22T17:13:12-0400 pcm[67643] end: 67643-1792703577 1
2026-10-22T17:14:28-0400 pcm[70709] start: 70709-1792703668 exec glitchtip -- ./manage.py shell --no-imports -c 
2026-10-22T17:14:30-0400 pcm[70709] end: 70709-1792703668 1
2026-10-22T17:15:09-0400 pcm[18761] start: 18761-1792703709 provision --as probe-check glitchtip org=probe
2026-10-22T17:15:10-0400 pcm[18761] end: 18761-1792703709 1
2026-10-22T17:15:11-0400 pcm[20024] start: 20024-1792703711 provision --as probe-check glitchtip org=Probe project=x
2026-10-22T17:15:12-0400 pcm[20024] end: 20024-1792703711 1
2026-10-22T17:15:12-0400 pcm[21388] start: 21388-1792703712 provision --as probe-check glitchtip project=x bogus=1
2026-10-22T17:15:13-0400 pcm[21388] end: 21388-1792703712 1
2026-10-22T17:15:13-0400 pcm[22633] start: 22633-1792703713 provision --as probe-check glitchtip org=admin project=x
2026-10-22T17:15:14-0400 pcm[22633] end: 22633-1792703713 1
2026-10-22T17:15:17-0400 pcm[28039] start: 28039-1792703717 provision --as probe-check glitchtip org=Probe project=x
2026-10-22T17:15:18-0400 pcm[28039] end: 28039-1792703717 1
2026-10-22T17:15:18-0400 pcm[29320] start: 29320-1792703718 provision --as probe-check glitchtip project=x bogus=1
2026-10-22T17:15:19-0400 pcm[29320] end: 29320-1792703718 1
2026-10-22T17:15:19-0400 pcm[30329] start: 30329-1792703719 provision --as probe-check glitchtip org=admin project=x
2026-10-22T17:15:22-0400 pcm[30329] end: 30329-1792703719 1
```

## r-20261022-4 space setup: what partitia needs (fnox 1Password provider per space, non-interactive, shell activation)

Status: open

Package: `core/wsm`

Input for the upcoming `anfs space setup` / `wsm setup`, from partitia (cnfs). It isn't a bug.

partitia's `pt services` provisions pcm services for a Rails app. With `PARTITIA_SECRETS_STORE=fnox` it pipes secrets (a GlitchTip DSN now; OIDC client secrets later) to `fnox set` in the app's own `fnox.toml`. fnox then exports them as `PARTITIA_<ENGINE>_*`. For that to work in a space, space setup should provide:

1. **Space-root `fnox.toml`:** at the space root, defining a 1Password provider authenticated by the space's service-account token (`OP_SERVICE_ACCOUNT_TOKEN`). The provider name must be stable and discoverable, so a tool can target it (partitia reads it from `PARTITIA_FNOX_PROVIDER`; a convention or an exported var naming it would be enough). One vault per space.
2. **Inheritance:** app dirs below the space root inherit that provider. An app's own `fnox.toml` holds only its keys.
3. **Shell activation:** fnox's shell activation on cd, so `rails console`, runners and jobs see the secrets, not only commands wrapped in `fnox exec`.
4. **Non-interactive:** with the token set, no 1Password unlock prompt. Today, cd into a dir with a `fnox.toml` prompts for the 1Password password, which blocks agents.

Recorded in partitia's ROADMAP ("Outside this repo"). The person will manually test the fnox → 1Password path once space setup exists.

### What was expected

anfs space setup / wsm setup provides a per-space fnox 1Password provider usable by tools like pt

### What happened

Not yet implemented (input for the upcoming feature)

### Steps to reproduce

n/a (requirements input)

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 32e4bdf | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 29e13fb | unpushed |
| core | b2656a8 | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.3.1 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-22T17:33:03-0400 partitia[29190] start: 29190-1792704783 engine check
2026-10-22T17:33:03-0400 partitia[29190] end: 29190-1792704783 1
```

## r-20261022-5 pcm remove: podman 'no container / no such pod' Error lines when the service has no containers

Status: fixed in core 4d8cf0e (2026-10-22)

Package: `core/pcm`

### What was expected

pcm remove on a stopped service with no containers prints no podman Error lines

### What happened

Error: no container with name or ID "authentik_worker_1" found (x4, worker/server) and Error: unable to find pod "pod_authentik": no such pod; the remove and the postgres deprovision still succeed

### Steps to reproduce

pcm down authentik (containers gone); pcm remove -y authentik. Related to r-20261022-3 (that fixed --rmi local only)

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 5031446 | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 29e13fb | unpushed |
| core | b2656a8 | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.3.1 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-22T17:48:43-0400 pcm[16630] start: 16630-1792705723 deprovision authentik --as partitia/ptsvc slug=ptsvc redirect=http://localhost:3000/auth/callback
2026-10-22T17:48:44-0400 pcm[16630] end: 16630-1792705723 1
2026-10-22T17:48:44-0400 pcm[16928] start: 16928-1792705724 deprovision glitchtip --as partitia/ptsvc org=partitia project=ptsvc
2026-10-22T17:48:44-0400 pcm[16928] end: 16928-1792705724 1
2026-10-22T17:48:42-0400 partitia[14895] start: 14895-1792705722 services --down
2026-10-22T17:48:44-0400 partitia[14895] end: 14895-1792705722 1
```

- psm copies local-path skills (core/skills/*) rather than linking them, and `psm sync` re-copies
  them only with `--local`: an edited core skill stays stale for every agent until someone runs
  `psm sync --local core` (found 2026-10-22 via r-20261022-5: pcm-containers named the old
  `~/.config/pcm/env/` path). Link them instead, or re-copy on every sync, or run that sync in
  core/psm's post-merge hook.

## r-20261022-6 pcm logs: no public command; 'podman compose --pcm logs' is a zsh function only

Status: fixed in core f54fb97 (2026-10-22)

Package: `core/pcm`

### What was expected

pcm logs [-f] [-s NAME] <service> works from any shell or script, like exec/show

### What happened

Logs need 'podman compose --pcm logs', a function in ~/.config/zsh/pcm.zsh, which fails in non-interactive or bash shells (agents and tools like pt have to source the zsh file)

### Steps to reproduce

bash -c 'podman compose --pcm logs telemetry'

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 44aa594 | unpushed |
| rws | 43a125f | dirty |
| user | 710b294 | dirty, unpushed |
| stack | 29e13fb | unpushed |
| core | 4d8cf0e | unpushed |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.1 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.3.2 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.0 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-22T18:09:41-0400 pcm[99278] start: 99278-1792706981 down valkey
2026-10-22T18:09:47-0400 pcm[99278] end: 99278-1792706981 1
2026-10-22T18:09:47-0400 pcm[7230] start: 7230-1792706987 down valkey
2026-10-22T18:09:53-0400 pcm[7230] end: 7230-1792706987 1
```

## r-20261022-7 infra tooling: what cnfs apps need for production deploy (provision parity with pcm, one app def across footprints, wildcard subdomains, per-tenant migrations)

Status: open

Package: `user/anfs`

Requirements input from cnfs (partitia + appwork apps) for anfs's generic infrastructure tooling (production deploy to EC2, local Proxmox VM, containers, later k3s). It isn't a bug. The user asked for our considered view of what would make deployment easy, in priority order:

1. **The same provisioning interface in production as pcm has in dev.** `cnfs services` (formerly `pt services`) calls `pcm provision <service> --as cnfs/<app> key=value…` and reads KEY=VALUE (e.g. authentik → ISSUER, CLIENT_ID; glitchtip → DSN). Engines declare what they need in gemspec metadata (`partitia.services`: authentik, telemetry, glitchtip). If production provisioning took the same args and returned the same keys for a given target, the app tooling would need no deploy-specific code. anfs maps a service name to its provider per footprint: the pcm container in dev; managed Postgres, a shared Authentik or a hosted error tracker in prod.
2. **One app definition, many footprints.** The app ships a Dockerfile (Rails 8 generates one) plus one small declaration: processes (web, jobs), health check (`/up`), release command (migrations), and the services it needs. Each footprint is a target with a profile (EC2, Proxmox VM, local containers, k3s); no per-footprint config in the app. Kamal under the hood for VM footprints, or Helm for k3s, is anfs's call; just no hand-written config per footprint.
3. **pcm-style commands, scriptable.** deploy, status, logs, exec (a production `rails console`), run (one-off), snapshot, rollback. Non-interactive, safe to rerun, `--json`. That lets agents operate it.
4. **Secrets from the space.** Values from the space's 1Password through fnox, delivered to the running app as environment variables, never baked into images. A rotation story would be nice. This extends r-20261022-4 to production.
5. **Wildcard subdomains.** partitia-tenanted resolves tenants from subdomains, so every footprint needs wildcard DNS and wildcard TLS (DNS-01) for `*.app.example.com`. Custom domains per tenant come later. Without this, multi-tenant apps can't deploy.
6. **Releases that know about data.** Snapshot, migrate, deploy behind the health check, roll back on failure. With one database per tenant, "migrate" is N migrations: a tracked job with progress and per-tenant failure handling. Backups per tenant, ideally continuous (e.g. Litestream if SQLite stays in production).
7. **Observability in every footprint.** An OTel collector, an error tracker and a log sink, with endpoints handed to the app as in #1, so partitia-telemetry works unchanged.
8. **A skill and a report path,** like pcm-containers and `anfs report`, so agents can use it from day one.

Open design question on our side that interacts with footprints: SQLite per tenant fits VM footprints with persistent disks, but is awkward on k3s (single writer, RWO volumes). Footprint choices may push production to Postgres. We'll settle that early in our D7 (production deploy).

Recorded in partitia's ROADMAP under D7.

### What was expected

anfs infrastructure tooling covers these app needs

### What happened

Requirements input; infra tooling under development

### Steps to reproduce

n/a (requirements input)

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 9f39e64 | clean |
| rws | 43a125f | dirty |
| user | 710b294 | dirty |
| stack | eb4dce1 | clean |
| core | f54fb97 | clean |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.2 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.4.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.1 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

## r-20261023-1 wsm repo push: accept a space spec (cnfs/) like repo list; hint for a bare id with no repositories

Status: fixed in core 589bacf (2026-10-23)

Package: `core/wsm`

Feature request (wsm 0.10.0): `wsm repo push` should take a space spec, as `wsm repo list` already does.

**Today:**
- `wsm repo list cnfs/` lists every repository under the cnfs spaces.
- `wsm repo push -n cnfs/` fails with `wsm: no repository 'cnfs/' (wsm repo ls)`. push accepts only exact repository names (`cnfs/partitia/partitia`) or `--all`.
- `--all` spans every space: on this machine `wsm repo push -n --all` would also push 80 commits in anfs-dev's `docs`. Pushing "everything in this project" has no safe scoped form.

**Requested:**
1. `wsm repo push [--all] [-n] [spec|repository]...`. Each argument is an exact repository name (as `repo list` prints it) or a space spec resolved exactly as `repo list` resolves it: an id like `cnfs/partitia` (that space), or a prefix ending in `/` like `cnfs/` (every space below it). Push the repositories that are ahead of their upstream; `-n` shows what would be pushed, as today.
2. Keep the existing spec semantics (bare id = that space, trailing `/` = the subtree), consistent with `install` and `list`. Add a hint for the common mistake: a bare id naming a space with no repositories of its own, whose children have some (`wsm repo list cnfs` prints nothing today), should say `no repositories in space 'cnfs'; did you mean cnfs/?` rather than nothing or an error.

Use case: after a working session across cnfs/partitia, cnfs/appwork and cnfs/apps (testbed, showcase), `wsm repo push cnfs/` pushes exactly that project's repositories.

### What was expected

wsm repo push -n cnfs/ pushes the repositories under the cnfs spaces that are ahead of upstream

### What happened

wsm: no repository 'cnfs/' (push accepts only exact repository names or --all, which spans every space)

### Steps to reproduce

wsm repo list cnfs/   # works; wsm repo push -n cnfs/   # fails

### Diagnostics

- anfs: 0.2.16
- platform: macos (Darwin 27.0.0, arm64; macOS 27.0.1)
- bash: 5.3.15(1)-release
- git: 2.55.0
- podman: 6.1.1

Sources:

| Source | Commit | Status |
| --- | --- | --- |
| anfs-dev | 77ff15d | clean |
| anfs-admin | 4413964 | clean |
| lgat | e3ae6b4 | clean |
| roteoh | a9ec35b | clean |
| cnfs | 076e5b0 | dirty |
| rws | 43a125f | dirty |
| user | 710b294 | dirty |
| stack | 4cdcf1b | clean |
| core | f54fb97 | clean |

Installed packages:

| Package | Version |
| --- | --- |
| anfs-dev/dev | 0.1.15 |
| cnfs/rails | 0.1.2 |
| core/anfs | 0.2.16 |
| core/node | 0.1.0 |
| core/pcm | 0.4.0 |
| core/pmm | 0.1.5 |
| core/podman | 0.1.1 |
| core/ppm | 0.2.8 |
| core/psm | 0.1.6 |
| core/qemu | 0.1.1 |
| core/varlock | 0.1.2 |
| core/wsm | 0.1.10 |
| pdt/pcs | 0.1.0 |
| pdt/python | 0.1.0 |
| rws/git | 0.1.0 |
| spaces/cnfs | 0.1.0 |
| spaces/rjayroach | 0.1.0 |
| spaces/rws | 0.1.0 |
| stack/antigravity | 0.1.1 |
| stack/bash | 0.1.1 |
| stack/claude | 0.1.1 |
| stack/cli | 0.1.0 |
| stack/firstmate | 0.1.0 |
| stack/fnox | 0.1.1 |
| stack/ghostty | 0.1.1 |
| stack/git | 0.1.2 |
| stack/herdr | 0.1.1 |
| stack/nvim | 0.1.1 |
| stack/obsidian | 0.6.0 |
| stack/op | 0.1.5 |
| stack/opencode | 0.1.1 |
| stack/pi | 0.1.1 |
| stack/pikvm | 0.1.2 |
| stack/python | 0.1.0 |
| stack/rails | 0.1.1 |
| stack/remotefs | 0.1.1 |
| stack/ruby | 0.1.2 |
| stack/ssh | 0.1.3 |
| stack/tmux | 0.1.0 |
| stack/ventoy | 0.1.3 |
| stack/zsh | 0.1.4 |
| user/anfs | 0.1.0 |
| user/claude | 0.1.0 |
| user/git | 0.1.0 |
| user/pjm | 0.1.0 |
| user/pvm | 0.1.0 |
| user/ssh | 0.1.1 |
| utils/ventoy | 0.1.0 |

Recent failures in the log (~/.local/state/anfs/anfs.log):

```
2026-10-23T00:13:11-0400 wsm[74868] error: no repository 'cnfs/' (wsm repo ls) (exit 1)
2026-10-23T00:13:11-0400 wsm[74868] start: 74868-1792728791 repo push -n cnfs/
2026-10-23T00:13:11-0400 wsm[74868] end: 74868-1792728791 1
```

- core `packages/anfs/tests/rpc.bats` line 193: a bare `! grep -q '"tool":"anfs"'` can never fail
  a bats test, so that watch assertion checks nothing (found in toolkit-api/06-watch-loop; the
  new test there counts instead). Grep the suites for other bare `! cmd` lines.

- Space ids (agents/01): only anfs-dev has one. To do by hand: `wsm id --new` for anfs-admin,
  lgat/*, roteoh, rws, user/evals (each commits in its own source repo; user and rws are the
  person's); cnfs/* asked of the cnfs session.
  **Needs the person:** `wsm id --new` in user and rws (their own sources).

- If beads + firstmate + herdr are adopted (a big if, 2026-10-23): compare and contrast them with
  the agents unit (beads vs work items/records, firstmate vs dispatch/supervision/approvals,
  treehouse worktrees vs `anfs work` jobs), as a learning exercise first. Not before the original
  agents plan is done.

- core `rpc.bats` "a group's list is a read" failed once in the full suite during agents/03 (passed
  12 reruns, 8 in parallel): flaky, not tracked down.
- ppm, pmm, wsm and psm emit no events yet, so anfs-ui shows their changes made in a terminal
  only at its 5-minute reconcile (agents/03). A follow-up plan: emitters in those tools.

- anfsd, smaller findings from `AGENT-NATIVE-REVIEW.md` (F8, 2026-10-24), to fix when they bite:
  per-scope token buckets don't isolate scopes (`limiter.Wait` runs inside one batch, so a
  flooding scope stalls shipping for all); the report sink's `MaxAckPending: 1` with nak delays
  up to 5 minutes lets one failing event hold up all rendering for about 12 minutes; a consumer
  deleted and recreated with `DeliverNewPolicy` skips the gap (deliver from the last-known time
  instead, the `stale` guard makes it safe); `runs/`, the supervisor's in-memory indexes and the
  month files grow without limit (retention, AGENT-NATIVE's open question 1).
- An event catalog, `anfs events types [space]` (review §4.5): the types packages declare plus
  those seen in the log, each with its last-seen time and an example, so an agent landing in a
  space knows what is on the bus.
- Harness definitions as package YAML (review §4.6: argv template, permission mapping, summary
  extraction), so a new harness is a ppm package, not an anfsd release. Revisit when a harness
  changes its command line.
- The flexibility acceptance test (review §4.1, AGENT-NATIVE principle 9): a second, non-anfsd
  consumer (Pi Durable or Firstmate) handling one space end to end, with 02d's dispatcher-off
  switch and no core change. Roadmap, not the next slice.

- [ ] **A package.yml that is not valid YAML passes its package tests** (2026-12-12): stack/herdr-app shipped `description:` with an unquoted `: ` and its 8 bats passed; ppm then refused it at install. Same as op's description earlier. A check in the package tests helper (or a stack-wide `yq` lint of every package.yml) would catch it.

- **Done** (stack `42f2d43`, cim 0.4.1): **cim's bats tests leak ssh-agents** (found 2026-12-14): tests 17–20 and 48 (`sites/<site>/agent.sock`
  under the bats temp dir) start `ssh-agent -a` and never kill it; three runs left 15 orphans
  (reparented to launchd) and kept the cli/03 agent's task looking alive for 2 h after it finished.
  Cause: the teardown globbed `$CIM_RUNTIME_DIR/*/agent.pid`, one level short of
  `sites/<site>/agent.pid`, so it never matched. Fixed: `tests/helper.bash`'s
  `cim_test_reap_agents` (teardown) stops every `ssh-agent -a` under the test's temp dir and the
  test's `SSH_AGENT_PID`; a last guard test fails if any is left under the run's dir. cim:
  `cim site agent --stop` finds the agent by its socket (not only `agent.pid`), and a stale
  agent is stopped before another starts. Before: 7 left a run and bats hung to its timeout;
  after: none, and the suite exits in about 70 s. macOS failures unchanged (81 of 115).

- **Done** (core `a03c420`, ppm 0.11.1): **ppm restores stale backups on remove** (found 2026-12-14, `ppm remove stack/op`): it "restored
  your original" `~/.config/zsh/op.zsh` and `~/.config/zsh/ssh/op.zsh`, which were dangling links
  into the pre-anfs `~/.local/share/ppm/pde-ppm/` (backed up 2026-09-23). A backup that is a
  dangling link (or a link into a source that no longer exists) should be dropped, not restored,
  with a note. Removed by hand. Fixed: remove and implode drop (`_backup_stale`) a backup that is
  a link pointing nowhere from where it was, or a link into the sources (ppm's own), with the note
  `Dropped the backup of ~/<path>, not restored: <why>`; the restore notes say `~` again (bash 5
  expanded `${p/#$HOME/~}`). Tests: `packages/ppm/tests/backup.bats`.
- **Done** (core `a03c420`, psm 0.5.2): **psm's removal callback notes every gone package** (same run): `core/psm: stack/op is gone, so
  its agent is unknown; unlink its skills with: psm agents rm <agent>`, though op never declared
  `meta.agent`. When the package.yml is gone, psm should compare its recorded agents with the
  installed packages that still declare them, and say something only when an agent is left
  without a package. Fixed: the callback records the installed packages' agent ids
  (`$PSM_STATE_HOME/agents`: each install run with an agent package, every remove run) and, for a
  gone package.yml, notes only a recorded id no installed package declares now (`<id>: no
  installed package declares this agent now (<pkg> is gone); unlink its skills with: psm agents
  rm <id>`). Until the first such callback on a host there is no record, so nothing is said.
  Tests: `packages/psm/tests/skills.bats` (callback).
- **wsm → psm `--by space:<id>` waits for the person** (found 2026-12-15, ROADMAP Now step 3).
  Decided 2026-12-15: part of chorus's revision, with psm's space scope (`units/chorus.md`
  decision 14). Was:
  wsm never calls psm. A space's source skills are linked by wsm itself through
  `lib/anfs/skill.sh` and its npx skills go to the skills CLI in the space's directory; psm is
  user-scope only. resources/05-records decided "a space's skills stay out of psm's record (wsm's
  links are its state)" (plan, decision 5), and resources/03-skills' open question 2 ("keep it as
  built, or change that?") is unanswered. The log's "wsm may call `psm install --by space:<id>`"
  needs psm to gain a project scope (a space's directory) and a record per scope first: the
  person's call. `anfs tool check wsm` already passes `calls` (ok) and `claims` (skip: no
  record.sh).

- **Review the ISO decision later** (the person, 2026-12-15: "good enough for now"):
  `units/resources.md` decided 3 keeps the ISO catalog as data in sources, `iso` in core/anfs
  (pmm, ventoy and cim use its store), the local catalog in `~/.config/iso/`. Revisit whether ISOs
  should be a kind after all (a lifecycle: pull, prune, claims by image), and where `iso` belongs.

- **Done** (stack `990fac5`, cim 0.5.0: each member's own saved `-target` plan, applied as saved,
  refused when it holds what the confirmed plan did not; `notes/cim-eval.md` "Done"): **cim: a multi-member apply runs other than the confirmed plan** (found 2026-12-15,
  `notes/cim-eval.md`): `sh/cmd/layered.sh:247-262` runs `-target` applies with `-auto-approve`,
  then a full apply with `-auto-approve`, not the saved `tfplan`, so a destroy can pass that the
  person never saw. Not yet hit (no network/services entry applied for real); fix before the first
  real network apply (e.g. the vyos pair): apply exactly the confirmed plan, or confirm per member.
- **Done** (stack `990fac5`, cim 0.5.0: entry, group_vars of all/role/os, host_vars, cim's version
  and plays): **cim: a host's fingerprint is its `hosts.yml` block alone** (same eval): a change to its roles,
  group_vars or cim's version never marks the host `changed`.

- **What the 2026-12-15 cleanup (core 3fc21a7, stack 2f0d62b, anfs-dev d76ad41, events
  52d7319) left**:
  - pmm `image-build.bats` 9 never ran (bats: "Executed 10 instead of expected 11", the same on
    main): a bare `cmd_image_build` in the test's own shell ended bats' run of it, unreported; under
    `run` it showed prune asks now (`-y`). Fixed in the test. Other tests that call a command bare
    (not under `run`) may hide the same; not surveyed.
  - `pmm run -h` is still 27 lines (H1's 25): `--size` replaced `--profile`, no line added.
  - anfs-io/events' REGISTRY.md says "The types are core's `ANFS_EVENT_TYPES`
    (`lib/anfs/events.sh`)": core has no such list now (anfs_publish takes any short type). Fix
    the sentence with the next registry change.
  - ~~anfs `settings.bats` 3 fails at main (pcm reads `PCM_FILE`, pcm.env does not document it; from
    machines/07): pcm's.~~ Done (core 73fe8e0, pcm 0.12.1: `PCM_FILE` under pcm.env's Internal).
  - The person: `~/scratch/vm-mac/pmm.yml`'s `profile: medium` is now a validate error: make it
    `size: medium`. A `~/.config/pmm/machines/profiles.yml` of their own would be `sizes.yml` (none
    exists on this Mac).

- **cim: what 0.5.0 left** (2026-12-15, `notes/cim-eval.md` "Done"):
  - ~~register `io.anfs.site.applied`, `site.failed`, `site.blocked` in `events/REGISTRY.md`~~
    (done, anfs-io/events 52d7319, v1.2.0, untagged: a Sites section, three examples, the
    manifest, SPEC.md's version, CHANGELOG; `tools/check --no-schema` passes, the schema half not
    run: check-jsonschema is not on this Mac. Not pushed. core vendors 1.0.0 in
    `packages/anfs/tests/fixtures/events-spec/`: copy the newer examples once the person tags);
  - ~~`anfs tool check`'s `claims` row fails cim~~ (done, core 3fc21a7, anfs 0.25.3: the row
    looks at the use of claims in the tool's own code: record.sh's `by:` functions or its
    claim-word check, `CLI_OPT[by]`, a declared `--by`; sourcing record.sh for the lock is `skip`.
    tool.bats has the lock-only case. Not rerun on cim itself: no cim on macOS);
  - ~~`record.sh` needs files.sh but does not source it~~ (done, core 3fc21a7: it sources
    files.sh when `anfs_lock` is not defined; record.bats has the record.sh-alone case);
  - cim still prints its `$ cmd` lines and the toolchain line itself (not `anfs_run`);
  - drift in `verify` (`tofu plan -detailed-exitcode`) and the eval's other risks (status renders
    run directories as a side effect) are untouched;
  - the out-of-scope items wait for the person: tenant layer, kinds' output contracts, sites on
    the lookup library, deploy/metal/ctm, the node and cluster plays.

- **Done** (core `c4f4e69`, pcm 0.12.0), each finding: (1) validate refuses a variable in
  another's default, naming the line (podman-compose half-expands it anywhere, not only in
  volumes: `E: ${A:-${B}/y}` becomes `${B/y}` silently); up and run validate, so they refuse it
  too. (2) run builds a missing `build:` image first through `anfs_run` (the run's log, `-v`
  shows it), and starts siblings the same way. (3) podman compose's `Error: executing ...: exit
  status N` is dropped from run's stderr; the exit stays the command's. (4) `pcm build
  [service...]` added: a passthrough to compose build, resolved as up. (5) Compose's semantics
  keep a built image that `image:` names, so the behaviour was right and the message wrong: remove
  now names each built image, deleted or kept (with the `podman rmi` for it); it also deletes the
  unnamed ones when the service is already down, which it did not. (6) the 77 was not a bug: the
  log's two 77 runs were `remove cim-tests/cim` without `-y` (cli.sh logs `-y` as given; the next
  run, with it, ended 0). All checked against a throwaway project with real podman. Left: on a
  project's first `pcm run`, podman-compose prints the new pod's id on stdout (its `pod create`),
  mixed with the command's output. Was:
  ~~**pcm, found running cim's tests as a project**~~ (2026-12-15, pcm 0.10.0 then 0.11.0, macOS,
  podman-compose 1.5.0; not filed: `anfs report` goes to GitHub and asks):
  - `pcm validate` passes a volume source with a nested default (`${A:-${HOME}/x}`) that
    podman-compose cannot parse; `pcm run` then prints podman-compose's Python traceback
    ("volume [...] not defined in top level");
  - `pcm run` streams the whole image build (podman build) at default verbosity;
  - `pcm run` of a command that exits non-zero adds `Error: executing .../podman-compose -p ...
    run ...: exit status 1` (the whole command line) to a normal failure; the exit is passed on;
  - no `pcm build`: a project's `build:` is built only by `run`/`up`;
  - `pcm rm -y <project>/<service>` says it removes "the ones compose built" but leaves the image
    built from `build:` when the service also names `image:` (`localhost/cim-tests:latest`); once
    it exited 77 with `-y` (seen in pcm's log), not reproduced.

- **Done** (cnfs `f71ab31`, rails 0.1.8; `notes/cnfs-review.md` "Done"): ~~**cnfs: the
  tool-check fixes and a help polish**~~ (`notes/cnfs-review.md`, 2026-12-15; after
  machines/08 merges, which updates cnfs for `pcm bind`): the help test (cli/03's group form),
  `package.yml` description, `CNFS_CD_FILE` declared, help width; then the help polish (one-line
  summaries, sections with the app's steps, settings out to a topic, topics, examples, `next:`).
  Done from anfs-dev's side; the agent that uses cnfs never changes it.
- **cnfs later** (same review): an app's services as a pcm project file; secrets through vsm;
  `--json`/detail views; cnfs in `anfs tool check`'s survey.

- **Push the sources and docs** (2026-12-15, `notes/multi-machine.md`): core, stack, anfs-dev,
  docs and cnfs are far ahead of their remotes. cnfs 0.1.9 calls `pcm bind` (core's pcm 0.11), so
  core, stack and cnfs go together; the other machine then runs `anfs src update`. Waits for the
  person (an unlocked ssh agent, and their go).

- **Push credentials: options to discuss** (`notes/push-credentials.md`, 2026-12-15, not
  decided): 1Password's agent loosened, a token, a token through fnox, or a machine user with a
  key per machine (keychain, Secret Service, a file or the TPM on headless Linux).
