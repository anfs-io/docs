---
type: item
id: anfs-gptfs
title: "One command grammar for every tool: REST methods, standard actions, alike in CLI, RPC, ui and bus"
kind: plan
state: ready
unit_id: cwhv6gnfe2
created_at: "2026-12-24T11:02:18+08:00"
generated: {by: claude-code, at: "2026-12-24T10:52:28+08:00"}
needs: person
name: cowbell
---

# One command grammar for every tool: REST methods, standard actions, alike in CLI, RPC, ui and bus

The standard grammar of every anfs tool's commands, as the person asked (2026-12-25), and the
renames it implies. No code changed: the renames are their own jobs once the questions are
answered. Every tool's commands (806 methods in 34 tools, from their declarations), their RPC
names, the ui's URLs, the bus's events, every inconsistency and the actions' output:
[the research](anfs-gptfs-one-command-grammar-for-every-tool-rest.research.md).

**Decided:** (the person, 2026-12-25) the principles: REST for what is RESTful (resources and
their standard methods); actions that are not CRUD (install, apply, up, down, validate, git
diff...) are outside REST but standardised across tools, the same action with the same name and
shape everywhere; not religious about it; the CLI has its own standards, formal long names with
standard short aliases (`list` and `ls`, `remove` and `rm`), declared once in core's cli.sh, not
per tool (these are part of the grammar, not the compatibility aliases "no aliases" forbids);
`index` is left alone (dsm's search index, anfs-qf7y4).

**Decided:** (the person, 2026-12-25) `implode` is a standard action: each tool that puts things
on the machine has its own `<tool> implode` (wsm, psm, pcm, pmm, ppm, ...), with `-n`, and `anfs
implode` composes them, as `anfs validate` composes the tools' validate. No remote form: `anfs
implode --host` is dropped (a fleet runs it over ssh, as Ansible would).

## The standard

### The shape

```
<tool> [<noun>] <verb> [<id>...] [<field>=<value>...] [flags] [-- <passed on>]
```

- One noun (Q28): a method is `<tool>.<noun>.<verb>`, never deeper. A tool under the anfs
  umbrella (`anfs ui`, `anfs bus`, `anfs tool`, `anfs callback`) counts as the tool (`anfs ui
  plugin list` is `anfs.ui.plugin.list`); the standard git family (`git history list|show`,
  `git status|diff|check`, dsm's `git branch list`) is exempt.
- Every command ends in a verb: a standard method or an action in core's verbs file. A noun
  alone is never a command (`dsm doc` is `dsm doc list`).
- A noun is singular, the noun of a kind its package declares (`meta.kinds[].noun`); its
  collection, the kind's `name`, is the plural the ui and the toolkit use.
- The tool's first kind's noun is implicit at its top level, on the command line only: `ppm
  install` is `ppm package install`, `wim list` is `wim item list` (Q3). A verb that acts on the
  tool's whole domain keeps no implied noun (`dsm search`, `wim count`, `fleet join`: Q27).
- A resource inside another is a noun of its own, named for itself; its parent is its first
  argument or a flag (Q28): `wim log create <item> <text>`, `pmm snapshot list <machine>`, `agm
  worktree create <repo...> [--job <job>]` (the job the current directory's by default).

### The standard methods

| Method | Typed | Grant | Arguments | RPC | ui | Event |
| --- | --- | --- | --- | --- | --- | --- |
| `list` | `ls` | read | `[pattern...]`, the list's filters | `<tool>.<noun>.list` | GET `/<collection>` | none |
| `show` | | read | `<id>` | `<tool>.<noun>.show` | GET `/<collection>/<id>` | none |
| `create` | `new` | write | `<name>` or `<title>`, `--from FILE` | `<tool>.<noun>.create` | POST `/<collection>` | `<noun>.created` |
| `update` | `set` | write | `<id> <field>=<value>...` | `<tool>.<noun>.update` | PATCH `/<collection>/<id>` | `<noun>.updated` |
| `remove` | `rm` | write | `<id>...`, `-y`, `-n` | `<tool>.<noun>.remove` | DELETE `/<collection>/<id>` | `<noun>.removed` |

`show` has no short form (it is short). `get`, `add`, `delete`, `destroy`, `info`, `edit` are not
methods: `add` is `create`, `get` and `info` are `show`, `delete` is `remove`; `destroy` and `edit`
are actions of their own (below). A list is always through table.sh, a show through detail.sh
(the anfs-tool skill), so their `--json` needs no more rules.

### The standard actions

An action is a verb with one meaning everywhere, declared once in core's verbs file
(`lib/anfs/verbs`) with its grant, whether it takes `-n` (every action that changes the machine
does: anfs-d955c), its inverse and its event's past tense. A command is `[<noun>] <action>
[<id>...]`; its RPC
`<tool>.<noun>.<action>`; its ui POST `/<collection>/<id>/<action>` (the kit's `kind_writes`
already); its event `<noun>.<past>`.

| Action | Meaning | Grant | `-n` | Inverse | Event |
| --- | --- | --- | --- | --- | --- |
| `install` | put a resource from a source on this machine, claimed (`--by`) | write | yes | `remove` | `installed` |
| `upgrade` | newer versions of what is installed | write | yes | | `upgraded` |
| `prune` | remove what nothing claims any more | write | yes | | `pruned` |
| `implode` | remove everything the tool put here; `anfs implode` composes the tools' (decided) | write | yes | | `imploded` |
| `pull`, `push` | bring content from its remote, send it there | write | yes | | `pulled`, `pushed` |
| `apply` | make what is here (or live) match what is declared; `-n` is its plan | write | yes | `destroy` | `applied` |
| `destroy` | take down what apply made; the definition stays | write | yes | `apply` | `destroyed` |
| `up`, `down`, `restart` | bring a running thing up, down, both | write | yes | each other | `started`, `stopped`, `restarted` |
| `move` (`mv`), `copy` (`cp`) | to another source or place | write | yes | | `moved`, `copied` |
| `adopt` | take an existing thing under the tool's management | write | yes | | `adopted` |
| `migrate` | rewrite its records to the current format | write | yes | | `migrated` |
| `setup` | prepare this machine for the tool | write | yes | | |
| `init` | make the current directory one of its things (a starter file) | write | yes | | |
| `build`, `import`, `export` | an artifact from its definition; into or out of a file | write | | | `built` ... |
| `render` | write generated text from records | write | yes | | `rendered` |
| `run` | run what is declared: a one-off instance, hooks, a report's entry | write | | | |
| `exec` | run a given command in an existing thing (`-- <cmd>`) | write | | | |
| `dispatch`, `send` | hand an event to its rule's run; a message to a session | write | `dispatch` | | `dispatched`, `sent` |
| `test` | exercise a live thing (anfs-g2buy) | write | | | `tested` |
| `join`/`leave`, `lock`/`unlock`, `login`/`logout`, `connect`/`disconnect`, `claim`/`release`, `approve`/`refuse`, `revoke` | pairs: each the other's inverse | write | yes | the pair | past tense |
| `validate` | is it right (anfs-g2buy's family), last as every verb: `<tool> <kind> validate`, `config validate`, `installation validate`; `<tool> validate` the first kind's (Q23 b) | read | | | |
| `check` | a verdict on what is about to happen (`git check <hook>`, `agm guard check`, `agm route check <event>`) | read | | | |
| `status` | how a running thing is now | read | | | |
| `logs`, `ps` | a thing's output; its running instances | read (`logs -f`: write) | | | |
| `search`, `count`, `wait` | records matching words; what waits, counted; block until it happens | read | | | |
| `path` | its directory | read | | | |
| `cd`, `shell`, `attach`, `edit` | the shell's cd; an interactive shell in it; a terminal on a session; its definition in $EDITOR | terminal | | | |

A tool's own verbs (the domain's: dsm's `ask`, `notice post|respond|finalize|withdraw`; wim's
`promote`, `verify`; `answer` is standard, dsm's and agm's; vrm's `cut`, `gate`, `freeze`, `record`; cxm's `gather`;
cim's `discover`, `define`, `prepare`, `enroll`, `use`; agm's `merge`, `watch`; vsm's `stamp`;
opm's `rotate`; pcm's and pmm's `reset`, `bind`/`unbind`, `resize`; ovm's `link`/`unlink`; ppm's
`protect`/`unprotect`) are in the verbs file too, marked as one tool's, with their meaning.

**The rule for adding one:** a verb is added to the verbs file, in core, before a command uses it:
its meaning in one line, its grant, `-n`, its inverse and past tense. First look for one that
means the same (the file's lines); a verb that would mean what one there means is that one.
A tool's own verb becomes standard when a second tool wants it, under the same line. A word new
to the glossaries goes through the domain-modeling skill.

### Nesting

One noun deep (Q28): a resource inside another is a noun of its own, named for itself, never a
sub-noun under its parent.
- Its methods take the parent as the first argument or a flag: `wim log create <item> <text>`
  (RPC `wim.log.create`, Q36), `pmm snapshot list <machine>`, `hrm seat create <space> <role>
  <person>`, `agm worktree create <repo...> [--job <job>]` (Q24), `agm sandbox show [--job
  <job>]` (Q31). Its event is its own noun's (`log.created`), the parent its subject.
- The parent's flag defaults to the current directory's where there is one (a job's worktree).
- A noun that reads badly bare at the tool's top level is named for what it is, not nested:
  `anfs subscription` (a subscription is only ever to notifications, Q34), `agm coordinator`
  (every space has one, Q32), `agm route` (Q25).
- Exempt: the umbrella tools under anfs, counted as the tool (`anfs.ui.plugin.list`), and the
  standard git family (`<tool>.git.history.list`, `dsm.git.branch.list`).

### One grammar across the four layers

The CLI's words, joined by dots with the implicit noun filled in, are the RPC method (dashes as
`_`); the noun's collection is the URL; the noun and the verb's past tense the event. Mechanical
both ways, so the SDK's names, the ui's routes and the bus's subjects are never chosen twice:

| CLI | RPC | ui | Event (bus subject) |
| --- | --- | --- | --- |
| `ppm list` | `ppm.package.list` | GET `/<org>/packages` | |
| `ppm install jq` | `ppm.package.install` | POST `/packages/jq/install` | `package.installed` (`anfs.machine.anfs.package.installed`) |
| `wim update anfs-x state=done` | `wim.item.update` | PATCH `/items/anfs-x` | `item.updated` |
| `wim log create anfs-x "..."` | `wim.log.create` | POST `/items/anfs-x/log` | `log.created` |
| `agm worktree create sdk` | `agm.worktree.create` | POST `/worktrees` | `worktree.created` |
| `pcm up postgres` | `pcm.container.up` | POST `/containers/postgres/up` | `container.started` (anfsd's follower) |
| `wsm repo push acme` | `wsm.repo.push` | POST `/repos/acme/push` | `repo.pushed` |
| `anfs bus up` | `anfs.bus.up` | | `bus.started` |

A tool that is a door's sub-tool is named with its door: `anfs ui`, never `anfs-ui` (methods
`anfs.ui.*`, as `anfs.bus.*`).

### What stays outside the grammar

`help`, `completion`, the plumbing (`__schema`, `__argv`, `__grant`, undeclared `__<name>`, and a
service's entry point: `bitwarden __agent`), `anfs rpc` (the API itself: `rpc.` is kept for
`rpc.discover` alone; the API's other methods are anfs's nouns, `anfs.version.show` and a
detached call's `anfs.call.create|show`, Q29, Q30), `dsm index` (decided),
the git group (anfs-0iq1y's, a group of every tool with records), `anfs shell init` and `env`
(what a shell evals, the convention shells share: `agm job env`, `cim site env`), and a wrapper
named for the CLI it wraps, its words passed on (`anfs bus nats`, `tsm status`).

### How `anfs tool validate` holds it

anfs-g2buy renames `anfs tool check` to `anfs tool validate`; its new `grammar` row fails:

- a command whose last word is no method or verb of the verbs file (a noun alone);
- a verb before its noun (`validate <kind>` too: Q23 b), or a noun its package declares nowhere
  (Q8);
- a second noun (Q28), outside the umbrella tools and the git family;
- `--alias` in a declaration (the short forms come from the verbs file);
- `--grant` in a declaration (the verb gives it): a list, show, path, logs, status or validate
  declared a write cannot happen;
- an action the verbs file says takes `-n` without it (anfs-d955c's rule, read from the file);
- an argument's name that is not `[a-z][a-z0-9_-]*` (wsm run's `"__ cmd"`);
- an event type emitted (`anfs_event_log`) whose verb is not the command's in the past tense;
- a plan or a run's rows not in the plan shape (next).

### The plan shape: one row shape for every action

Today (the research, section 7): of the 59 actions with `-n`, 7 plans are tables, 11 rows from
the helpers, 41 free text; their `--json` is 5 table arrays, 6 hand-built objects, 30 JSON Lines
(9 of them with rows) and 18 broken (text on stdout); 9 real runs print the plan's rows. The two
rules disagree (the anfs-tool skill: silent on success, as mv; AGENTS.md's Messages: an item per
thing and a summary), and `anfs tool validate` runs `-n --json` without arguments, so every broken
one passes (tool.sh:874-876).

The proposal (Q11 to Q17), the validate family's shape (anfs-g2buy: THING RULE STATUS DETAIL)
with the change where validate has its rule:

```
THING            CHANGE  STATUS   DETAIL
anfs/jq          remove  plan     nothing else asks for it
~/.local/bin/jq  remove  plan     its link
brew:jq          remove  plan     installed by ppm; autoremove takes oniguruma
anfs/git         keep    plan     asked for by stack:dev
Would remove 1 package, keep 1; nothing is changed (-n)
next: ppm remove jq
```

- A row per thing: THING (the record, `<org>/<name>`, a path, `brew:<formula>`), CHANGE
  (`create`, `update`, `remove`, `keep`, `skip`, `run` for a step), STATUS (`plan` in a plan;
  `done`, `failed`, `refused` in a run; `refused` in a plan too: in the way), DETAIL (why).
  `--json` adds `tool`, `kind`, `parent` (the row a composed action's row is under) and `undo`
  (the command that puts it back).
- A plan is the run's rows with STATUS `plan`: the run prints the same rows as it does each
  (`done`), so `diff <(x -n --json) <(x --json)` shows only the statuses.
- `--json`, plan or run: JSON Lines from the helpers, a row each, then the summary and the next;
  never a hand-built object.
- A composed action (anfs implode, stm remove, pcm remove's ppm, anfs upgrade's ppm upgrade)
  calls each tool with `-n --json` or `--json` and re-emits its rows with `tool` and `parent`,
  shown nested on a terminal; never `== <tool>` text passed through.
- One library (log.sh's row, table.sh's columns) prints the rows, the footer, the summary, the
  next; the plan before every question; the exit codes below.

## Landing order

The review's (2026-12-27, [the review](anfs-gptfs-one-command-grammar-for-every-tool-rest.review.md),
section 6). Each step is one job, merged with the SDK regenerated and the ui and fleet-ui vendored
again. S under a day's agent run, M one job with callers in several repos, L several jobs.

- [x] 1. The item's text against the decisions through Q36 (this section and the standard
  above). Docs only. S.
- [x] 2. The grammar branches rebuilt on main: kernel 167f8da1 (fleet), d7fbec62 (`answer`
  standard) and fd94a6ee's stm part; 2b425bed dropped (step 3 redoes it); sdk 8761c91's ui-kit
  Stacks kind, the `stm` override dropped. S.
- [x] 3. agm's grammar job: `job create`; `agm worktree create|list|remove` (Q24); `agm sandbox
  show|remove` (Q31); `agm coordinator claim|release|show` (Q32, with extensions bosun, claude,
  herdr and the docs); `agm route list|check` (Q25's commands; `agm.dispatch.dispatch` goes).
  New kinds: worktrees, coordinators. M. Landed (2026-12-27): kernel afd55f2e, extensions 088b38f,
  anfs 5ae7076; the sandbox (Q31) kernel aabf3fc2 and extensions 33dafcf since, on main.
- [x] 4. The routes' home (Q25 as Q33 b settles it): dispatch routes in `agm.routes`, notify
  routes stay anfsd's (`anfsd.routes`, or `anfsd.notify`); runtime's space parsing, the agm and
  anfsd block schemas, a `wsm migrate` step, this space's space.yml, dashboard-app.md. anfsd
  rebuilt and restarted (the person's step). M. Landed (2026-12-28): kernel 46d9ce39, runtime
  57b4158, events 145514c, anfs e75637f; anfsd rebuilt and restarted.
- [x] 5. One-noun leftovers: `dsm question list|show` (`dsm.question.*`, Q28), `wim log create`
  (`wim.log.create`, Q36), the dsm and wim ui plugins, then the testbed hand-back. S. Landed
  (kernel a7cd378a, e08c94a6); the testbed hand-back is cnfs's to make (in the log).
- [x] 6. The API's own: `anfs.version.show`, `anfs.call.create|show` (Q29, Q30; kernel
  `distro/bin/anfs`; the SDK's client, fake and tests; the ui's About and Restart; the ui-kit;
  runtime's tests), shipped with the SDK in one release. M. Landed with step 7 (2026-12-28): kernel
  ea0506d2, 55cb61dc, dca115cc; sdk bf3eeb2, tagged v0.52.0-dev.2 locally (not pushed); runtime
  4447bd0; the ui restarted.
- [x] 7. `anfs notification send|show` and `anfs subscription list|create|remove` (Q34, in place
  of 2026-12-24's sub-nouns), the ui's notifications, anfsd's `anfs notify send` (runtime), the
  routes' `notify:`. M. Landed (2026-12-28): kernel ea0506d2, runtime bfa5dc2, anfs 0be1dfe; anfsd
  rebuilt and restarted; the routes' `notify: person` key unchanged.
- [x] 8. Q23 b's validate order across the 15 tools (`<tool> <kind> validate`, `config validate`,
  `installation validate`), the git hook runner, `anfs validate`, the release gate, docs and
  skills, and the SDK generator's `validate_`. Done last and alone: it touches every tool's help.
  L. Landed (2026-12-28): kernel a1910495, 93995329, 18bc8fa1, the version f033b174 and the
  vendored SDK 85526755; extensions 6c3592f; anfs bfe8408; sdk f651288, tagged v0.52.0-dev.3
  locally (not pushed); the ui restarted.
**Needs the person:** the push of steps 6 to 8 (2026-12-28): sdk `main` (f651288) and its tags
`v0.52.0-dev.2` and `v0.52.0-dev.3`; kernel `main` (18bc8fa1); extensions `main` (6c3592f);
runtime `main` (63547c1); anfs/anfs `main` (bfe8408). Rec: push them (`anfs source push` for
kernel, extensions and anfs; `git push origin main v0.52.0-dev.2 v0.52.0-dev.3` in sdk, `git push
origin main` in runtime); the gems stay unpublished until vrm's plugin.
- [ ] 9. The remaining tools' jobs of "The renames" (extensions: pim, cim, ovm, vsm, opm and the
  small ones), the events' renames, and core's last job (refuse `--alias`/`--grant read`,
  `CLI_NOUN` default, the grammar row's event, `-n` fixture and one-noun checks). L. So far
  (2026-12-28): the events' renames (events 294af8f, runtime 72cfc02, kernel to 409b27fd, anfsd
  restarted); the grammar row's one-noun and event checks (kernel 8b5d4e35); the extensions
  tools' jobs, each logged below as it lands. Left: cim's job (its suites never run on macOS: a
  Linux host's), Q13's `-n` fixture run (no fixture format yet), and the refusals below.
**Needs the person:** (1) cli.sh refusing `--alias` and `--grant read` at load, and `CLI_NOUN`
defaulting to the first kind's noun, would break what is live: cnfs's `cnfs` (5 `--alias`),
rjayroach's `pjm`, cim (not done), and agm, fleet and anfs ui, whose `cmd_` functions are named
without an implicit noun. Rec: hold both until those tools' jobs land (cnfs and rjayroach by
their spaces), then land them in one core commit. (2) Three event types are no verb's past tense,
so the grammar row's event check fails their tools: `session.input` (decided 2026-12-24),
`message.delivered` (no `deliver` verb), `space.completed` (wsm exec's). Rec: add `deliver`
(past `delivered`) to lib/anfs/verbs; rename `space.completed` to `space.installed` (entering
does what wsm install does); `session.input` to `session.sent` (agm session send's verb) or keep
it and the row names it. (3) Q13's fixture run: where a package says what to run each `-n`
with. Rec: `tests/dry-run.tsv` in the package (a command and its arguments a line), run by the
dry-run row in its temp HOME.
**Needs the person:** bitwarden's job (2026-12-28), done on its branch and not merged: the
installed `~/Library/LaunchAgents/io.anfs.bitwarden.plist` runs `bitwarden agent`, which the job
renames `__agent` (its service argv in lib/bitwarden/session.sh). extensions is linked, so a merge
is live at once: the next start of the service (a login, a restart) would run a command that is
gone, and no agent would end a session at its timeout. Branch `cowbell-bitwarden` (extensions
b5798e2, job cowbell-bitwarden: bitwarden.bats 19/19, vsm-plugin.bats 14/14, validate grammar
ok). Rec: merge it (`git merge --ff-only cowbell-bitwarden` in extensions, after a rebase onto
main), then at once `ppm install -r bitwarden` (its post_install writes the plist again with
`__agent` and reloads the service; the session it holds is locked when it stops), then `agm job
remove cowbell-bitwarden -y`.

## The renames

One job a tool, each deleting the old names (no compatibility aliases), and each doing its tool's
anfs-g2buy rows in the same job (marked g2buy; anfs-0iq1y's `vrm bump` too); `ls`, `rm`, `new`,
`set`, `mv` and `cp` come from cli.sh, so a rename to `create` or `update` is typed as before.
Core first, in one release, then the SDK and the ui, then the tools. 172 renames in 31 tools,
19 of them anfs-g2buy's; 12 core changes; 10 event types. What is left is in the steps (Landing
order, above); a line marked done landed in its tool's job (the log).

Superseded since, read with the decisions: every `validate <kind>`, `validate config` and
`validate installed` below is `<kind> validate`, `config validate`, `installation validate`
(Q23 b, step 8), the ones marked done included; dsm's item commands are wim's (anfs-rp3dk);
nothing is two nouns deep (Q28).

Core (kernel `distro/lib/anfs`, then `sdk`, `containers/ui`, `events`):

- done: cli.sh: the short forms declared once (`list` `ls`, `remove` `rm`, `create` `new`,
  `update` `set`, `move` `mv`, `copy` `cp`), shown in help and completion from the verb.
  To do (step 9): `--alias` refused in a declaration.
- done: cli.sh: the verbs file (`lib/anfs/verbs`, one line each: name, method or action, grant,
  `-n`, inverse, past tense, meaning, standard or one tool's); `cli_cmd` takes the grant from its
  last word's verb. To do (step 9): `--grant` refused (`--grant-write-if` stays: logs `-f`).
- done: cli.sh: the first kind's noun implicit (`CLI_NOUN`: the declaration `cli_cmd "item list"`,
  typed `wim list`); methods.sh names the method in full (Q3). To do (step 9): `CLI_NOUN` defaults
  to the package's first `meta.kinds` noun.
- done: cli.sh: an `--arg` spec checked (`[a-z][a-z0-9_-]*`, `[]`, `...`), refused otherwise.
- done: cli.sh: the git group only in a tool whose package declares `meta.kinds`, never in a
  door's sub-tool.
- done: cli.sh: the config group `config list|show|update|remove` (typed `config ls`, `config set
  NAME=VALUE`) (Q7).
- done: log.sh, table.sh: the plan shape, one library for every action's plan and run (Q11-Q13).
- done: tool.sh: `anfs tool validate`'s `grammar` row. To do (step 9): its event check, Q13's
  fixture run of each `-n`, and Q28's one noun.
- done: anfs: the doors' tool-name aliases go (`anfs ppm` ... `anfs wsm`); `anfs ui` (`CLI_TOOL`).
- done (step 6), the API's own (Q29, Q30): `anfs.version` → `anfs.version.show`; `anfs.detach` →
  `anfs.call.create`, `anfs.detached` → `anfs.call.show` (list and remove later); `rpc.` stays for
  `rpc.discover` alone.
- sdk: `bin/export-schema && bin/generate` after core, then after each tool's job.
- ui: the row verbs and the PATCH fields follow (the kinds' `subjects:`, DsmUi's WRITES, agm's
  state).
- events (REGISTRY.md and the emitters): `notice.final` → `notice.finalized` (done, dsm's job),
  `notify.test` → `bus.tested`, `agent.message` → `session.input` (decided 2026-12-24; never
  `message.sent`, which is a note to a space's coordinator and, since pocket, notifies the
  person's phone), `agent.delivered` → `message.delivered`, `source.updated` → `source.pulled`,
  `guard.skipped` → `skip.created` (and `skip.removed`; done, agm's job),
  `organization.added|changed` and `source.added|changed` → `.created|.updated`; `report.*` per
  Q8.

The tools, in the order their users meet them (kernel, then extensions):

- anfs (13), done but the events: `organization add` → `organization create`; `organization set`
  → `organization update`; `source add` → `source create`; `source set` → `source update`; `source
  update` → `source pull`; `catalog kinds` → `kind list`; `log` → `logs`; `anfs bug` and `event
  validate` gone before their renames; the doors' tool-name aliases go (`anfs package` stays).
  Done (step 7): `notify send|show` → `notification send|show` (channels folded into show), `notify
  subscription list|create|remove` → `subscription list|create|remove` (Q34); anfsd's
  `anfs notify send` followed (runtime).
- anfs bus (3), done: `start` → `up`; `stop` → `down`; `test-notify` → `test`
- anfs inbox (2): gone before its renames
- anfs tool (1), done: `check` → `validate` (g2buy)
- anfs ui (5), done: `anfs-ui` → `anfs ui` (its CLI_TOOL: methods `anfs.ui.*`); `start` → `up`;
  `stop` → `down`; `plugins` → `plugin list`; `collections` → `collection list`
- ppm (5), done: `validate` → `validate package` (g2buy; Q23 b: `package validate`); `check` →
  `validate installed` (g2buy; Q23 b: `installation validate`); `deps` → `dependency list`; `file
  add` → `file adopt`; `file reset` → `file release`
- psm (5), done: `install`'s alias `add` goes; `list`'s alias `status` goes; `sync` → `apply`;
  `update` → `upgrade`; `section` → `section show`; `agent list|remove` → `harness list|remove`
- pcm (4), done: `down`'s alias `stop` goes; `outdated` → `upgrade -n`; `machine supported` →
  `machine show`; `validate` → `validate container` (g2buy; Q23 b: `container validate`)
- pmm (5), done: `down`'s alias `stop` goes; `shell`'s alias `ssh` goes; `provision` → `apply`;
  `validate` → `validate machine`, `image validate` → `validate image` (g2buy; Q23 b: `machine
  validate`, `image validate` again)
- wsm (11), done: `new` → `create`; `add` → `file adopt`; `run` → `exec`; `sections` → `section
  list`; `section` → `section show`; `id` → `show` (its id), `id create` (`--new`); `repo id` →
  `repo show`; `mcp sync` → `mcp apply`; `lease holder`, `wait` are agm's; `validate` → `validate
  space` (g2buy; Q23 b: `space validate`)
- dsm (18), done, the item's commands since moved to wim (anfs-rp3dk): `new item` → `create`
  (`wim create`, typed `wim new`); `new doc` → `doc create` (typed `dsm doc new`); `doc` → `doc
  list`; `decision` → `decision list`; `feature` → `feature list` (wim's); `next` → `list
  --unblocked` (wim's); `counts` → `count`; `log` → `log create` (wim's: `wim log create <item>`,
  `wim.log.create`, Q36, step 5); `state`, `set` → `update <id> <field>=<value>` (Q6; wim's for
  items); `question` → `question list`, `question show` (alias `qa` goes; `dsm.question.list|show`
  by Q28, step 5; ask, answer and wait stay as they are, anfs-31njv); `notice final` → `notice
  finalize`; `unit sync` → `unit render` (wim's); `store spaces` → `store list`; `section` →
  `section show`; `lint` → `validate` (g2buy); `graph` → `graph show` (wim's)
- agm (20), part A and B done: `send` → `message send`; `sync` → `apply`; `check` → `validate
  installed` (g2buy; Q23 b: `installation validate`); `session take|new|stop|read` →
  `session claim|create|remove|logs`; `skip new|end` → `skip create|remove`; `section` → `section
  show`; `run` folded into session (`redispatch` → `session create --event <id>`); `unhandled` →
  `message list --kind=unhandled`; `pause|resume|paused` → `dispatch pause|resume|show`; `work` →
  `job`; `interaction new` → `interaction create`. To do (step 3): `job new` → `job create`
  (typed `new`); `job add` → `worktree create|list|remove <repo...> [--job <job>]` (Q24); `job
  sandbox show|remove` → `sandbox show|remove [--job <job>]` (Q31); `session claim|release`,
  `session show <space>` → `coordinator claim|release|show` (Q32; `session show <id>` stays);
  `dispatch route list` → `route list`, `dispatch -n <event>` (`agm.dispatch.dispatch`) → `route
  check <event...>`, a read (Q25). Step 4: the dispatch routes' home `agm.routes` (Q25, Q33 b).
- cxm (4), done: `new` → `create`; `summary set` → `summary update`; `history` → `record list`;
  `validate` → `validate context` (g2buy; Q23 b: `context validate`)
- hrm (7), done: `add` → `create`; `seats` → `seat list`; `seat` → `seat create`; `unseat` → `seat
  remove`; `whoami` → `show` (no person: you); `resolve` → `show --identity`; `lint` → `validate`
  (g2buy)
- dvm (1), done: `lint` → `validate` (g2buy)
- rsm (5), done: `space` → `entry list`; `facts` → `fact list`; `activity` → `activity show`;
  `history` → `output list`; `check` → `validate output` (g2buy; Q23 b: `output validate`)
- vrm (3), done: `head` → `part update <release> <part> head=<commit>`; `perf` → `perf list`;
  `bump` goes (anfs-0iq1y)
- iso (4), done: `pull`'s alias `get` goes; `catalog add` → `catalog create`; `catalog update` →
  `catalog pull`; `src list|path|cd` → `source list|path|cd`
- tsm (4), done: `set` → `apply`; `show` → `render`; `info` → `show`; `prereqs` → `validate
  installed` (rows; Q23 b: `installation validate`), a help topic
- stm, fleet (the sweep's): stm's `CLI_NOUN=stack`; fleet's grants and alias from the verbs
  (step 2)
- pim (3): `blueprint check` → `blueprint validate` (g2buy, Q23 b); `plan` → `deployment apply
  -n`; `apply` → `deployment apply`
- cim (12): `plan`, `<layer> plan` → `apply -n`, `<layer> apply -n`; `verify`, `<layer> verify`,
  `media verify` → `test`, `<layer> test`, `media test` (g2buy); `kinds` → `kind list`; `host log`
  → `host logs`; `host ssh` → `host shell`; `host update` → `host upgrade`; `media add` → `media
  create`; `media rm` → `media remove`; `media attach` → `media connect`; `media detach` → `media
  disconnect`; `site key` → `site key show`; `site agent` → `site env`
- ovm (8): `new` → `create`; `sync` → `apply`; `update` → `upgrade`; `docs` → `doc list`;
  `tasks` → `task list`; `show <doc>` → `doc show`; `space add` → `space create`; `validate` →
  `vault validate` (g2buy, Q23 b)
- vsm (8): `init` → `setup`; `vault add` → `vault create`; `vault create` → `vault apply`;
  `vault record` → `vault import`; `item add` → `item create`; `item move`'s `mv` from cli.sh;
  `secret add` → `secret create`; `status` → `validate` and `status` (g2buy)
- opm (2): `remove`'s alias `destroy` goes; `link` → `init`
- bitwarden (3): `apikey set` → `apikey update`; `apikey rm` → `apikey remove`; `agent` →
  `__agent`
- remotefs (3): `add` → `create`; `mount` → `up`; `umount` → `down`
- gem-local (1): `source add` → `source create`
- git-account (1): `add` → `create`
- ssh-key (2): `add` → `create`; `public` → `show`
- ventoy (3): `copy`'s `cp` from cli.sh; `disk prepare` → `disk install`; `plugin sync` →
  `plugin apply`
- pikvm (6): `update` → `upgrade`; `run` → `exec`; `rw` → `unlock`; `ro` → `lock`; `copy-id` →
  `key create`; `msd with` → `msd exec`

Asked (answered below): the questions below, each worded so "yes" takes the recommendation.

1. Q1: The shape: `<tool> [<noun> [<sub-noun>]] <verb>`, every command ending in a verb (a method or
   an action of core's verbs file), the five methods `list`, `show`, `create`, `update`, `remove`
   (REST's GET, GET one, POST, PATCH, DELETE), sub-resources after their parent with its id first,
   at most two nouns deep; and the four layers derived from the CLI's words (RPC
   `<tool>.<noun>.<verb>`, the ui's `/<collection>[/<id>[/<action>]]`, the event `<noun>.<past
   tense>`)? Recommended: yes.
2. Q2: The short forms: `ls` (list), `rm` (remove), `new` (create), `set` (update), `mv` (move),
   `cp` (copy), from core's verbs file only; `show` none; every alias a tool declares goes (`qa`,
   `get`, `destroy`, `stop`, `ssh`, `add`, `status`, `up` and `down` on mount, and anfs's doors'
   `anfs ppm` ... `anfs wsm`, the door being `anfs package`)? Recommended: yes: `new` and `set`
   keep `dsm new`, `wsm new`, `config set` typed as today.
3. Q3: The first kind's noun is implicit on the command line only (`ppm install` is `ppm package
   install`), and the RPC method, the URL and the event carry it in full (`ppm.package.install`,
   so the SDK's names change once: `Ppm::Package#install`)? Recommended: yes; the other way keeps
   `ppm.install` and makes the mapping one rule less mechanical.
4. Q4: One word an action: `add` is `create`; `sync` and `provision` are `apply`, and `plan`,
   `outdated` and `match` are `apply -n`, `upgrade -n`, `dispatch -n`; `update` (fetching what is
   newer) is `pull` for content and `upgrade` for installed versions; `start`, `stop`, `mount`,
   `umount` are `up`, `down`; `run` a given command in an existing thing is `exec` (`run` runs
   what is declared); media `attach` is `connect`; `log` (output) is `logs`; `destroy` only
   apply's inverse? Recommended: yes: the table of families in the research, section 6.
5. Q5: A command that is only a noun becomes its noun's `list` or `show` (51 commands: `dsm doc`
   → `dsm doc list`, `agm rules` → `agm rule list`, `hrm seats` → `hrm seat list`), with five
   named exceptions (`anfs rpc`, `dsm index`, `anfs shell init`, `env`, a wrapper named for the
   CLI it wraps: `anfs bus nats`)? Recommended: yes.
