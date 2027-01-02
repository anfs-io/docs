---
type: item
id: anfs-k61py
title: "Three formulas: core (libraries, ppm, stm), anfs and fleet, each with an extensions repo"
kind: plan
state: draft
unit_id: i1bzyccu4i
tags: [fleet, opening-night]
name: horn
created_at: "2026-12-23T11:08:20+08:00"
generated: {by: claude-code, at: "2026-12-23T11:08:20+08:00"}
---

# Three formulas: core (libraries, ppm, stm), anfs and fleet, each with an extensions repo

From the exchange of 2026-12-23, after the fleets item (anfs-gu7u9).

## Decided (the person, 2026-12-23)

**Decided:** three formulas. **core** (today's anfs formula, renamed): the shared libraries,
ppm (packages are needed to get anything going) and stm (both layers above add resources that
combine into stacks; stm is agnostic). **anfs**: everything else of today's kernel, psm included
(skills are endemic to agents), with the **anfs extensions** repo for optional agent things (the
harnesses, the agents). **fleet**: the fleet tool, on core, with the **fleet extensions** repo:
the personal and machine things (nvim, tmux, zsh and the like; cim; tsm, fnox, 1Password,
Ansible) and an `anfs` package, so a fleet installs anfs like any other package.

**Decided:** the ways in: a random user runs the anfs installer (core and anfs, a default
machine.yml and organisations) and never meets fleet; the person installs fleet, whose
rjayroach/.fleet puts nvim, tmux and anfs on his nodes; RWS installs fleet and provisions its
cluster with cim.

**Decided:** fleets have no spaces and no virtual machines (a cluster runs Proxmox and its VMs in
a VPC, nothing else). A tool fleet turns out to need moves from anfs into core, when needed.

**Decided:** straddling packages: tmux to fleet extensions (a personal tool); herdr stays with
anfs (endemic to the agent-native stack); nvim and the rest are the person's, through his fleet.

**Decided:** an anfs user's harness API key is theirs to provide (the person, Ansible on a
cluster, an end user): a how-to, no mechanism in anfs beyond today's.

**Decided:** joining a fleet adopts the machine's existing machine.yml into the fleet's repo.

**Decided:** rjayroach moves to his fleet (rjayroach/.fleet) and needs no `.anfs` of his own:
his work happens in organisations (roteoh, anfs, cnfs); his agents' parts go.

**Decided:** the repos and sources are renamed for the new layout (wsm's repo move and the
labels make it cheap); names settled in the glossary first.

## Proposal (Claude, 2026-12-23, not decided)

The person's question: could anfs and fleet be the same thin wrapper by two names? After
anfs-x11ls, `anfs` is already mostly that: its Tools section is generated from the kinds
register, its commands are the tools'. So core could ship the master tool's library and its
contract (the kinds register, the generated help, the dispatch to tools, setup), and `anfs` and
`fleet` are two small wrappers over it, each with its own register.

## Open

1. cim: a package in fleet extensions (only cluster fleets need it), or in the fleet formula?
2. tmux carries agm's tmux session host: does the adapter stay in anfs extensions (a small
   package apart from the person's tmux config), or does agm drop tmux now that herdr is its host?
3. The master tool's library in core, with anfs and fleet as two wrappers: yes?
4. The names (formulas, repos, source labels), through the glossary.

## Answers (the person, 2026-12-23)

**Decided:** cim is a package in fleet extensions.

**Decided:** herdr-core is agm's session host; agm's tmux adapter goes (tmux stays the person's
terminal tool, in fleet extensions). Leaning in, as with podman and qemu. Claude agreed: herdr
gives status with reasons from outside any harness, delivery only when idle, events, kept
terminals and labels; tmux gives none. The cost: agents on Debian servers wait for anfs/herdr on
Linux and its smoke test (anfs-zx2g6, recommendation 5).

**Decided:** core ships the master tool's library and contract; anfs and fleet are two wrappers.

**Decided:** the names through the glossary.

**Decided:** fnox is out of the way for this refactoring: the installation procedures are what
matter (a how-to for an API key); the 1Password ssh agent keeps working.

## More answers (the person, 2026-12-23)

**Decided:** the anfs stack proper is what agents need: dsm, wsm, anfsd (with nats, the events
and the runtime), agm with herdr, psm, cxm and rsm. pcm and pmm become extension packages: they
bring podman and qemu, heavy and not required by the agent-native stack.

