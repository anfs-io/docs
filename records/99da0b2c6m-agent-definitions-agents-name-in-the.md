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

Every question is answered or withdrawn (2027-01-02); this is the spec as answered. Stages 1 and
2 can start now, in parallel jobs; stage 3 starts when rhino's reader lands; the rest wait on
each other and on beret (1z8u88k7lm) stage 10 for tags, named stage by stage under Plan. It
reverses one part of anfs-5biq8 (agent definitions removed with its roles) and brings the word
role back with a new meaning (Q18): what anfs-5biq8 retired stays retired.

## What

A space's coordinator stays small and generic; what a space knows in depth is carried by agents
started for the work, each with only the skills it needs. An **agent definition** is a catalog
resource: what an agent is told and the skills it selects. A space's `space.yml` `roles:` says,
for each **role** it has, who plays it (its identity), which definition, which harness and which
model, and optionally the container it runs in. An agent started in a role is a **specialist**;
the role coordinator holds the space, the others work for it.

## What's history

- caddy zn8kdngoc6 Q31-Q34 (2027-01-02, morning) gave the first shape: `agents/<name>/agent.yml`
  with `model: {class}`, `tools:`, `runs_in:` and `sandbox:`, and `space.yml` `agents:`. The
  person, on Q34: "I like that shape ... very elegant". Basin's questions then took most of it
  apart, each place marked *Supersedes caddy Q34* below.
- The person, on the definition: agent, harness and model are separate things the space combines
  (Q3, Q11): the definition says what the agent is told and its skills, nothing more (Q1).
- The person, on Q4: "what matters is the container ... If we had a whole bunch of sandbox types,
  well, even then, it's just the container."
- The person, on where a role works: it "needs a directory to operate to put his skills into, and
  then his subagents would work in a worktree"; "the coordinator is a special type ... he runs in
  the space. Every other role runs in a cache directory ... there's a way to compute that path, and
  that keeps it simple ... if container is defined, then it runs in a container, and if not, it
  runs in this computed path." So no `runs_in`.
- The person, on sessions: a session is an instance of a role, "but you're not going to have
  multiple sessions of a role, are you? I don't think so."
