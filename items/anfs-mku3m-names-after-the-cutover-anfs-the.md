---
type: item
id: anfs-mku3m
title: "Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door"
kind: plan
state: ready
unit: setup
after: [anfs-k61py]
needs: person
created: 2026-12-23
generated: {by: claude-code, at: "2026-12-23T21:43:40+08:00"}
---

# Names after the cutover: anfs the umbrella, the agent layer its own name, core alone a door

After the 0.51.0 release (the person, 2026-12-23: "file it as an item for after the release"). It
is the rename anfs-k61py left for later ("will do a rename after the cutover as structure and
names become clearer", the person's answer 17).

## The problem

The functions are in the right places after anfs-k61py; the names are not. "anfs" names five
things at once:

1. the organisation and brand (anfs.io, anfs-io on GitHub);
2. the agent layer (dsm, wsm, agm, anfsd, herdr): the formula `anfs`;
3. core's command `anfs` (setup, source, implode), which ships in `anfs-core`, not in `anfs`;
4. core's package `anfs/anfs`, which every package depends on: the reason the agent door's
   package had to be called `anfs/anfs-temp`;
5. the organisation id in every package name (`anfs/ppm`, `anfs/fleet`).

A person who uses ppm alone for their own packages (the person will: their own repo, like nvim
and tmux) runs `anfs`, from `anfs-core`, with packages named `anfs/...`, and never an agent.

## The framing proposed

"Agent-native" is not "for agents only": a stack a person and an agent can both operate, every
part (CLI first, typed lists, `--json`, the RPC with grants, a plan before a change, every change
reversible). By that reading ppm and fleet are agent-native without an agent near them, and the
full stack is core (one machine's software) plus agents plus fleet (many machines).

## The proposal

- anfs stays the umbrella: the brand, the organisation, and the `anfs` command that spans the
  layers.
- The layers carry layer names under it: `anfs-core` (as now), the agent layer's own name (for
  example `anfs-agents`), and fleet's (for example `anfs-fleet`). The agent door's package becomes
  `anfs/agents` (today `anfs/anfs-temp`); fleet's stays `anfs/fleet`.
- Core alone is a third door, made official: `install.sh --core` and a page in the docs ("just the
  package manager, for your own machines"). `brew install anfs-io/tap/anfs-core` already works
  (anfs-k61py task 7).
- ppm keeps its name: "portable" (the person's answer 13) fits a person's packages on any of
  their machines and an organisation's (RWS) alike.

The cost: renaming the agent layer's formula and core's `anfs/anfs` touches every `depends:
[anfs]`, the tap, install.sh and the docs: a release of its own. Each settled name goes into its
glossary through the domain-modeling skill.

**Decided:** (the person, 2026-12-23: "I agree 100% with your assessment and all the
suggestions"): anfs is the umbrella (the brand, the organisation, the `anfs` command); the agent
layer gets its own name, the formulas `anfs-agents` and `anfs-fleet` beside `anfs-core`, the agent
door's package `anfs/agents`; the core-alone door is made official (`install.sh --core` and a docs
page); ppm keeps its name. Implemented after the 0.51.0 release.

**Decided:** core's package `anfs/anfs` is renamed `anfs/core` (the person, 2026-12-23: "Yes,
agree on that renaming").

**Decided:** (the person, 2026-12-24) the stack `anfs/agents` is renamed `anfs/bus`; the package
`anfs/agents` keeps its name. An installed one moves on an upgrade, as the packages do.

**Decided:** (the person, 2026-12-24) `rjayroach/agents` is renamed `rjayroach/agents-conf`
(rjayroach/claude's depends with it), on a branch `mku3m` of rjayroach's source.

**Decided:** (the person, 2026-12-24) the person's repos rename `packages/anfs` to `packages/core`
too: rjayroach's source and rws-io/.anfs, each on a branch `mku3m`.

**Decided:** (the person, 2026-12-24) merge: each `mku3m` branch rebased on its main, the named
tests again, `--ff-only`, for kernel, extensions, anfs/anfs, the docs store, rjayroach's source
and rws's .anfs; not the tap's (it waits for the next release); then this Mac upgraded live.

## Log

- Built (claude-code, 2026-12-24) on branch mku3m in each repo, rebased on each main after the
  0.51.0 release, not merged, not pushed: kernel 42552f5e (3 commits), extensions dfb0613, anfs
  c5d9ad5, homebrew-tap 144767d, docs store d676635 (the builders' glossary). The rename:
  packages/anfs is packages/core, packages/anfs-temp packages/agents; every bare `anfs` in a
  depends: is `core`; the formulas anfs-agents and anfs-fleet (the tap's `formula_renames.json`:
  anfs, fleet); install.sh's doors: anfs-agents by default, `--fleet` anfs-fleet, `--core`
  anfs-core alone (`ANFS_INSTALL_CORE=1`), its usage and the core-alone guide
  (docs/guides/core-alone.md); the release's `formula.file` list; setup.d/anfs.yml is agents.yml;
  the docs, AGENTS.md, READMEs and the glossaries (consumers': door; builders': core's package,
  layer mark, rename stub; notes/old-names.md). History (logs, release notes, old items) as
  written.
- The upgrade path. A rename stub at each old name (packages/anfs, packages/anfs-temp:
  `meta.renamed`, `depends:` the new name only, version 0.52.0-dev.1): main's ppm upgrades through
  it as through any package, the new one coming in as its dependency. This ppm's tidy (first step
  of `ppm upgrade`, `ppm __tidy`; lib/ppm/rename.sh) folds an installed old name into the new one,
  no hook: the tracker moves or merges, `dep:` claims, claims.yml, callbacks, backups and stack
  records follow, the old links are made again into the new package. A formula its tap renamed is
  renamed in the trackers' `installed_deps` (`_tidy_formulas`); Homebrew moves the keg itself on
  `brew update`. After a bare `brew upgrade`, `ppm upgrade` moves core's source to the installed
  release's tag (`ppm_anfs_core_follow`). A person's own layer of the old name (`packages/anfs`)
  still installs, with a note, and waits in tidy (said, with the `git mv`) until its repo renames
  it.
- Tested end to end in a scratch HOME (brew, launchctl and systemctl stubs): main's anfs setup
  --base from the old layout, the source moved to mku3m; then (a) main's ppm upgrade (through the
  stub) and this ppm's, or (b) this ppm's at once. Both end with one anfs/core tracker (by manual,
  8 links into packages/core, none dangling) and a second run that does nothing. (a) found a bug,
  fixed in 5f067dbc: a merge with no links to remake ended ppm under set -e.
- Bats, named files, temp HOME: rename.bats 6/6 (new), agents.bats 11/11, validate.bats 8/8 (the
  three checkouts: no fail), linger 10/10, install-brew 8/8, anfs-upgrade 13/13, door-formulas
  6/6, setup 20/21, onboard 43/43, rpc 44/44, fleet 21/21, the tap's formulas.bats 7/7,
  extensions' git onboard 24/24; and others the rename touched (notify, report, unit-home,
  service, anfsd, agm interaction, wsm coordinator) all passed. 7 failures, each the same test on
  main's tip 94ae2cbd: setup's pre-release clone, system's last step, settings' two, config's pcm,
  socket's two implodes. `brew style`: no offenses. dsm lint: clean but the existing warning on
  anfs-l9vlw.
- Claude's choice, not confirmed by the person: the rename stubs, removed in a later release once
  no supported ppm needs them; the layer marks `agents` and `agents-extensions` (validate reads
  `anfs` and `anfs-extensions` with a warning); `ppm upgrade` moving core's tag after a bare `brew
  upgrade`; the trackers' formula renames; anfs/core and anfs/agents at version 0.51.0 (a folded
  tracker equals its source), the stubs at 0.52.0-dev.1; paths kept under their old names
  (`~/.config/anfs/anfs.env`, `anfs.d/anfs`, `git config anfs.hook.anfs`, the agents record moved
  from `$ANFS_STATE_HOME/anfs-temp` to `agents` once); a person's `packages/anfs` still installed
  as core's layer, with a note; the lifecycle fixture (packages/dev, modelled on rws) left on
  `packages/anfs`, so it exercises that path; the agents layer's setup naming `anfs/agents`
  (anfs-0ha10, the coordinator's addition), the package's hook skipping itself.
- The order to merge: the tap's branch goes live only with the release whose tag carries kernel's
  (its formulas install setup.d/agents.yml, which v0.51.0's tarball lacks): merge it before that
  release's formula step, never ahead of the kernel.
- **Needs the person:** rename packages/anfs to packages/core in your own repos (rjayroach/anfs,
  rws/anfs: `git mv packages/anfs packages/core`, commit, then `ppm upgrade`); until then ppm says
  so on each upgrade.
- **Needs the person:** rjayroach's `agents` package (your AGENTS.md files) shares its bare name
  with anfs/agents: rjayroach/claude's `depends: [agents]` now also pulls in anfs/agents (on a
  Homebrew machine, the anfs-agents formula and its setup). Rename yours, or depend on
  rjayroach/agents.
- **Needs the person:** the stack anfs/agents (stacks/agents: the bus and agm) and the package
  anfs/agents share an address; `stm` and `ppm` keep them apart, a person reading `anfs/agents`
  may not. A rename of the stack is an item of its own.