**Decided:** the ui is optional, an anfs extension that brings pcm and podman (the telemetry
containers beside it); the CLI does everything, basic reporting and listing included: CLI first.
The fleet's ui (the System page's content: Tailscale, packages, the node) is likewise an external
package. Both are Roda apps, so they share a common Ruby toolkit (a gem, beside the bus's SDK)
for the ui's common functionality (the plugin host, the list and show pages, the RPC client).

**Decided:** everything stays under the anfs organisation. For the cutover the repos stay as
they are; the formulas (the tap) take what each needs from them; the repos are reorganised
(cherry-picked, moved) after the dust settles. Answers research questions 1 (layering first,
repos last) and 12.

**Decided:** breaking this Mac is acceptable (no other machine depends on it); what must keep
running is the coordinator's session (Claude Code, its hooks, the 1Password ssh agent).

## Extensions repos (the person, 2026-12-23)

**Decided:** three extensions repos, a package's repo following what it depends on: common
extensions (core only, either layer uses it: pcm, pmm, pim and its blueprints, the telemetry
containers, the shared ui gem), anfs extensions (an anfs tool: the harnesses, agent definitions,
the anfs ui's plugins), fleet extensions (the fleet tool: cim, ctm, the fleet ui's
plugins, a node's setup: tsm, fnox, 1Password, Ansible). A lint checks the placement. Generic
packages (nvim, tmux with tpm, mise) are common with reasonable defaults.

**Decided:** the person's own config (his nvim, tmux's C-a and theme, shell) goes in his own
extensions repo under his GitHub user, public in case anyone wants it; not in his `.fleet`, which
holds his fleet. rjayroach has no `.anfs`: he is not an organisation using anfs (not yet).

## The research's questions answered (the person, 2026-12-23)

1–4: answered above (the order; formulas as entry points; the wrappers; rjayroach has no `.anfs`).

**Decided:** 5. dvm and a host's identity: a fleet thing (the details later).
**Decided:** 6. iso is used by pmm, ventoy and the like: common extensions, with them. git and ssh
packages go to the person's own extensions repo (Claude's note: anfs itself needs the git binary
and an ssh client, so the anfs formula depends on git; only the packages' config is personal).
**Decided:** 7. herdr is a dependency of the anfs formula.
**Decided:** 8. cim goes to common (by the dependency rule: it needs core only; this replaces "a
package in fleet extensions" above).
**Decided:** 9. pim and pmm-installers: common.
**Decided:** 10. mise to common (perhaps the person's repo); ppm handles mise being absent
gracefully.
**Decided:** 11. anfsd's service PATH: a fixed one plus what packages declare, as a setting (the
person: "I guess"; Claude's recommendation, technical).
**Decided:** 12. every repo stays a source of the anfs organisation, for now.
**Decided:** 13. P is for portable; renames are out of scope for this move.
**Decided:** 14. the fleet tool is `fleet`, for now.
**Decided:** 15. the core formula is `anfs-core`.
**Decided:** 16. the fleet-extensions `anfs` package: deferred, not a blocker.
**Decided:** 17. the layer words and renames after the cutover, as structure and names settle.

## The cutover (the person, 2026-12-23)

**Decided:** all the work on one branch, `k61py`, in worktrees of every repo it touches
(`~/work/k61py-<repo>`); nothing merges into a main until everything is refactored and tested;
then the person tests it end to end on this Mac. Repos stay where they are; moves and renames
come after.

**Decided:** (the person, 2026-12-23) task 0, the hooks, merges early and alone, so the
coordinator's session is protected before the rest merges.

**Decided:** (the person, 2026-12-23) no release until after the cutover; the tap's held
commit (stm in the formula, anfs-gnla6) goes out with that release.

**Decided:** (the person, 2026-12-23, going AFK for several hours) the work goes on without
asking: the fleet tool is designed and built first (branch k61py-fleet), then the rest; each
question an agent meets is answered with the smallest reversible choice consistent with the
decisions here, and recorded as Claude's choice, not confirmed by the person, for review on
return. Nothing merges into a main except task 0; nothing is pushed.

## Tasks

- [x] 0. The coordinator's hooks (agm's, `chorus`'s, wsm's) pass on any internal error and deny only on a guard's decision.
- [x] 1. Core names nothing above it (the kinds register, stacks.sh); ppm copes with mise absent; anfsd's service PATH is a fixed one plus what packages declare, as a setting.
- [x] 2. Each package's layer marked (core, anfs, common, anfs extensions, fleet extensions); a lint checks a package's layer against what it depends on. Repos do not move.
- [x] 3. iso, cim, pim, pmm-installers, mise to common; git's and ssh's config marked the person's; herdr in the anfs layer.
- [x] 4. The formulas: anfs-core (the libraries, ppm, stm) and anfs (core and the anfs tools; depends on git and herdr), from one release.
- [x] 5. The fleet tool as a package: `fleet join` adopts this machine's machine.yml into a `.fleet` repo.
- [x] 6. The ui (the person, 2026-12-23, widened): a common ui gem beside the bus's SDK; the anfs ui refactored onto it, the fleet's pages (the System page) moved out; the fleet app on the same gem; both show a common tool's pages (pcm, pmm...) only when it is installed (plugins shipped by those packages); both optional packages bringing pcm and podman, telemetry its own package. Branch k61py-ui.
- [ ] 7. Tested from the branch: a temp HOME on the Mac, a fresh Debian VM (pmm) through each rung of the ladder; then merged, and the person's end-to-end test.

## Log

- Task 0 built (claude-code, 2026-12-23) on branch k61py, not merged, not pushed: extensions cd0b7a8
  (claude 0.6.1, `chorus` 0.37.4; its own commit, mergeable ahead alone). Each hook's EXIT trap turns
  any status but its chosen one into 0 (wsm's listen keeps wsm wait's 2); agm's and `chorus`'s
  pre-edit deny only on deny/block with the runner's exit 1 and its whole JSON object. Bats:
  claude/tests/failsafe.bats (9), `chorus/tests/failsafe.bats` (4), hook.bats's listen test; hook.bats's
  four `silent_everywhere` tests fail on main too ("mcp" in the session dir), not this change.
- Task 0 merged into extensions main alone (the person, 2026-12-23): `k61py-hooks` cd0b7a8,
  `git merge --ff-only` (exit 0), main = cd0b7a8, not pushed; `k61py` rebased on it. The live hooks
  (links into the clone) now fail open; checked: `chorus`'s and agm's pre-edit exit 0 here.
- Tasks 1-3 built (claude-code, 2026-12-23) on branch `k61py`, not merged, not pushed, not
  installed: kernel 5c09286, 5b87cbf, ea08222, e9f78ca; extensions 6d07da2, 43abbe9; anfs/anfs
  546af14, 9815352. Task 1: core's kinds file names packages and stacks only; pcm, pmm, psm, wsm
  and iso declare theirs in meta.kinds (order:, stack: for stm's claims, status verbs, supported
  check, have list); stacks.sh and ANFS_TOOLS come from the declarations. anfs_service_path is a
  fixed PATH (setting ANFS_SERVICE_PATH) plus installed packages' meta.service_path (claude, pi,
  opencode, firstmate: mise's shims). mise left core: new common package anfs/mise (extensions,
  replaces anfs/ppm's mise.sh files), `depends: mise` on the 14 packages with a mise toml, ppm
  without mise names what it skipped and how; anfs/node is Homebrew's node, bats moved to
  anfs/anfs's dev (brew bats-core). Tasks 2-3: `meta: {layer: ...}` on every package of the three
  repos; `ppm validate [pkg...]` (lib/ppm/validate.sh) checks the layer against the dependencies.
  Today: 4 fails, all on the person's ssh/git (1password, cim, pikvm depend on ssh; firstmate on
  git), and warns for the harnesses (they depend only on mise, no anfs tool). Not marked: the ui
  and telemetry (containers, no package.yml: their layer needs a key, x-pcm's, or task 6's ui
  gem). Bats: validate.bats 6, service-path.bats 6, stacks.bats 47, rpc.bats 44, config.bats 21,
  socket/registry/settings fail only as on main; the layering ratchet adds nothing (mise ignored:
  ppm's backend). A test of mine once wrote the real ~/.local/state/anfs/kinds/declared (rebuilt
  by `anfs catalog kinds` at once; seed_kinds now refuses outside the test's temp dir).
- Task 5 built (claude-code, 2026-12-23) on kernel branch `k61py-fleet` (from `k61py`, rebased on
  its 5c09286), worktree `~/work/k61py-fleet-kernel`, b42960f; not merged, not pushed, not
  installed. New package `packages/fleet` (fleet 0.1.0-dev.1): `fleet join <owner>[/<node>]
  [--origin] [-n] [--commit]`, `leave [-n]`, `show`, `path`, `node list`, `node show [<node>]`,
  `config`; its design and the twelve choices for the person's review in the
  [fleet design](anfs-k61py-three-formulas-core-libraries-ppm-stm.fleet.md). Differences from the
  design as written: `leave` takes no `--commit` (it changes no source); `node list`'s columns are
  NODE OS ARCH HOST SINCE, this node `this` in `--json` only; core's columns.yml gains the row word
  NODE (its one core change). Tests: `packages/fleet/tests/fleet.bats` 16 of 16 in temp HOMEs with
  a bare repo as the fleet's origin (join into an empty repo, `--commit`, no machine.yml, `anfs
  organization set` through the link, rejoin, a second machine, a rebuilt node, leave, refusals);
  `anfs tool check` all ok (5 skips: no rows in an empty HOME, no claims, no kind).
  registry.bats 41/42 and isolation.bats 9 fail on dsm's, tsm's, psm's and others' files, not
  fleet's (fleet's guard link added).
- The fleet tool folded into `k61py` (claude-code, 2026-12-23): `k61py-fleet` rebased onto kernel
  `k61py` and fast-forwarded (dde1102), its worktree and branch removed. Marked `layer: fleet`
  (a15e897); fleet.bats 16 of 16 against this checkout's library.
- Choices 1–3 built (claude-code, 2026-12-23), not merged, not pushed: extensions 6a44e09: git
  0.5.0 and ssh 0.3.4 `layer: common` (git brews git, gh, git-filter-repo; ssh is the system's
  client); the person's git aliases and helpers and nvim's git plugins moved to a new package
  anfs/rjayroach-git 0.1.0 (`layer: person`, depends on git); claude 0.6.3, pi 0.4.2, opencode
  0.5.2 depend on agm. Kernel a15e897: the anfs layer may depend on common. `ppm validate` over
  the three branch checkouts (validate.bats, ANFS_TEST_EXTENSIONS and ANFS_TEST_ANFS): 80
  packages, no fail, 11 warnings, all "depends on no <layer> package": dev, antigravity, beads,
  herdr-tui, hermes, omlx, orca (anfs extensions) and tsm, ansible, fnox, node-exporter (fleet
  extensions). Bats: validate.bats 6/6, git's and ssh's 68/68.
- Task 4 built (claude-code, 2026-12-23), not merged, not pushed, nothing installed or tapped:
  kernel 5d666c3, b375775; tap `k61py` 6cedd32 (worktree `~/work/k61py-homebrew-tap`, on the
  tap's unpushed 1336444). Formula/anfs-core.rb is the former anfs.rb (distro's bin and lib: anfs,
  ppm, stm, the library), no mise, `link_overwrite` of the old keg's paths; Formula/anfs.rb
  depends on anfs-core and git and installs distro/share/anfs/setup.d/anfs.yml (stacks:
  [anfs/system], packages: [anfs/herdr]), which `anfs setup` now reads from
  `<prefix>/share/anfs/setup.d` (none: the base only). vrm: `formula.file` may be a list, each set
  to the one tag tarball in one commit; releases/anfs names both. ppm's self-upgrade is
  `brew upgrade anfs-io/tap/anfs-core` plus anfs when installed (opt/anfs-core); install.sh records
  both formulas for implode --all. Bats: formula.bats 7/7 (two new: a list, a missing formula),
  vrm.bats 7/7, setup.bats 18/18 (three new), anfs-upgrade.bats 11/11 (one new),
  install-brew.bats 5/5 (one new), the tap's tests/formulas.bats 3/3 (both kegs laid out and
  linked as brew would, from `git archive` of kernel k61py); `brew style` clean on both formulas.
  Not run: `brew audit` and `brew test` (anfs-io/tap is not tapped here; tapping changes this
  Mac's Homebrew): task 7's, with the fresh-machine test, written in the tap's README ("Trying the
  formulas on a fresh machine"). The layering ratchet fails on kernel main and on the branch alike
  (137 hits, the same set); task 4 adds three allow lines (herdr in the anfs layer's setup file,
  anfs-k61py).

- Task 6 built (claude-code, 2026-12-23) on branches k61py-ui, not merged, not pushed: sdk
  93c042a (from sdk main 4ddeab8: sdk has no k61py), kernel 0d663ba (on k61py 8f5ccc3),
  extensions 5e5e3cf (on k61py 6a44e09). The toolkit is the gem anfs-ui-kit in sdk's `ui-kit/`:
  the Roda plugin (guards, CSP, static files, page updates, a plugin's assets, restart,
  Telemetry, error pages, row actions), the plugin host and loader (a plugin may declare kinds),
  the kinds register and core's kinds (sources, stacks, packages), the RPC client on the SDK
  (either server: `anfs rpc` per connection or anfsd's; its README says so and
  rpc_servers_test holds both), the lister (no bus), the list and show parts, the Shell layout and
  the rail, the theme and scripts, telemetry, the tests' support; 70 tests and RuboCop clean, the
  scripts' 58 under node. Each app vendors it (`bin/vendor-ui-kit`, as the SDK). anfs's ui keeps
  spaces, items, agents, the bus, reports, contexts; System left for the fleet's ui
  (`/admin/system` goes to ANFS_UI_FLEET_URL, else Admin; Telemetry is `/admin/telemetry`, the
  old address 301/308); the person's links (`/<org>/items/<id>`, no ?repo=) unchanged. pcm's
  Containers and pmm's Images and Machines are their packages' plugins (`packages/{pcm,pmm}/ui`,
  meta `ui.plugin` and `fleet.plugin`): installed, shown; absent, hidden. The fleet's ui is
  `containers/fleet-ui` (anfs/fleet-ui, port 9393): Home is System's content with the node
  (`fleet show`), then `/nodes` and `/nodes/<node>` (`fleet node list|show`, read by name: the
  SDK does not type them yet), core's kinds and the plugins' over RPC alone. Packages: anfs/ui
  (anfs-extensions; pcm, anfsd), anfs/fleet-ui (fleet-extensions; pcm, fleet), anfs/telemetry
  (extensions, common; pcm); stacks ui 0.2.0, fleet-ui, telemetry; `ppm validate` passes over the
  three worktrees. Tests in the dev image: anfs's ui 379 runs (442 before: 64 moved to the
  toolkit, the System and phone tests to the fleet's), the fleet's ui 24, dsm/ui 128, agm/ui 27,
  `chorus/ui` 11, pcm/ui 4 and pmm/ui 3 against each ui; RuboCop clean everywhere. Headless check
  (Playwright's headless shell, containers k61py-ui-check :29292 and k61py-fleet-ui-check :19393
  from anfs-ui:dev, no tools reachable, stopped after): 14 pages at 1280 and 390 px, no console
  error; it found the fleet's ui needing Puma's threads (config/puma.rb) and no updates on /nodes,
  both fixed. Not checked in a browser: an organisation's pages (`/anfs/items/<id>`), which need
  the tools (dsm/ui's tests hold them). Known: TelemetryRequestLogTest fails now and then with
  another test's log record first, on k61py too; the layering ratchet fails on k61py (141 hits)
  and on k61py-ui (138: the vendored copies skipped, three debts paid, none new).
- Task 7, first part (claude-code, 2026-12-23): the cutover tested from the branches on fresh
  machines, not merged, not pushed. Heads after the fixes: kernel 9971e36, extensions 79ec002,
  anfs/anfs 9815352 (unchanged), homebrew-tap e634e90, sdk k61py 93c042a (made from k61py-ui);
  k61py-ui folded into k61py by fast-forward in kernel (0d663ba) and extensions (5e5e3cf), its
  worktrees and branches removed, sdk's worktree now `~/work/k61py-sdk`. Two pmm VMs from
  anfs/debian-13 (arm64, Debian 13.8, Homebrew 7.0.22; destroyed after), the tap copy's formulas on
  a `git archive` of kernel k61py, the sources clones of the three branches (`--sources`).
  - Rung 1, broke and fixed: (1) `install.sh --tap` stopped at Homebrew 7's "Refusing to load
    formula anfs-io/tap/anfs-core from untrusted tap" (only the formula named is trusted):
    install.sh and ppm's brew upgrade trust the tap first (kernel 8415fd1; install-brew.bats 5/5,
    anfs-upgrade.bats 11/11). (2) `brew audit --strict`: `pkgshare` for anfs's setup file (tap
    7704d6e; formulas.bats 3/3, brew style clean). Then all yes: brew has anfs and anfs-core and no
    mise, `brew test` and `brew audit --strict` pass, `brew doctor` clean, anfs/ppm/stm 0.51.0,
    anfs/system and anfs/herdr (hc 0.1.23) installed by setup; a space (`wsm new`, a docs
    repository), `dsm new item` twice, `dsm lint` clean; `stm install anfs/agents`, `anfs bus status`
    all ok but session watch (the pinned anfsd v0.50.0 predates it: a release's pin, not the
    branch); `ppm install anfs/opencode` brought anfs/mise (brew mise); `agm session new opencode`
    (no key, Big Pickle), `agm send` delivered at idle and it answered "hello world", `agm session
    stop -y` ended its serve; `ppm validate` 69 ok, 11 warnings (the known ones), no fail.
  - Core alone (a fresh VM, `brew install anfs-io/tap/anfs-core`, `anfs setup`): brew has anfs-core,
    jq, yq only; the base packages, no anfs/system, no wsm/dsm/agm/hc; `ppm install anfs/pcm`
    (podman, varlock) and `pcm up valkey` ran healthy, `pcm down` stopped it.
  - Upgrade: the tap's main formula (one `anfs`, 1336444, depends on mise) on a tarball of kernel
    main as 0.50.0, installed by main's install.sh, with a space, an item, anfs/agm and an
    organisation priority; then the tap copy and `brew upgrade anfs-io/tap/anfs`: refused the same
    way (untrusted anfs-core) until `brew trust anfs-io/tap` (the tap's README says so now, e634e90);
    then anfs-core 0.51.0 linked over the old keg's bin/anfs, bin/stm, lib/anfs (link_overwrite), the
    0.50.0 keg cleaned up, `brew doctor` clean. Sources to k61py, `anfs setup` again (added
    anfs/herdr), `ppm upgrade` (node, psm, wsm): every package, stack, space, item, organisation
    setting, source and skill before is there after; mise stays brewed.
  - Fleet (in the VM, a bare repo): `ppm install anfs/fleet`, `fleet join demo --origin ...
    --commit`: machine.yml (none before: anfs setup writes none) written into nodes/deb and linked
    back; `anfs organization set` wrote through the link; `fleet show`, `fleet node list` right.
    Fixed: `join -n` said it would move a machine.yml that was not there (kernel 8f5ccc3, fleet
    0.1.0-dev.2; fleet.bats 16/16).
  - The uis (second VM): `stm install ui` stopped at "unknown key 'containers'": stm learns a kind
    from the packages a stack names, and pcm came only as anfs/ui's dependency; fixed by naming
    anfs/pcm in the ui, fleet-ui and telemetry stacks (kernel 9971e36, extensions 79ec002;
    system.bats 12/12). pcm refused fleet-ui: its container.yml's description had an unquoted ": "
    (no YAML map); quoted (fleet-ui 0.1.1). `stm install telemetry` was refused for its `stacks:
    [anfs/system]` (kernel's, a higher-priority source: stm allows a stack's own source or a lower
    one; `chorus`'s and cim-lab's stacks fail the same way on main and on this Mac): telemetry 0.1.1
    depends on no stack. Then: anfs's ui on :9292, 12 pages 200 (/admin, items, agents, events,
    harnesses, skills, packages, stacks, sources, spaces, containers, /anfs, /help) with the tools'
    data through RPC; Containers shown with pcm, Images and Machines 404 and out of the rail until
    `ppm install anfs/pmm`, then shown after `pcm down ui && pcm up ui` (not before: plugins are
    mounted at the container's start). The fleet's ui on :9393: /, /nodes, /nodes/deb 200, Home the
    fleet and this node, the rail Containers, Images, Machines, Packages, Sources, Telemetry.
    `ANFS_UI_FLEET_URL` in the ui's local.env: /admin/system 302 to the fleet's ui. Telemetry:
    Grafana, the collector, Tempo, VictoriaLogs and VictoriaMetrics, GlitchTip on postgres and
    valkey all up; the ui's OTLP endpoint and `pcm bind glitchtip` DSN set as the README says: its
    request log in VictoriaLogs (`service.name:"anfs-ui"`), GlitchTip 200.
  - Found, not fixed (the ui toolkit's, sdk ui-kit's ReadCache): after `fleet leave` the fleet's ui
    still showed the fleet past 40 s: a revalidation that fails (fleet show's exit 1, "in no
    fleet") is never stored, so the last good read is served up to STALE_TTL (10 minutes). A tool's
    answer that is an error should replace the stale value; only an unreachable API should keep it.
  - This Mac in a temp HOME (env -i; the branch clones as `--sources`; stubs for brew, read-only,
    launchctl, systemctl and sudo, which refuse and log; no mise on PATH): `anfs setup --base`, `stm
    install anfs/system` (no brew change needed), a space and its docs repository, `dsm new item`,
    `dsm lint` clean, `ppm validate` 69 ok/11 warn, `ppm install anfs/fleet` and `fleet join` with
    `anfs organization set` through the link, `fleet leave -n`. With mise absent `ppm install
    anfs/python` installed the package and said which tools it did not install and how. The stub
    caught `launchctl bootstrap gui/501 .../io.anfs.rpc.plist`: a temp HOME on a Mac shares the
    person's launchd domain, so an unstubbed test install would have replaced the live io.anfs.rpc
    label. herdr, the bus, agm and the uis not run on the Mac (they would start services there).
  - Not run: the ui rungs on the Mac (they share its podman and the live containers' names), the
    Sentry DSN's errors reaching GlitchTip (no error raised), `brew test`/`audit` on macOS (needs a
    tap on this Mac's Homebrew).

- Task 7, two fixes before the merge (claude-code, 2026-12-23), on k61py, not merged, not pushed.
  Heads: kernel 1d69952, extensions 95836ad, sdk 80ddc66, homebrew-tap e634e90 and anfs/anfs
  9815352 unchanged.
  - The fleet's ui's stale fleet after `fleet leave` (sdk 80ddc66, kernel cb0ed2c): a read again
    whose answer is the tool's error forgets the value it would replace, so the next ask reads
    afresh; only an unreachable API (`Result#unreachable?`: no code, no exit) keeps the old value
    served. A write from a terminal cannot tell the container (no bus, no mount of
    ~/.config/anfs), so the read again is the signal: `fleet leave` shows within READ_TTL (15 s)
    and a request, not STALE_TTL. A first read's error is still not kept. Both apps vendor the
    toolkit at 80ddc66. Tests: the toolkit 72 runs (two new: the tool's error forgets, the
    unreachable API keeps; the first fails without the fix), anfs's ui 379, the fleet's ui 24,
    dsm/ui, agm/ui, `chorus/ui`, pcm/ui, pmm/ui against each; RuboCop clean.
  - Units from a HOME other than the user's own (kernel 1d69952, extensions 95836ad): paths.sh's
    `anfs_unit_home_ok` refuses the system's launchctl or systemctl when HOME is not the password
    database's home of the user (a stub on PATH passes, as every suite's does). service.sh (anfsd,
    nats, node-exporter, bitwarden) asks it before load (exit 1), stop, remove (the file still
    deleted) and kill; rpc.sh before the socket's install (exit 1, the files written; anfs/anfs's
    post_install fails), unload and daemon-reload; `chorus`'s old timer cleanup too. Not a
    label-path check: this Mac's io.anfs.rpc is not loaded (anfsd is resident), so the temp HOME's
    bootstrap would have loaded a new one on 47100, which no check of a loaded label's plist
    catches. Left as they are: podman's `systemctl --user enable podman.socket` (Linux, the
    vendor's unit, idempotent) and herdr's vendor installer (not run on the Mac). Bats in temp
    HOMEs: unit-home.bats 9/9 (seven fail without the fix), service 10, socket 15/17, rpc 44,
    anfsd 10, bus 27, nats 19, setup 18, service-path 6, node-exporter 3, bitwarden 19, `chorus`
    hooks 11/12. Failing before the change too: socket.bats's two implode tests (ppm implode finds
    no machine.yml), system.bats 7, upgrade-leftovers 3, setup-repo-layer 3, isolation 9-10,
    `chorus` hooks' `chorus-notify` test.
