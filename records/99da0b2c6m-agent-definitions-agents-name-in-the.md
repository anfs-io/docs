---
type: item
id: 99da0b2c6m
title: "Agent definitions: agents/<name>/ in the catalog, specialists started in a place of their own"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: basin
created_at: "2027-01-02T13:56:54+08:00"
blocked_by_ids: [1z8u88k7lm]
generated: {by: claude, at: "2027-01-02T13:56:54+08:00"}
---

# Agent definitions: agents/<name>/ in the catalog, specialists started in a place of their own

Stages 1 and 3 can start now, in parallel jobs; the rest wait on each other and on beret
(1z8u88k7lm) stages 3 and 10, named stage by stage under Plan. It reverses one part of anfs-5biq8
(agent definitions removed with the roles), and only that part: the roles stay retired.

## What

The person, 2027-01-02 (caddy zn8kdngoc6 Q31-Q34): a space's coordinator stays small and
generic, and what a space knows in depth is carried by agents started for the work, each with
only the skills it needs. An **agent definition** is a reusable catalog resource: what an agent
is told, the skills it selects by tag and by name, the model class and tools it asks for, and the
places it can run. A space names the definitions it uses. Starting one makes a place for it,
installs its skills there, writes its harness's files and starts its agent session. That agent is
a **specialist**, working for the coordinator. The coordinator is itself a definition,
`anfs/coordinator`, so the space's root has only the working skills.

## Decided

1. An agent definition is a catalog resource kind: `agents/<name>/agent.yml` (the manifest) and
   `AGENT.md` (its instructions, the content), in any source, address `<org>/<name>`. The kind's
   name is agent (caddy Q34 a). It is defined outside any space so other spaces can reuse it
   (Q33, withdrawn, for the path there).
2. Its manifest has the shared head (name, version, description, depends, tags) and then its own
   keys (sage ndtesnoyxz Q7, Q14; the dependency word is `depends:`, sage Q2). It is a definition,
   read in place and never placed (sage Q1): what is installed is its skills.
3. `skills: {tags: [...], names: [...]}` is a filtered select over the catalog's skills. A skill
   is picked when any of its tags matches or its address is named. The select is resolved when a
   space names the definition, and the result is recorded, so a skill tagged later joins only at
   the next install, shown in the plan (Q33, Q34).
4. It is harness-neutral. It asks for `model: {class, effort}` (classes fast, balanced,
   capable) and `tools: [capabilities]` (read, edit, shell, web), never a model id or a harness's
   tool names. Each harness package maps them in its `harness:` block (`models:`, `tools:`).
   Claude Code's balanced is claude-sonnet-5-6; OpenCode's is whatever its organisation configures
   from its providers (Q34).
5. `runs_in: [directory, worktree, sandbox]`, the first its default. directory is
   `.anfs/agents/<name>/` in the space; worktree is an agm job's; sandbox is an agent sandbox, a
   pcm container named in `sandbox:` (`anfs/openshell`, the container bonfire anfs-g5i69 spiked),
   brought up for the session and down after (Q34).
6. A space names the definitions it uses in `space.yml` `agents:` and may set `harness:`,
   `model:` (the harness's id, from its providers) and `runs_in:` for each. A start may choose
   again (`agm agent start <name> --in sandbox`). Whatever is left unset comes from the
   definition, then the harness's default (Q34).
7. A specialist is an agent session of its own, started in its own place. The coordinator needs
   to know none of its skills, because an in-session subagent shares its parent's skills (Q32,
   withdrawn, for the path there).
8. The coordinator is `anfs/coordinator`, a definition whose skills are the working skills. Only
   its skills are at the space's root, and psm installs the rest per agent (Q32, Q34).
9. A routine's step may name an agent (Q33, Q34; swallow anfs-9h15d Q6's steps; beret
   Decided 27).