- The person, on the shape: `[name, {options}]` arrays were tried and withdrawn ("not worth it to
  change that to an array just to have that thing and then lose inheritance"); "with this shape
  ... that is the way to go. Settled."
- Models: not `models/<name>/model.yml` (Q10 withdrawn) and no providers kind ("scratch providers
  and just go with models.dev for now", Q13): models.dev, fetched into the machine's feeds
  database (Q15, rhino nz6w7f3k91, landed). The research: `99da0b2c6m-*.research.md` (its
  section 4's providers kind and agm cache are superseded by Q13 and rhino).
- Tools: deferred (Q7, kiv): the person runs Claude with `--dangerously-skip-permissions` and it
  has caused no problem.

## Decided

From caddy (Q31-Q34), as they stand:

- An agent definition is a catalog resource kind, `agents/<name>/agent.yml` and `AGENT.md`, in any
  source, address `<org>/<name>`, the kind's name agent (caddy Q34 a); a definition read in place,
  never placed (sage Q1); what is installed is its skills.
- Its manifest has the shared head (name, version, description, depends, tags; sage Q7, Q14, Q2).
- `skills: {tags, names}` is a select over the catalog's skills, resolved when a space names the
  definition and recorded (caddy Q33, Q34).
- A specialist is an agent session of its own, in its own place: the coordinator needs to know
  none of its skills (caddy Q32).
- One coordinator per space, holding its lease (anfs-5biq8); another role holds no lease and no
  seat, and needs no person (caddy Q16's reasoning).
- A routine's step may name who runs it (caddy Q33, Q34; beret Decided 27): now a role.
- A schema a selected skill names joins the space's store (beret Decided 7).

Basin's questions (`dsm question list 99da0b2c6m`; each answer's note is the wording):

- Q1 yes: the term agent definition, "A catalog resource, `agents/<name>/`, saying what an agent is
  told and the skills it selects." Avoid: agent (for the resource), profile, persona.
- Q2 withdrawn: replaced by Q9 (the coordinator is a specialist too).
- Q3 withdrawn: no per-harness class maps in the root space; replaced by Q10-Q12.
- Q4 no: no sandbox value, key or glossary term (no "agent sandbox"); a role's optional
  `container:` names the pcm container it runs in. (The note's `runs_in: {name: container, ...}`
  is superseded by the settled shape: no `runs_in`.)
- Q5 withdrawn: replaced by Q8 and Q9.
- Q6 yes: a role's resolved skill list is in psm's install record on each machine, keyed by space
  and role, resolved at each host's install into the role's home; nothing committed beside
  `space.yml`.
- Q7 withdrawn (kiv): no `tools:` in a definition, no tool maps in the harness blocks; a role gets
  its harness's tools as today. Revisit when a role must be restricted.
- Q8 yes: the coordinator is a role like any other, every skill from its agent definition
  (`anfs/coordinator` by default); `psm.skills` retires; a space adds skills in its coordinator
  role's agent map or names a definition of its own; each space's `psm.skills` moves there through
  the person's `wsm section` runs.
- Q9 yes: the term specialist, "An agent started in a role of a space, in an agent session and a
  place of its own. The role coordinator holds the space; the others work for it." Avoid:
  subagent, helper, worker.
- Q10 withdrawn: no `models/<name>/model.yml`; models come from the models-dev feed (rhino).
- Q11 yes: a definition names no harness and no model; the fast/balanced/capable classes go; the
  role picks all three; unset keys fall to the parent space's same role (maps merged), then the
  harness's default (no model passed); a model the harness cannot take, or an effort the model
  lacks, is refused at start, naming it.
- Q12 yes: efforts belong to the model, their levels from the models-dev feed (`efforts`, from
  models.dev's `reasoning_options`); the harness package says only how it passes one; agm checks
  the role's effort against both.
- Q13 no: no providers kind, not even optional.
- Q14 yes: models.dev's `api.json` is the list (MIT, no key); no other public list is fetched
  (LiteLLM kept in view for prices); a provider's own endpoint is a later check with the person's
  key.
- Q15 yes, amended: fetched on a schedule with its ETag into the one machine SQLite database, a
  table per feed, by a reusable library function: rhino's feeds (landed: `anfs feed`, the feed
  `models-dev`, the schema `anfs/model`). With no rows yet, a model name passes to the harness
  unchecked, with a warning.
- Q16 yes: a role's model is `{name: <provider>/<model>, effort, ...}` in models.dev's key, split
  at the first slash; agm gives each harness its form; harness aliases (opus) stay the harness's.
- Q17 yes: `agm model list [<provider>] [--reasoning] [--harness <h>] [--max-in <usd>] [--all]`
  and `agm model show <provider>/<model>` over the feed; no `agm provider` (refresh is `anfs feed
  refresh`); the ui after, through RPC.
- Q18 yes, amended: `space.yml` `roles:` keyed by role, each with `identity: {title, name}`,
  `agent`, `harness`, `model` (each a name or a map `{name, ...options}`) and an optional
  `container`; unset keys fall to the parent space's same role; the role coordinator holds the
  space. Glossary: role redefined ("the part an agent plays in a space, such as coordinator or
  security reviewer"), title its own term ("a role's title in your organisation, such as Head of
  Engineering"); hrm's seats and people untouched, joined with roles later; `access:` reserved
  (city d2amfc9ca7). (The note's `runs_in` is superseded: no `runs_in`.)

## Spec

Paths are the kernel's (`~/.local/share/anfs/sources/anfs/kernel`) unless another is named;
extensions' is `~/.local/share/anfs/sources/anfs/extensions`.

### The agent definition

- When a source has `agents/<name>/agent.yml`, `anfs catalog list agent` shall list it, address
  `<org>/<name>`. The kinds register shall have `agents` (class definition, noun agent, tool agm,
  manifest `agent.yml`, content `AGENT.md`), declared in `packages/agm/package.yml` `meta.kinds`;
  that file's comment "It owns no catalog kind (agents/<name>/agent.yml retired: anfs-5biq8)" goes.
- `agent.yml` shall be checked against `packages/agm/agent.schema.yml`: the head (name, matching
  the directory; version, semver; description; depends; tags, in the records' tag grammar), then
  `skills:` and nothing else. The retired schema (`git show
  2515632b^:packages/agm/home/.local/share/agm/agent.schema.yml`) is prior art, not to restore.
  *Supersedes caddy Q34: no `model:` (no classes), `tools:` (Q7), `runs_in:` or `sandbox:`.*

```yaml
# agents/frontend-designer/agent.yml
name: frontend-designer
version: 0.1.0
description: Designs and builds ui pages, reviewed from screenshots
depends: []
tags: [frontend, design]
skills:
  tags: [frontend, design]        # any of
  names: [anfs/ux-design, anfs/ruby-ui]
```

- `AGENT.md` holds the agent's instructions, Markdown with no front matter.
- `depends:` names other definitions whose skills and instructions this one adds to its own
  (their AGENT.md before its own, in dependency order), resolved through `anfs_resolve`
  (`distro/lib/anfs/resolve.sh`). A cycle is refused.
- `skills:` picks a skill when any of its tags matches or its address is named. `names:` takes
  what `psm.skills` takes today: an address, or `{repo: <owner/repo>, skills: [...]}` (so a
  space's `psm.skills` moves into a role unchanged, Q8).
- `agm agent list [--tag <t>]` lists definitions (`AGENT SOURCE VERSION TAGS ROLES`, ROLES the
  spaces' roles that name it); `agm agent show <address>` the definition, its depends resolved
  and its select resolved (each skill marked recorded, new or gone when `--space` is given); `agm
  agent validate [<address>|<dir>]` the schema, that every `names:` skill resolves, no cycle.

### A space's roles

- `space.yml` `roles:` (top level, the person's shape) shall be a map from a role's name
  (`^[a-z0-9][a-z0-9-]*$`: coordinator, security-reviewer) to its entry. Its schema is agm's,
  `packages/agm/roles.schema.yml`, composed by wsm into space.yml's schema at `properties.roles`
  as a section's is (`distro/lib/anfs/sections.sh`), checked by `wsm validate`, written with
  `wsm section set <space> roles`, never by hand. *Supersedes caddy Q34's `agents:` keyed by
  definition address.*

```yaml
roles:
  coordinator:
    identity: {title: Head of Engineering, name: Fred}
    agent: {name: anfs/coordinator, skills: {names: [anfs/ux-design]}}
    harness: {name: claude, permissions: skip}
    model: {name: anthropic/claude-opus-5-6, effort: high}
  security-reviewer:
    identity: {title: Security Lead, name: Ada}
    agent: anfs/security-reviewer          # a bare string is {name: ...}
    harness: opencode
    model: {name: anthropic/claude-sonnet-5-6, effort: medium}
    container: anfs/openshell              # optional: the pcm container it runs in
```

- Keys: `identity: {title, name}` (title: the glossary's title; name: its agent name, the
  glossary's agent name; later an hrm id, Q18); `agent`, `harness`, `model`, each a name or a map
  `{name, ...options}`, a bare string being `{name: <it>}`; `container`, a pcm container's
  address. Nothing else: `access:` is reserved for city (d2amfc9ca7) and refused until it is
  designed.
- `agent` options: `skills: {tags, names}`, added to the definition's (Q8). `harness` options: the
  ones its package declares (below; Claude Code's `permissions: skip`). `model` options: `effort`,
  and any the harness package declares for models.
- Inheritance (Q11, Q18): a role's unset keys come from the parent space's same role, up to the
  root space, maps merged key by key (the child's over the parent's; a list is replaced, not
  joined). A role only the parent has is not the child's: a space has the roles it names, and
  always `coordinator` (empty: every key inherited, agent `anfs/coordinator`).
- What is still unset after the parents: `agent` is refused at start (except coordinator's
  default); `harness` is the machine's (`ANFS_AGM_COORDINATOR_HARNESS`, then the highest-priority
  installed harness with the coordinate contract, as `agm help coordinators` says today); `model`
  is none passed (the harness uses its own configured one); `container` is none.
- `agm role list [--space <space>|-a]` (`ROLE NAME TITLE AGENT HARNESS MODEL CONTAINER SESSION`)
  and `agm role show <role> [--space]` (the entry merged over its parents, each key marked with
  the space it came from, the resolved skills, the harness's argv for the model and effort, the
  home). `wsm validate` checks each role: its agent resolves, its harness is installed (a warning:
  another host may have it), its model is in the feed and its effort the model's and the
  harness's, its container a pcm container.

### A role's home

- The coordinator's home is the space's root (Q18). Every other role's is computed:
  `~/.cache/anfs/organizations/<org>/spaces/<space>/roles/<role>/`, the paths register's entry
  `roles` (cache, organisation scope, as rhino's scopes are), printed by `agm role path <role>
  [--space]`; agm never chooses one. *Supersedes caddy Q34's `runs_in:` and its directory
  `.anfs/agents/<name>/`: no `runs_in`, no `--in`.*
- agm fills the home from the definition: the recorded skills installed there for the role's
  harness (psm's engine, `distro/lib/anfs/skill.sh`, which installs into a directory; no new
  scope, sage Q3), and the harness's files: its project instructions (the `instructions.project`
  of its `harness:` block: Claude Code `CLAUDE.md`, OpenCode and pi `AGENTS.md`) made of the role's
  identity line ("You are <name>, <title>, the <role> of <space>"), the definitions' AGENT.md,
  and the space's `AGENTS.md` (by the harness's import where it has one, Claude Code's `@<path>`,
  else copied in and refreshed), since a home outside the space reads nothing above it; its
  skills directory; its MCP file when the space has MCP servers. A second fill refreshes what
  changed and removes what left.
- Worktrees are a job's (`agm job path <job> [repo]`): a role works in them from its home, and
  its in-session subagents too; the session is given the space's root and its job's directory
  where the harness takes extra directories (Claude Code `--add-dir`), declared in its block.
- One session per role at a time (the person: "you're not going to have multiple sessions of a
  role"): a start of a role whose session is live says so and names it (`agm session attach`).

### Models

- The list is the feed `models-dev` (kernel `feeds/models-dev`, rows of the schema `anfs/model`:
  provider, id, name, family, context, output, price_input, price_output, price_cache_read,
  price_cache_write, reasoning, efforts, modalities, knowledge, release_date, status,
  open_weights). agm reads it only through rhino's reader, `anfs feed row list models-dev
  --json` (with a filter), and knows nothing of fetching (rhino's log); `anfs feed refresh`
  and `routines/feeds` keep it current. *Supersedes caddy Q34's classes (fast, balanced,
  capable) and the harness's `models:` map; supersedes the research's providers kind and agm
  cache (Q13, Q15).*
- A role's `model.name` is `<provider>/<id>` in models.dev's key, split at the first slash (an id
  may have slashes: `openrouter/anthropic/claude-opus-5.6`). It is refused at start, naming it:
  a provider the harness does not take; a name not in the feed; an effort not in the row's
  `efforts` or the harness's `levels`. When the feed has no rows (never refreshed), the name
  passes unchecked with one warning (Q15); harness aliases (`opus`) pass to the harness as they
  are, unchecked (Q16).
- Every harness package's `meta.harness` block shall say how it passes a model and an effort, and
  which options it takes, nothing of which models exist:

```yaml
# extensions/packages/claude/package.yml, meta.harness
model:  {argv: [--model, "{id}"], providers: [anthropic]}
effort: {argv: [--effort, "{effort}"], levels: [low, medium, high, xhigh, max]}
dirs:   {argv: [--add-dir, "{dir}"]}
options:
  permissions: {skip: [--dangerously-skip-permissions]}
# opencode: model {argv: [-m, "{provider}/{id}{effort:#}"], providers: any}, effort in the model's argv
# pi: model {argv: [--model, "{provider}/{id}"], providers: any, rename: {moonshotai: moonshot}},
#     effort {argv: [--thinking, "{effort}"], levels: [off, minimal, low, medium, high, xhigh, max]}
```

  `providers:` is the models.dev providers it takes (`any`, or a list), `rename:` where its id
  for one differs from models.dev's (the research, section 2: pi's are not always models.dev's).
  agm's harness validation (`agm validate installed`, the harness rows) checks the block; `agm
  harness show <harness>` prints it. *Supersedes caddy Q34's `tools:` map (Q7).*
- `agm model list [<provider>] [--reasoning] [--harness <h>] [--max-in <usd>] [--all]`: columns
  `MODEL CONTEXT OUTPUT IN $/M OUT $/M CACHE $/M EFFORTS RELEASED HARNESSES` (MODEL
  `<provider>/<id>`; HARNESSES the installed harnesses whose `providers:` take it; deprecated rows
  only with `--all`). `agm model show <provider>/<model>`: every field, the feed and its last
  refresh, and the argv each harness is given. No `agm provider`.

### Starting a role

- `agm role start <role> [--space <space>] [--job <job>] [--brief <file>|--prompt <text>]
  [--headless] [-n]` starts the role's one session: fills its home, brings up its container when
  it has one, and starts its harness there with the argv from its harness, model, effort and
  options. Interactive, it is a window of the session host (`agm session create`'s start words);
  headless, anfsd's headless sessions with the brief (paused dispatch does not stop a start the
  person asks for). `-n` prints the plan: the home, the skills, the files written, the argv, the
  container. *Supersedes caddy Q34's `agm agent start <name> --in`.*
- The session is an agm session labelled with the role (`agm session ls` shows `ROLE`), so `agm
  session send` and `attach` reach it and the coordinator sees it. Only the coordinator's holds a
  lease; the coordinator's is started as today (`wsm install`, the coordinator cascade), now from
  `roles.coordinator`.
- When the session stops, agm keeps its home and its job's files (a job's go with `agm job
  remove`).

### In a container

- A role with `container:` runs in that pcm container (Q4): agm brings it up (`pcm up`) if it is
  not, holding a claim on it for the session, and brings it down when the last claim goes. The
  home is filled on the host as above and copied in; the container's `container.yml` `session:`
  block holds the commands agm runs to create a session's place in it, exec into it, copy in and
  out and remove it (OpenShell's are its CLI's `sandbox create|exec|upload|download|delete`, as
  bonfire anfs-g5i69's `spike/job.sh` runs them). Code goes in as a git bundle of the job's branch
  and its new commits come out as a bundle, verified and fetched to the job's branch, so the
  container never sees a repository's `.git`. The harness's credential is given to the container
  as the container provides (OpenShell's providers), set by the person (tier 3: secrets).
  *Supersedes caddy Q34's `runs_in: sandbox` and `sandbox:` (Q4: no sandbox term).*
- At stop agm removes the session's place in the container; the home on the host stays.

### The coordinator role

- The kernel shall ship `agents/coordinator/` (`anfs/coordinator`): its `AGENT.md` today's
  `~/.local/share/anfs/tools/agm/coordinator.md`, moved; its `skills:` the working skills (anfs,
  dsm, agm, orient, bug-fix, grilling, domain-modeling and the like) by `names:` until beret
  stage 10's tags, then `tags: [working]` with the tag in their `skill.yml`.
- `roles.coordinator` replaces `agm.coordinator.harness` and `agm.coordinator.model` (the role's
  `harness` and `model`); `agm.coordinator` keeps its wake and headless runs, not the role's (wake,
  window, arm, concurrency, queue, budget_usd, and its headless runs' tools and disallowed_tools,
  untouched by Q7). `wsm install` and `wsm apply` install the coordinator role's resolved skills
  at the space's root. `psm.skills` retires (Q8): wsm validate refuses it, naming
  `roles.coordinator.agent.skills`; each space's list moves there through the person's `wsm
  section` runs (tier 2), as do its `agm.coordinator` harness and model. No shim reads the old
  keys (nothing in production). *Supersedes caddy Q34's and this item's earlier
  `agm.coordinator.agent:`.*
- This space's domain skills (ux-design, ruby-ui, anfs-ui-page, web-design-guidelines, the
  security audits, project-eval) are proposed as definitions and roles, handed to the person as
  `wsm section` runs.
- The coordinator's instructions and the agm skill say how to pick and start a role (`agm role
  list`, `agm role start`).

### The select, resolved and recorded

- When a space's role names a definition (`wsm section set`, `wsm install`, `wsm apply`), psm
  resolves the select (the definition's and the role's agent map's) and records the result in its
  install record on the machine (`~/.local/state/anfs/tools/psm/skills.yml`), keyed by space and
  role, claimed `dep:role:<space>/<role>` (beret stage 10's `dep:<kind>:<address>`), installed
  into the role's home (Q6). Each host resolves at its own install; nothing is committed beside
  `space.yml`. When the record and a fresh resolution differ, `wsm apply -n` shows the skills
  joining and leaving and `wsm apply` applies it.
- A schema a selected skill names in `skill.yml` `schemas:` is added to the space's store (`dsm
  schema add`), as a routine's skill's is (beret stage 2, T013).

### Routines name a role

- A routine's `skill:` step (`packages/agm/routine.schema.yml`, beret stage 3, landed) shall take
  `role: <role>`: the step runs headless as that role, in its home or container, with its harness,
  model and skills plus the step's skill. A role the space does not have is an `agm routine
  validate` error; the run's record names each step's role. *Supersedes caddy Q33's `agent:` on a
  step.*

### The ui

- agm's ui plugin (`packages/agm/ui/`) shall list a space's roles and the definitions, a role's
  page (its merged entry, skills, argv, home, session) with a start button, and a model picker on
  `agm model list`, each calling the CLI through RPC (read and write methods with their grants),
  never logic of its own (AGENTS.md: the command first, then its ui).

## Plan

Each stage lands alone (`agm job merge`), its tests green: agm's `bats packages/agm/tests
</dev/null`, psm's and wsm's when touched, core's `bats packages/core/tests </dev/null` when
`distro/lib` changes, the extensions' `bats packages/<name>/tests </dev/null` for a harness
package. Each stage's job is `basin-<n>`; scratch is `agm job path <job> scratch -p`.

**Now.** Stages 1 and 2, in separate jobs: both touch agm in different files; merge one after the
other. **Next.** Stage 3 when rhino's reader (`anfs feed row list`) lands, and after stage 2.
Stage 4 after 1, 2 and 3 (beret stage 3, the section schema's routines, has landed: no wait).
Stage 5's names after 4; its tags and claim label wait on beret stage 10 (T054, T057). Stage 6
after 4 and 5's names. After 6: stages 7, 8, 9 and 10 can run at once in separate jobs; 7 also
waits on bonfire's OpenShell container made a resource (extensions' `containers/openshell`, only
on the unmerged `openshell-spike` branch) and the person's credential; 9 and pub/sub's stage 5
both change `agm routine run`, one after the other. Stage 11 last, beside beret stage 11, the two
glossary commits merged in order.

### Stage 1: the agents kind, `agm agent list|show|validate` (can start now)

- Read first: `packages/agm/package.yml` (meta.kinds), `distro/lib/anfs/{kinds,resolve,resource,
  schema}.sh`, the retired `agent.schema.yml` (2515632b^), anfs-5biq8, psm's `skill.schema.yml`,
  beret stage 1 (the schemas kind: the same pattern).
- Builds: the `agents` kind; `agent.schema.yml` (head and `skills:` only); `agm agent
  list|show|validate`; `depends:` resolved; the head checked in agm's schema until beret stage
  10's head reader, then through it; names-only resolution for `show`.
- Tests: `packages/agm/tests/agents.bats` in a temp HOME with a test source (listed, shown,
  validated; a bad head; a `model:` or `tools:` key refused; a cycle in depends; an unresolved
  name).

### Stage 2: harness blocks pass a model, an effort, options (can start now)

- Read first: `extensions/packages/{claude,opencode,pi}/package.yml` (`meta.harness`), agm's
  harness code (`coordinator.sh`'s harness reading, `agm harness ls|show`, `agm validate
  installed`), the research's section 2 (each harness's flags and levels).
- Builds: `model:`, `effort:`, `dirs:`, `options:` in the harness block and agm's check of it; the
  three packages' blocks; `agm harness show`; agm's function giving a harness's argv for a model
  name, effort and options (used by stages 3, 4, 6).
- Tests: agm's `harness.bats` extended (the argv for each harness, a provider refused, an unknown
  option or level refused by name); each package's own suite.

### Stage 3: `agm model list|show` over the models-dev feed

- Read first: rhino (nz6w7f3k91), kernel `feeds/models-dev`, `schemas/model`, `anfs feed`'s
  commands.
- Waits: rhino's reader `anfs feed row list <feed> --json` (open on rhino for the person); stage
  2 (HARNESSES, the argv in show).
- Builds: `agm model list` with its filters and columns, `agm model show`; agm's lookup of a
  `<provider>/<id>` and its efforts (used by stages 4 and 6); the no-rows warning.
- Tests: `packages/agm/tests/models.bats` against a feed loaded from a small fixture (filters,
  `--all`, a slash in an id, efforts, no rows warned).

### Stage 4: `space.yml` `roles:`

- Read first: agm's `section.schema.yml`, `distro/lib/anfs/sections.sh`, beret's `routines:`
  (T018), wsm's `section set` and `validate`, the coordinator cascade (`coordinator.sh`).
- Waits: stages 1, 2, 3.
- Builds: `roles.schema.yml` at space.yml's `properties.roles`; `wsm section set <space> roles`;
  the merge over the parents; the bare-string rule; `access:` refused; `agm role list|show`; `wsm
  validate`'s checks of each role.
- Tests: `packages/agm/tests/roles.bats` (a three-space tree: a key inherited, a map merged, a
  list replaced, a bare string, a model or effort refused by name); wsm's section tests.

### Stage 5: the select, resolved and recorded

- Read first: psm (`psm list --all`, its record, the claim label), `distro/lib/anfs/skill.sh`,
  beret stage 10 (tags, `--tag`, `dep:<kind>:<address>`).
- Waits: stage 4; for tags and the claim label, beret stage 10 (T054, T057).
- Builds: names (addresses and `{repo, skills}`) now; tags when beret stage 10 lands; the set
  recorded by space and role, claimed; the plan's difference on `wsm apply -n`; selected skills'
  schemas added to the store.
- Tests: `packages/psm/tests/role-select.bats` (names, any-of tags, a skill tagged later joining
  only on apply, one untagged leaving, the claim released when the role goes, a schema added).

### Stage 6: a role's home, `agm role start`

- Read first: `packages/agm/home/.local/lib/anfs/tools/agm/{sessions,headless,job}.sh`, the paths
  register (core's `paths`, rhino's cec24ed8 for a cache entry), psm's install into a directory,
  each harness's adapter (`~/.local/lib/agm.d/<harness>`).
- Waits: stage 4; stage 5's names.
- Builds: the `roles` register entry and `agm role path`; the home filled (skills, instructions
  with identity and the space's AGENTS.md, MCP); `agm role start` interactive and headless, `-n`;
  the `ROLE` label; one session per role; `--add-dir` for the space and the job.
- Tests: `packages/agm/tests/role-start.bats` with a stub harness (the home at the computed path,
  the skills linked, the instructions file's three parts, the argv from harness, model, effort and
  options, a second start refused naming the session, `-n` changing nothing, nothing written in a
  repository's worktree); one real Claude Code start in a temp HOME listing its skills, run by the
  person (tier 2: their sign-in).

### Stage 7: a role in a container

- Read first: bonfire anfs-g5i69 (its Spike section), extensions' `containers/openshell` (branch
  `openshell-spike`, aaa5d02: a spike), pcm's `container.yml`, anfs-i7wc.
- Waits: stage 6; the person's verdict on bonfire and `containers/openshell` made a resource (its
  own item); the harness credential in the container (the person's, tier 3).
- Builds: `container.yml` `session:`; agm's container path (pcm up with a claim, the place per
  session, the home copied in, bundles in and out, the place removed at stop).
- Tests: `packages/agm/tests/role-container.bats` against a stub container whose `session:`
  commands are scripts; OpenShell end to end on this Mac's podman machine, a scripted agent then
  Claude Code (the person's token).

### Stage 8: the coordinator role

- Read first: `coordinator.md`, wsm's skill install (`wsm install`, `wsm skill install`), psm's
  `psm.skills` handling, agm's `section.schema.yml` (`coordinator`), the working skills'
  `skill.yml`.
- Waits: stage 6 (its words on starting roles); stage 5.
- Builds: `agents/coordinator/`; `roles.coordinator` read by the cascade and wsm install;
  `agm.coordinator.harness` and `.model` removed; `psm.skills` refused with its pointer; the root's
  skills from the coordinator role; the coordinator's and agm skill's words; the `wsm section`
  runs for every space's `psm.skills` and coordinator harness and model, and this space's domain
  roles proposed, handed to the person (tier 2).
- Tests: wsm's install tests (the root gets the coordinator role's skills; a space naming its own
  coordinator definition; `psm.skills` refused); `agm coordinator show` naming the role's
  definition, harness and model.

### Stage 9: routines name a role

- Waits: stage 6; after or before pub/sub's stage 5, never beside it.
- Builds: `role:` on a `skill:` step in `routine.schema.yml`; `agm routine validate`; the step run
  headless as the role; the run's record.
- Tests: agm's `routines.bats` extended (a step as a role, in its home, with its skills and model;
  an unknown role refused).

### Stage 10: the ui

- Waits: stages 3, 4, 6. Read the anfs-ui-page skill first.
- Builds: agm's plugin pages for roles, definitions and models; the start button and the model
  picker through RPC.
- Tests: the plugin's tests under `packages/agm/ui/test` and the headless browser check.

### Stage 11: docs and glossaries

- Waits: stages 8 and 9; beside beret stage 11.
- Builds: the consumers' glossary (`docs/concepts/glossary.md`): agent definition (Q1),
  specialist (Q9), role redefined (Q18), title a term of its own (role's old text; title out of
  role's Avoid), seat ("with a title", not a role), coordinator ("the role that holds a space"),
  agent name (a role's `identity.name`); no "agent sandbox" (Q4); `docs/concepts/` and agm's
  README (definitions, roles, homes, models); the developers' glossary (the `roles` register
  entry, the claim label).
- Tests: `dsm validate` (glossary and vocabulary rows) here and on the kernel's docs.

## Tasks

### Stage 1
- [x] T001 the `agents` kind in agm's `meta.kinds`; `anfs catalog list agents`; the comment removed
- [x] T002 `packages/agm/agent.schema.yml`: the head and `skills:`
- [x] T003 `agm agent list|show|validate`; `depends:` through `anfs_resolve`; `agents.bats`

### Stage 2
- [x] T004 `model:`, `effort:`, `dirs:`, `options:` in the harness block; agm's check; `agm harness show`
- [x] T005 claude's, opencode's and pi's blocks; the argv function; `harness.bats`

### Stage 3
- [x] T006 `agm model list|show` over `anfs feed row list models-dev`; the lookup; `models.bats`

### Stage 4
- [x] T007 `roles.schema.yml` at `properties.roles`; `wsm section set <space> roles`
- [x] T008 the merge over the parents; `agm role list|show`; `wsm validate`'s checks; `roles.bats`

### Stage 5
- [ ] T009 the select by names, recorded by space and role; the plan's difference; schemas added
- [ ] T010 tags and `dep:role:<space>/<role>` (beret stage 10); `role-select.bats`

### Stage 6
- [ ] T011 the `roles` register entry; `agm role path`; the home filled from the definition
- [ ] T012 `agm role start`: argv, session label, one per role, headless, `-n`, `--add-dir`
- [ ] T013 `role-start.bats`; the person's real Claude Code start

### Stage 7
- [ ] T014 `container.yml` `session:`; agm's container path with pcm's claim
- [ ] T015 bundles in and out; the place at stop; `role-container.bats`; OpenShell end to end (the person's token)

### Stage 8
- [ ] T016 `agents/coordinator/` from `coordinator.md`; `roles.coordinator` in the cascade and wsm install
- [ ] T017 `psm.skills` and `agm.coordinator.harness|model` retired; the coordinator's and agm skill's words
- [ ] T018 the `wsm section` runs for every space and this space's domain roles, handed to the person

### Stage 9
- [ ] T019 `role:` on a `skill:` step; validate; the run as the role; its record

### Stage 10
- [ ] T020 agm's ui pages for roles, definitions and models; start and picker through RPC; the headless check

### Stage 11
- [ ] T021 the glossaries (Q1, Q9, Q18; Q4's absence); the concepts page and agm's README; `dsm validate` green

## Log

### 2027-01-02

- stage 4 moved: roles: is a top-level block of space.yml, not agm.roles (the person: "top key is roles"); agm owns it (roles.schema.yml, package.yml's meta.section.blocks), wsm composes and validates it, wsm section set <space> roles writes it (kernel e8272fcc, b252bee9)
- stage 4 built: agm.roles, the merge over the parents, agm role list|show
  Job basin-roles, kernel bfb02fda (wsm) and df81e109 (agm), not merged: agm.roles in agm's section.schema.yml (identity, agent, harness, model, container; a name or a map for the middle three; access refused), its shape in role-shape.sh, checked by agm __section_check for wsm validate. lib/anfs/tools/agm/role.sh: the merge over the parent spaces by path (maps key by key, a list replaced, a bare string {name}; a parent's role not the child's; coordinator always), agm role list (SPACE ROLE NAME TITLE AGENT HARNESS MODEL CONTAINER SESSION) and agm role show <role> [--space] (each key's space, or default, or the machine's; the agent's skills with the role's; the argv through _agm_model_check, now with the harness's options; problems exit 1). packages/agm/tests/roles.bats 7/7; agm.bats 39/39, models 8/8, agents 8/8, harness 5/5, routines 14/14, hooks 8/8; wsm validate 14/14, section-set 11/11, sections 14/14, repos 11/11 (one new: agm.roles' errors).
  Beside the spec: the block is agm's (agm.roles, a block keyed by its package as beret's routines are), so no roles.schema.yml at properties.roles and it is written with wsm section set <space> agm; no -a on list (every installed space's, --space the list's filter, as agm routine list); wsm validate checks the shape only, the agent, harness, model and effort are agm role show's; container is not checked against pcm (agm does not depend on pcm: stage 7); a home only for the coordinator (its space) until stage 6, SESSION the coordinator's lease holder; the coordinator's harness when no role names one is agm.coordinator.harness's cascade, then the machine's, until stage 8; the default anfs/coordinator is not in the sources yet (stage 8): a warning, not a problem; model's map is {name, effort} (no harness declares model options). Fixed on the way: wsm's schema reader broke on an additionalProperties map (yq's tostring of a map is YAML lines); AM_FOUND unbound when _agm_model_check ran first; agm route's summary shortened so agm -h stays in 40 lines.
- stage 3 built: agm model list|show over the models-dev feed, the lookup
  Job basin-models, kernel 6dabe77f (not merged): agm's lib/anfs/tools/agm/model.sh over `anfs feed row list models-dev --json` alone (--search to narrow, the exact provider and id matched in agm). agm model list [<provider>] [--reasoning] [--harness <h>] [--max-in <usd>] [--all] (MODEL CONTEXT OUTPUT IN_USD OUT_USD CACHE_USD EFFORTS RELEASED HARNESSES; HARNESSES the installed harnesses whose model.providers take it; --harness any harness's, installed or not; deprecated only with --all; no rows: one warning, empty, 0); agm model show <provider>/<id> [--effort] (every field, the feed's loaded_at, each installed harness's argv; not in the feed 1, an effort not the model's 64, a harness lacking the level left out with a warning). _agm_model_find and _agm_model_check for stages 4 and 6 (alias unchecked and silent; no rows or an unreadable feed unchecked with AGM_WARN). packages/agm/tests/models.bats 8/8 (the real anfs, the checkout linked as anfs/kernel, fixtures/models-dev.json loaded by anfs feed refresh); harness.bats 5/5, agents.bats 8/8, agm.bats 39/39.
  Beside the spec: the headers IN $/M, OUT $/M, CACHE $/M are IN_USD, OUT_USD, CACHE_USD (columns.yml's words are upper case joined by _; registry.bats holds it); the models kind (state, noun model) joins agm's meta.kinds for the grammar row; Q17's size-tiered price mark is not built (anfs/model has no tiers); the ui's SDK picks up agm.model.list and agm.model.show at the next regen.
- stage 2 built: harness blocks, the argv function, agm harness show
  Job basin-harness, kernel 8a4cc03f, extensions fceea51 (not merged): meta.harness model, effort, dirs, options (agm's lib/anfs/tools/agm/harness.sh: _agm_pass_check, and _agm_harness_argv for stages 3, 4 and 6); agm harness show prints the block and, with --model, --effort, --dir, --option, the argv or the refusal (64, naming the provider, level, option or value); agm installation validate's RULE block; agm help harnesses and the README. The three packages' blocks, each with a harness.bats running core's agm beside it; kernel packages/agm/tests/harness.bats 5/5, agm.bats 39/39 (its validate test expects the block row).
  Beside the spec: pi's rename is kimi-for-coding: kimi-coding (pi 1.12's own ids; moonshotai is models.dev's and pi's alike, so the spec's moonshotai: moonshot was wrong); opencode's effort is {levels: any}, passed in model.argv's {effort:#}; options claude permissions: skip, auto, accept-edits, plan, opencode permissions: auto (--auto); a dir for a harness with no dirs: is left out with a warning, not refused. Unverified: opencode 2.6.7's top-level --help lists no -m (only opencode run -m); agm session create --model still passes --model itself, not through the block.
- stage 1 built: the agents kind, agent.schema.yml, agm agent list|show|validate
  Job basin-agents, kernel ab0e3d96 (not merged): the agents kind in agm's meta.kinds (anfs catalog list agents, the plural as the catalog takes kinds), agent.schema.yml (the head and skills:; model:, harness:, tools:, runs_in:, sandbox: refused naming the role), agm agent list [--tag] (AGENT SOURCE VERSION TAGS), show (depends in order, each AGENT.md, the select by names) and validate; packages/agm/tests/agents.bats 8/8. Left for later stages: the ROLES column and show --space (stages 4, 5: no roles or record yet), tags in the select (beret stage 10). Shared: TAGS added to core's columns.yml.
- the role's shape settled: identity, agent, harness, model, container
  - The person, 2027-01-02, the role's shape settled ('that is the way to go. Settled.'): space.yml roles: keyed by role; each role has identity: {title, name} (an hrm id later), agent, harness, model (each a name, or a map {name, ...its options}; not [name, {options}] arrays: they would lose inheritance, the person withdrew that), and an optional container (a pcm container: the role runs in it). No runs_in: the coordinator's home is the space; every other role's home is computed, ~/.cache/anfs/organizations/<org>/spaces/<space>/roles/<role>/ (a paths-register entry, filled by agm from the definition). Worktrees are a job's, used by any session from its home. Unset keys fall to the parent space's same role, maps merged over. Q4 (sandbox) answered no: no sandbox value, key or term; the container is what matters.
- models: providers, their lists downloaded and cached
  - The person, 2027-01-02: the space's shape discussed: specialists: keyed by local name, each with agent:, harness:, model: maps (name plus options); asked, not yet answered. Models: not models/<name>/model.yml (hundreds of directories); the resource is the provider (Anthropic, OpenRouter, Moonshot's Kimi...), its model list and options, ideally downloaded from the provider or a public dataset, cached (YAML if converted), with pricing and other metadata for an informed choice. A research agent looks into the sources and the shape first.
- tools deferred; models for open harnesses
  - The person, 2027-01-02: tools deferred (Q7 withdrawn, kiv): a definition has no tools: and the harness blocks no tools: map for now; a specialist gets its harness's tools as today. Models: the person doubts a per-harness models map for open harnesses (OpenCode, pi: hundreds of models); the spec already leaves their models: out and has the organisation map the three classes (Q3).