- Runbook steps 0-9 run on this Mac (claude-code, 2026-12-23, the person's go). Mains
  fast-forwarded: kernel 1d69952, extensions 95836ad, anfs/anfs 9815352, sdk 80ddc66, tap e634e90
  (none pushed). Found: `ppm validate` failed 16 packages of rjayroach, lgat, cnfs and rws (no layer
  mark); kernel f-merged a fix, another organisation's unmarked package warns "no layer: unchecked"
  (validate.bats 7, 1 skip): 72 ok, 27 warnings, exit 0. Step 9's local.env folder did not exist
  (now in the runbook). The pre-anfs ~/.local/share/ppm sources and the old anfs-*-manager names
  leave 30 dangling links, from before the cutover, left alone. Checks passed: bus all ok with the
  session watch, anfsd alone on 47100 (io.anfs.rpc not loaded), the plist's fixed PATH, the anfs
  ui's rail (Containers, Images, Machines, Toolkit), /admin/system 302 to :9393, the fleet ui 200
  with the tailnet host. Steps 10 (the person's serve) and 11 (fleet join) not run.
- The fleet door built (claude-code, 2026-12-23), on branch `fleet-door` (worktrees
  ~/work/fleet-door-kernel, ~/work/fleet-door-homebrew-tap), rebased on kernel main a55e23c0; not
  merged, not pushed. Heads: kernel 9d3e32c1, homebrew-tap 2e608d4; extensions not needed.
  - Setup file and formula: core's distro/share/anfs/setup.d/fleet.yml (packages: [anfs/fleet]);
    the tap's Formula/fleet.rb (depends on anfs-core and git, installs only that file into
    share/anfs/setup.d, same tag tarball, caveats and test as anfs.rb); vrm's formula.file for
    anfs lists it third. `brew style` clean on the three formulas.
  - install.sh `--fleet` (or ANFS_INSTALL_FLEET=1): the fleet formula instead of anfs's, then `anfs
    setup`; records `formulas=fleet anfs-core` for implode --all. The default is unchanged. A new
    `--help` names both doors and the other door's package; still bash 3.2.
  - The fleet door from anfs: anfs/fleet's package.yml has `brew: [anfs-io/tap/fleet]`. ppm treats
    anfs's own formulas (anfs-core, anfs, fleet) in a package's brew: as brewable only where this
    anfs is Homebrew's (lib/ppm/anfs.sh, ppm_anfs_brew_own); from a checkout, as on this Mac, it
    leaves them out with a note and the install goes on. `ppm software list` shows no missing row
    for them. The anfs upgrade upgrades the fleet formula too, when it is installed.
  - The anfs door from fleet: anfs/anfs-temp (kernel packages/anfs-temp, layer anfs): `brew:
    [anfs-io/tap/anfs]`, and its post_install runs the stacks and packages the anfs layer's setup
    file names (stm install anfs/system, ppm install anfs/herdr), as `anfs setup` does. It installs
    only what is missing and records it in ~/.local/state/anfs/anfs-temp. pre_remove removes
    exactly that, last first. A reinstall and ppm's implode leave it alone. For the rule that every
    change is shown and reversible (kernel main a55e23c0), ppm gained `install_check`, an optional
    read-only hook like upgrade_check: `ppm install -n` shows each line it prints as a `hook` line.
    anfs-temp's lists the stack and herdr; checked in a temp HOME with the worktree as the source.
    `ppm validate` (temp HOME, the worktree and extensions): 73 ok, 10 warnings, exit 0.
  - Tests, every one in a temp dir under the scratchpad, with the PCM_ variables unset and
    ANFS_TEST_UNSET=CLAUDE, brew, launchctl and systemctl stubbed: setup.bats 21 (four new: fleet
    alone, anfs alone, both in either order, through _setup_layers and _setup_toolkit),
    install-brew.bats 8 (three new: install_anfs with the fleet formula, main's door choice,
    --help under /bin/bash 3.2), anfs-temp.bats 10 (new), ppm door-formulas.bats 6 (new: the
    filter, a checkout leaves the formula out, a Homebrew keg brews it, software list, the plan's
    hook lines), the tap's formulas.bats 5 (two new: fleet alone, both doors in either order). Also
    run, all passing: ppm's other suites (anfs-upgrade 11, root 8, software 13, upgrade 23, plan 4,
    layered-deps 21, records 29, validate 7 with 1 skip, and the rest), fleet 16, vrm formula 7,
    stm stacks 47. These fail on main too: move.bats 3, 4 and 7; isolation.bats 9 and 10 (resolve,
    scope and tsm suites; cxm and tsm with no guard); layering.bats 8, whose hits are the same as
    main's.
  - Not run: a real `install.sh --fleet` and `ppm install anfs/anfs-temp` (task 7's fresh-machine
    rung, README step 4 in the tap); `brew audit`/`brew test` of fleet (the tap is not tapped on this
    Mac); anfs-temp's nested stm and ppm runs against the real tools (the stubs stand in for them).

## The uis and the bus (2026-12-23)

The person asked how the fleet ui talks to the tools without the bus. Proposal (Claude, not
decided): through the RPC, not the bus: `anfs rpc` (core; launchd's io.anfs.rpc, a process per
connection) serves the method table with no anfsd or NATS; anfsd's resident RPC is a faster server
of the same protocol. The bus and NATS stay anfs's; pages fed by events appear only when it is
installed. Events are written to the local spool by core's library either way; anfsd ships them.

## Choices after tasks 1–3 (Claude's choices, not confirmed by the person, 2026-12-23)

The agent's questions, answered with the smallest reversible choice consistent with the decisions:
1. git and ssh: a generic package each in common (installs the tool, plain defaults), the
   person's config layered over them from his own repo; 1password, cim, pikvm and firstmate depend
   on the common ones. (The person decided git's and ssh's config is his; anfs needs the tools.)
2. The anfs layer may depend on common (anfs's ui needs pcm; herdr's install needs nothing above
   core): allowed directions are common → core; anfs → core, common; anfs extensions → anfs,
   common, core; fleet and fleet extensions likewise; core → nothing.
3. A package in an extensions repo that depends on no tool of its layer stays a warning; the
   harnesses declare agm (their adapters are agm's), which clears theirs.
4. mise stays ignored by the check as ppm's own backend.
5. The ui and telemetry containers are marked by task 6 (the ui work, branch k61py-ui), as
   packages that bring them.
Known after the merge: this Mac loses mise's shell activation until `ppm install anfs/mise`; the
cutover's merge runs it.

## Choices in folding the fleet tool, choices 1–3 and task 4 (Claude's choices, not confirmed by the person, 2026-12-23)

1. The fleet tool's branch was rebased onto `k61py` and fast-forwarded (linear history), not merged.
2. ssh in extensions held nothing of the person's (his keys and hosts are rjayroach/ssh already):
   the whole package is common. Its tool is the system's ssh client, no Homebrew openssh, so this
   Mac's ssh and the 1Password agent stay as they are.
3. git in extensions is common and brews git too; what was the person's in it (gacp, gmv, gpl,
   git-status, git-reorg, gh-create-repos; nvim's gitsigns and fugitive with their keys) moved to
   a new package, anfs/rjayroach-git (layer person), kept in extensions until the person's own
   extensions repo exists. Its name is a placeholder. After the merge this Mac loses those
   aliases until `ppm install anfs/rjayroach-git`.
4. The harnesses that declare agm are the three with an agm adapter: claude, pi, opencode.
   Antigravity, hermes, omlx, orca, beads and herdr-tui stay warnings, as do the fleet
   extensions with no fleet tool to depend on yet (tsm, ansible, fnox, node-exporter).
5. anfs-core is the former anfs formula renamed, the `anfs` command included: setup and the
   sources are the master command's, which core ships (the person's decision on the wrappers).
   The anfs formula installs no tool: only the anfs layer's setup file; the layer's tools stay
   packages, installed by `anfs setup` from the sources.
6. The anfs layer's setup installs anfs/system (as `anfs setup` did) and anfs/herdr; the agents
   stack (nats, anfsd, agm) stays opt-in as today. herdr-core has no Homebrew formula, so "the
   anfs formula depends on herdr" is the setup file naming its package (the vendor's installer).
7. The setup file lives in core's distro/share/anfs/setup.d, so both formulas come from the one
   tag tarball and a checkout sets up as anfs (every layer's file); a fleet formula adds its own
   file there later.
8. One release, two formulas: vrm's `formula.file` takes a list (same tap, same tarball, one
   commit), not a list of formula maps.
9. ppm's upgrade of a Homebrew anfs upgrades anfs-core and, when installed, anfs in one `brew
   upgrade`; anfs-core's `link_overwrite` takes over the old anfs keg's bin and lib on the first
   upgrade after the split (to be checked by task 7's upgrade step).

## Choices in task 6, the uis (Claude's choices, not confirmed by the person, 2026-12-23)

1. The toolkit's name is anfs-ui-kit, in sdk's `ui-kit/` beside `ruby/`; sdk's branch k61py-ui
   starts at sdk main (sdk has no k61py).
2. The apps vendor it (`bin/vendor-ui-kit <sdk> <ref>`, `vendor/anfs-ui-kit/VENDORED`) as they
   vendor the SDK: no gem install, no image rebuild. Its gemspec is there for later.
3. The constants stay `Anfs::` and `Views::`, so dsm's, agm's and `chorus`'s plugins change nothing;
   each app says what it is through `Anfs::UIKit.configure` (name, brand, service, top, plugins
   variable). Inside a container both apps read the `ANFS_UI_*` names (the toolkit's contract);
   outside, the fleet's ui's settings are `ANFS_FLEET_UI_*`.
4. A plugin may declare kinds (`kind key: ...`), its own in the register; pcm's and pmm's kinds
   moved to their plugins. Core's kinds (sources, stacks, packages) are the toolkit's, and each
   app registers the ones it shows. A plugin of kinds alone has no rail entry of its own.
5. anfs's ui's top place System is Toolkit (its menu: anfs's kinds, Telemetry, Help); Telemetry
   moved to `/admin/telemetry`; `/admin/system` goes to ANFS_UI_FLEET_URL when set, else Admin, and
   Home shows "Fleet ›" then. Packages stay in anfs's ui too (core's kind); the fleet's ui shows
   them as well.
6. Open on your phone (tsm serve list, the QR code) moved with System to the fleet's Home; anfs's
   Home has no phone line now.
7. The fleet's ui: pages at the top (no /admin, no organisations), port 9393, `toolkit: write`
   (rows' Install, Remove, Up, Down, local only), plugins through `fleet.plugin`
   (ANFS_FLEET_PLUGINS), the same Containerfile and Gemfile as anfs's ui (one set of gems, trimmed
   later), the whole toolkit vendored (mermaid included; `--without public/vendor/mermaid` is
   there to drop it). It reads fleet's methods by name until the SDK is generated with them.
   No secrets backends page yet: the fleet's design puts `secrets:` in a node's entry later.
8. The layering ratchet skips `containers/*/vendor/**` (the vendored SDK and toolkit, checked in
   sdk's own repo), as it skipped the ui's vendored SDK.

## Trying the uis from the branch (for task 7)

The branches are local (k61py-ui in sdk, kernel, extensions; not pushed): a fresh machine needs
them pushed or copied first. On a machine with core and pcm (podman, varlock) from k61py:

- anfs's ui: `ppm install anfs/ui` (brings pcm and anfsd, which brings nats), or `stm install ui`;
  then `pcm up ui` (builds localhost/anfs-ui:dev the first time) and open http://localhost:9292.
  Items, Documents and the Register come with anfs/dsm installed, Agents with anfs/agm,
  Containers with anfs/pcm, Images and Machines with anfs/pmm.
- The fleet's ui: `ppm install anfs/fleet-ui` (brings pcm and fleet), or `stm install fleet-ui`;
  `fleet join <owner>` for its Home's fleet (without, Home says how); then `pcm up fleet-ui` and
  open http://localhost:9393. It needs no anfsd and no NATS: `anfs rpc` (io.anfs.rpc) is enough.
- The link between them: `ANFS_UI_FLEET_URL=http://localhost:9393` in
  `~/.config/pcm/containers/ui/local.env`, then `pcm down ui && pcm up ui`.
- Telemetry (extensions): `stm install telemetry` (anfs/telemetry, GlitchTip), then the uis'
  `*_OTLP_ENDPOINT` and `*_SENTRY_DSN` settings (README: Telemetry).
- Their tests, in anfs's ui's dev image: in kernel `containers/ui`,
  `podman run --rm -v "$PWD":/app:ro -v "$PWD/../..":/core:ro -e ANFS_UI_DOCS_DIR=/core/docs
  localhost/anfs-ui:dev bundle exec rake`; in `containers/fleet-ui` the same without the docs;
  a plugin's: `bin/plugin-test <plugin dir>` from either; the toolkit's: sdk `ui-kit/bin/test`.

## Choices in task 7's first part (Claude's choices, not confirmed by the person, 2026-12-23)

1. "The old released formula": none was ever released (the tap's v0.51.0 has a zero sha256), so the
   upgrade started from the tap's main (1336444, the pre-split formula with the held stm commit) on
   a tarball of kernel main as 0.50.0, installed by main's install.sh.
2. install.sh and ppm's upgrade trust the whole tap (`brew trust anfs-io/tap`), as ppm already does
   for a package's tap-qualified formula; the pre-split upgrade is documented, not automated (the
   old ppm cannot be changed).
3. The container stacks name anfs/pcm rather than stm learning kinds through dependencies; the
   telemetry stack drops its anfs/system dependency rather than stm's source-priority rule
   changing. `chorus`'s and cim-lab's stacks (the same failure, on main) left as they are.
4. fleet-ui's container.yml and the stacks bumped (fleet-ui 0.1.1, ui 0.2.1, fleet-ui stack 0.1.1,
   telemetry 0.1.1); fleet 0.1.0-dev.2.
5. On the Mac, setup ran `--base` then `stm install anfs/system` (no herdr: its vendor installer and
   hc may start launchd jobs in the person's domain).
6. The ReadCache's stale read after a failed revalidation is recorded, not fixed: it is the ui
   toolkit's design (sdk), and the fix's line (a tool's error against an unreachable API) is the
   ui's owner's to draw.

## The fleet door (the person, 2026-12-23)

**Decided:** (the person, 2026-12-23) two front doors, anfs and fleet, over core. Each has a
formula (anfs-io/tap/anfs, anfs-io/tap/fleet) and an install script path that installs Homebrew
and that door (`install.sh`, `install.sh --fleet`). The other door is then a package (`ppm install
anfs/fleet` from anfs, `ppm install anfs/anfs-temp` from fleet), so either order ends with the same
machine. anfs-temp is the person's name, temporary until the rename after the cutover.

Sapphire's path (macOS, a leaf): `install.sh --fleet`, then `ppm install anfs/anfs-temp`. The
first installs Homebrew, the fleet formula (with anfs-core) and runs `anfs setup`: the base
packages and anfs/fleet. The second brews the anfs formula and installs the anfs layer (the
anfs/system stack and anfs/herdr), which is what `install.sh` alone leaves. `ppm install -n
anfs/anfs-temp` shows both first.

## Choices in the fleet door (Claude's choices, not confirmed by the person, 2026-12-23)

1. fleet.rb installs its file into share/anfs/setup.d, not its pkgshare (share/fleet): the
   directory is every layer's, and `anfs setup` reads only that one.
2. A checkout's setup now installs anfs/fleet too. This follows task 4's choice 7: a checkout has
   every layer's file, so `anfs setup` from a checkout (`--dev`) sets up both doors. On this Mac
   anfs/fleet is installed already (runbook step 6).
3. The skip rule is "brewed only where this anfs is Homebrew's" (ppm_anfs_how: brew), not "the tap
   is tapped". A tapped tap on a checkout machine would still put a second anfs on PATH, and the
   checkout already has the setup files. It covers all three of anfs's formulas.
4. PPM_ANFS_ABOVE lists the fleet formula, so the anfs upgrade (`meta.anfs.min`) upgrades anfs-core,
   anfs and fleet together, whichever of them are installed.
5. anfs-temp's mechanism is its install hook reading the anfs layer's setup file, not `depends:`.
   That keeps one list (setup.d/anfs.yml, the list `anfs setup` reads), and it gives what depends
   cannot: stm's record of anfs/system and the stack's skills. It is reversible through its own
   record and never removes what was there before.
6. `install_check`, a new optional read-only ppm hook (AGENTS.md, "install.sh Hooks"), is how
   `ppm install -n` shows what a hook will change. Before the anfs formula is brewed, anfs-temp's
   reads core's source's copy of the setup file.
7. anfs-temp lives in kernel's packages/ beside anfs/fleet (its layer is anfs) and starts at
   0.1.0-dev.1. Its post_install says what it did with user_notice, which shows under -q too.
8. install.sh takes ANFS_INSTALL_FLEET=1 as well as `--fleet`, as every other option has a
   variable; `--help` is new.

## The Mac's cutover runbook

What the merge changes on this Mac, in order, each step with its check and the way back. The
person runs it; nothing of it has been run. This Mac runs anfs from the kernel source
(`~/.local/bin/{anfs,ppm,stm}` link to `~/.local/share/anfs/sources/anfs/kernel/distro/bin`,
ANFS_LIB its distro/lib/anfs): it has no anfs formula, so there is no formula swap here, and
anfs-io/tap is not tapped. anfsd is a source build (ANFSD_BIN in anfsd.local.env), which a
reinstall keeps. The coordinator's hooks do not change on the branch (claude 0.6.3 changes
package.yml only, `chorus` 0.37.4 that and its old timer's cleanup), and fail open since task 0.
Every install below runs in the person's own shell: from a HOME other than theirs a service's
install is refused ("left alone: HOME is ...", core's anfs_unit_home_ok). Mains before (the way back): kernel
0788baa, extensions cd0b7a8, anfs/anfs 34df1c6, sdk 4ddeab8, homebrew-tap 1336444; every k61py
fast-forwards its main.

0. Record what is there, in XDG state (anfs-46eb9: nothing in home outside XDG): `b=~/.local/state/anfs/k61py-before;
   mkdir -p $b; ppm list > $b/ppm; stm list > $b/stm; pcm ps > $b/pcm; plutil -extract
   EnvironmentVariables.PATH raw ~/Library/LaunchAgents/io.anfs.anfsd.plist > $b/path; tailscale
   serve status > $b/serve`. Check: the five files are there; `anfs bus status` all ok. Back:
   nothing.
1. Merge: `git -C <repo> merge --ff-only k61py` in `~/.local/share/anfs/sources/anfs/{kernel,
   extensions,anfs}`, `~/spaces/anfs/sdk` and `~/spaces/anfs/homebrew-tap` (the guard: a skip, or
   the person's own shell). At once: anfs, ppm and stm are the branch's (their links point into
   kernel); the ui container's /app changes on disk (the running Puma keeps the old code until step
   8); four links dangle: `~/.config/sh/00-env/mise.sh` and `20-tools/mise.sh` (ppm's, now
   anfs/mise's), `~/.config/mise/conf.d/node.toml` and `~/.config/sh/20-tools/node.sh` (anfs/node is
   Homebrew's node now); `~/.config/sh/20-tools/git.sh` loses the person's aliases (now
   anfs/rjayroach-git's). A new shell has no mise activation until step 3; the coordinator's running
   session is not affected. Check: `git -C <repo> log -1 --oneline` is each k61py head; `anfs
   --version` 0.51.0-dev.7; `find -L ~/.config -maxdepth 4 -type l` lists those four. Back: `git -C
   <repo> reset --keep <main before>` in each, then `ppm upgrade`.
2. The kinds: `anfs catalog kinds` (core's kinds file names packages and stacks only; pcm, pmm, psm,
   wsm and iso declare theirs). Check: `stm show ui` reads (no "unknown key"); `anfs -h` lists the
   tools as before. Back: the same command after step 1's way back.
3. mise: `ppm install anfs/mise` (Homebrew's mise is installed: no brew change). Check: in a new
   zsh, `mise --version`, `command -v claude pi opencode` resolve; no mise link dangles. Back: `ppm
   remove anfs/mise`.
4. The changed packages: `ppm upgrade -y`. Re-stows the installed ones whose version moved: ppm,
   psm, wsm, iso, node (Homebrew's node, mise's node.toml gone), pcm and pmm (their ui plugins),
   1password, claude 0.6.3, `chorus`, fnox, git 0.5.0, go, opencode, pi, ruby, rust, ssh 0.3.4, herdr
   0.7.0 and dev 0.7.0, whose bats is Homebrew's: `brew install bats-core`, the one Homebrew
   change (mise's npm:bats goes with node.toml). Check: `ppm list` against ~/.local/state/anfs/k61py-before/ppm, each
   at its k61py version; `ppm validate`: no fail (11 warnings); `command -v bats` is
   /opt/homebrew/bin/bats; `find -L ~/.config ~/.local/bin -maxdepth 4 -type l` lists nothing. Back:
   step 1's way back, `ppm upgrade`, `brew uninstall bats-core`.
5. The person's git: `ppm install anfs/rjayroach-git` (gacp, gmv, gpl, git-status, git-reorg,
   gh-create-repos; nvim's gitsigns and fugitive). Check: a new shell's `type gacp`; nvim's
   :Gitsigns. Back: `ppm remove anfs/rjayroach-git`.
6. The new packages: `ppm install anfs/fleet anfs/ui anfs/telemetry` (the fleet tool, joined to
   nothing; the two others claim what runs: pcm, anfsd, the containers unchanged). `stm install
   telemetry` would record the stack over the running telemetry and glitchtip, but what pcm does to
   a running container there was not tested: leave it, or run it and check `pcm ps`. Check: `fleet
   show` says no fleet; `pcm ps` against ~/.local/state/anfs/k61py-before/pcm unchanged. Back: `ppm
   remove anfs/fleet anfs/ui anfs/telemetry`; `stm remove telemetry` would stop the containers:
   use `ppm remove` only.
7. anfsd's PATH (restarts anfsd: the bus's shipper and session watch pause; the coordinator's
   session runs on). `anfs config list` now has ANFS_SERVICE_PATH (empty: the fixed PATH, the
   package bin, ~/.local/bin, core's distro/bin, /opt/homebrew/bin and sbin, /usr/local/bin,
   /usr/bin, /bin, /usr/sbin, /sbin, plus what packages declare: ~/.local/share/mise/shims for
   claude, pi and opencode). Today's captured PATH has more, which anfsd's runs lose: ~/.avm/bin,
   solana's, ~/.cargo/bin, ~/.local/share/gems/bin, ~/.local/share/go/bin, Ghostty's, mise's install
   dirs (the shims cover them) and a Claude rm-guard dir. If a dispatch rule needs one: `anfs config
   set ANFS_SERVICE_PATH=<the list>`. Then `ppm install -r anfs/anfsd` (rewrites and reloads
   io.anfs.anfsd; anfsd keeps serving the RPC on 127.0.0.1:47100, so io.anfs.rpc stays out: never
   `ppm install -r anfs/anfs` alone while anfsd runs, which would load io.anfs.rpc on the same
   port). Check: the plist's PATH is the new one; `anfs bus status` all ok, session watch ok; an
   `agm send` to the coordinator arrives. Back: `anfs config set ANFS_SERVICE_PATH="$(cat
   ~/.local/state/anfs/k61py-before/path)"`, `ppm install -r anfs/anfsd`.
8. The anfs ui, replaced (its code is the branch's since step 1; pcm's and pmm's pages are their
   packages' plugins since step 4): add `ANFS_UI_FLEET_URL=https://roberts-macbook-pro.beardie-kardashev.ts.net:9393`
   to `~/.config/pcm/containers/ui/local.env` (after step 10, or /admin/system leads nowhere), then
   `pcm down ui && pcm up ui`. Check: http://127.0.0.1:9292/admin 200; the rail has Containers,
   Images, Machines and Toolkit (System gone: /admin/system 302 to the fleet's ui, Telemetry at
   /admin/telemetry, the old address redirected); a `/<org>/items/<id>` link opens; `pcm logs ui`
   clean; Grafana's Explore shows `service.name:"anfs-ui"` again. Back: step 1's way back, then
   `pcm down ui && pcm up ui`.
9. The fleet's ui, new: `stm install fleet-ui` (anfs/pcm, anfs/fleet-ui, the container on
   127.0.0.1:9393; builds localhost/anfs-fleet-ui:dev the first time), then
   `ANFS_FLEET_UI_HOSTS=roberts-macbook-pro.beardie-kardashev.ts.net` in
   `~/.config/pcm/containers/fleet-ui/local.env` (its folder made first: nothing makes it) and `pcm down fleet-ui && pcm up fleet-ui`. Check:
   http://127.0.0.1:9393/ 200 (Home says how to join), /nodes 200, Open on your phone there. Back:
   `stm remove fleet-ui`.
10. The tailnet (the person's lines): `tailscale serve --bg --https=9393 http://127.0.0.1:9393` for
    the fleet's ui; `/` (9292), `/grafana` (8080) and :8443 (19292) stay as they are. Check:
    `tailscale serve status` against ~/.local/state/anfs/k61py-before/serve has :9393 more; the phone opens both.
    Back: `tailscale serve --https=9393 off`.
11. The fleet, when rjayroach/.fleet exists (a repo the person makes; not part of the merge):
    `fleet join rjayroach` (or `--origin <url>`), `--commit`. Check: `ls -l
    ~/.config/anfs/machine.yml` a link into `~/.local/share/fleet/rjayroach/nodes/<node>`; `anfs
    organization list` as before; `fleet show`, `fleet node list`; the fleet's ui's Home shows it
    (at its next read: a first read's error is never kept). Back: `fleet leave`; the fleet's ui
    says "in no fleet" within 15 s (a read again that the tool answers with its error replaces
    what it showed).
12. Last checks: `anfs bus status`; `agm session ls`; `wsm list`; `dsm lint` in ~/spaces/anfs/docs;
    a new terminal has mise, claude and the git aliases; agm's pre-edit hook exits 0.

**Decided:** (the person, 2026-12-24) no hurry for the next release: it is cut only when every
change in flight has landed (the XDG move, `chorus`'s removal, the one ui, the anfsd refactor
anfs-3x19l's items, the framework and content split, and the rest), then Sapphire is installed
from it in one go. Sapphire stays out while the large changes continue.
