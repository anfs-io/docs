---
type: item
id: anfs-x11ls
title: "Audit anfs's top-level commands: whole-of-anfs stays, the rest moves to its kind's tool"
kind: idea
state: draft
tags: [christmas-2026, opening-night]
name: clover
created_at: "2026-12-23T05:29:46+08:00"
generated: {by: claude-code, at: "2026-12-23T05:29:46+08:00"}
---

# Audit anfs's top-level commands: whole-of-anfs stays, the rest moves to its kind's tool

The person (2026-12-23): `anfs` risks becoming a dumping ground of commands that seemed useful
once; the person's tendency is to formalise what was done a couple of times, which cuts both ways.
Is `anfs tool` (new, validate) necessary?

Claude (proposed, not decided): `anfs tool validate` earns its place (it holds 20-odd tools to one
standard; every agent brief ends with it); `anfs tool new` is a once-per-tool generator. A test
for the top level: `anfs` holds what operates on anfs as a whole (organisations, sources, the
install: setup, implode; the log, events, rpc); a command managing one kind of resource belongs to
that kind's tool. Candidates found by it (2026-12-23, 23 commands of its own and 5 from
packages): `ls|show|install|rm|path` (stacks: one kind, in the top level); `catalog` (blueprints
and targets: pim's kinds); `tool`, `interaction` (developer concerns: a developer package through the
`anfs-<name>` mechanism, as `work` and `hook` are, so a consumer's `anfs -h` stays short); also
`onboard` beside `setup`, `notify`, `callback`, `report`. Apply the test to each and propose a
home; a discussion, not a change yet. Related: anfs-rcld0 (the tool test), the anfs-tool skill.

## Evaluation (Claude, 2026-12-23)

Proposed, not decided. Read against kernel 999c340 (`b1c156c`, the anfs-tool skill's step 0),
the SDK's schema, the ui (`kernel/containers/ui`, the dsm plugin), runtime, extensions and the
skills. Users: C a consumer at the terminal, D a developer, A an agent; then the code that calls it.
Every method in the schema is `experimental` (sdk/README.md), so renaming one is allowed in any
release: the SDK is regenerated, nothing more. Event types are named by noun (`report.created`,
`package.installed`), never by tool, so no step below changes an event type or a NATS subject.

### The inventory and the test

| Command (RPC methods) | Operates on | Users | Keep or move | New home | Reason |
| --- | --- | --- | --- | --- | --- |
| `organization` ls show add rm set migrate (`anfs.organization.*`) | the organisations | C, setup; the ui's switcher (`organization.list`); runtime denies add/rm/set to agents | keep; `migrate` goes | `anfs` | the namespaces every address names: anfs as a whole. `migrate` is a one-off move onto organisations: deleted once every machine has run it |
| `source` ls show add rm set ssh update push install (`anfs.source.*`) | the sources | C, D (update, push daily), the ui (Sources: `source.list`, `source.push`), runtime denies the writes | keep | `anfs` | where every kind comes from. `source install` spans every tool, so it stays with the sources |
| `catalog list` (`anfs.catalog.list`) | blueprints and targets, read from the sources | the ui (an organisation's Home, the blueprint and target pages) | keep, widened | `anfs` | the catalog is the sources merged: anfs as a whole. It exists today only for the two kinds no core tool owns (core may not name pim); widened to every kind (the extension contract, below) |
| `list`/`ls`, `show`, `install`, `remove`/`rm`, `path` (`anfs.list` `.show` `.install` `.remove` `.path`) | stacks: one kind (`stacks/`) | C (`anfs install chorus`), setup (`install system`), onboard (a profile is a stack), implode; the ui (Stacks: `anfs.list`); runtime denies install and remove | move | `stm`, new (`anfs stack`) | one kind's five commands hold the top level's most generic words, so `anfs install` reads as installing anfs. The person's example |
| `onboard` (`anfs.onboard`) | the install, made the person's | C (a newcomer), install.sh's hint | keep | `anfs` | the whole install; its steps are declared by packages. Beside `setup`: question 4 |
| `setup` (`anfs.setup`) | the install | install.sh, C (`--dev`) | keep | `anfs` | the install itself |
| `implode` (refused over RPC) | the install | C | keep | `anfs` | the install's undo; calls stm once stacks move |
| `callback list` (`anfs.callback.list`) | the tools' callback registrations | D only (no code or ui caller) | move | the developer package, `anfs callback` | a developer's diagnostic. The library (callbacks.sh) stays core: ppm and wsm invoke it |
| `shell init` (`anfs.shell.init`) | a shell's integration | C (rc files), shell packages | keep | `anfs` | every tool's snippets, band by band |
| `log` (`anfs.log`) | the log every tool writes | C, D, A | keep | `anfs` | whole-of-anfs |
| `rpc` | the toolkit's API | the ui, the SDK, cnfs | keep | `anfs` | whole-of-anfs |
| `tool` new validate (`anfs.tool.*`) | packages' tools against the standard | D, A (every brief ends with `anfs tool validate`), the anfs-tool skill | move | the developer package, `anfs tool` | developer-only: a consumer never writes a tool. Through `anfs-<name>` its words and methods stay the same |
| `report` new diag check status ls show close reopen note wait (`anfs.report.*`) | bug reports about anfs's tools | C, A (the anfs-bug-report skill), runtime (post-merge creates and notes, the sink renders, close and reopen denied) | keep | `anfs` | its subject is anfs itself, and every consumer needs it. The word clashes with rsm's reports: question 3 |
| `interaction` new ls (`anfs.interaction.*`) | candidates for a contract between layers | A, D (the anfs-interactions skill) | move | the developer package, `anfs interaction` | a developer's record of where contracts are missing. Or agm: question 5 |
| `notify` (`anfs.notify`) | the person at this machine | anfsd's notify sink, tools, extensions' scripts | keep | `anfs` | the toolkit's one notifier, a primitive like the log |
| `event` ls validate (`anfs.event.*`) | the event log | C, the ui (Events), runtime | keep | `anfs` | whole-of-anfs |
| `config` ls get set unset (`anfs.config.*`) | anfs's settings | C | keep | `anfs` | anfs's own settings |
| `completion`, `help` | the command line | C | keep | `anfs` | every tool has both |
| Tools: `package`/ppm, `container`/pcm, `machine`/pmm, `skill`/psm, `space`/wsm, `device`/dvm, `iso` | forwarding to the kind's tool | C | keep, generated | `anfs` | the right shape, hand-kept: hrm, rsm, vrm and pim own kinds and are missing. Generated from the kinds (the extension contract, below) |
| `agent` ls unhandled show logs stop rules redispatch pause resume status match (anfsd's `anfs-agent`, `anfs.agent.*`) | dispatch: runs and rules | the person, runtime (every message names it; denied to agents) | move | agm (decided in anfs-1msga) | the agent manager owns runs |
| `inbox` ls show approve refuse ask redispatch dismiss (anfsd's `anfs-inbox`, `anfs.inbox.*`) | what waits on the person: approvals, unhandled work | the person, the dsm ui plugin (`anfs.inbox.list`), runtime (denied) | move | agm (`agm inbox`) | anfs-1msga: the inbox and approvals move to agm |
| `bus` status start stop restart reload logs test-notify nats (anfsd's `anfs-bus`, `anfs.bus.*`) | NATS and anfsd on this machine | C on core's `bus` stack, runtime's messages | keep | `anfs`, from anfs/anfsd | the machine's bus: whole-of-anfs, shipped by the package that runs it, which is what `anfs-<name>` is for |
| `hook` status install uninstall (anfs/anfs's `anfs-hook`, `anfs.hook.*`) | repos' git hook wiring | D (the releases skill) | move | the developer package, `anfs hook` | developer-only |
| `work` new add ls show path cd env run rm (anfs/anfs's `anfs-work`, `anfs.work.*`) | jobs: worktrees on one branch | D, A, runtime (dispatch runs `work new`, `path`, `env`) | move | the developer package, which anfsd and agm depend on; or `agm job` (question 2) | developer and dispatch only. anfs-7834 moved it into anfs/anfs so dispatch finds it on every host; a dependency of agm's package keeps that |

After it, a consumer's `anfs -h` has 15 commands of its own (organization, catalog, source, onboard,
setup, implode, shell, log, rpc, report, notify, event, config, completion, help), the Tools
generated, and From packages only what the installed packages add (`bus` from core's `bus` stack;
the developer package's five on a developer's machine).

Callers counted (`rg -L`, files): stacks' commands are named in 7 kernel code files, 6 test files,
11 docs pages and README, 3 of extensions' stacks, 2 ui files, the anfs-tool skill and 65 store
files (history: not rewritten). The ui calls anfs's methods only for the version, detach,
organisations, the catalog, sources (list, push) and stacks (list); the dsm plugin
`anfs.inbox.list`. Runtime's `harness.Denied` holds the command strings `anfs install`, `anfs
remove`, `anfs agent`, `anfs inbox`: a rename that misses it lets a dispatched agent run the new
name.

### What is irregular today (why the kernel should define the contract)

A kind is named in at least seven places, and they disagree:
1. `paths.sh`: `anfs_tool_dir`'s case (ppm pcm pmm psm wsm rsm vrm dvm: hrm's `people/` is
   missing) and `ANFS_CATALOG_KINDS` (blueprints, targets).
2. `resolve.sh`: `anfs_kind_marker`'s case.
3. `sources.sh`: `GITSRC_DIRS`, the kinds `anfs source ls|show` counts (people again missing).
4. `reserved-names`: the `resource` lines (branch r569a).
5. `bin/anfs`: the Tools section (`_anfs_tool`, hrm rsm vrm pim missing) and `ANFS_TOOLS` (the RPC
   toolkit: ppm pcm pmm psm wsm; the rest need `meta: {rpc: true}`).
6. The ui's `kinds.rb` (`KINDS`: tool, args, columns, statuses per kind).
7. kernel AGENTS.md's and docs/concepts/resources.md's tables.

A package's `anfs <name>` (`anfs-<name>` in `~/.local/bin`, "From packages") works and keeps
names and methods stable (`anfs.work.*` is served from `anfs-work`), but help shows the
executable's path, not what it does, and nothing stops one taking a kind's noun.

### The extension contract

Two mechanisms, each for one thing:
- `anfs <name>` from a package (`anfs-<name>`) is for a command about anfs as a whole that ships
  with a package (`anfs bus` with anfsd) or a developer's command. Never for a kind.
- A tool (`<xx>m`) is for a kind. The kernel defines what a tool that owns a kind is, so adding
  one (agm's agents, cxm's contexts, rsm's reports, pim's blueprints) is a package, not a
  kernel edit.

The kind contract, proposed:
1. Declared, once: a package says the kinds its tool owns in `package.yml`, `meta: {kinds: [{dir:
   agents, marker: agent.yml, noun: agent, tool: agm, installed: false}]}`; core's own kinds are
   the same lines in one kernel data file (`distro/lib/anfs/kinds`, beside reserved-names, which
   it subsumes for resources). ppm caches the installed packages' declarations as it does
   `meta: {rpc: true}` (`$ANFS_STATE_HOME/rpc/declared`). Every list in "What is irregular" reads
   the registry instead: resolution and markers, `anfs source show`'s counts, the reserved
   resource names, the Tools section (`anfs <noun>` forwards to the tool), the ui's kind list.
2. Its commands: `list|ls` (anfs_table, `--json`, scoped by directory through scope.sh's
   `anfs_scope_org` with `-a|--all`), `show <ref>` (anfs_detail), `path <ref>` and `cd <ref>` (the
   shell snippet in `20-tools/<tool>.sh`), `new <name>` (a resource scaffolded into a source,
   `--source` as `anfs tool new` takes it), `validate [ref]` when the kind has a schema
   (schema.sh); `install`/`remove` with `--by` (record.sh) only when the kind is installed; the
   config group.
3. Its names: `<org>/<name>`, a bare name through `anfs_scope_name`; completion by
   `complete_<noun>() { anfs_complete_kind <dir>; }`.
4. Its API: every command declared with its grant (`cli_cmd --grant`), `meta: {rpc: true}`; the
   list's `--table` columns are its result's schema, so a program and the ui know its rows.
5. Its events: `<noun>.<verb>ed`, registered in events' REGISTRY; callbacks only when another
   tool must act synchronously on this machine.
6. Its ui: a generic list and show page for every declared kind, built from rpc.discover (the
   list method's columns, the kind's noun and label), with no edit to the ui; a plugin
   (`meta: {ui: {plugin: ui}}`, `organization_pages`) only for what more it shows. Commands first,
   then the ui over RPC (the space's rule).
7. Its space section: when spaces declare it (agm's `agents:`), the tool contributes its part of
   space.yml at `wsm new -i` (the space-sections contract, proposed in anfs-3cypa, not built).
8. Checked: `anfs tool validate` gains the kind rules (its declaration matches its commands; list
   scopes and takes `--all`; show, path, completion), so a tool is held to the contract as to the
   standard.

The catalog, or each tool: both, layered. `anfs catalog list [kind...]` is what the sources
hold, for every declared kind, in one shape (KIND RESOURCE SOURCE SHADOWED PATH), with no state
of this machine: the ui's organisation Home counts and the pages of kinds whose tool is outside
core read it, and it needs no tool installed. The tool's `list` is the kind on this machine:
installed, running, deployed, its verbs. A kind gets the catalog for free by declaring itself.

The kinds coming, under it: agents, `agents/<name>/agent.yml`, agm's (harnesses are not a kind:
packages with an adapter agm discovers, decided in anfs-1msga); reports, rsm's `reports/` already,
brought to the contract; contexts, cxm's: a space's context is state in its store (anfs-3cypa), so
a catalog kind only if context definitions are authored in sources; skills' metadata extends
psm's kind (keys beside SKILL.md), no new kind.

### Migration (no shims; each step its own job, tested before the next)

1. The kinds registry: `distro/lib/anfs/kinds` and `meta: kinds`, read by paths.sh, resolve.sh,
   sources.sh, reserved-names and the ui; pim declares its two kinds. Breaks nothing outside the
   kernel (`anfs source show` now counts people). Tests: resolve, sources, resource, registry,
   reserved bats; a new kinds.bats (a declared kind resolves, counts, is refused as a space name);
   the ui's kinds tests; `anfs tool validate` on pim.
2. The contract written down: kernel AGENTS.md "A tool that owns a kind", the anfs-tool skill, the
   kind rules in `anfs tool validate`. Tests: tool.bats; check run over ppm pcm pmm psm wsm hrm rsm
   vrm dvm pim, failures listed as items, not fixed here.
3. stm: `distro/bin/stm` beside ppm (setup runs it before any package is installed) on stacks.sh
   unchanged, with `cd`, `new`, `validate`; `anfs stack` in Tools; ANFS_TOOLS gains stm; setup,
   onboard and implode call it. Breaks: `anfs list|show|install|remove|path` (64, unknown
   command); RPC `anfs.list` etc. become `stm.*` (the SDK regenerated); the ui's Stacks kind;
   runtime's `harness.Denied` and its golden files in the same release; the stacks' error
   messages; docs (kernel AGENTS.md "Stacks", README, sources-and-the-catalog, home-lab, dsm,
   overview, security, the reference), extensions' stack.yml comments, the anfs-tool skill, the
   store's COMMANDS.md. Tests: stacks, system, onboard, setup, implode bats moved to stm; tool
   check stm; the ui's; runtime's harness tests; the SDK's.
4. Help from the registry: the Tools section generated (person/hrm, release/vrm, stack/stm,
   blueprint and target/pim join); From packages with each command's one-line summary, recorded
   by ppm at install, so help still starts no process; a package's `anfs-<name>` refused when it
   is a noun or an anfs command. Tests: the help bats, help-time and help-width checks.
5. The catalog for every kind: `anfs catalog list [kind...]`, `anfs catalog show <kind>
   <org>/<name>`, scoped by directory. Breaks: `anfs.catalog.list`'s `kind` becomes optional
   (the ui's catalog.rb). Tests: catalog bats, the ui's catalog and organisation tests.
6. The developer package (a name: question 2): `anfs-tool`, `anfs-hook`, `anfs-interaction`,
   `anfs-callback`, `anfs-work`, out of anfs/anfs and the distro's dispatch, their libraries with
   them where nothing else sources them (tool.sh, interaction.sh); anfs/anfsd depends on it.
   Breaks no name or method; a consumer's machine no longer has them; anfs/anfs's package.yml,
   kernel AGENTS.md, COMMANDS.md. Tests: tool, interaction, anfs-work, callbacks bats moved;
   rpc-declared.bats (the methods still served); a temp HOME with the system stack only shows
   none of them.
7. agm (anfs-1msga's own plan): `anfs agent` and `anfs inbox` fold in. Breaks `anfs.agent.*` and
   `anfs.inbox.*` (agm.*), runtime's Denied and messages, the dsm plugin's inbox read, the
   anfs-bug-report skill, COMMANDS.md.
8. Cleanups: `anfs organization migrate` deleted.

### Recommendations

1. Adopt the test as written in the anfs-tool skill's step 0, and the table above as its first
   application: 15 commands of anfs's own stay; stacks go to a new `stm`; tool, interaction,
   callback, hook and work to one developer package; agent and inbox to agm.
2. Start with the kinds registry (step 1): it removes seven hand-kept lists and makes every later
   step, and every new kind, a declaration.
3. Build stm next, to the written contract, as its first tool: it proves the contract on a kind
   whose callers are all known.
4. Keep `anfs-<name>` for whole-of-anfs commands shipped by packages and for developers, never for
   a kind; its help gets a summary.
5. Layer the catalog and the tools: the catalog lists every kind from the sources, each tool its
   kind on this machine.
6. Derive runtime's denied commands from the grants (a dispatched agent runs read-grant commands
   plus what its rule allows), so a rename can never open a command to an agent.
7. Update the store's COMMANDS.md as each step lands; it is already behind (`anfs agents`, `anfs
   hooks`, anfs-dev's dev package).

### Questions for the person

1. `stm` (stack manager) for the stacks tool, with `anfs stack` as its alias?
2. The developer package's name (`anfs/dev`, `anfs/builder`?), and `anfs work`: in it, with agm
   depending on it, or agm's own (`agm job`)?
3. `anfs report` (bug reports) beside rsm's reports and cxm: keep it, or rename it `anfs bug`, so
   the noun `report` forwards to rsm like the other kinds?
4. `onboard` beside `setup`: keep both (setup the install, unattended; onboard the person's steps),
   or one `anfs setup` that asks its steps when at a terminal?
5. `anfs interaction`: the developer package, or agm (agents create them)?
6. `iso`: stay in anfs/anfs, or its own package that pmm depends on (only images use it)?
7. Runtime's denied commands derived from the grants (recommendation 6): agreed?
8. Contexts: a catalog kind (definitions in sources) or only cxm's state in each space's store?

**Decided:** (the person, 2026-12-23: agreed with Claude's leans on the eight questions)
1. The stacks tool is `stm` (stack manager), with `anfs stack` as its alias.
2. The developer package is `anfs/dev`; `anfs work` goes to agm (jobs are agents' work).
3. `anfs report` (bug reports) becomes `anfs bug`; "report" is the reports' word.
4. `onboard` and `setup` become one `anfs setup`, which asks its steps at a terminal.
5. `anfs interaction` goes to agm.
6. `iso` becomes its own package in the kernel, which pmm (kernel) and ventoy (extensions) both
   depend on (the person: ventoy uses it too).
7. Runtime's denied commands are derived from the commands' grants, before any rename.
8. Contexts are cxm's own records in each space's store, and cxm registers the kind so the
   catalog and the ui know it.

## Where a tool's data lives (2026-12-23)

The person: if cxm's catalog kind is contexts but stores no contexts there, where do they go (the
document store seems right)? What decides whether a tool has a resource, and whether its information
goes in a resource, a document store or elsewhere (volume, and whether it is a largely static
document)? Every resource kind should have a YAML file describing it: a requirement.

Claude (proposed, not decided): the test is whether it is a definition, a record or state.
- Resource (in a source): a definition, what something is or should be; written deliberately;
  reusable across spaces and organisations; versioned; a manifest YAML. Packages, images, spaces,
  agents, skills.
- Record (in a document store): what happened or what is known; written by a tool or agent over time;
  one space; accumulates, dated, a lifecycle; Markdown with front matter (a dsm type). Items,
  report outputs, notices, contexts.
- State (on the machine, XDG state): working data; disposable, rebuildable. Leases, caches, the
  index, run logs.
1. cxm has both, like reports: a context definition (a resource: what to gather, from where, how
   often, whom it reports to; in a source or space.yml) and the context (records in the space's
   document store). Refines decision 8 above.
2. The kinds register knows two classes: resource kinds (the catalog, in sources) and record types
   (dsm types, in stores); the ui knows both.
3. A tool owns a resource kind only when people author definitions for it; some tools own only
   records or state. Resource names reserve their URL segment (anfs-r569a).
4. Every resource kind has one manifest: `<kind>.yml`, or a standard format with an `x-`
   extension where one exists (pcm's compose.yml with x-pcm). Known gaps: skills (skill.yml,
   anfs-euh1y); to check: hrm's people/, blueprints, targets. The register checks it.
5. The anfs-tool skill gets a step after "Is it a tool?": "Where does its data live?".

**Decided:** (the person, 2026-12-23) where a tool's data lives, points 1 to 5 as proposed above; the table goes into the documents where it belongs (the anfs-tool skill, the kernel's resources page).

**Decided:** (the person, 2026-12-23) start the refactor now, agm being merged.

## Log

### 2026-12-23

- step 1, the kinds register, merged (kernel ac90473, 2e9a29a; extensions 550d340): core's kinds in lib/anfs/kinds, a package's in package.yml meta: kinds (agm, dsm, hrm, rsm, vrm, dvm, pim); anfs_tool_dir, source show's counts, the catalog (`anfs catalog list [kind...]`, every resource kind; `anfs catalog kinds`), reserved names, the ui's reserved words and generic catalog pages read it; `anfs tool check`'s kinds row; ppm list --meta gives a list of maps as JSON (claude-code)
- step 2, the denials derived from the grants, merged (runtime 29a6df4, kernel eabff76): harness.Never plus every command whose grant is not read (rpc.Table.Writes, the forwarders too through __rpctable's new aliases), less the rule's tools:; live once anfsd is rebuilt (claude-code)
- the reads that carried the write grant are reads (kernel a9ff15d, extensions 847d560): config get, anfs log, callback list, tool check, report diag|check, ppm check|deps, pcm ps|outdated|machine supported, pmm ps, agm unhandled, dsm lint, `chorus lint|check`, tsm info|prereqs, wsm lease holder; wsm id/repo id a write only with --new (claude-code)
- step 3, stm, merged (kernel 28967a7, extensions b53e4e2, sdk a379fab; the tap's formula on its branch x11ls-stm, 971c9a3, for the first release with distro/bin/stm): stm list|show|install|remove|path (anfs stack), anfs/stm its package in the system stack, rpc stm.*, the SDK and the ui's vendored copy regenerated; anfs catalog kinds' class key is type (claude-code)
- anfs-jk1v0 (claude-code): lib/anfs/stacks.sh stack_have_load runs the kinds' lists side by side, stack_list loads only the kinds the records hold (stm list 4.1 s to ~2 s); log.sh/cli.sh have --time (kernel 5131b3a)
- step 4, the developer package and jobs to agm, merged (kernel 96086e3, f941f38; runtime bc0381a; extensions 3974578, 98671c0; anfs/anfs source 421b8cf): anfs tool, anfs callback and anfs hook are anfs/dev's (the anfs/anfs source's developer package, 0.6.0: anfs-tool, anfs-callback, anfs-hook on core's tool.sh, callbacks.sh, git-hooks; installed here); anfs work and anfs interaction are agm work and agm interaction (agm.work.*, agm.interaction.*; anfsd's Supervisor.Agm, ANFSD_AGM; the anfs space's verify runs agm work run); interaction records move to ~/.local/state/agm/interactions. anfsd needs a rebuild for agm work (claude-code)
- step 5 merged (kernel 698089c, f4ec8f7; runtime 8f8fe2c; extensions 49c0730; anfs/anfs source 34df1c6): anfs report is anfs bug (anfs.bug.*; anfsd's sink, post-merge and landing call anfs bug; events stay report.*, items keep their "Filed with `anfs report`" key); onboard folded into anfs setup (the install, then the steps at a terminal or with -y; --steps, a step named, --check, --collect, --answers or -n: the steps only); iso is anfs/iso (its command, iso.env, completion, tests; core's lib/anfs/iso.sh stays), pmm and ventoy depend on it, installed here. Also the anfs/anfs source's round trips now say stm list|install (a step 3 leftover). anfsd needs a rebuild for anfs bug (claude-code)
- step 6 merged (kernel b59ced3, 78706f3; extensions 3c56808, 587c63a): anfs -h's Tools are the kinds register's: each tool that owns a resource kind under its first kind's noun, the kind's summary its line (core's kinds: `-- <summary>`; a package's meta: kinds: summary:), so an installed package's kind is anfs <noun> with no kernel edit (anfs person: hrm, anfs agent: agm, anfs report: rsm, anfs release: vrm, anfs blueprint: pim). Then the SDK again (sdk 4ddeab8: agm.work.*, agm.interaction.*, anfs.bug.*, anfs.setup) vendored into the ui (kernel d3b5c4b; ui rake 442 runs, 0 failures), and COMMANDS.md brought up to date (c2414aa) (claude-code)
- From anfs-3x19l (its recommendation 12, the person's Decided of 2026-12-24): step 7 (`anfs inbox` into agm) is anfs-3x19l's recommendation 8, filed as anfs-iwpr3 (the inbox and approvals in agm) (claude-code)
