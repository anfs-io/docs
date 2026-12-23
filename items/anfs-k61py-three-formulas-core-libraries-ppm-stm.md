---
type: item
id: anfs-k61py
title: "Three formulas: core (libraries, ppm, stm), anfs and fleet, each with an extensions repo"
kind: plan
state: draft
unit: platform
created: 2026-12-23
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
chorus, the anfs ui's plugins), fleet extensions (the fleet tool: cim, ctm, the fleet ui's
plugins, a node's setup: tsm, fnox, 1Password, Ansible). A lint checks the placement. Generic
packages (nvim, tmux with tpm, mise) are common with reasonable defaults.

**Decided:** the person's own config (his nvim, tmux's C-a and theme, shell) goes in his own
extensions repo under his GitHub user, public in case anyone wants it; not in his `.fleet`, which
holds his fleet. rjayroach has no `.anfs`: he is not an organisation using anfs (not yet).

## The research's questions answered (the person, 2026-12-23)

1–4: answered above (the order; formulas as entry points; the wrappers; rjayroach has no `.anfs`).

**Decided:** 5. dvm and a device's identity: a fleet thing (the details later).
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

- [x] 0. The coordinator's hooks (agm's, chorus's, wsm's) pass on any internal error and deny only on a guard's decision.
- [x] 1. Core names nothing above it (the kinds register, stacks.sh); ppm copes with mise absent; anfsd's service PATH is a fixed one plus what packages declare, as a setting.
- [x] 2. Each package's layer marked (core, anfs, common, anfs extensions, fleet extensions); a lint checks a package's layer against what it depends on. Repos do not move.
- [x] 3. iso, cim, pim, pmm-installers, mise to common; git's and ssh's config marked the person's; herdr in the anfs layer.
- [x] 4. The formulas: anfs-core (the libraries, ppm, stm) and anfs (core and the anfs tools; depends on git and herdr), from one release.
- [x] 5. The fleet tool as a package: `fleet join` adopts this machine's machine.yml into a `.fleet` repo.
- [x] 6. The ui (the person, 2026-12-23, widened): a common ui gem beside the bus's SDK; the anfs ui refactored onto it, the fleet's pages (the System page) moved out; the fleet app on the same gem; both show a common tool's pages (pcm, pmm...) only when it is installed (plugins shipped by those packages); both optional packages bringing pcm and podman, telemetry its own package. Branch k61py-ui.
- [ ] 7. Tested from the branch: a temp HOME on the Mac, a fresh Debian VM (pmm) through each rung of the ladder; then merged, and the person's end-to-end test.

## Log

- Task 0 built (claude-code, 2026-12-23) on branch k61py, not merged, not pushed: extensions cd0b7a8
  (claude 0.6.1, chorus 0.37.4; its own commit, mergeable ahead alone). Each hook's EXIT trap turns
  any status but its chosen one into 0 (wsm's listen keeps wsm wait's 2); agm's and chorus's
  pre-edit deny only on deny/block with the runner's exit 1 and its whole JSON object. Bats:
  claude/tests/failsafe.bats (9), chorus/tests/failsafe.bats (4), hook.bats's listen test; hook.bats's
  four `silent_everywhere` tests fail on main too ("mcp" in the session dir), not this change.
- Task 0 merged into extensions main alone (the person, 2026-12-23): `k61py-hooks` cd0b7a8,
  `git merge --ff-only` (exit 0), main = cd0b7a8, not pushed; `k61py` rebased on it. The live hooks
  (links into the clone) now fail open; checked: chorus's and agm's pre-edit exit 0 here.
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
  chorus/ui 11, pcm/ui 4 and pmm/ui 3 against each ui; RuboCop clean everywhere. Headless check
  (Playwright's headless shell, containers k61py-ui-check :29292 and k61py-fleet-ui-check :19393
  from anfs-ui:dev, no tools reachable, stopped after): 14 pages at 1280 and 390 px, no console
  error; it found the fleet's ui needing Puma's threads (config/puma.rb) and no updates on /nodes,
  both fixed. Not checked in a browser: an organisation's pages (`/anfs/items/<id>`), which need
  the tools (dsm/ui's tests hold them). Known: TelemetryRequestLogTest fails now and then with
  another test's log record first, on k61py too; the layering ratchet fails on k61py (141 hits)
  and on k61py-ui (138: the vendored copies skipped, three debts paid, none new).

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
3. The constants stay `Anfs::` and `Views::`, so dsm's, agm's and chorus's plugins change nothing;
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
  Items, Documents and the Register come with anfs/dsm installed, Agents with anfs/agm, the
  chorus pages with chorus; Containers with anfs/pcm, Images and Machines with anfs/pmm.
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
