---
type: document
kind: research
created_at: "2026-12-28T10:22:20+08:00"
description: "118 commands act on a space and 110 take it by name, but only one reads ANFS_SPACE and none follows flag, environment and directory alike; the directory is read four ways in fifteen copies; one core resolver with the order --space, ANFS_SPACE (one path), the directory, none fixes it"
generated: {by: claude-code, at: "2026-12-28T10:21:07+08:00"}
---

# Research: how every installed tool finds its space, and one rule for all of them

For [pigeon (anfs-0zvi6)](anfs-0zvi6-one-rule-for-the-active-space-in-every.md).

Read and run 2026-12-28, nothing changed. Read: core's `lib/anfs/scope.sh`, `events.sh` (the
space of an event), `paths.sh` (`anfs_space_dir`, `anfs_space_path`), `resolve.sh`, `cli.sh`'s
globals, `verbs`; wsm's `_active_space`, `_space_flag`, `_space_here_installed`, `cmd_path`; dsm's
`_wsm_source`, `_project_of_dir`, `_project_here`; wim's `wim.sh`; agm's `_agm_space`,
`_agm_guard_space`, `_agm_hook_space`, `coordinator.sh`, `message.sh`, `interaction.sh`,
`job.sh` (`_aj_choose_org`, `_aj_item`, `_aj_job_at`); cxm's `context.sh`; vrm's `release.sh`;
rsm's `report.sh`; pmm's `settings.sh` and `project.sh`; pcm's, psm's and ppm's lists; hrm, dvm,
fleet; the extensions' tools (mx, ovm, pim, firstmate, bosun, claude-import, opm, vsm, ventoy,
pikvm, bitwarden); the ui plugins' calls (dsm's and wim's `place.rb`); runtime's dispatch (no
`ANFS_SPACE` set anywhere). Run: every tool's `-h`, and their reading commands against the real
HOME from the scratchpad (outside every space), with and without `ANFS_SPACE=anfs/technical`,
with `--space` or a SPACE argument, from `technical/kernel` (a source link inside the space) and
from the job worktree `organizations/anfs/jobs/shebang/kernel`. This machine has
`ANFS_SCOPE=directory` (its `anfs.local.env`); the shipped default is `all`.

## 1. The inventory

A command counts when it acts on a space, its organisation's things or its store. **Name**: how it
is told the space (a flag, a SPACE argument, a spec); **Env**: `ANFS_SPACE` read; **Dir**: how
the directory is read when nothing is named; **Outside**: whether it works from outside every
space's directory (with the name given); **Should**: whether it should follow the active space.

### Space-scoped tools