6. Q6: dsm's field changes are one method, as the ui's PATCH already is: `dsm state <id> done` and
   `dsm set <id> priority 2` become `dsm update <id> state=done` and `dsm update <id> priority=2`
   (`--note` kept), typed `dsm set <id> state=done`; `dsm new item` is `dsm create` (typed `dsm
   new`); `dsm next` is `dsm list --unblocked`; the skills (dsm, bug-fix, agm, anfs-tool) change
   with it? Recommended: yes; the other way keeps `state` as dsm's own verb (a field change with
   side effects: closed, the note).
7. Q7: The config group follows the methods: `config list|show|update|remove`, so `config set
   NAME=VALUE` is typed as today (`set` is update's), `config get` is `config show`, `config
   unset` is `config rm`? Recommended: yes; the other way keeps git's `get|set|unset` as the one
   exception.
8. Q8: Every noun a command names is declared in its package (`meta.kinds`, a collection of
   state with `class: state`: agm's sessions, runs, jobs; wsm's repos, leases; pim's deployments),
   and the CLI's noun is its kind's: pcm's argument `service` becomes `container`, dsm's docs
   kind's noun becomes `doc`, and `anfs bug`'s events `report.*` become `bug.created`,
   `bug.closed` (rsm's reports keep `report`)? Recommended: yes.
9. Q9: The words: "standard method" (one of list, show, create, update, remove) and "action" (a verb
   outside them, one meaning in every tool) in the consumers' glossary
   (`kernel/docs/concepts/glossary.md`, under How the parts talk: a person meets them in help and
   the API), avoiding "subcommand verb", "operation"; and "verb" (a command's last word, a method or
   an action, declared in core's `lib/anfs/verbs` with its grant, `-n`, inverse and past tense) in
   the developers' `GLOSSARY.md`, avoiding "verb register" (the register is the notices') and
   "subcommand"? Recommended: yes.
10. Q10: The order: core's twelve changes in one release (the verbs file, the short forms, the
    implicit noun, the grants, the git group, the config group, the plan shape, the validate row,
    the SDK, the ui, the events), then one job a tool with its anfs-g2buy rows, deleting the old
    names; extensions last? Recommended: yes.
11. Q11: Every action's plan and run is rows of THING CHANGE STATUS DETAIL (CHANGE `create`,
    `update`, `remove`, `keep`, `skip`, `run`; STATUS `plan`, `done`, `failed`, `refused`),
    `--json` adding `tool`, `kind`, `parent`, `undo`, a plan being the run's rows with STATUS
    `plan`, so a plan and its result diff, and validate's THING RULE STATUS DETAIL the same
    shape? Recommended: yes; ppm remove -n's content (each link, hook, formula and why) in tsm
    serve apply's mechanics (the same rows in plan and run, a summary, clean JSON Lines).
12. Q12: The run prints its rows as it does them, by default (`-q` silences them), so the
    anfs-tool skill's "silent when it succeeds (as mv)" goes and AGENTS.md's Messages rule (a row
    a thing, a summary) stands? Recommended: yes: a run you can diff against its plan.
13. Q13: An action's `--json`, plan or run, is JSON Lines from the helpers, the row's fields on
    its `item` line, then `summary` and `next`; the six hand-built objects go (ppm upgrade's
    `{packages,software}`, pcm upgrade's, anfs upgrade's `-n`, anfs bug new's, wsm run's, cxm
    gather's), and `anfs tool validate` runs each `-n` command with a fixture argument so a text
    plan fails (the 18 that pass today)? Recommended: yes.
14. Q14: A composed action calls each tool with `-n --json` (or `--json`) and nests its rows
    (`tool`, `parent`), never `==` text; so every install, remove, upgrade and implode takes `-n`
    (stm stops reading help for `--dry-run`, stacks.sh:1077), and anfs upgrade's plan shows ppm
    upgrade's rows, vsm init's the ppm install it runs? Recommended: yes.
15. Q15: Asking: `-n` never asks; the plan is printed before every question, with `-y` too (ppm
    remove's `-y` hides it today); every question is `anfs_confirm` (77 without a terminal or
    under `--json` without `-y`), so opm's `confirm`, vrm's `_vr_go_on`, tsm's `read` (which runs
    under `-n`), vsm's `_vsm_ask` and wsm run's `_enter_ask` go; a reversible change does not ask
    (vsm vault add and record, opm link, cim device define); ppm upgrade takes `-y` and asks
    before what it replaces (anfs upgrade's `--now` stays its consent)? Recommended: yes.
16. Q16: Exit codes: 0 done, nothing to do included (the summary says so, in the library's one
    wording; vsm vault create's 73 for "already there" goes); 1 when a row failed or was refused,
    the summary counting them; `-n` 1 when a row would be refused (ppm install -n's today), so a
    script stops before the run; refused is 1 everywhere (pmm image import's 65, fleet's 64,
    move.sh's 2 go); 64, 69, 73, 75, 77 as AGENTS.md lists? Recommended: yes.
17. Q17: `next:` and the streams: a plan ends with `next: <the command without -n>`, a run with
    its undo as a next (`next: ppm install jq`, never "To put it back" text), one `next:` each;
    rows, summary and next on stdout, warnings and errors on stderr (pcm remove's plan, ventoy's
    removal list, vrm bump's rows move to stdout; tsm's prompt to stderr); children only through
    `anfs_run` (cim's `$ cmd` on stderr goes); one footer, from the library? Recommended: yes.

## The tools' jobs

One job a tool, in the order above (kernel, then extensions), each in one merge with the SDK
regenerated, the ui and fleet-ui re-vendored and fixed, their tests and the Chrome check (the
same-merge rule). Every job does, besides its renames listed under "The renames":
- sets `CLI_NOUN` (its first kind's noun) and declares its commands with it in full, so its
  methods become `<tool>.<noun>.<verb>` (the ui's and partitia's calls follow);
- declares every noun as a kind (`meta.kinds`, Q8), drops each `--alias` and `--grant read`
  (the verbs file gives them), names a short form's command by its verb (`session new` →
  `session create`), gives each `-n` verb `--changes` and `-n`;
- moves its actions to the plan shape (`anfs_change` and friends; its `anfs_item` lines and
  hand-built JSON go), its questions to `anfs_confirm` after the plan, its exit codes to Q16's;
- renames the event types it emits (the core list above: `notice.final` → `notice.finalized`
  in dsm, `agent.message` → `session.input` in agm, never `message.sent`, ...);
- ends with `anfs tool validate`'s `grammar` row ok.

The jobs, with what each adds to its renames:
- anfs: `organization add|set`, `source add|set|update`, `catalog kinds`, `log`, `bug *`, `event
  validate` (above); the doors' tool-name aliases go (`anfs package` stays); `anfs-ui` →
  `anfs ui` (`CLI_TOOL`, methods `anfs.ui.*`); (C) `anfs service list|show|restart`, every
  package's services. anfs bus, anfs inbox, anfs tool: as listed.
- ppm, psm, pcm, pmm, wsm, dsm, cxm, hrm, dvm, rsm, vrm, iso, tsm: as listed (dsm and wsm: a
  partitia hand-back each, its calls renamed).
- agm: as listed, and `session take` → `session claim` (claim/release in the verbs file); (A)
  space.yml's dispatch `rules:` → `anfsd.routes` (built), now the dispatch routes in agm's block,
  `agm.routes`, and the notify routes anfsd's (Q25, Q33 b: step 4); `agm rules` → `agm route
  list` (Q25; was `agm dispatch route list`); (B) `agm dispatch pause|resume|show`, `match` →
  `agm route check <event...>`, a read (Q25; was `agm dispatch -n <event>`), `redispatch` → `agm
  session create --event <id>`, unhandled work a message kind, `agm session send`; `agm job
  create`, `agm worktree`, `agm sandbox`, `agm coordinator` (Q24, Q31, Q32: step 3).
- extensions: pim, cim, ovm, vsm, opm, bitwarden, remotefs, gem-local, git-account, ssh-key,
  ventoy, pikvm: as listed.
- other organisations' sources (cnfs/anfs, lgat, rws, roteoh, rjayroach): their own jobs, by
  their spaces; nothing breaks before the last core job.

## Grammar sweep (2026-12-27)

The person's go (Q22): every tool's commands against core's grammar (`lib/anfs/verbs`, `anfs tool
validate`'s `grammar` row), run on main in a temp HOME for each package that ships a tool (kernel,
extensions, cnfs/anfs, rjayroach/anfs; anfs, ppm and stm, in `distro/bin`, by tool.sh's
`_tc_grammar` by hand), and the SDK's schema (458 methods) against the RPC form
`<tool>.<noun>.<verb>`. The grammar row passes for anfs-callback, anfs-tool, anfs-ui, claude-import,
cxm, dsm, dvm, hrm, iso, pcm, pmm, ppm, psm, rsm, tsm, vrm, wim and wsm. Kind: **plain** (the
grammar or a decision settles it; built on the `grammar` branches, or the plan's own job),
**choice** (a question below), **note** (nothing to change here).

| What | Tool | Proposed | Kind |
| --- | --- | --- | --- |
| `job new` (`agm.job.new`): `new` only create's short form | agm | `job create`, typed `new` (`agm.job.create`) | plain, step 3 (built on the old branch, dropped) |
| `job list`, `job remove` declare `--alias ls`, `rm`; `job list\|show\|path` `--grant read` | agm | dropped: the verbs give them | plain, step 3 |
| `job add` ends in no verb | agm | `worktree create\|list\|remove <repo...> [--job <job>]` (`agm.worktree.*`) | decided (Q24), step 3 |
| `dispatch dispatch -n` (`agm.dispatch.dispatch`): the noun and the verb one word | agm | `route check <event...>`, a read, beside `route list` (`agm.route.*`) | decided (Q25), step 3 |
| no `CLI_NOUN`; `list`, `remove` `--alias`; `list\|show\|path` `--grant read` | stm | `CLI_NOUN=stack` (`stm.stack.list\|show\|install\|remove\|path`), typed as before | plain, step 2 |
| `node list` `--alias ls`; `show`, `path`, `node list\|show` `--grant read` | fleet | dropped | plain, step 2 |
| no `CLI_NOUN`: `join`, `leave`, `show`, `path` name the fleet, not a node | fleet | stays the tool's own (`fleet.join`) | decided (Q27) |
| `answer`, scope `own`, used by dsm (`record answer`) and agm (`message answer`) | verbs | `standard` (the file's rule: a second tool wants it) | plain, step 2 |
| `notify send\|show\|subscription ...`: no kind names `notify` | anfs | `notification send\|show`, `subscription list\|create\|remove` (2026-12-24, Q34) | decided, step 7: anfsd runs `anfs notify send` (runtime) |
| `<tool> validate <kind>\|config\|installed` (39 methods: `pmm.validate.image`, `*.validate.config` ×15, `*.validate.installed` ×6, ...): the verb before its noun | 15 tools | `<tool> <kind> validate`, `config validate`, `installation validate` | decided (Q23 b), step 8 |
| `anfs.version`, `anfs.detach`, `anfs.detached`: the API's own, no command; `detach` and `version` no verbs | anfs rpc | `anfs.version.show`, `anfs.call.create\|show` | decided (Q29, Q30), step 6 |
| `<tool> <verb>` with no noun where the tool has an implicit one: `dsm.search\|count\|migrate`, `wim.count`, `wsm.migrate`, `psm.cd`, `pcm.init`, `pmm.init`, `agm.apply`, `anfs.setup\|logs\|upgrade` | 9 tools | stay the tool's own | decided (Q27) |
| `add`, `public`; `list --alias ls` | ssh-key | `create`, `show` (the plan's) | plain, the plan's job |
| `add`; `list`, `remove` `--alias` | git-account | `create` | plain, the plan's job |
| `source add`; `source` no kind; `--alias`; `source remove` `--changes` without `-n` | gem-local | `source create`; a state kind; `-n` | plain, the plan's job |
| `add`, `mount`, `umount`; four `--alias` | remotefs | `create`, `up`, `down` | plain, the plan's job |
| `list`, `remove` `--alias` (`rm destroy`) | opm | dropped (the plan's: `destroy` goes) | plain, the plan's job |
| `agent`; `apikey set\|rm` by their short forms; `lock\|unlock\|login\|logout` `--changes` without `-n` | bitwarden | `__agent`; `apikey update\|remove`; `-n` | plain, the plan's job |
| `rw`, `ro`, `copy-id`; `msd` no kind; `msd list --alias`; `msd connect\|disconnect\|reset\|setup` without `-n` | pikvm | `unlock`, `lock`, `key create`; a state kind; `-n` | plain, the plan's job |
| `plugin sync`; `disk`, `plugin` no kinds; five `--alias` | ventoy | `plugin apply`; state kinds | plain, the plan's job |
| `sync`, `docs`, `tasks`, `space add`, `mint`; `new`; `space` no kind; `--alias`; `init` without `-n` | ovm | the plan's (`apply`, `doc list`, `task list`, `space create`); `mint` not in the plan: a question for ovm's job | plain, the plan's job |
| `vault add`, `item add`, `secret add`; `account\|vault\|item\|secret` no kinds; five `--alias`; `vault record`, `stamp` without `-n` | vsm | `create` each; state kinds; `-n` | plain, the plan's job |
| `plan`; `deployment` no kind; `--alias`; `--grant read` ×8; no `CLI_NOUN` | pim | `deployment apply -n` (the plan's); `CLI_NOUN=blueprint` | plain, the plan's job |
| `plan`, `kinds`, `site key\|agent`, `host log`, `host\|cluster\|network\|service plan`, `media add\|detach`; `site new`, `media rm`; seven nouns no kind; six `--alias`; 15 `--changes` without `-n` | cim | the plan's (`apply -n`, `kind list`, `site key show`, `site env`, `host logs`, `<layer> apply -n`, `media create\|disconnect\|remove`) | plain, the plan's job |
| `*.git.status\|check\|diff\|history.list\|show` in every tool with records | 20 tools | the git group (anfs-0iq1y): outside the grammar; one copy each is a duplication question, not a grammar one | note |
| `dsm.notice.post\|respond\|finalize\|withdraw`, `wim.item.promote\|verify`, `agm.session.claim\|attach\|watch\|wait`, `ppm.file.protect\|unprotect\|adopt\|claim\|release`, `pcm.container.bind\|unbind`, `pmm.image.export\|import`, `cxm.context.gather`, `dsm.search`, `fleet.join\|leave`, `anfs.setup`, `wsm.migrate`, `dsm.migrate` | | every verb is in the verbs file (standard: claim, attach, wait, adopt, release, bind, unbind, export, import, search, join, leave, setup, migrate; own: post, respond, finalize, withdraw, promote, verify, watch, protect, unprotect, gather); `dsm index` is outside (decided); `anfs.detach` is `anfs.call.create` (Q30) | note |
| `rpc.discover` | anfs rpc | OpenRPC's own name | note |
| anfs-bus: `__grammar` exit 69 (no anfsd in a temp HOME) | anfs bus | its job was done (start, stop, test-notify); unread here | note |
| cnfs (`bootstrap`, `smoke`, `db schema` ... 11 without a verb), pjm (exit 69); firstmate, rpi-imager (not on cli.sh), bosun (a script) | other sources | their own jobs, by their spaces (the plan) | note |

Asked (answered below): Q23 to Q27.

Asked: the questions below, each worded so "yes" takes the recommendation.

23. Q23: The validate family's order. Q1 says every command ends in its verb; anfs-g2buy Q2 (the
    person, 2026-12-25) made `<tool> validate <kind>|config|installed`, which the grammar row
    leaves out (`validate *`), so 39 methods are `<tool>.validate.<noun>` and the SDK's models
    (sdk `milestone`, anfs-model) cannot hang `validate` on the record. a) keep it. b) `<tool>
    <kind> validate` (`pmm image validate`, `pmm.image.validate`), `config validate`, and
    `installed` a noun, `installation validate`; `<tool> validate` stays the first kind's (`ppm
    validate` is `ppm package validate`). Reverses g2buy Q2 (main has it in core's cli_standard,
    validate.sh, the git hook runner's `validate <kind> --staged`, `anfs validate`, the release
    gate, every tool's help, README and skill). Rec: b, one mapping for the four layers.
24. Q24: `agm job add <job> <repo...>` (another repo joins a job) ends in no verb. a) `agm job
    repo create <job> <repo...>` (a job's repos a sub-resource, `agm.job.repo.create`; its
    remove when wanted). b) `agm job update <job> repos+=<repo>`. c) `agm job create` on an
    existing job adds the repos (the plan's first wording). Rec: a.
25. Q25: `agm dispatch -n <event>` (decided (B), 2026-12-25) is declared `dispatch dispatch`, the
    method `agm.dispatch.dispatch`. a) keep it. b) `agm dispatch route check <event...>`: a read
    (check: a verdict on what is about to happen), `agm.dispatch.route.check`, beside `route
    list`. c) `agm event dispatch -n`, a noun agm does not keep. Reverses (B)'s typed form. Rec: b.
26. Q26: The API's own methods `anfs.version`, `anfs.detach`, `anfs.detached` have no command and
    name no verb. a) keep them. b) `rpc.version`, `rpc.detach`, `rpc.detached`, beside
    `rpc.discover` (JSON-RPC reserves `rpc.` for the API's own); the SDK's version check, the
    ui's Restart and partitia's version check follow (a cnfs hand-back). c) `anfs.call.create|
    show`, `anfs.version.show`. Rec: b.
27. Q27: A top-level verb that acts on the tool's whole domain, not one of its first kind, stays
    `<tool>.<verb>` with no implicit noun: `dsm search|count|migrate`, `wim count`, `wsm migrate`,
    `psm cd`, `pcm init`, `pmm init`, `agm apply`, `anfs setup|logs|upgrade`, and fleet's `join|
    leave|show|path` (this machine's fleet), so fleet needs no `CLI_NOUN` and the grammar row
    takes a tool whose first kind's commands all name it (`fleet node list|show`) as it takes a
    state kind's? Rec: yes; the other way gives each its noun (`fleet node join`, as tsm's, `wim
    item count`), one by one.

Built (claude-code, 2026-12-27), not landed, on branches `grammar` (`~/.local/share/anfs/jobs/grammar`):
- kernel 2b425bed (agm job create), 167f8da1 (fleet's grants and alias), fd94a6ee (stm's
  `CLI_NOUN=stack`, the SDK vendored into the ui and fleet-ui), d7fbec62 (answer standard); sdk
  8761c91 (the schema spliced from the job's agm and stm, the stubs, the ui-kit's Stacks kind on
  `stm.stack.list`). No cnfs call is renamed (partitia and testbed call no `agm.job.*`,
  `stm.*`): no hand-back.
- Tests (temp HOME): agm job.bats 37 ok; stm stacks.bats and rename.bats 55 of 56 (49, on main
  too); fleet.bats 21 ok; core verbs.bats 6 ok; ownership, layering, calls ok; `anfs tool
  validate`: stm's grammar row ok, agm's fails only on `job add` (Q24), fleet's only on its noun
  (Q27); the SDK's rake 85 runs, 0 failures (RuboCop's two LineLength offenses are main's:
  fake.rb, fake_test.rb). The ui's, fleet-ui's and the ui-kit's Minitest not run (the dev image
  is podman's); the Stacks kind's `list_method` checked in plain Ruby.
- Landing: after sdk and kernel `milestone`. Overlap: kernel `AGENTS.md` (merges clean) and the
  four `VENDORED` files of `containers/ui` and `containers/fleet-ui` (conflict: vendor again);
  sdk none by file, but milestone's `generator/lib/anfs_sdk_generator/model.rb` OVERRIDES
  `"stm" => { name: "Stack" }` (stm's implied noun) goes once stm names it, and its generated
  models (`model/lib/anfs/model/generated/agm.rb`, `stm.rb`) are made again: rebase sdk on
  milestone, `bin/export-schema` from installed tools (or the splice again), `bin/generate`,
  then kernel's ui and fleet-ui vendored again. Restart the ui after the merge (its vendored SDK).

## Log

### 2026-12-28

- bitwarden merged (the person's go, 2026-12-28): rebased onto main, bitwarden.bats and 1password's vsm-plugin.bats 50/50 on the merged main, then ppm install -r bitwarden: io.anfs.bitwarden runs bitwarden __agent, running; the job removed. Step 9 is done on this Mac but cim (Linux).
- vsm: init → setup, vault add → create, vault create → apply, vault record → import, stamp → vault stamp, item add → create, secret add → create (vsm create), secret validate → vsm validate; CLI_NOUN secret; state kinds secrets, secret-accounts, secret-vaults, secret-items; no --alias; -n on vault import and stamp; every action in the plan shape (rows, the question after the plan, anfs_changes_end); vault create, apply and import ask nothing (Q15); vault apply on one there is 0 (Q16); setup -y nests ppm install's rows (Q14); _vsm_ask gone (anfs_prompt). secret list's file key: .ownership-allow (anfs-860hm). Callers: 1password, bitwarden, fnox, git, reference-nvim, docs; kernel's dashboard-app guide. extensions 6885fdb, kernel 75a196ac. Tests: vsm 97, plugin suites with opm, fnox values and git onboard 90, all ok; anfs tool validate vsm: grammar ok, no fail. Nothing the person runs calls the old names.
- bitwarden: done on its branch, handed back (extensions b5798e2 on cowbell-bitwarden, not merged; the job kept). agent __agent (plumbing: undeclared, out of the help), apikey set update, apikey rm remove; state kind bitwarden-apikeys (apikey), no CLI_NOUN; unlock, lock, login, logout --changes -n, and with apikey update/remove in the plan shape (login:<p>, session:<p>, apikey rows; -n asks bw nothing and never reads the keychain). The installed io.anfs.bitwarden.plist runs bitwarden agent: merging would leave the service's next start on a gone command, so it waits for the person (Needs the person above: merge, then ppm install -r bitwarden). bitwarden.bats 19/19, vsm-plugin.bats 14/14; validate no fail or warn, grammar ok; ownership 0, calls 0, layering as main.
- remotefs: done (extensions 3a51421). add create, mount up, umount down; the four --alias gone; no kind (its commands name none; the sweep table gives it none). create, remove, up, down in the plan shape, a row per label; up keeps one mounted, refuses a stale one or an unknown label, fails with why without stopping the rest; no sshfs stays 69; down of one not mounted is kept (0, was 1). The shell function's cd runs up -q (rows on stderr): shells opened before the merge keep the old function (remotefs mount) until reloaded (zsrc). Callers checked: no plist, unit or cron runs remotefs; mounts.yml's format unchanged. --help's long epilogue is a help topic, REMOTEFS_CONFIG documented: validate no fail or warn, grammar ok. remotefs.bats 22/22; ownership 0, calls 0, layering as main.
- ssh-key: add → create (typed new), public → show (the public key as written, --detail text), no --alias; create's plan as rows (~/.ssh made or its mode set, the key's .pub with its private key), then the run's; a key there already a keep row, nothing to do. git-account calls ssh-key create -q. extensions e73eccf. Tests: packages/ssh/tests and packages/git/tests 86 ok (after the rebase too); anfs tool validate ssh-key and git-account: grammar ok; ownership, layering, calls ok. Nothing else calls ssh-key add or public.
- pikvm: done (extensions 610393f, 7247c53). update upgrade, run exec, rw unlock, ro lock, copy-id key create, msd with msd exec; msd list's --alias gone; state kinds pikvm-drives (msd), pikvm-keys (key), no CLI_NOUN; upgrade, unlock, lock, msd connect/disconnect/reset/setup --changes -n in the plan shape (upgrade -n by pacman -Qu, --check refreshed first); --help's long paragraph a help topic (help-width ok). Callers fixed: cim's device enroll (pikvm key create), cim's media play (ventoy plugin apply, its JSON Lines; ventoy cp --json), nfs's example, docs. ventoy's job had missed cim's calls (rg skips home/.local without -uu). pikvm.bats 31/31; validate no fail or warn, grammar ok; ownership 0, calls 0, layering as main. cim's suite not run (macOS): its media play's new changed_when is untested.
- ovm: CLI_NOUN=vault, kinds obsidian-vaults, vault-spaces, vault-docs, vault-tasks (state, tool ovm); new -> create, sync -> apply, update -> upgrade, docs -> doc list, tasks -> task list, show -> doc show, space add -> space create, mint -> doc mint (mint added to the verbs file as ovm's own verb: none there means the same; the item left it to this job), vault validate typed ovm validate (the shipped Shell commands command and OVM_SHELLCMD too); --alias gone, init takes -n. init, apply, upgrade, doc mint and space link|unlink|remove|apply in the plan shape (rows, summary, next; space remove's plan before its question, -y too); sync's and update's hand-built --json table gone (the rows are its JSON); a failed fetch stays 69, in the way 1. task list's file key a known handout in .ownership-allow (anfs-860hm), pjm's contract. kernel 1b05d65a (verbs), extensions c84071a. Tests: ovm's 104 bats ok (sandbox, no network); anfs tool validate ovm: grammar, kinds, keeps ok, no fail; ownership, calls ok; layering on extensions fails on main too, nothing new but the allow line. wsm's callback (ovm space apply --callback) unchanged; nothing else called the old names.
- git-account: add → create (typed git account new), no --alias; create's plan as anfs_change rows (the record, a key made, the key on the account by its file, or key:<fingerprint> for an agent's), before the run's rows and before the question a different user asks, -n stops after it; remove the same, its undo the next. README, the setup unit. extensions 95d160b. Tests: packages/git/tests 56 ok; anfs tool validate git-account: grammar ok; ownership, layering, calls ok. Nothing the person runs calls git account add (no onboarding step, plist or hook).
- gem-local: its repos a state kind (gem-sources, noun source, tool gem-local), no --alias; source add → source create (typed source new), source remove --changes with -n; source create, source remove and build as anfs_change rows (build: a gem a row, the Gemfile, bundle install through anfs_run), the help epilogue within 80 columns. extensions 3550e5f. Tests: gem-local, default-gems, migrate bats 13 ok; anfs tool validate: grammar, kinds, dry-run, help-width ok (bip39's libraries and completion fails are main's); ownership, layering, calls ok. Nothing the person runs calls gem-local source add.
- opm: no --alias (ls, rm from the verbs; destroy gone); link → init (./fnox.toml); create, rotate, remove in the plan shape (anfs_change rows vault:, service-account:, item:<vault>/<title>; the plan, then anfs_confirm: 77 with no terminal; opm's confirm and rotate's second question gone), init asks nothing (Q15), -n its plan and the config; the wizard's questions through anfs_ask. opm has no kinds: no CLI_NOUN. Docs: 1password README and AGENTS.md, fnox's AGENTS.md, README and config.toml's comment, vsm README, docs/pde.md. extensions a0eef14. Tests: opm.bats 29, ssh-hook and vsm-plugin ok (55); anfs tool validate opm: grammar ok. Nothing the person runs calls opm link or destroy.
- ventoy: disk prepare → disk install, plugin sync → plugin apply, the --alias declarations gone (cp, ls, rm from the verbs); state kinds ventoy-disks, ventoy-plugins (no CLI_NOUN: the top-level list, copy, remove act on iso's ISOs); every action (disk install, disk prune, plugin apply, copy, remove) in the plan shape (anfs_change rows, the plan before every question, 1 when a row is refused or failed; plugin apply's --json the rows, was a table); an erase without a terminal is refused (77); cp's update-first is a composed disk install (anfs_changes_from). extensions 3a686e6. A known debt added to extensions .ownership-allow (anfs-860hm's handout rule): list's and plugin list's file key is an ISO's name and a file on the disk, not ventoy's own files; the rule reads every file key once a package declares kinds, a false positive for the coordinator to settle. Tests: ventoy.bats 37 of 39 (4, 8 fail on main too), its Linux disk tests run here too against a stand-in block device (all ok); anfs tool validate ventoy: grammar, kinds, dry-run, keeps ok, no fail; ownership, calls ok, layering as on main.
- events: step 9's event renames landed (job cowbell-events): notify.test → bus.tested, agent.message → session.input, agent.delivered → message.delivered, source.updated → source.pulled (anfsd's post-merge, reload, lander; dsm wait; agm job merge), organization.added|changed and source.added|changed → .created|.updated; no aliases, the log's old lines and the spec's examples keep their bytes, the spec's CHANGELOG says what changed. report.*: none left in REGISTRY.md (gone with anfs bug, anfs-tu6kr), so nothing for Q8. Commits: events 294af8f; runtime 72cfc02; kernel 164ce940..409b27fd (6); extensions 6104155; anfs c2fe09b (a comment). No route names a renamed type. anfsd rebuilt and restarted, dispatch still paused. Open: anfs tool validate agm's grammar row fails on session.input and message.delivered (input and delivered are no verb's past tense in lib/anfs/verbs); it failed on agent.message and agent.delivered on main before.
- pim: CLI_NOUN=blueprint (pim list|show|path|cd|validate, pim.blueprint.*), deployments a state kind, no --alias or --grant read; plan → deployment apply -n (the saved plans made, nothing applied), apply → deployment apply, both in the plan shape (stopped before planning or waiting is refused, exit 1, was 75; the run's plan before anfs_confirm, 77 with no terminal; nothing saved is nothing to do). pim cd in the shell function; README, pim-blueprints skill, the deploy unit. Kernel: log.sh keeps a refused row under the plan's header (under -n, and in a run until anfs_changes_plan): it printed a second table. extensions 2b1c9f1, kernel 691dcad3. Tests: pim.bats 18 of 21 (12, 13, 19 need the OpenTofu registry, as on main), rows.bats 8 ok, ownership, layering, calls ok; anfs tool validate pim: grammar, kinds, validate, dry-run ok. No SDK change (extensions). Nothing the person runs calls pim plan or apply.
- Step 8 landed: the validate family in Q23 b's order (<tool> <kind> validate, the first kind's typed <tool> validate; config validate; installation validate; dsm, wim, anfs, anfs tool validate whole-domain, Q27), the release gate, hook checks, help, docs, skills; rpc.discover and anfs rpc serve anfs's own family; the model generator keeps a record's validate (no validate_). anfs 0.52.0-dev.3; sdk f651288 tagged v0.52.0-dev.3 locally, vendored into ui and fleet-ui (kernel 85526755); the ui restarted. images/truenas/README.md keeps pmm validate image: its pre-commit fails on this machine (no anfs/pmm-installers, pmm's installer rule reads the machine).
- Steps 6 and 7 landed, with the SDK's local pre-release 0.52.0-dev.2 (sdk bf3eeb2, tag v0.52.0-dev.2, not pushed): anfs.version.show and anfs.call.create|show (result key name, was detached) in place of anfs.version and anfs.detach|detached (Q29, Q30); anfs notification send|show and anfs subscription list|create|remove in place of anfs notify (Q34; no default command, send is said; methods anfs.notification.*, anfs.subscription.*). kernel ea0506d2 (anfs rpc, notify.sh, upgrade's and rsm's calls, the ui's About, Restart and Notifications, docs, tests), 55cb61dc (release.yml and VERSION 0.52.0-dev.2, the API's version; package versions left to the freeze), dca115cc (the SDK and ui-kit vendored into ui and fleet-ui at the tag); sdk bf3eeb2 (client's check on anfs.version.show, the ui-kit's Restart on anfs.call.*, Tool's private helper _call so anfs.call's group does not hide it, the schema and stubs from kernel main: steps 3-5's names too, model 0.52.0-dev.2); runtime 4447bd0 (rpc tests), bfa5dc2 (the notify sink runs anfs notification send); anfs 0be1dfe (space.yml comment). The routes' notify: key is unchanged (Q34 renames commands only). Gems built from the tag: ~/.cache/anfs/scratch/anfs-sdk-0.52.0-dev.2/anfs-sdk-0.52.0.dev.2.gem and anfs-model-0.52.0.dev.2.gem. Tests: rpc.bats 44, notify.bats 5, webpush.bats 10 ok (webpush 3 flaked once, ok twice after), rpc-declared.bats 12 of 13 (13 fails on main too), rpcd.bats skips (no ANFSD_RPC_BIN); ownership, layering, calls 0; anfs tool validate anfs/core ok; go test notify, rpc, cmd/anfsd, space, config ok (temp HOME); SDK 95 runs ok, RuboCop's fake_test.rb:54 main's; the models' 32 ok; the ui's and the ui-kit's Minitest not run (no host bundle with rack-test; the dev image is podman's), the changed ui files ruby -c ok. Live: anfsd rebuilt from runtime main and restarted (notify ok: osascript, dispatch still paused); anfs ui restarted, / answers 302, About says anfs 0.52.0-dev.2 through anfs.version.show, /admin/notifications 200 (push not set up, as before). For cnfs: partitia's anfs-sdk is the sdk checkout's ruby/ by path (now 0.52.0.dev.2; its Gemfile.lock says dev.1 until a bundle install); no partitia code names anfs.version, anfs.detach or anfs.notify
- The person (2026-12-28): step 6's SDK release is the agents' (the version, vrm's cut, the local tag, the build, vendoring, the ui's restart); only the push to GitHub stays the person's.
- Step 4's follow-ups on cowbell-routes: Q13's validate landed (kernel cb24e2f3: agm validate installed, wsm projection validate); Q8 built and held for the person's go; Q7 waits on the person (haven).
- Step 4 (Q25 with Q33 b; anfs-1e99h Q5, Q13, Q14) landed: wake routes are agm.routes, published by agm route apply as routes.<host>.<space id> in agm's bucket; anfsd reads them from there (missing: fails closed); anfsd.routes are the notify routes (anfs bus route list). kernel 46d9ce39, runtime 57b4158, events 145514c, anfs e75637f; anfsd rebuilt, restarted, 13 projections on the bus, dispatch still paused.
- step 5, dsm's questions: `dsm question list|show` their own noun, dsm.question.* (was dsm.record.question.*; typed as before), kernel e08c94a6; the dsm and wim ui plugins read dsm.question.list by name until anfs-ts6zw makes the SDK again (their fixtures follow). Tests: dsm's 99 bats ok (qa.bats asserts the names); layering, ownership, calls ok; anfs tool validate dsm as on main (its kinds row's questions: no list stays: question list has no --table, its --json typed values); the plugins' RuboCop ok on the host, their Minitest not run (no podman, no host bundle). ui restarted: /anfs/technical/questions and anfs-s6ld2's page answer 200 with the same questions as before. Left: the testbed hand-back below, cnfs's to make
  Testbed hand-back (cnfs, testbed c6d067c; not edited here: cnfs's write), dsm.record.question.list → dsm.question.list, the params unchanged (space, id, state):
  - anfs-console/app/models/question.rb:30 `Partitia::Anfs.gateway.call("dsm.record.question.list", ...)` → `"dsm.question.list"`; :3 (comment) the same
  - anfs-console/app/models/records.rb:16 `ReadCache.fetch([ "dsm.record.question.list", space, state ])` → `"dsm.question.list"`
  - anfs-console/test/support/fake_anfs.rb:75 `when "dsm.record.question.list"` → `when "dsm.question.list"`
  - anfs-console/test/system/home_test.rb:53 `method == "dsm.record.question.list"` → `"dsm.question.list"`
  dsm.record.answer stays (anfs-31njv). Until it lands, the console's questions read fails on this machine's dsm.
- step 5, wim's log: `wim log create <item> <text>` is the log's own noun, wim.log.create (was wim.item.log.create; typed as before), kernel a7cd378a; with parsley's fix (kernel a642996c) this line is the first written by wim log create on this item. Tests: wim's 68 and dsm's 99 bats ok; layering, ownership, calls ok; anfs tool validate wim as on main. Nothing called the old method; the SDK's schema and stubs come with anfs-ts6zw. Left of step 5: dsm question list|show (dsm.question.*; the dsm and wim ui plugins call dsm.record.question.list), then the testbed hand-back

### 2026-12-27

- step 3 merged but the sandbox: kernel afd55f2e (`agm job create`, `new` its short form; `agm worktree create|list|remove [--job]` in place of `job add`; `agm coordinator claim|release|show` in place of session's, `session show` a session's alone; `agm route list|check` in place of `dispatch route list` and `dispatch -n`, check a read; the help topic `coordinators`, the group taking `help coordinator`), extensions 088b38f (bosun, claude's hook and brief, mx, herdr, bug-fix), anfs 5ae7076 (space.yml); no aliases, every caller updated. Held on the job cowbell-agm for the person's go: kernel aabf3fc2 and extensions 33dafcf, `agm sandbox show|remove [--job]` and its plumbing `agm sandbox __env|__roots` (Q31), since agm.sh's hook calls them and a shell that sourced the old agm.sh loses its sandbox until a new shell. Tests: agm's 13 bats files in full, rpc, bus, mx, bosun's coordinator.bats, ok; claude hook.bats 22 and rpc-declared.bats 13 fail on main too; bosun's Minitest not run (no test bundle); ownership, layering, calls ok; `anfs tool validate` agm ok. runtime's comments still name `agm dispatch route list` and `-n` (step 4)
- step 2 merged: kernel dadc40a1 (fleet, was 167f8da1), 5a947b57 (answer standard, was d7fbec62), 4ec4ef54 (stm CLI_NOUN=stack, fd94a6ee's stm part), 622dfeaa (the ui-kit vendored again into the ui and fleet-ui); sdk 43c26dd (the ui-kit's Stacks kind on stm.stack.list). Dropped: 2b425bed (step 3 redoes it), fd94a6ee's vendored SDK and 8761c91's schema and stubs (made again at the end, anfs-ts6zw). The generator's `"stm" => { name: "Stack" }` override stays until then: dropped over the schema's stm.list, the models' drift test fails (an empty class name). Tests: stacks.bats, rename.bats, fleet.bats, verbs.bats 84 of 85 (stacks 49, on main too); ownership, layering, calls ok; the SDK's 95 runs (RuboCop's two are main's), the models' 32, the ui-kit's core_kinds 3; `anfs tool validate` fleet: grammar fails only on its noun (Q27, core's last job). The live ui's Stacks page calls stm.list until `anfs ui restart`
- step 1: the standard (shape, Nesting, the four layers), the validate rows, the dsm rows now wim's, the core events (agent.message → session.input, never message.sent), the renames and the jobs rewritten to the decisions through Q36; the landing order (steps 1-9) the task list. Logged by hand: `wim log create` fails on this item (dsm record update's `printf | yq --front-matter=extract` takes SIGPIPE on a text over the pipe's buffer, 97 KB here)

### 2026-12-26

- anfs source ssh removed (the person's decision; the --ssh rename dropped): the command, gitsrc_ssh, anfs_repo_ssh and anfs_repo_ssh_url, the verbs file's ssh row, their tests and docs; anfs.source.ssh gone from the SDK and the ui's and fleet-ui's copies; kernel a41d2b10, 71b66efb; sdk 7df03f6

### 2026-12-24

- part B merged: agm job (was agm work), ANFS_JOB, $XDG_DATA_HOME/anfs/jobs, runtime's route names; kernel 93628eaa, extensions 968e986, anfs/anfs 7966bb3, runtime 9280fc3, sdk 4b15373; the coordinator moves the jobs home, repairs the worktrees, rebuilds anfsd
- tsm's job landed: kernel 54ab5239, 2d26138c; sdk da5e7a6
  tsm: CLI_NOUN=node (node join|apply|status|render|show, typed as before); set → apply; show → render (-n declared, --changes: render writes nothing, so -n prints the same; its grant is write, the verb's); info → show; prereqs → `tsm help prereqs` (the manual setup, a topic) and `tsm validate installed` (rows: config, credential, tags, operator). State kinds tailnet-nodes, tailnet-serves. RPC: tsm.node.*, tsm.validate.installed; tsm.serve.list (anfs-ui's) unchanged. grammar, kinds ok (settings fail and the description warn are main's). Tests, in a sandbox-exec profile that hides /Applications/Tailscale.app and /usr/local/bin/tailscale and denies IP network: tsm.bats and tailnet.bats 61 ok; ownership, layering, calls; SDK 85 ok; fleet-ui 24 ok; fleet plugin 4 ok; ui 396 at its baseline (11 failures, 5 errors, as on main). No headless check: the one page tsm feeds reads tsm.serve.list, unchanged. sdk da5e7a6; kernel 54ab5239, 2d26138c (vendored).

  Before the sandbox: two unsandboxed `anfs tool validate` runs on packages/tsm (main's and the job's) ran tsm serve list and the -n previews with this machine's real tailscale found by absolute path (tsm's darwin.sh looks in /Applications/Tailscale.app): reads only (tailscale serve status, status, version), nothing joined, set or served.

  **Needs the person:** `render` is a write verb with -n (lib/anfs/verbs) and tsm render writes nothing: its -n is the same as without. Recommendation: keep render (the item's decision) and accept the -n no-op; the other is a read verb for generated text, a change to the verbs table.
- iso's job landed: kernel 1dcc5d40, extensions 0246962
  iso: get alias gone; catalog add → catalog create; catalog update → catalog pull; src list|path|cd → source list|path|cd (the shell function too). pull and catalog pull take -n (tests). The command declarations moved from core's lib/anfs/iso.sh (anfs_iso_cli) to anfs/iso's lib/iso/cli.sh (iso_cli): validate can read them, every row ok (it failed 'libraries' before). State kinds iso-catalog, iso-sources. ventoy (extensions 0246962), pmm's messages, the skills follow. Tests: iso.bats 37 ok; ventoy.bats 37 of 39 (4, 8 fail on main too); pmm image-validate 10 ok; ownership, layering, calls. anfs/iso reinstalled here (ppm install: one link, ~/.local/lib/iso/cli.sh) so the live iso finds its commands.
- vrm's job landed: kernel e12775a2
  vrm: CLI_NOUN=release (release list|show|status|cut|gate|freeze|record, typed as before); head → part update <release> <part> head=<commit> (no default: head=main names the branch); perf → perf list; bump was gone (anfs-0iq1y). cut and freeze declare --changes; record takes -n (a test). State kinds release-perf, release-parts. Help epilogue within 80 columns. grammar ok. Tests: vrm's 6 suites 42 ok; ownership, layering, calls. No rpc. Left: kernel's releases/anfs/perf.tsv header comment still says 'vrm perf anfs' (a data file the person's release wrote).
- rsm's job landed: kernel 9ae9ca07
  rsm: CLI_NOUN=report (report list|show|run, typed as before); space → entry list; facts → fact list; activity → activity show; history → output list (check was validate output, g2buy). State kinds report-entries, report-facts, report-activity, report-outputs. cxm (rsm activity show, rsm output list) and vrm (rsm fact list, rsm output list) call the new forms. grammar ok. Tests: rsm's suites, cxm.bats, vrm's: 87 ok after the help test's command list was fixed; ownership, layering, calls. No rpc: no SDK change, no ui page.
- dvm's job landed: kernel af5b6695
  dvm: CLI_NOUN=device (device list|show|invite|join|approve|revoke, typed as before). invite, join, approve, revoke take -n (pull and check, say what they would write; no write, push, key or bus/tailnet apply) and declare --changes; a test covers invite, approve, revoke -n. grammar ok. Tests: dvm.bats 13 of 14 (12, 'anfs device is dvm', fails on main too); ownership, layering, calls; bus.bats not run (a NATS server). No rpc: no SDK change.
- hrm's job landed: kernel c2c58559
  hrm: CLI_NOUN=person (person list|show|create, typed hrm ls, hrm show, hrm create); seats → seat list; seat → seat create; unseat → seat remove (-n); whoami → hrm show (no person: you); resolve → hrm show --identity (the person's detail plus identity and kind; --json's record key is now person). State kind seats. grammar, kinds rows ok. Tests: hrm's 4 suites (28 ok); dvm.bats (only the known 11 fails); ownership, layering, calls. hrm has no rpc: no SDK change, no ui page.
- cxm's job landed: kernel 61d2ad5f's merge, sdk 121e24c
  cxm: CLI_NOUN=context (context list|show|path|create|gather|render, typed cxm ls, cxm create, cxm gather); history → record list; summary set → summary update; validate context stays the family's. State kinds contexts, context-records, context-summaries. No --alias/--grant read; gather and render --changes. grammar, kinds, validate, dry-run rows ok. Tests: cxm.bats 14 ok; ownership, layering, calls; SDK 85; ui 396 (main's 16 host failures), fleet-ui 24. No ui page reads cxm: no headless check. No partitia call.
- wsm's job landed: kernel b4732bdf, sdk fccfc7e, extensions, events; partitia and runtime hand-back below
  wsm: CLI_NOUN=space (`wsm space list|show|install|remove|create|cd|path|exec|move`, typed
  `wsm ls`, `wsm create`, `wsm exec` ...); `new` → `create`; `run` → `exec`; `sections` →
  `section list`; `add` → `file adopt` (-n); `id` → `wsm show` (its `id`), `id --new` → `id create`;
  `repo id` → `repo show` (`--new` still writes); `mcp sync` → `mcp apply`. No --alias or --grant
  read left; repo push, repo move, file adopt, skill remove, implode and core's anfs_move_cli take
  -n and declare --changes. Its nouns are state kinds in package.yml (repos, space-files, space-ids,
  space-skills, space-mcp, policies, space-events); `ssh` joined lib/anfs/verbs (wsm repo ssh, anfs
  source ssh). `anfs tool validate`: grammar ok, kinds ok, dry-run ok, detail ok. Not in this job:
  `validate` → `validate space` (g2buy's; the validate row still warns); `lease holder`, `wait`
  are agm's now (no such wsm commands); wsm's plan shape (Q11-Q13).

  Callers: the ui (wsm.space.show, Coordinators' Tools::Wsm::Space::ListResult, the spaces kind's
  `space list`, its keys-table rows by the full names), agents' dashboard tiles (wsm.space.list),
  agm's and dsm's messages, the shell's wsm cd and claude's start hook and bosun (`wsm exec`), the
  ui toolkit's examples and its rpc tests (and dsm's REST forms they still lacked), events
  REGISTRY.md and SPEC.md, docs. SDK regenerated and vendored into ui (and its ui-kit) and fleet-ui.

  Tests: wsm's 18 suites; core sections, rpc-declared, link, move, verbs; tool.bats; agm agm and
  coordinator; dsm commands; claude guard, mcp, hook (hook.bats "wsm.anfs beats WSM_ANFS" fails on
  main too); ownership, layering, calls; SDK 85 runs and RuboCop (fake_test.rb:54 line length is
  main's); ui 396 runs, the 16 host failures main has; plugins agm, dsm, fleet, pcm, pmm; fleet-ui
  24; bosun's suite skips (no bundle with its test gems). Headless check on a trial ui (127.0.0.1:
  19294, fixtures): Spaces list, two space pages and a skill page at 1440x900 and 390x844, light
  and dark, no page errors; a filter 4 → 2 rows.

  Partitia hand-back (cnfs, not edited here), file: old → new:
  - partitia/anfs/app/models/partitia/anfs/space.rb:38 `anfs(:list, "wsm.list") { |client| client.wsm.list(**filters) }`
    → `anfs(:list, "wsm.space.list") { |client| client.wsm.space.list(**filters) }`
  - space.rb:44 `anfs(:show, "wsm.show", space: name) { |client| client.wsm.show(space: name) }`
    → `anfs(:show, "wsm.space.show", space: name) { |client| client.wsm.space.show(space: name) }`
  - space.rb:58-59 `write(:create, "wsm.new", space: name)` / `client.wsm.new(space: name, answers: ...)`
    → `write(:create, "wsm.space.create", space: name)` / `client.wsm.space.create(space: name, answers: ...)` (same keywords)
  - space.rb:6, 8, 10, 23, 55 comments: wsm.list, wsm.show, wsm.new, wsm sections → wsm.space.list,
    wsm.space.show, wsm.space.create, wsm section list
  - lib/partitia/anfs/test_helper.rb:13, 15 and test/models/space_test.rb (16-113): the method
    strings "wsm.list", "wsm.show", "wsm.new" → "wsm.space.list", "wsm.space.show", "wsm.space.create"
  - typed results, where named: Tools::Wsm::ListResult → Tools::Wsm::Space::ListResult,
    Tools::Wsm::ShowResult → Tools::Wsm::Space::ShowResult

  Runtime (1e99h's repo, not edited here): runtime/go/internal/space/space.go:376
  `"no id: (wsm id --new)"` → `"no id: (wsm id create)"`.
- dsm's job landed: the item the implied noun, dsm update <id> field=value (typed set), create (typed new), list --unblocked
  - kernel 7b638c8f, e4684c23 (the SDK re-vendored after the merge); sdk 3a03977; extensions a238104.
  - The item is dsm's implied noun (CLI_NOUN=item; `dsm list` is dsm.item.list). `dsm update <id>
    <field>=<value>... [--note]` (typed `set`) replaces state and set: several fields, one commit;
    `create` (typed `new`) and `doc create`; `list --unblocked` is next's queue (ready, not blocked,
    priority, unblocks, age); count, log create, question list|show (show new), notice finalize
    (event notice.finalized), unit render, graph show, doc|decision|feature list, section show
    (core's section group: agm's and psm's too). store spaces goes: `store list --json` gives each
    store's `spaces` (dir, register), which cxm reads now. `format github` was no command any more;
    lint was done by g2buy. The unit-list marker's words stay "dsm unit sync" (the format's).
  - Kinds: docs' noun doc; log, question, decision, feature, graph, store as class state (main's
    b398df00 class, widened in its comment to a part of another kind's records); tool.sh's kinds row
    asks a state kind no list or show it lacks (dsm's log is created only).
  - Callers: cxm, rsm, vrm (doc create, doc list, question list); the dsm ui plugin on dsm.item.*;
    the ui's jobs_test; skills dsm, orient, cxm, anfs-ui-page, bug-fix, project-eval,
    domain-modeling; guides, FORMAT.md, READMEs; records/026wmf03oc-roda-apps.md here.
  - Tests: dsm's 16 suites (all but scale), core sections, tool.bats, psm/agm/wsm section tests,
    cxm, rsm, vrm, freeze; ownership, layering, calls; `anfs tool validate` dsm grammar, kinds,
    validate, detail ok (command-help, help-width, columns, stack-blind fail as before). SDK 85 runs
    (drift ok against the merged kernel), RuboCop clean. ui 396 runs (the same failures as main on
    this host), fleet-ui 24, plugins dsm 128, agm 10, pcm 4, pmm 3, fleet 4: run on the host with
    ~/.local/share/anfs-ui/bundle on GEM_PATH (no bundle install, no podman). Headless check
    (playwright-core from the npx cache, the cached headless shell) of Items, Board, an item,
    Waiting, Documents, Decisions and two units at 1440x900 and 390x844, light and dark, on a
    trial ui over the plugin's fixtures (127.0.0.1:19293, nothing real reached): no page errors,
    a filter ticked narrows the list.
  - Partitia hand-back (cnfs, its write): partitia/anfs/app/models/partitia/anfs/
    - question.rb:40 `client.dsm.question(space:, id: item, state:)` → `client.dsm.item.question.list(space:, id: item, state:)`; method name "dsm.question" → "dsm.item.question.list"
    - question.rb:54 `client.dsm.ask(...)` → `client.dsm.item.ask(...)` ("dsm.ask" → "dsm.item.ask")
    - question.rb:81 `client.dsm.answer(...)` → `client.dsm.item.answer(...)` ("dsm.answer" → "dsm.item.answer")
    - document.rb:41 `client.dsm.doc(space:, **filters)` → `client.dsm.doc.list(space:, **filters)` ("dsm.doc" → "dsm.doc.list")
    - document.rb:50, item.rb:77 `client.dsm.show(space:, ref:)` → `client.dsm.item.show(space:, ref:)` ("dsm.show" → "dsm.item.show")
    - item.rb:63 `client.dsm.list(...)` → `client.dsm.item.list(...)` ("dsm.list" → "dsm.item.list"); lib/partitia/anfs.rb:22's comment the same
    - item.rb:96 `client.dsm.new.item(space:, title:, kind:, unit:, state:, after:, needs:)` → `client.dsm.item.create(...)`, the same keywords ("dsm.new.item" → "dsm.item.create")
    - item.rb:123 `client.dsm.state(space:, id:, state: new_state.to_s, note:)` → `client.dsm.item.update(space:, id:, assignment: ["state=#{new_state}"], note:)` ("dsm.state" → "dsm.item.update")
    - and its tests' method strings the same (test/models/item_test.rb, question_test.rb, document_test.rb, space_test.rb); results typed Tools::Dsm::Item::ListResult, Item::ShowResult.
  - Restart: none done; the live ui (pcm) and anfsd still hold the old vendored SDK and dsm's old
    method names until `pcm down ui && pcm up ui` and an anfsd restart (the person's).
- Q18 b timing, before and after paging: lists are kept reads, paging saves little; the console's uncached shows (dsm show 0.9-2.8 s) are the cost
  Timing (kernel packages/ui/tests/timing.sh, N=20 after 2 warm-up, sequential, ms p50/p95/max; load 4-7).
  Before: the live ui (9292) and anfs-console (3960), 17:00. After: a trial ui on 9393 with the paging
  merges (kernel c988147b) and the console on testbed main with pagy, 17:33.

  | endpoint | ui before | ui after | console before | console after |
  |---|---|---|---|---|
  | home | 18/48/64 | 19/44/44 | 21/29/29 | 15/16/22 |
  | items | 44/82/83 | 42/49/76 | 31/43/57 | 33/49/49 |
  | items?state=ready | 39/45/75 | 39/69/70 | 34/40/42 | 34/36/37 |
  | item | 28/32/33 | 28/33/239 | 1313/2227/3273 | 1274/2162/2379 |
  | questions | 5/13/16 | 5/7/8 | 19/22/25 | 15/18/18 |
  | documents | 14/18/23 | 6/7/8 | 24/35/45 | 23/25/26 |
  | document | 12/21/27 | 12/22/22 | 2700/4284/5297 | 2805/4447/4727 |
  | reports | 5/5/6 | 5/5/5 | 15/17/20 | 16/19/20 |

  What the time goes to (each request's traceparent, continued by both apps; the console's Rails log by
  trace id; Tempo has no host port and Grafana needs a login, so the spans themselves were not read):
  - Warm, both apps answer lists in 5-45 ms: they serve kept reads (the ui's 15 s stale-while-revalidate
    read, the console's 20 s ReadCache). A list never waits on dsm when warm, so paging changes little:
    the rendered page is smaller (ui documents 14 -> 6 ms), the read is the same.
  - dsm list costs ~400 ms whole or paged (--limit 50 --offset 50: 393 ms): process start and the
    index's freshness check, not rows. Paging in dsm saves nothing per request at 900 items.
  - The console's slow pages are uncached shows: item 1.3 s p50 = dsm show (873 ms from the CLI) plus
    the layout's rail reads (Views 0.5-1.7 s); document 2.8 s p50 = dsm show of a document (2.8 s from
    the CLI: dsm doc is 2.9 s too). The ui's item and document are warm reads (12-28 ms).
  - Cold first hits: ui home 19 s, items 2.2 s, docs 3-4.7 s; console home 2.6 s, document 7.6 s.
  Next by cost: dsm show of a document (2.8 s) and dsm doc (2.9 s); the console keeping its shows.
  Trace ids of the slowest requests: kept in the run's output (before 0f4340ea... item, 1c7b045d...
  document; after d6ee115d... item, 3bc7c121... document).
- state: draft → ready (claude-code)

Added 2026-12-25 (the person: to settle with this item's questions): agm's commands that do not fit the grammar: (1) two sends: `agm send` to a session and `agm message send` to a space's coordinator (decided: `agm session send`); (2) noun-less dispatch verbs `pause`, `resume`, `paused` (proposed `agm dispatch pause|resume|show`); (3) `unhandled`, `rules`, `redispatch`, `match` without a shared noun (proposed `agm dispatch rules ls`, `agm dispatch match`, `agm run new <event>` for redispatch, unhandled folded into `message ls` as a kind); (4) `work cd|env|path`, three reads of one job. Also on the list: `anfs service ls|show|restart` (every package's services, systemctl-like: anfs-wro23 Q12).

**Decided:** (the person, 2026-12-25) Q1–Q6, yes to all, as recommended: the shape and the four derived layers (Q1); short forms only from core's verbs file, every tool's own alias goes, `anfs ppm` becomes `anfs package` (Q2); the first kind's noun implicit on the command line only (Q3); one word an action, as the research's families, with `prune` a standard action (Q4); a noun-only command becomes its list or show, five exceptions (Q5; "rule"'s two meanings settled separately); dsm's field changes are update (`dsm set <id> state=done`), `dsm new`, `dsm list --unblocked` (Q6).

**Decided:** (the person, 2026-12-25) Q7–Q12, yes to all: config by the methods (Q7); every noun declared in its package, the CLI's noun its kind's; agm's kinds session, job, message (run folded, roles gone), wsm's leases to agm, `anfs bug`'s part dropped (deleted) (Q8); standard method and action (consumers'), verb (developers') (Q9); the order, the git group and validate rows already done (Q10); THING CHANGE STATUS DETAIL rows for every plan and run (Q11); a run prints its rows by default, `-q` silences (Q12).

**Decided:** (the person, 2026-12-25) Q13–Q17 and today's additions, yes to all: JSON Lines for every action's `--json` (item rows, summary, next), the six hand-built objects go, `anfs tool validate` runs each `-n` with a fixture (Q13); composed actions call each tool with `-n --json` and nest its rows, so every install, remove, upgrade and implode takes `-n` (Q14); asking: `-n` never asks (the dry run shows the plan and stops), the plan prints before every question with `-y` too, one library prompt (77 without a terminal), five home-made prompts go, a reversible change does not ask (Q15); exit codes as recommended (Q16); `next:` and the streams, one footer from the library (Q17). (A) "rule" keeps validate's meaning; space.yml's dispatch `rules:` become `anfsd.routes` (a route: which events wake the coordinator or run a handler), `agm rules` becomes `agm dispatch route ls`. (B) `agm dispatch pause|resume|show`; `match` is `agm dispatch -n <event>`; `redispatch` is `agm session new --event <id>`; unhandled work is a message kind; `job cd|env|path` stay actions; `agm session send`. (C) `anfs service ls|show|restart` across every package's services, `restart` in core's verbs. All questions answered.

The person (2026-12-25): after the SDK is rebuilt, both the anfs ui and cnfs partitia's anfs engine and its test apps are rebuilt. The ui under the same-merge rule; partitia (a cnfs repo, the person's go) checked in a copy, its changes handed back.

**Decided:** (the person, 2026-12-25) Q18 (added: paging in the uis and the SDK), b: core's list library adds `--offset` and a total count beside `--after` (agents and scripts keep the cursor; the uis use the offset); the SDK has one page type (rows, total, the next cursor, the offset) with `each_page`; the anfs ui and cnfs's apps page with pagy (one gem in Roda and Rails), the ui-kit's in-memory `Anfs::Pager` replaced. Adds to anfs-2osq0, reverses none of it. The person's go on the timing comparison (the anfs ui against cnfs testbed's anfs-console, same endpoints, telemetry on both).

Core's release (claude-code), merged in steps that each left main working (kernel unless named):
- 440cf1cf, sdk a9ef070, c9ec5f8b: the SDK caught up (agm.message.*, the validate family, list
  paging, roles retired), vendored into the ui and fleet-ui, their typed reads fixed.
- extensions cad17e3, 04f3674c, sdk 808bf9d, 5dde63c3: `lib/anfs/verbs` (92 verbs; a tool's own
  verbs are scope `own`, so core names no tool), a command's grant and short form from its verb,
  an `--arg` name a word (refused at load: wsm run's `cmd`, pim's and vsm's validate args).
- 0842760e: the implicit noun (`CLI_NOUN`; `cli_cmd "item list"` typed `dsm list`, method
  `dsm.item.list`) and `anfs tool validate`'s `grammar` row. No tool sets `CLI_NOUN` yet, so no
  method changed.
- 0660e432 and the store's GLOSSARY.md: standard method, action (consumers'), verb (developers').
- 431edfea: the plan shape, log.sh's `anfs_change`, `anfs_changes_plan`, `anfs_changes_end`,
  `anfs_changes_from` (rows, `-q`, JSON Lines, `next:`, exit 1 on failed or refused, nesting).
- 4476d5f7, extensions d167335, sdk 0b4370f, b183001a: the config group `config list|show|update|remove` (typed `ls`, `set`, `rm`).

Each RPC change regenerated the SDK and re-vendored the ui and fleet-ui in the same step; the ui's
tests (396 runs: only the known AppActions, AppRunningJob, HelpContents), fleet-ui's (24), the
agm, pcm, pmm, dsm and fleet plugins', and a headless Chrome check of the pages they feed (two
sizes, light and dark, no console errors) passed each time.

Transitional, on purpose (other organisations' tools load cli.sh too): cli.sh still accepts a
declared `--alias` and `--grant read` and the grammar row fails them; a declared `--grant read`
on a write verb stays a read (a dispatched run could not do it otherwise). The last core job,
after every tool's job: cli.sh refuses `--alias` and `--grant read` at load, and `CLI_NOUN`
defaults to the package's first kind's noun. Still to write in core then: the grammar row's
event check (an emitted type's verb in the past tense) and Q13's fixture run of each `-n`.

Asked (answered below): cnfs partitia's anfs engine (`partitia/anfs`, read-only to agents) against
the SDK of this release, checked in a scratch copy: 74 runs, 1 failure. To change, a cnfs write:
`partitia-anfs.gemspec` `~> 0.51.0.dev` → `~> 0.52.0.dev`; `Gemfile.lock`'s anfs-sdk
`0.51.0.dev.7` → `0.52.0.dev.1` (`bundle update anfs-sdk`); `test/.../errors_test.rb:60`'s
`needs anfs 0\.51\.x` → `0\.52\.x`. It calls dsm.answer, ask, doc, list, new.item, question,
show, state and wsm.list, new, show: none renamed by core; the dsm and wsm jobs rename them
(dsm.new.item → dsm.item.create, dsm.state → dsm.item.update, ...), each a hand-back like this
one. Rec: yes, the three changes as listed.

The partitia hand-back is done under the person's go on the timing work (2026-12-24): partitia b28b4a2 (the pin `~> 0.52.0.dev`, the SDK path) and 6803559; the engine's 75 runs pass, so the version test at errors_test.rb:60 already reads 0.52.

Asked (answered below): (from the paging work) the items lists in both uis stay read whole and page with pagy, because their facet counts, groups, Board and derived sorts need every item, which `dsm list` cannot give: a) give dsm derived sorts and a facet-counts query so the uis page in dsm, or b) keep it as it is. Recommended: b, paging in dsm saves nothing at about 900 items.

**Decided:** (the person, 2026-12-24, Q19) b: the uis keep reading the items whole and paging with pagy; dsm gains no derived sorts or facet-counts query for them.

Found by the cim group (2026-12-24): two cim tests fail on main since the core release, "help is in sections" and "site use … config set" (likely the config group and help changes); for cim's job in the extensions jobs.

anfs's job (claude-code), merged:
- kernel b398df00: state kinds (`class: state`, Q8: a machine's working data, no manifest, never
  in a source); the grammar row takes a `--passthrough` command (a door's tool) as outside it.
- kernel 549a8727, 4d870c12, 4eab67f0, sdk 318718e, extensions 7581839, anfs 949411a: anfs's
  renames as listed (`organization create|update`, `source create|update|pull`, `kind list|show`,
  `logs`), and `catalog show`, `event show`, `kind show` (each state kind has its list and show);
  update takes `<field>=<value>...` (`anfs source update anfs/kernel ref=v0.51.0`; `ref=` takes
  it off). The doors' forwards are `--passthrough`, so `anfs ppm` ... `anfs wsm` are gone (the
  shell function's too). anfs's nouns are core's state kinds (organizations, sources, catalog,
  kinds, events, services): no `validate <noun>`, no git scope, no reserved space name (the ui's
  and wsm's), no keeper beside core (ownership.sh); a tool whose first kind is state needs no
  `CLI_NOUN`. (C) `anfs service list|show|restart`: every unit file service.sh wrote in this HOME,
  whichever package wrote it, restart in the plan shape (launchd `kickstart -k`, or bootstrap
  when not loaded; systemd `restart`). anfs bus: `up`, `down`, `test`, each in the plan shape.
  `anfs-ui` is `anfs ui` (`CLI_TOOL`; its settings file stays anfs-ui's, `CLI_SETTINGS`): `up`,
  `down`, `plugin list|show`, `collection list|show` (anfs/ui's state kinds); its methods are
  `anfs.ui.*`, so the ui's own restart button (`anfs.ui.restart`) now names a real method.
  `anfs tool create` (typed `new`), `anfs callback list` by its verb. `anfs bug` and `anfs inbox`
  are gone already, `anfs event validate` never landed: nothing to rename.
- Tests: the named suites of each touched package (core's organization, source, source-pull,
  registry, callbacks, resolve, rpc-declared, service with two new tests, events, config; tool,
  bus, ui, fleet, ppm anfs-upgrade, wsm reserved, git onboard): only the known fails; ownership,
  layering, calls ok; the SDK's 85; the ui's 396 (the known three), fleet-ui's 24, the agm, dsm,
  fleet, pcm and pmm plugins'; a trial ui on 9473 (the bus unreachable on purpose) through
  Playwright's headless shell: Home, an organisation, its blueprints (from `anfs.kind.list`),
  notifications, events, spaces, two sizes, light and dark, no console errors. No partitia call is
  renamed (it calls no `anfs.*` method of these): no hand-back.
- Not done here: the event renames anfs emits (`source.updated` → `source.pulled`,
  `organization.*`, `source.added|changed` → `.created|.updated`, `notify.test` → `bus.tested`).
  anfsd emits and dispatches on `source.updated` (runtime's land, dispatch and postmerge) and the
  events repo, dsm, agm and the ui read them: one change across runtime, events and kernel, with
  anfsd rebuilt and restarted, after the runtime work in flight. Its own job.
- Not moved to the plan shape: organization and source create, update, remove and pull (sources.sh's
  own plan text, `gitsrc_plan`), implode, setup and upgrade: sources.sh and upgrade.sh are another
  agent's triage area today, so this job kept to their renames. Later, with them.
- The anfs grammar row still fails on two things the item does not settle (below).
- `anfs tool validate` never reaches anfs or ppm (they live in `distro/bin`, no package's
  `home/.local/bin`): their rows were checked by hand (tool.sh's `_tc_grammar` on each).

Asked (answered below): `anfs notify` (send, show, subscription list|create|remove) has no noun of
a kind, and anfsd runs `anfs notify send`. a) `anfs notification send`, `notification channel
list` (for show), `notification subscription list|create|remove`, a state kind notifications;
anfsd's call follows in runtime. b) `notify` a state kind as it is (noun notify). Rec: a.

**Decided:** (the person, 2026-12-24) a: `anfs notification`, its channels and subscriptions; anfsd's call follows.

Asked (answered below): `anfs source ssh` (a source's remote from https to ssh) ends in no verb.
a) `anfs source update [<source>...] --ssh`. b) a verb `ssh` added to the verbs file. Rec: a.

**Decided:** (the person, 2026-12-24) a: `anfs source update [<source>...] --ssh`.

**Decided:** (the person, 2026-12-26) the `--ssh` rename is dropped and `anfs source ssh` is removed
entirely (no alias, no message), as `wsm repo ssh` was (anfs-pdmzq): anfs does not switch a
source's remote; `ANFS_GITHUB_SSH=true` clones over ssh. No `--ssh` anywhere.

ppm's job (claude-code), merged: kernel 5e68a676, sdk 9204710, extensions 4b4164d.
- `CLI_NOUN=package`: `package list|show|install|upgrade|remove|prune|path|cd|move|implode`, typed
  as before (`ppm list`), the methods `ppm.package.*`; `ppm deps` is `ppm dependency list`,
  `ppm file add` `file adopt`, `file reset` `file release` (the plan heading and the `--commit`
  message say the new verbs). No `--alias`, no `--grant read`. ppm's other nouns are state kinds
  in its package.yml (software, categories, files, dependencies). `anfs_move_cli` names move
  under the tool's implied noun and declares `--changes` (wsm's move gets it with wsm's noun).
  The ui-kit's Packages kind lists with `ppm.package.list` and acts with
  `ppm.package.install|remove`; core's dashboard tiles read `ppm.package.list`; the ui's, fleet-ui's
  (its ui-kit too) vendored copies at sdk 9204710; git's install calls `ppm file adopt`.
- Tests: all 35 ppm files; core registry (41–43, 77, 78: also on main), rpc-declared, resolve (31:
  also on main), upgrade, system (6: also on main), move; tool; wsm move; git onboard; ownership,
  layering, calls ok; the SDK's 85; the ui's 396 (the known three, telemetry's flake), fleet-ui's 24,
  the agm, dsm, fleet, pcm and pmm plugins'; a trial ui on 9473 through Playwright's headless shell:
  Packages (Admin's and an organisation's), Home, two sizes, light and dark, no console errors.
  Partitia calls no `ppm.*` method: no hand-back. The runtime's tests carry their own fixtures
  (`ppm.list` in rpc_test.go, testfake): untouched, nothing calls ppm by the old names at run time.
- Not moved to the plan shape: ppm's actions (ppm is in a triage agent's area today): renames only.
- The live ui runs the source clone's code: `anfs ui restart` picks up the Packages kind's new
  method (until then its Packages page reads `ppm.list`, which no longer exists).

psm's job (claude-code), merged: kernel e9f12c2a, sdk 020bd1d.
- `CLI_NOUN=skill`: `skill list|show|install|remove|apply|upgrade|prune`, typed as before
  (`psm list`), the methods `psm.skill.*`; `sync` is `apply`, `update` `upgrade`; the aliases
  `add` and `status` go with every `--alias` and `--grant read`. `section show` came with the dsm
  job (core's group). psm's agents are a state kind (noun agent). `implode` takes `-n` and is in
  the plan shape. Callers: agm's sync (`psm apply`), psm's ppm callback, the ui's Skills kind
  (`psm.skill.list`, `psm.skill.show`), the keys table, docs and skills.
- Tests: psm's skills and scope (36 and scope 1: also on main), agm, core rpc, rpc-declared,
  sections, registry (41–43, 77, 78), upgrade-leftovers (1–3: also on main); tool; ownership,
  layering, calls ok; `anfs tool validate psm`: no fail (dry-run ok now: implode's `-n`);
  the SDK's 85; the ui's 396 (the known three), fleet-ui's 24, the plugins'; Skills and a skill's
  page on a trial ui through Playwright's headless shell, two sizes, light and dark, no console
  errors. Partitia calls no `psm.*` method: no hand-back.
- Not moved to the plan shape: install, remove, apply, upgrade, prune and agent remove print
  their plans as text through `_plan_say` and core's skill library (`anfs_skill_sync_rows`,
  shared with wsm): their own merge, with wsm's skill commands.
- The live ui reads Skills with `psm.skill.list` once restarted (`anfs ui restart`).

Asked (answered below): psm's `agent list|remove` lists and unlinks the harnesses skills are
installed for (Claude Code, OpenCode: the skills CLI's agent ids); the glossary's word for them
is harness, and agm already has `harness list`. a) `psm harness list|remove` (the state kind
harnesses). b) keep `agent`. Rec: a.

**Decided:** (the person, 2026-12-24) a: `psm harness list|remove`.

agm's job (claude-code), part A merged: kernel 1e19666b and 3b3485ab (the SDK vendored),
extensions 133a75c, runtime 1ec0dc7, sdk 2319d77.
- Renames: `apply` (sync); `session claim|create|remove|logs` (take, new, stop, read); `skip
  create|remove` (new, end; events `skip.created`, `skip.removed`); `interaction create`;
  `message count` (summary). Every noun a state kind; no `--alias`, no `--grant read`; every `-n`
  verb in the plan shape (`session claim|release|create|remove`, `skip remove`, `dispatch
  pause|resume`).
- `agm run` folded into session (anfs-wro23 Q14 b, lib/agm/headless.sh): `agm session ls
  [--headless]` (HOST `headless`), `show|logs|rm <id>`, `agm session create --event <id> [--route
  R]` (was redispatch). lib/agm/dispatch.sh: `agm dispatch pause|resume|show`, `agm dispatch
  route ls` (through `anfsd routes`), `agm dispatch -n <event>` (anfsd match). `agm unhandled`
  goes: `agm message ls --kind=unhandled`.
- (A) `anfsd.routes`: anfsd's key, `anfsd routes` (`--json` field `route`, ROUTE), `anfsd.rules`
  refused naming it; the anfsd block's schema, wsm's old-shape names and migrate, `anfs bus
  status`. Every space.yml of this host's sources checked (`wsm validate`, 13 spaces ok): none
  has `rules:` or `routes:`, nothing to migrate. The consumers' glossary: `route` (rule avoided:
  validate's word), and the headless agent session in agent session, wake, dispatch, pause.
- Callers: anfs/claude's hook (`message count --json`), bosun (`session claim`), herdr's
  template (`session create`), the adapters' `agm apply`; the agents collection's tile reads
  `agm.session.list` where host is headless.
- Tests: agm's 11 files (headless.bats was runs.bats), core rpc, anfsd bus and lib, wsm repos,
  validate, list, repo-move, migrate; claude (hook.bats "the space's wsm.anfs beats WSM_ANFS":
  also on main), bosun, herdr; runtime `go test ./...`; ownership, layering, calls ok; the
  agm plugin's 10; the SDK's 78; the ui's 396 (the same 10 as at e9f12c2a), fleet-ui's 24;
  Harnesses, Drift, a harness and a space's Hooks on a trial ui (9498) through Playwright's
  headless shell, light and dark, no page errors. `anfs tool validate agm`: grammar fails only
  on `work`. Partitia calls no `agm.*` method: no hand-back.
- Part B, done (2026-12-24, below: agm's job, part B). Was: `agm work` → `agm job` (`ANFS_WORK` → `ANFS_JOB`, `$XDG_DATA_HOME/anfs/work`
  → `jobs`): it renames every entry script's preamble (lib/anfs/work.sh, about 400 lines across
  kernel, extensions, anfs/anfs and runtime) and the home of every job in flight; landed while
  the wsm job and the triage agents work in `~/.local/share/anfs/work`, their next `agm work`
  fails and their branches conflict. It wants a quiet host: the merge, then at once the move
  (`mv ~/.local/share/anfs/work ~/.local/share/anfs/jobs`, then `git worktree repair` in each
  repository with a worktree there) and anfsd rebuilt. Also left: `wsm lease` into agm (Q8:
  the wsm job's), the Go names (`Rule`, `rulesCmd`) and the run record's `rule` field.
- Restart: anfsd (`anfs bus status` and `agm dispatch route ls` call `anfsd routes`, which the
  running binary lacks); the ui (`anfs ui restart`: the vendored SDK).

**Needs the person:** `agm dispatch` without `-n`: the decision names only the dry check (`agm
dispatch -n <event>`), so the command refuses (64) without it, pointing to `agm session create
--event <id>` (anfsd dispatches what arrives). a) keep the refusal. b) dispatch the event now (a
second way to ask for a headless session). Rec: a.

Kept in view (the person, 2026-12-24): deferred; until then it stays as built.

Asked (answered below): `agent.message` (a message into a session): this item's renames say
`message.sent`, anfs-wro23 Q18 says `session.input`, and `message.sent` is already a note to a
space's coordinator (anfsd's inbox, the coordinator's wake set). Not renamed. a) `session.input`.
b) `message.sent` with a kind. Rec: a.

**Decided:** (the person, 2026-12-24) a: `agent.message` → `session.input`.

Asked (answered below): part B (`agm job`, `ANFS_JOB`, the `jobs` directory) as one merge on a
quiet host, the coordinator moving the directory and rebuilding anfsd right after. Rec: yes,
when the wsm job and the triage agents have landed.

**Decided:** (the person's go, anfs-wro23 Q15) yes: started 2026-12-24 once the host was quiet.

agm's job, part B (claude-code), merged: kernel 93628eaa, extensions 968e986, anfs/anfs 7966bb3,
runtime 9280fc3, sdk 4b15373.
- `agm job new|add|list|show|path|cd|env|run|merge|remove` (was `agm work`), the methods
  `agm.job.*`, agm's kind `jobs` (noun `job`); `agm work` and `anfs work` are 64, no alias.
- `ANFS_JOB` (was `ANFS_WORK`; `ANFS_JOB_SAID`, `ANFS_JOB_TMP`, `ANFS_JOB_DIR`; `agm job env`'s
  `ANFS_JOB_NAME` and `ANFS_JOB_NUMBER`, were `ANFS_WORK_JOB` and `ANFS_WORK_NUMBER`), core's
  `lib/anfs/job.sh` (was `work.sh`: `anfs_jobs_home`, `anfs_job_find|where|map|handover`) and
  every entry script's preamble in kernel, extensions and anfs/anfs; the jobs home
  `$XDG_DATA_HOME/anfs/jobs`, a job's temp dirs `anfs-job-<uid>-<n>`, `pmm-job-<uid>-<n>`; no
  fallback to `anfs/work`. Docs, AGENTS.md, the agm and bug-fix skills, the glossary,
  COMMANDS.md.
- runtime: a route's `job:` runs `agm job new|path|env`; `config.Paths.Jobs`; the Go names
  `space.Route`, `Space.Routes`, `routesCmd`, `RouteKey`; the run record's, an approval's, a
  redispatch request's and `anfsd match --json`'s `rule` is `route` (agm and anfsd's library
  read and write `route`). The events' data keep `rule` (the event spec's REGISTRY.md: its own
  change, not made here).
- SDK: the schema exported from the job's tools (only agm's ten methods changed), regenerated,
  vendored into the ui and fleet-ui.
- Tests: agm job (36), headless, message, upgrade, agm; core job (two fail on main too), config,
  conf, isolation, cd, system, bash (only main's fails), tool, callback; anfsd lib, bus, anfsd;
  wsm repo-move; extensions bitwarden, ventoy, ssh-key, git account, ruby gem-local, claude hook
  (main's fails only); runtime `go test ./...` ok; ownership, layering, calls ok; `anfs tool
  validate tool` agm as main (grammar fails on `job` as it did on `work`); SDK 85 runs (RuboCop's
  two are main's); ui 391 runs on the host (main's failures, telemetry's flaky one aside),
  fleet-ui 24, the agm plugin 10; Harnesses, Drift, a harness and a space's Hooks on a trial ui
  (127.0.0.1:9499, fixtures) through Playwright's headless shell, light and dark, no page errors.
- After: the coordinator moves `~/.local/share/anfs/work` to `~/.local/share/anfs/jobs` and runs
  `git worktree repair` in each repository with a worktree there, rebuilds anfsd, restarts the
  ui (the vendored SDK).

pcm's job (claude-code), merged: kernel bfaaa359, sdk 0b32a49, extensions 7eb5ced.
- `CLI_NOUN=container`: `container list|show|path|cd|install|up|build|down|remove|bind|unbind|ps|
  exec|logs|run|shell|reset|upgrade`, typed as before, the methods `pcm.container.*`, their
  argument `container` (was `service`; `-s --service` stays: a compose service). `down`'s alias
  `stop` goes with every `--alias` and `--grant read`; a stack's stopped container is `down`.
  `machine supported` is `machine show` (`--detail text`, 69 as before; stm's `supported:` check).
  `init` and `implode` take `-n` (init's plan a row; implode's its list, then stops). pcm's
  snapshots and podman machine are state kinds (container-snapshots, podman-machines: pmm has
  snapshots and machines of its own). `validate container` was g2buy's.
- `outdated` is `upgrade -n`: none or several containers is the survey, as outdated was (a row per
  image tag; SUPPORT, product, cycle and eol in the row and its JSON; `outdated.json` still
  written, validate's support rule unchanged but for its words); one container is the plan (its
  row, then upgrade_check's steps; a blocked or unknown one is its row, exit 0; a refusal comes
  after the row, exit 1). `--json` is `{"services": [...]}` either way, `"steps"` with one. The
  first column stays SERVICE (`service`): CONTAINER would be the kind's, and SOURCE (the source's
  pin) beside it then fails validate's columns rule.
- Callers: the ui-kit's Restart (`pcm.container.down` and `up` with `container:`), the pcm plugin's
  kind and toggle, stm's supported check, the keys table, docs, the pcm-containers skill, the
  postgres and authentik READMEs.
- Tests: pcm's own suites are off for agents (AGENTS.md, "pmm's and pcm's suites are off"):
  updated for the new names (upgrade.bats's outdated tests now `upgrade -n`, machine.bats), not
  run; the person runs them with `ANFS_TESTS_PMM_PCM=1`. Run: core rpc-declared, rpc, registry
  (41–43, 77, 78), resolve (31), stm stacks (49: also on main), tool; ownership, layering, calls;
  `anfs tool validate pcm`: no fail (grammar, dry-run and help-width ok now); the SDK's 85; the
  ui's 396 (the known three), fleet-ui's 24, the plugins'; a smoke of upgrade -n, init -n,
  implode -n and machine show in a temp HOME with fakes first; Containers and Admin on a trial ui
  (the job's plugins) through Playwright's headless shell, two sizes, light and dark, no console
  errors. Partitia calls no `pcm.*` method: no hand-back.
- Not moved to the plan shape: pcm's actions (pcm is in a triage agent's area): renames only.
- `pcm upgrade -n` is a write grant, as every run of a write verb is (methods.sh's cli_grant reads
  no `-n`); outdated was a read, so a run (anfsd denies it writes) cannot survey upgrades now.
- The live ui: its Restart button calls `pcm.down` until restarted; restart it from a terminal
  (`anfs ui restart`). A ui that reloads its plugins (development) breaks on the pcm plugin's
  `pcm.container.list` until its app is restarted with the new SDK.

**Needs the person:** a `-n` run of a write verb needs the write grant (cli_grant), so `pcm
upgrade -n` (once `outdated`, a read) and every other preview are refused to a run. a) a `-n` run
of a command declared `--changes` is a read (cli_grant and the schema), for every tool. b) keep
it. Rec: a.

Kept in view (the person, 2026-12-24): deferred; until then it stays as built.

pmm's job (claude-code), merged: kernel dddfd35b, sdk 6d0c589.
- `CLI_NOUN=machine`: `machine run|up|down|apply|shell|exec|logs|ps|list|show|reset|remove|path|
  cd|install`, typed as before, the methods `pmm.machine.*`; `provision` is `apply`, `image new`
  `image create`; `down`'s alias `stop` and `shell`'s `ssh` go, with every `--alias` and `--grant
  read` (logs' grant is its verb's; `-f` a write as before). `init` and `implode` take `-n`
  (implode's list now on stderr), `image push` is `--changes` (it had `-n`). pmm's snapshots and
  networks are state kinds (machine-snapshots, networks); machines and images name their nouns; a
  stack's stopped machine is `down`. `validate machine` and `validate image` were g2buy's.
- Callers: the pmm plugin's machines kind (`pmm.machine.list`, up and down by `machine`), the keys
  table, the images' READMEs, docs, the pmm-images skill, stm's stacks test.
- Tests: pmm's own suites are off for agents: updated (project, dry-run, machine, image-sources,
  e2e), not run. Run: core rpc-declared (13: agm's `unhandled`, also on main), registry, resolve,
  stm stacks (49: also on main), tool; ownership, layering, calls; `anfs tool validate pmm`:
  grammar, json, dry-run ok (command-help's `run -h` 28/25 as on main); the SDK's 85; the ui's 396
  (the known three), fleet-ui's 24, the plugins'; a smoke of init -n, implode -n, apply and the
  gone aliases with fakes first; Machines, Images and Admin on a trial ui (the job's plugins)
  through Playwright's headless shell, two sizes, light and dark, no console errors. Partitia
  calls no `pmm.*` method: no hand-back.
- Not moved to the plan shape: pmm's actions (a triage agent's area): renames only.

**Decided:** (the person, 2026-12-27) Q23 b: the standard already says it (every command ends in
its verb), so `<tool> <kind> validate`, reversing g2buy Q2's exception. Q27 yes: a verb that acts
on the tool's whole domain keeps no implied noun.

**The person (2026-12-27), on Q24-25:** `agm job worktree create` is very long; something like
`agm worktree create ... --job <job>` instead, and perhaps a standard limiting how deep a command
goes. Likewise Q25: `agm route check|list`, if routes belong to nothing but dispatch. Both kiv,
reviewed at the keyboard before anything is built, with a new question:

28. Q28: A depth standard: a command is `<tool> <noun> <verb>` (a method `<tool>.<noun>.<verb>`),
    one noun; a resource inside another becomes a noun of its own, named for itself, its parent a
    flag or an argument (`agm worktree create <repo> --job <job>`, the job the current
    directory's by default; `agm route list|check`; `anfs notify`'s subscriptions, dsm's
    questions alike). Today 367 of 461 methods are already that deep; the deeper are 59 + 8: every
    tool's standard `git history list|show` (kept as the standard family, or flattened), `anfs
    <ui|bus|tool|callback> ...` (tools under the umbrella, counted as the tool), and a handful
    (`agm.dispatch.route.list`, `anfs.notify.subscription.*`, `dsm.record.question.*`,
    `dsm.git.branch.list`). To check for Q25: routes are anfsd's (space.yml's `anfsd.routes`, the
    rules `anfs bus status` counts), so who lists and checks them, agm or anfsd, is part of it.
    Rec: yes.

**Decided:** (the person, 2026-12-27) Q26 b: the API's own methods are `rpc.version`, `rpc.detach`, `rpc.detached`, beside `rpc.discover`.

**Q26 reopened** (the person, 2026-12-27): does `rpc.version` read as the RPC's own version; should
it be namespaced under anfs? The coordinator: JSON-RPC 2.0 reserves names starting `rpc.` "for
rpc-internal methods and extensions"; `anfs.version` returns more than the API's version (anfs's,
the release's, every installed tool's), so `rpc.version` would misname it, while detach and
detached are the API's own mechanism (calls that outlive a request), which is what `rpc.` is for.

29. Q29: Q26 split: `anfs.version` becomes `anfs.version.show` (anfs's installation, the tool
    grammar; the SDK's check reads its `version`), and `anfs.detach|detached` become
    `rpc.detach|detached` (the API's own mechanism, beside `rpc.discover`). Rec: yes.

**Decided:** (the person, 2026-12-27) Q29, its first half: `anfs.version` becomes
`anfs.version.show`. Its second half reopened: why should detach and detached be `rpc.`, not anfs's?

30. Q30: A detached call (a call that outlives its request) is a resource of anfs's: a)
    `rpc.detach|detached`, an extension in JSON-RPC's reserved namespace (allowed: the spec keeps
    `rpc.` for "rpc-internal methods and extensions"; nothing overloaded); b) `anfs.call.create`
    (detach) and `anfs.call.show` (detached), the tool grammar's noun and verbs, `anfs.call.list`
    and `anfs.call.remove` (cancel) later at no new shape, a model in the SDK like any other;
    `rpc.` kept for `rpc.discover` alone. Rec: b.

**Decided:** (the person, 2026-12-27) Q30 b: a detached call is `anfs.call.create|show` (list and remove later); `rpc.` stays for `rpc.discover` alone. Q26 and Q29 settle on `anfs.version.show` and `anfs.call.*`.

**Decided:** (the person, 2026-12-27) Q28 yes: a command is `<tool> <noun> <verb>`, one noun; the
umbrella tools under anfs count as the tool; the standard git family (`git history list|show`,
`git status|diff|check`, dsm's `git branch list`) is exempt; dsm's questions become `dsm question
list|show`. Q24 yes: `agm worktree create|list|remove <repo...> [--job <job>]`, the job the current
directory's by default, in place of `agm job add`. Q25 yes: the routes move into agm's block of
space.yml (`agm.routes`, beside `agm.coordinator` and `agm.hooks`; a `wsm migrate` step rewrites
`anfsd.routes`), anfsd the engine that runs them; `agm route list|check <event...>` (check reads
only), `agm dispatch pause|resume|show` unchanged. Every question of the sweep is answered.

**Decided:** (the person, 2026-12-27) Q31 yes: `agm sandbox show|remove [--job <job>]` in place of
dowel's `agm job sandbox show|remove`. And Q32 (asked in the talk): the coordinator is its own
noun, every space having one: `agm coordinator claim|release|show` in place of `agm session
claim|release` and `agm session show <space>`.

**Decided:** (the person, 2026-12-27; written "Q25 b", the question that amends Q25) Q33 b: dispatch
routes (wake a coordinator, run a handler) in `agm.routes`; notify routes stay anfsd's
(`anfsd.routes`, or renamed `anfsd.notify` in the build), core's notify. Q34 yes: `anfs notification
send|show` (channels folded into show), `anfs subscription list|create|remove`. Q36 yes: `wim log
create <item>` (`wim.log.create`). Q35 asked back: is it the Q&A on items (`items/<id>.qa.yml`,
anfs-nvjor)? Yes: Q35 renames only its commands.

**Decided:** (the person, 2026-12-27) Q35 moved out to anfs-31njv, decided later: it does not block the sweep, and dsm's ask, answer and wait stay as they are until it is.