10. There is still one coordinator per space, holding its lease (anfs-5biq8). A specialist holds
    no lease and no seat, and needs no person (caddy Q16's reasoning).
11. A schema named by a skill that a definition selects joins the space's store, as it does for a
    `psm.skills` skill or a routine's skill (beret Decided 7).

## Spec

Paths are the kernel's (`~/.local/share/anfs/sources/anfs/kernel`) unless another is named;
extensions' is `~/.local/share/anfs/sources/anfs/extensions`.

### The resource

- When a source has `agents/<name>/agent.yml`, `anfs catalog list agent` shall list it, with its
  address `<org>/<name>`. The kinds register shall have `agents` (class definition, noun agent,
  tool agm, manifest `agent.yml`, content `AGENT.md`), declared in `packages/agm/package.yml`
  `meta.kinds`. That file's comment "It owns no catalog kind (agents/<name>/agent.yml retired:
  anfs-5biq8)" goes.
- `agent.yml` shall be checked against `packages/agm/agent.schema.yml`: the head (name, which
  must match the directory; version, semver; description; depends; tags, in the records' tag
  grammar), then `skills:`, `model:`, `tools:`, `runs_in:`, `sandbox:` and nothing else. The
  retired schema (`git show 2515632b^:packages/agm/home/.local/share/agm/agent.schema.yml`) is
  prior art to read, not to restore.

```yaml
# agents/frontend-designer/agent.yml
name: frontend-designer
version: 0.1.0
description: Designs and builds ui pages, reviewed from screenshots
depends: []
tags: [frontend, design]
skills:
  tags: [frontend, design]        # any of
  names: [anfs/ux-design]
model: {class: balanced, effort: medium}
tools: [read, edit, shell, web]
runs_in: [directory, worktree, sandbox]   # the first is the default
sandbox: anfs/openshell           # a pcm container; needed when runs_in has sandbox
```

- `AGENT.md` shall hold the agent's instructions as Markdown with no front matter. It becomes the
  harness's project instructions file in the agent's place.