| Tool | Commands that act on a space | Name | Env | Dir | Outside | Should |
| --- | --- | --- | --- | --- | --- | --- |
| wsm | 22: `space list\|show\|install\|remove\|create\|cd\|path\|exec`, `file adopt`, `repo list\|install\|push\|move\|show`, `skill list\|show\|install\|remove`, `mcp apply`, `id create`, `policy list`, `event list` | 21: SPEC or `--space SPACES` (a comma list, `all`); `file adopt` by its paths | no (`exec` sets it for CMD) | lists and multi-space actions: scope.sh, only with `ANFS_SCOPE=directory` and the command typed; a bare name: `anfs_scope_name`; `path`, `exec` with none: its own walk, canonical | yes, named | yes |
| dsm | 28: every `doc`, `decision`, `record`, `question`, `notice`, `store`, `validate store`, `git`, `search` command | 28: `--space`, `--repo`, a store's name; `--space` is the store the space reads (its own, else the nearest above) | no | its own: the repo's git common dir (a governed repo or a worktree of one is its store's), a source's tree, then the deepest installed space's directory (its cache) | yes, named | yes |
| wim | 15: `item list\|show\|create\|update\|promote\|verify`, `item log create`, `feature list`, `decision list`, `graph show`, `unit list\|render`, `validate store`, `count`, `git history list` | 15: `--space` or `--repo`, passed to dsm (`count` and `git history` `--repo` only) | no | dsm's | yes, named | yes |
| agm | 21: `session create\|watch`, `coordinator show\|claim\|release`, `guard show\|check\|list`, `skip create\|remove`, `hook show\|run\|list`, `message list\|send\|count`, `interaction create`, `job create`, `mcp list`, `route list` | 16: a SPACE argument (`coordinator show`, `guard show`, `hook show`, `message list`), `--space` (`session watch`, `skip create\|remove`, `hook run`), `--to` (`message send`), the path (`guard check`), every space (the lists, `message count`) | `interaction create` only (its copy of events.sh's rule) | four ways: events.sh's nearest `space.yml` (coordinator, messages, interaction); its own canonical walk (`hook`); its own git-and-directory walk (`guard`); paths.sh's layout for a job's organisation | partly: `session create`, `coordinator claim\|release`, `interaction create` and `job create --item` need the directory | yes |
| cxm | 9: `context list\|show\|path\|create\|gather\|render`, `summary show\|update`, `record list` | 9: SPACE (a path, or a unique last segment) | no | its own: `pwd -P`, the deepest of `wsm ls`'s directories | yes, named | yes |
| rsm | 5: `entry list`, `fact list`, `activity show`, `report run`, `output list` | 5: `--store`, `--space`, `--repo`, passed to `dsm store show` | no | dsm's | yes, named | yes |
| vrm | 4: `release cut\|gate\|freeze\|record` (the release's record in a store) | 4: `--store`, `--space` (an exact match on `dsm store list`'s space), `--repo` | no | its own: `pwd -P` inside a store's tree or repos, else the only store | yes, named | yes |
| hrm | 3: `seat list\|create\|remove` | 3: SPACE (`seat list`: every space) | no | none | yes | yes (named is enough today) |
| dvm | 2: `device invite\|join` (a join's spaces) | 2: the spaces named | no | none | yes | yes |
| mx | 5: `session list\|show\|create\|remove\|attach` (a tmux window per space) | 5: SPACE..., an organisation, `--root` | no | none | yes | yes |
| ovm | 2: `space link\|unlink` (a vault space into a wsm space) | 2: a wsm SPEC | no | its own vault walk (`ovm.yml` up the tree: a vault, not a space) | yes | yes, for the wsm side |
| pim | 2: `deployment list\|show` (deployments in the spaces' repositories) | 0: every space's | no | none | yes | yes: a list narrowed to the active space |

**Totals**: 118 commands; 110 take the space by name; 1 reads `ANFS_SPACE`; 0 follow flag,
environment and directory alike.

### Organisation-scoped (what lives in `organizations/<org>/`, the paths register's)

| Tool | Commands | How the organisation is found | Should |
| --- | --- | --- | --- |
| ppm | `list` | scope.sh's `anfs_scope_org` (`ANFS_SCOPE=directory`, the command typed), `--all` | follow the active space's organisation |
| psm | `list` | the same | the same |
| pcm | `list` | the same; the containers' own scoping is goat's (anfs-4s9vo) | the same |
| pmm | `create`, `list` and every machine command | `mach_place`: the project's directory (`pmm.yml` up the tree), a job's `machines/`, paths.sh's `anfs_space_path`, else `PMM_ORG` (a test hook), else the person's own organisation | the active space's organisation |
| agm | `job create` (and the job's every command by its name) | `_aj_choose_org`: paths.sh's layout for the directory, a job's directory, the repos' sources, else the person's own | the active space's organisation; the job records its space |
| fleet | `node list\|show` | an ORGANIZATION argument, else this machine's fleet's | named is enough |

### Machine- or person-scoped (rightly not space-aware)

ppm's installs and removes (a machine's packages; `--by space:<id>` is a claim, not a scope), stm
(stacks applied to a target), tsm (this node on the tailnet), vsm (the person's vaults and
secrets), iso, ventoy, pikvm, rpi-imager (media and hardware), bitwarden, opm, ssh-key,
git-account, gem-local (the person's accounts and keys), anfs's `source`, `organization` and
`path` (the machine's list), `anfs event list` (every space, or a SPEC). Each has a why: what it
acts on belongs to the machine or the person, never to one space.

### The ui's RPC

The plugins pass the space as a param (`dsm.store.show(space:)`, `wsm.space.list` with `space`,
wim's place pages); anfsd runs a method in its own directory, which is in no space, with no
`ANFS_SPACE`. So a method is aimed only by its params: `agm.coordinator.claim|release` and
`agm.session.create`, which only the directory aims, cannot be aimed at a space over RPC.

## 2. What was run

From the scratchpad (outside every space):

| Command | Plain | `ANFS_SPACE=anfs/technical` | Named |
| --- | --- | --- | --- |
| `wim list` | not a document store | not a document store | `--space anfs/technical`: ok |
| `dsm list`, `dsm store show` | not a document store | the same | `--space`, a store's name: ok |
| `dsm show anfs-pdmzq`, `wim show nozzle` | not a document store | the same | (an id's prefix is not used) |
| `dsm notice list` | which space asks (`--space`) | the same | `--space`: no register (below) |
| `rsm entry list` | which store? | the same | `--space`: ok |
| `agm coordinator show` | not inside a space | the same | `anfs/technical`: ok |
| `agm hook show` | in no installed space | the same | `anfs/technical`: ok |
| `agm message list` | no space at . | the same | `anfs/technical`: ok |
| `agm guard show` | in no installed space | the same | `anfs/technical`: "no installed space" (the guard's stale cache, below) |
| `wsm path` | not inside an installed space | the same | (a QUERY: ok) |
| `wsm repo ls` | every space's | every space's | SPEC: ok |
| `psm ls`, `vrm list` | the machine's | the same | `--space`: unknown option (not space-scoped) |

From `technical/kernel` (the source link `kernel`, inside the space): `wsm ls` and `agm
coordinator show` say anfs/technical; `wim list` works (kernel is a governed repo); `wsm path`
("not inside an installed space"), `wsm exec -n` ("nothing to enter"), `agm hook show` and `cxm
context show` find no space: they compare canonical paths, and the link's target is in
`sources/`.

From the job worktree `organizations/anfs/jobs/shebang/kernel`: `wim list` works (by git);
`wsm ls` scopes to the organisation (`anfs and below`); `agm coordinator show` fails; an event
there finds no `space.yml` above and goes to the machine scope (by the code).

The coordinator's case (2026-12-28): `agm job create --item anfs-todoh --name x anfs/kernel` from
`~` fails, "no item anfs-todoh here: dsm: ~ is not a document store": `_aj_item` runs `wim show
<ref> --json` in the current directory, and nothing passes the space or reads the id's prefix,
though the repo argument names the organisation.

## 3. Where the resolution lives

**Core (three):**

1. `events.sh`: `anfs_event_space_at <dir>` (the nearest `space.yml` at or above, the logical
   path, then `_anfs_ev_path_of`: installed, a source's `spaces/`, through links) and
   `anfs_event_space_named <path>`; `_anfs_event_log`'s order: `--at DIR`, else `ANFS_SPACE`, else
   the current directory, else the machine scope. The only reader of `ANFS_SPACE`.
2. `paths.sh`: `anfs_space_path <dir>` (a directory under `organizations/<org>/spaces/` to its
   path, by the layout, no `space.yml` read) and `anfs_space_dir <path>`.
3. `scope.sh` (ridge): `anfs_scope_at` (the organisation and the space, on events.sh), gated by
   `_anfs_scope_on` (`ANFS_SCOPE=directory`, `ANFS_SCOPE_RUN`: only the command typed),
   `anfs_scope_name` (a bare name from the directory's walk), `anfs_scope_org` (a list's
   organisation and its stderr line).

**In tools (twelve copies):**

| Tool | Copy | What it does differently |
| --- | --- | --- |
| wsm | `_space_here_installed` | canonical PWD, the deepest installed space; no `space.yml` walk |
| wsm | `cmd_path`'s own loop | the same again, inline |
| dsm | `_project_of_dir`, `_project_here` | git common dir first, then a source's tree, then the deepest installed space from its cache |
| dsm | `_wsm_source` | `--space`/`--repo` to a store, through wsm's lists |
| agm | `_agm_guard_space` | git common dir, then the deepest installed directory (its own cache) |
| agm | `_agm_hook_space` | `pwd -P` both sides, the deepest |
| agm | `interaction.sh` | events.sh's `ANFS_SPACE`-then-directory order, copied |
| agm | `_aj_choose_org` | paths.sh's layout, a job's directory, the repos, the person's own organisation |
| cxm | `_cx_space_find` | `pwd -P`, the deepest of `wsm ls`; a bare name by its last segment |
| vrm | `_vr_store` | `pwd -P` inside a store's tree or repos, else the only store; `--space` an exact match |
| pmm | `mach_place`, `pmm_org` | the project's directory, a job's, paths.sh, `PMM_ORG`, the person's |
| mx | its own name matching | ids, organisations and `--name` against `wsm ls --space all` |

wsm's `_active_space` and agm's `_agm_space` and `_co_space` are built on core's and are not
counted. So: **three in core, twelve in tools, four ways of reading the directory** (git, the
logical walk to `space.yml`, the canonical deepest directory, the layout), and one opt-in setting
(`ANFS_SCOPE`) that only wsm's, ppm's, psm's and pcm's lists obey.

## 4. The rule, and the options where they are real

**One resolver in core.** scope.sh grows `anfs_active_space [--space VALUE] [--for one|list]`:
into `ANFS_ACTIVE_SPACE` (the path), `ANFS_ACTIVE_ORG`, `ANFS_ACTIVE_SID`, `ANFS_ACTIVE_DIR` and
`ANFS_ACTIVE_FROM` (`flag`, `environment`, `directory`, `none`), and the stderr line when it came
from the environment or the directory and a list was narrowed. events.sh's choice of a space and
every tool copy above call it; dsm keeps only "this space's store" and "this governed repo's
store". The command line's `--space` comes from one cli.sh option a command declares, so its help
and its RPC param are the same everywhere.

**The order: flag, environment, directory, none.** A configured default (`ANFS_SPACE_DEFAULT` in
anfs.env) was weighed and left out: a machine default makes a write land in a space from anywhere
without a sign, and a person who wants one exports `ANFS_SPACE` in their shell profile, which is
the same thing in a place they chose.

**Environment against directory** is the real choice (Q3). Environment first: an agent's job pins
it (Q11) and it stays pinned while it reads another space's files; kubectl's context and
`AWS_PROFILE` work this way. Directory first: what you see is what you act on, git's and direnv's
way, and the environment is only the answer outside every space. The proposal takes the first, and
says so in a line whenever the two differ, so a person is never surprised silently.

**The variables** (Q4):

| | Set it | Read it | Risk |
| --- | --- | --- | --- |
| a: `ANFS_SPACE` = a path (`anfs`, `anfs/technical`) | one export | the organisation is the first segment | none: one value |
| b: `ANFS_ORGANIZATION` + `ANFS_SPACE` (`technical`) + a full path, derived | two exports, or the full one | three to keep in step | two of three disagree; `ANFS_SPACE` changes meaning |
| c: `ANFS_ORGANIZATION` + `ANFS_SPACE` (the full path) | one or two exports | the organisation derived, a mismatch refused | a refused mismatch to explain |

(a) does what the person asked ("set the organisation, or the organisation and space, in one
go": `ANFS_SPACE=anfs` is the organisation, its root space and below, as nozzle's active space
already reads it), keeps the variable `wsm exec` and the event log use, and needs no rule for
disagreement. The organisation needs no variable of its own because every space path starts with
it; an organisation with no spaces still has its name as a path (wsm's `SCOPE_EMPTY`).

**Lists and children.** ridge's rule stays: a tool another tool runs (`wsm ls --json` under dsm)
is never narrowed, so no program is handed part of a list; a named space (flag or environment)
narrows the typed command's lists whatever `ANFS_SCOPE` says; `ANFS_SCOPE` governs only whether
the directory narrows them. A command that acts on one space follows `ANFS_SPACE` in any process,
as an event does now: that is what makes a job's pin reach `wim show` under `agm job create`.

**The directory, one walk.** The logical path first (`$PWD`: a source link inside a space is in
that space), then the canonical; the nearest `space.yml`; a job's worktree is its job's space (its
`.job.yml`). dsm's git lookup stays as the store step after the space is known.

**A record id carries its store.** `anfs-` names the anfs store in `dsm store list`; dsm reads an
id with a known prefix from its store before it needs an active space. That alone fixes the
coordinator's `agm job create --item` case; Q11's pin fixes the rest of a job's commands.

**Organisation-level commands** (jobs, machines, containers, a fleet) take the active space's
first segment; `--organization ORG` where a command must be told one (`organization` is the CLI's
spelling: `anfs organization`). pmm's `PMM_ORG` test hook becomes `ANFS_SPACE` in its tests.

**Jobs.** `.job.yml` holds `org`, `item`, `repos` today, no space. The job records `space:` when
made (the active space; with `--item`, the space of the item's store), and `agm job env`, `agm
job run`, the sandbox's shell hook and a headless session export `ANFS_SPACE`.

**RPC.** The runner clears `ANFS_SPACE` and runs every method outside every space, so the resolver
yields none unless the params name one; `agm.coordinator.claim|release` and `agm.session.create`
gain a `space` param. The ui already passes it everywhere it reads.

**Declared scope.** `package.yml` says `space`, `organization` or `machine` (with `why:` for
machine) under a key named by Q14's word; `anfs tool validate` checks that a space-scoped tool's
commands that act on a space declare cli.sh's `--space`, and that a machine-scoped one has a why.

## 5. The words (for domain-modeling, settled nothing)

- **space-aware**: a tool or command that takes the active space by this rule; the word for one
  that is rightly not (organisation-scoped, machine-scoped). The consumers' glossary already has
  **active space** (nozzle); "space-aware" would be the developers'.
- **The name of `anfs/technical`**: the code calls it a space's path (`wsm path`, events'
  `spacepath`, `anfs_space_path`); dsm's, wim's, rsm's and vrm's help call it an id (`--space
  id`); the developers' glossary's **space id** is the ten-character `id:` in `space.yml`. The
  variable's value and `--space`'s placeholder need one word.
- **scope** is taken: the developers' glossary's event subject token, and `ANFS_SCOPE` the
  directory setting; the declared-scope key should not reuse it without the session's say.

## 6. Found on the way

- **agm's guard covers nothing on this machine now.** `~/.cache/anfs/tools/agm/guard.tsv`, written
  2026-12-28 09:49, has its header and watched paths and no `#s` line: `agm guard ls` prints
  nothing and `agm guard check` exits 0 for every path, the default branches included. The same
  discovery into another cache directory (`AGM_CACHE_HOME`) lists every space, `anfs/technical
  block`. `_agm_wsm_spaces_json` turns a failed `wsm ls --space all --json` into `[]`, and
  `_ag_fresh` keeps that until a watched path changes. Left as found.
- **No register for anfs/technical.** `dsm notice list` there: "its tree's top has no document
  store": the root space `anfs` (`organizations/anfs/spaces`) declares no `dsm.stores`; the store
  is anfs/technical's.