- `depends:` names other agent definitions whose skills and instructions this one adds to its
  own (their AGENT.md after the dependency's, in dependency order), resolved through
  `anfs_resolve` (`distro/lib/anfs/resolve.sh`). A cycle is refused.
- `agm agent list [--space <space>|-a] [--tag <t>]` shall list definitions (`AGENT SOURCE VERSION
  TAGS SPACES`), or with `--space` a space's named ones with its settings over them. `agm agent
  show <name> [--space]` shall print the definition merged with the space's settings: the
  resolved skills (each marked recorded, new or gone), the model and tools as the chosen harness
  maps them, and the places it can run. `agm agent validate [<address>|<dir>]` shall check the
  schema, that every `names:` skill resolves, that `sandbox:` is a pcm container when `runs_in:`
  lists sandbox, and that every `tools:` value is a known capability.

### Harness-neutral model and tools

- Every harness package's `meta.harness` block shall take `models: {fast, balanced, capable}`
  (the harness's own ids, any left out), `efforts: {low, medium, high}` (the argv words or
  setting for each, left out where it has none), and `tools: {<capability>: [<its tool
  names>]}`. The capabilities are read, edit, shell, web and mcp (Open 7). agm's harness
  validation (`agm validate installed`, the harness rows) shall check the block.
- Claude Code (`extensions/packages/claude/package.yml`): models fast claude-haiku-5-5, balanced
  claude-sonnet-5-6, capable claude-opus-5-6; tools read [Read, Grep, Glob], edit [Edit, Write,
  NotebookEdit], shell [Bash], web [WebFetch, WebSearch], mcp ["mcp__*"]. OpenCode and pi: tools
  from their docs, and no `models:`, because their models are their providers' (Open 3 says where
  an organisation sets them).
- When a start resolves the model, agm shall take the first of: the start's `--model`; the
  space's `agents:` entry's `model:`; the organisation's class map for that harness (Open 3); the
  harness package's `models:` for the definition's class. If none gives one, the start is refused,
  naming the class and the harness. An effort the harness has no words for is dropped, with one
  warning.
- `agm harness show <harness>` shall print its models, efforts and tools maps.

### A space's agents

- `space.yml` `agents:` shall be a map from a definition's address to the space's settings for
  it: `harness:`, `model:` and `runs_in:` (one of the definition's), each optional. It is in
  agm's section schema by the same mechanism as beret's top-level `routines:` (beret stage 3,
  T018), and is written with `wsm section set`, never by hand.

```yaml
agents:
  anfs/frontend-designer: {}
  anfs/security-reviewer: {harness: opencode, model: anthropic/claude-sonnet-5-6, runs_in: sandbox}
```

- The harness is the first of: `--harness`; the entry's `harness:`; agm's coordinator cascade
  (the space's, then its parents' up to the root, then `ANFS_AGM_COORDINATOR_HARNESS`, then the
  highest-priority harness that has the coordinate contract: `agm help coordinators`).
- When a space names a definition (`wsm section set`, `wsm install`, `wsm apply`), psm shall
  resolve its select and record the result for that space and agent. When the recorded set and a
  fresh resolution differ, `wsm apply -n` shall show the difference (skills joining and leaving)
  and `wsm apply` shall apply it. Where the record is kept is Open 6.
- A schema that a selected skill names in `skill.yml` `schemas:` shall be added to the space's
  store (`dsm schema add`) as a `psm.skills` skill's is (beret stage 2, T013).

### Starting a specialist

- `agm agent start <name> [--space <space>] [--in directory|worktree|sandbox] [--job <job>]
  [--harness <h>] [--model <id>] [--brief <file>|--prompt <text>] [--headless] [-n]` shall start
  one agent session of the definition. It is interactive in a window of the session host
  (`agm session create`'s start words), or headless through anfsd's headless sessions with the
  brief (paused dispatch does not stop a start the person asks for). `-n` prints the plan: the
  place, the skills, the files written, the harness, model and tools.
- The session shall be an agm session labelled with the agent (`agm session ls` shows `AGENT`),
  so `agm session send` and `attach` reach it, and the coordinator sees it. It holds no lease.
- directory: agm shall make `.anfs/agents/<name>/` under the space's root, a path the paths
  register gives (the activity `agent`, added to the register: `anfs path show agent`), never one
  agm chooses. It installs the recorded skills there for the chosen harness (psm's engine,
  `distro/lib/anfs/skill.sh`, which already installs into a directory; no new scope, sage Q3) and
  writes the harness's files: the project instructions from `AGENT.md` (Claude Code `CLAUDE.md`,
  OpenCode and pi `AGENTS.md`: the `instructions.project` of its `harness:` block), its skills
  directory (Claude Code `.claude/skills/`), its MCP file when the space has MCP servers, and its
  permissions from `tools:` (Claude Code's `.claude/settings.json` allow list). The session starts
  there. A second start of the same agent reuses the directory and refreshes what changed.
- worktree: `--job <job>`, or a new job (`agm job create`, named `<agent>-<short id>`). The
  harness's files and skills are written in the job's directory (`agm job path <job>`), never in a
  repository's worktree, and the session starts there.
- sandbox: agm shall bring up the definition's `sandbox:` container (`pcm up`) if it is not up,
  holding a claim on it for the session, and bring it down when the last claim goes. It prepares
  the agent's place as for directory in the job's scratch (`agm job path <job> scratch -p`) and
  drives the container through its `container.yml` `sandbox:` block (the commands agm runs to
  create, exec into, upload to, download from and delete a box; OpenShell's are its CLI's
  `sandbox create|exec|upload|download|delete`, as bonfire's `spike/job.sh` runs them). Code goes
  in as a git bundle of the job's branch and its new commits come out as a bundle, verified and
  fetched to the job's branch, so the box never sees a repository's `.git`. The harness's
  credential is a provider of the agent sandbox (OpenShell's), set by the person (tier 3: secrets).
- When the session stops, agm shall remove an agent sandbox's box and keep a directory's or a
  job's files (a job's go with `agm job remove`).
- What the harness reads from directories above the agent's place (the space's `AGENTS.md`, a
  `CLAUDE.md` or `.claude/skills/` at the space's root) shall be listed by a test for each harness,
  and the spec's behaviour fixed from that: a specialist gets the space's `AGENTS.md` on purpose;
  if the harness also lists the root's skills, the coordinator's are the only ones there (below),
  which is acceptable.

### The coordinator as a definition

- The kernel shall ship `agents/coordinator/` (`anfs/coordinator`). Its `AGENT.md` is today's
  `~/.local/share/anfs/tools/agm/coordinator.md`, moved. Its `skills:` selects `tags: [working]`,
  and the working skills (anfs, dsm, agm, orient, bug-fix, grilling, domain-modeling and the
  like) carry the tag `working` in their `skill.yml` (the tags of sage Q14).
- A space's coordinator shall be `agm.coordinator.agent:` (default `anfs/coordinator`). `wsm
  install` and `wsm apply` install its skills at the space's root, together with what Open 5
  leaves in `psm.skills`. The skills that only specialists use move into definitions through the
  person's `wsm section` runs.
- The coordinator's instructions shall say how to pick and start a specialist (`agm agent list
  --space`, `agm agent start`), and the agm skill says it too.

### Routines name an agent

- A routine's `skill:` step (beret stage 3's `routine.yml`) shall take `agent: <address>`. The
  step then runs as that agent: its place, harness, model and tools, its skills plus the step's
  skill, headless. An agent the space does not name is a `agm routine validate` error.
- The run's record shall name the agent of each such step.

### The ui

- agm's ui plugin (`packages/agm/ui/`) shall list a space's agents and a definition's page (its
  resolved skills, model and tools as mapped, places), with a start button that calls `agm agent
  start` through RPC (a write method with its grant), never logic of its own (AGENTS.md: the
  command first, then its ui).

## Plan

Each stage lands alone (`agm job merge`), its tests green: agm's `bats packages/agm/tests
</dev/null`, psm's and wsm's when touched, core's `bats packages/core/tests </dev/null` when
`distro/lib` changes, the extensions' `bats packages/<name>/tests </dev/null` for a harness
package. Each stage's job is `agents-<n>`; scratch is `agm job path <job> scratch -p`.

**Parallel.** Now, in separate jobs: stage 1 (kernel agm: the kind and its commands) and stage 3
(extensions' harness packages and agm's harness reading); both touch agm, in different files, so
merge them one after the other. Stage 2 waits on beret stage 10. Stage 4 waits on stage 1 and
beret stage 3 (agm's section schema; one job at a time on that file). Stage 5 waits on stages 2,
3 and 4. After stage 5, stages 6, 7, 8 and 9 can run at once in separate jobs. Stage 6 also waits
on bonfire's OpenShell container landing; stage 8 on beret stage 3; stage 8 and pub/sub's stage 5
(the other spec) both change `agm routine run`, so one after the other. Stage 10 comes last,
beside beret stage 11, with the two glossary commits merged in order.

### Stage 1: the agents kind, `agm agent list|show|validate`

- Read first: `packages/agm/package.yml` (meta.kinds), `distro/lib/anfs/{kinds,resolve,resource,
  schema}.sh`, the retired `agent.schema.yml` (2515632b^), anfs-5biq8, psm's `skill.schema.yml`
  (a manifest's schema), beret's stage 1 (the schemas kind: the same pattern).
- Moves: the `agents` kind; `agent.schema.yml`; `agm agent list|show|validate` over the catalog;
  `depends:` resolved; the head checked in agm's schema until beret stage 10's head reader, then
  through it; names-only select resolution for `show`.
- Tests: `packages/agm/tests/agents.bats` (a definition listed, shown, validated; a bad head, an
  unknown capability, a `sandbox:` that is not a container, a cycle in depends), in a temp HOME with
  a test source.

### Stage 2: the select, resolved and recorded

- Read first: psm (`psm list --all` filters, its record `~/.local/state/anfs/tools/psm/skills.yml`,
  the claim label), `distro/lib/anfs/skill.sh`, beret stage 10 (tags, `--tag`, `dep:<kind>:<address>`).
- Waits: beret stage 10 (T054 tags in `skill.yml` and `--tag`; T057 the claim label).
- Moves: `psm list --all --tag` feeding the select; tags or names, a skill once; the resolved set
  recorded (Open 6), claimed `dep:agent:<space>/<name>`; the plan's difference; `dsm schema add`
  for selected skills' schemas.
- Tests: `packages/psm/tests/agent-select.bats` (any-of tags, names added, a skill tagged later
  shown as joining only on apply, one untagged shown as leaving, the claim released on removal, a
  schema added to the store).

### Stage 3: harness blocks map models and tools

- Read first: `extensions/packages/{claude,opencode,pi}/package.yml` (`meta.harness`), agm's
  harness code (`agm harness ls|show`, `agm validate installed`), each harness's docs for its
  tool names and effort setting.
- Moves: `models:`, `efforts:`, `tools:` in the harness block and agm's check of it; the three
  packages' maps; `agm harness show`; the model resolution order (less Open 3's source until it
  is answered).
- Tests: agm's `harness.bats` extended (a map read, an unknown capability, a missing class
  refused by name); each package's own suite.

### Stage 4: `space.yml` `agents:`

- Read first: agm's `section.schema.yml`, `distro/lib/anfs/sections.sh`, beret stage 3's T018
  (how `routines:` is declared), wsm's `section set`.
- Waits: stage 1; beret stage 3 (the same file, agm's section schema).
- Moves: `agents:` in agm's section schema; `wsm section set <space> agents` writing it; `wsm
  validate` checking each address resolves and each `runs_in:` is one of the definition's;
  `agm agent list --space`.
- Tests: `packages/agm/tests/agents-space.bats`; wsm's section tests for the new block.

### Stage 5: `agm agent start` in a directory or a worktree

- Read first: `packages/agm/home/.local/lib/anfs/tools/agm/{sessions,headless,job}.sh`, the paths
  register (core's `paths`), psm's install into a directory, each harness's adapter
  (`~/.local/lib/agm.d/<harness>`).
- Waits: stages 2, 3, 4.
- Moves: the `agent` activity in the paths register; `agm agent start` for directory and
  worktree, interactive and headless; the harness's files from the definition; the session's
  `AGENT` label; refresh on a second start; the test of what each harness reads from above.
- Tests: `packages/agm/tests/agent-start.bats` with a stub harness (the place made, the skills
  linked, `CLAUDE.md` equal to AGENT.md, the allow list from `tools:`, the model chosen in order,
  `-n` changing nothing, worktree writing nothing in a repository); one real Claude Code start in
  a temp HOME listing its skills, run by the person (tier 2: their sign-in).

### Stage 6: agent sandboxes

- Read first: bonfire anfs-g5i69 (the Spike section), extensions' `containers/openshell` (branch
  `openshell-spike`, aaa5d02: a spike, not merged), pcm's `container.yml`, anfs-i7wc.
- Waits: stage 5; the person's verdict on bonfire and `containers/openshell` made a resource
  (its own item); the harness credential as a provider of the box (the person's, tier 3).
- Moves: `container.yml` `sandbox:` (the box's commands); agm's sandbox place (pcm up with a
  claim, the box per session, bundles in and out, the box deleted at stop).
- Tests: `packages/agm/tests/agent-sandbox.bats` against a stub container whose `sandbox:`
  commands are scripts; the OpenShell run end to end on this Mac's podman machine, a scripted
  agent then Claude Code (the person's token).

### Stage 7: the coordinator as `anfs/coordinator`

- Read first: `coordinator.md`, wsm's skill install (`wsm install`, `wsm skill install`),
  `psm.skills` handling, the working skills' `skill.yml`.
- Waits: stage 5.
- Moves: `agents/coordinator/`; `working` tags; `agm.coordinator.agent:`; the root's skills from
  the definition plus Open 5's `psm.skills`; the coordinator's and agm skill's words on
  specialists; the mapping of this space's domain skills (ux-design, ruby-ui, anfs-ui-page,
  security audits) into definitions, handed to the person as `wsm section` runs.
- Tests: wsm's install tests (the root gets the coordinator's skills; a space naming another
  coordinator definition); `agm coordinator show` naming the definition.

### Stage 8: routines name an agent

- Waits: stage 5; beret stage 3. One after the other with pub/sub's stage 5.
- Moves: `agent:` on a `skill:` step in `routine.schema.yml`; `agm routine validate`; the run
  starting the step as the agent; the run's record.
- Tests: beret's `routines.bats` extended (a step as an agent, in its place, with its skills and
  model; an unnamed agent refused).

### Stage 9: the ui

- Waits: stage 5. Read the anfs-ui-page skill first.
- Moves: agm's plugin pages for agents; the start button through RPC.
- Tests: the plugin's tests under `packages/agm/ui/test` and the headless browser check.

### Stage 10: docs and glossaries

- Waits: stages 7 and 8; beside beret stage 11.
- Moves: the consumers' glossary (Open 1, 2, 4 as the person settles them); `docs/concepts/`
  and agm's README (agent definitions, specialists, where they run); the developers' glossary
  (the `agent` activity, the claim label).
- Tests: `dsm validate` (glossary and vocabulary rows) here and on the kernel's docs.

## Open

Each one is asked on this item with `dsm ask`, and each blocks only the statements that cite it.

1. **The term agent definition** (consumers'): "A catalog resource, `agents/<name>/`, saying what
   an agent is told, the skills it selects, the model class and tools it asks for, and where it
   can run." Avoid: agent (for the resource), profile, persona. Rec: yes.
2. **The term specialist** (consumers'): "An agent started from an agent definition to work for
   the coordinator, in an agent session and a place of its own." Avoid: subagent (a harness's
   in-session helper, another thing), helper, worker. Rec: yes.
3. **Where an organisation maps a class for a harness with no defaults** (OpenCode, pi): Rec: in
   agm's block of its root space, `agm.harnesses.<harness>.models: {fast, balanced, capable}`,
   inherited down the tree as the hooks are, with a space's `agents:` entry's `model:` over it.
4. **The word sandbox.** The consumers' glossary avoids sandbox alone (job sandbox, a harness's
   sandbox). Rec: `sandbox` stays the `runs_in:` value and the `sandbox:` key (the person's
   shape), the prose term is agent sandbox ("a box a pcm container makes for one agent session,
   no network but what its policy allows"), added to the consumers' glossary beside job sandbox.
5. **What `psm.skills` means after agents.** Rec: it stays the extra skills at the space's root,
   installed with the coordinator's. A skill only specialists use moves into a definition, so a
   space that keeps domain skills there pays for them at the root, as it does today.
6. **Where the resolved select is recorded.** Rec: psm's record on the machine (as every skill
   install is), keyed by space and agent, claimed `dep:agent:<space>/<name>`. Each host resolves
   on its own install; nothing is committed beside `space.yml`.
7. **The capability set.** Rec: read, edit, shell, web, mcp, each harness mapping the ones it
   has. A definition asking for one its harness lacks is refused at start, naming it.

## Tasks

### Stage 1
- [ ] T001 the `agents` kind in agm's `meta.kinds`; `anfs catalog list agent`; the comment removed
- [ ] T002 `packages/agm/agent.schema.yml`; the head and the agent's keys
- [ ] T003 `agm agent list|show|validate`; `depends:` through `anfs_resolve`; `agents.bats`

### Stage 2
- [ ] T004 the select over `psm list --all --tag` and names; the set recorded (Open 6); the claim
- [ ] T005 the plan's difference on `wsm apply -n`; selected skills' schemas added; `agent-select.bats`

### Stage 3
- [ ] T006 `models:`, `efforts:`, `tools:` in the harness block; agm's check; `agm harness show`
- [ ] T007 claude's, opencode's and pi's maps; the model resolution order

### Stage 4
- [ ] T008 `agents:` in agm's section schema; `wsm section set`; `wsm validate`'s checks
- [ ] T009 `agm agent list --space`; `agents-space.bats`

### Stage 5
- [ ] T010 the `agent` activity in the paths register
- [ ] T011 `agm agent start` in a directory: the place, the skills, the harness's files, the session
- [ ] T012 `agm agent start` in a worktree; headless with a brief; `-n`
- [ ] T013 what each harness reads from above, tested; `agent-start.bats`; the person's real start

### Stage 6
- [ ] T014 `container.yml` `sandbox:`; agm's sandbox place with pcm's claim
- [ ] T015 bundles in and out; the box at stop; `agent-sandbox.bats`; OpenShell end to end (the person's token)

### Stage 7
- [ ] T016 `agents/coordinator/` from `coordinator.md`; `working` tags; `agm.coordinator.agent:`
- [ ] T017 the root's skills from the definition (Open 5); the coordinator's and agm skill's words
- [ ] T018 this space's domain skills as definitions, the `wsm section` runs handed to the person

### Stage 8
- [ ] T019 `agent:` on a `skill:` step; validate; the run as the agent; its record

### Stage 9
- [ ] T020 agm's ui pages for agents; the start button through RPC; the headless check

### Stage 10
- [ ] T021 the glossaries (Open 1, 2, 4); the concepts page and agm's README; `dsm validate` green

## Log

### 2027-01-02

- the role's shape settled: identity, agent, harness, model, container
  - The person, 2027-01-02, the role's shape settled ('that is the way to go. Settled.'): space.yml roles: keyed by role; each role has identity: {title, name} (an hrm id later), agent, harness, model (each a name, or a map {name, ...its options}; not [name, {options}] arrays: they would lose inheritance, the person withdrew that), and an optional container (a pcm container: the role runs in it). No runs_in: the coordinator's home is the space; every other role's home is computed, ~/.cache/anfs/organizations/<org>/spaces/<space>/roles/<role>/ (a paths-register entry, filled by agm from the definition). Worktrees are a job's, used by any session from its home. Unset keys fall to the parent space's same role, maps merged over. Q4 (sandbox) answered no: no sandbox value, key or term; the container is what matters.
- models: providers, their lists downloaded and cached
  - The person, 2027-01-02: the space's shape discussed: specialists: keyed by local name, each with agent:, harness:, model: maps (name plus options); asked, not yet answered. Models: not models/<name>/model.yml (hundreds of directories); the resource is the provider (Anthropic, OpenRouter, Moonshot's Kimi...), its model list and options, ideally downloaded from the provider or a public dataset, cached (YAML if converted), with pricing and other metadata for an informed choice. A research agent looks into the sources and the shape first.
- tools deferred; models for open harnesses
  - The person, 2027-01-02: tools deferred (Q7 withdrawn, kiv): a definition has no tools: and the harness blocks no tools: map for now; a specialist gets its harness's tools as today. Models: the person doubts a per-harness models map for open harnesses (OpenCode, pi: hundreds of models); the spec already leaves their models: out and has the organisation map the three classes (Q3).
