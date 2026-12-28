---
type: item
id: anfs-0zvi6
title: "One rule for the active space in every tool: --space, then ANFS_SPACE, then the directory"
kind: plan
state: draft
unit: cli
needs: person
alias: [pigeon]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T10:21:00+08:00"}
---

# One rule for the active space in every tool: --space, then ANFS_SPACE, then the directory

## Spec

The person (2026-12-28, through the coordinator): to run `wim update` on the technical docs an
agent first had to `cd` into the space's directory. Needing the directory to name a space leaks the
layout. A space should be selectable by name, the same way in every tool: the person's idea is the
environment (an organisation, a space within it, and the full path as a third), so a person sets
the organisation, or the organisation and the space, in one go. "Space-aware" would be a
developers' term: a tool is space-aware or not, and if not, why not.

This item is the inventory of every installed tool and the rule proposed. Nothing is built.

Builds on nozzle (anfs-pdmzq: wsm's active space, `--space SPACES`, merged) and ridge (anfs-xt1ee:
lists scoped by the directory, `ANFS_SCOPE`); the paths register (navy, anfs-61j5z) says where an
organisation's jobs, machines and containers live; goat (anfs-4s9vo) scopes containers and VMs.

## What is there today

The inventory, each tool's commands, tests and the code they resolve through:
[the research](anfs-0zvi6-one-rule-for-the-active-space-in-every.research.md).

- **118 commands act on a space, its organisation's things or its store** (wsm 22, dsm 28, wim
  15, agm 21, cxm 9, rsm 5, vrm 4, mx 5, hrm 3, dvm 2, ovm 2, pim 2). **110 take the space by
  name** (a `--space`, `--repo` or `--store` flag, or a SPACE argument) and work from outside
  every space. **One reads the environment** (`agm interaction create`, a copy of the event log's
  rule); **none follows all three** (flag, environment, directory). `ANFS_SPACE` is set by `wsm
  exec` and read only by core's event log and that copy.
- **The directory is read four ways**: dsm and wim by the repository's git (a governed repo is its
  store's: they work in a job's worktree); wsm's lists through core's scope.sh, and only with
  `ANFS_SCOPE=directory` (the default is `all`); wsm's `path` and `exec`, agm's hooks and cxm by
  the canonical path (a source link inside a space is in no space); agm's coordinator and messages
  by the nearest `space.yml` above. Tested today in `technical/kernel` (a source link): `wsm ls`
  and `agm coordinator show` say anfs/technical, `wsm path` and `cxm context show` say "not inside
  a space". In a job's worktree: `wsm ls` scopes to the organisation, `agm coordinator show` fails,
  an event goes to the machine scope.
- **About fifteen copies of the resolution**: three in core (events.sh's `anfs_event_space_at` and
  `anfs_event_space_named`, paths.sh's `anfs_space_path`, scope.sh's `anfs_scope_at`,
  `anfs_scope_name`, `anfs_scope_org`), twelve in tools (wsm 2, dsm 2, agm 4, cxm, vrm, pmm, mx).
- **An item's id does not find its store**: `dsm show anfs-pdmzq` and `wim show nozzle` from `~`
  fail ("not a document store") though the prefix names the store. So `agm job create --item
  anfs-todoh --name x anfs/kernel` from `~` fails: agm's `_aj_item` runs `wim show` in the current
  directory, though its repo argument names the organisation (the coordinator's case, 2026-12-28).
- **Rightly not space-aware**: what is the machine's or the person's (ppm's installs, stm, tsm,
  vsm, iso, ventoy, pikvm, rpi-imager, bitwarden, opm, ssh-key, git-account, `anfs source`, `anfs
  path`, `anfs organization`). **Organisation-aware**: ppm, psm and pcm's lists (scope.sh), pmm's
  machines (the project's directory, else `PMM_ORG`, else the person's organisation), agm's jobs,
  fleet's nodes.
- **The ui's RPC passes the space**: its plugins call `dsm.store.show(space:)`, `wsm.space.list`
  with `space`; anfsd runs a method in no space's directory, so a method only the directory can
  aim (`agm coordinator claim|release`, `agm session create`) cannot be aimed over RPC.

## The rule proposed

One resolver in core gives every tool the **active space** (the consumers' glossary's term,
nozzle's): **the space named on the command line, else `ANFS_SPACE`, else the directory, else
none**; its organisation is the path's first segment. Every tool that acts on a space uses it;
the tools' copies go. Its parts are the questions below (Q1 to Q14), worded so yes takes them.

- `--space` (or the command's SPACE argument) takes a space as wsm names one (a path, a bare name
  from the directory, a space id); wsm's lists keep their comma list and `all` (nozzle).
- `ANFS_SPACE` holds one space path: `anfs` (the organisation, its root space and below) or
  `anfs/technical`. Set it with `wsm space use <space>` (a shell function, as `wsm cd` is; `use` is
  in core's verbs already).
- The directory is one walk, the logical path first, then the canonical; a job's worktree is its
  job's space.
- A record id with a store's prefix is read from that store from anywhere.
- Organisation-level commands take the active space's organisation, `--organization ORG` to name
  one.
- A job records its space and exports `ANFS_SPACE` (its env, its sandbox, a headless session).
- RPC never resolves from anfsd's directory or environment: a method takes `space` as a param.
- Each package declares whether it is space-, organisation- or machine-scoped, with a why for the
  last; `anfs tool validate` holds it to that.

## Found on the way (not this item's)

- **agm's guard covers nothing on this machine now**: `~/.cache/anfs/tools/agm/guard.tsv` (written
  09:49 today) lists no spaces, so `agm guard ls` is empty and `agm guard check` lets every path
  through. A fresh discovery (`AGM_CACHE_HOME` elsewhere) gives `anfs/technical block`. The
  discovery caches a failed `wsm ls` (`_agm_wsm_spaces_json`'s `|| '[]'`) until a watched path
  changes. Handed to the coordinator; cache left as found.
- **`dsm notice list` in anfs/technical**: "no register: its tree's top has no document store":
  the root space `anfs` declares no `dsm.stores` since the restructure.

**Needs the person:** answer Q1 to Q14 (beside this item). Q1 to Q4 settle the rule; Q14 is for a
domain-modeling session, settled there.

1. One resolver in core (scope.sh's, grown) for the active space, used by every tool that acts on
   a space; the twelve copies in tools go, and dsm keeps only its mapping of a space or a governed
   repository to its store. Rec: yes.
2. The order: the command line (`--space`, or the command's SPACE argument), then `ANFS_SPACE`,
   then the directory, then none, and no configured default: a person who wants one exports
   `ANFS_SPACE` in their shell profile. With none, the command says what it needs (`which space?
   --space, ANFS_SPACE, or run it in one`). Rec: yes.
3. The environment wins over the directory: an agent pinned to its space stays there whatever
   directory it reads; when the two differ the command says so in one line on stderr
   (`anfs/technical (from ANFS_SPACE; the directory is rws/technical's)`). No: the directory wins,
   the environment applies only outside every space. Rec: yes.
4. The variables (a choice): (a) one, `ANFS_SPACE`, a space path (`anfs` or `anfs/technical`), the
   organisation its first segment, so setting the organisation alone is `ANFS_SPACE=anfs`; (b)
   three, as the person sketched: `ANFS_ORGANIZATION`, `ANFS_SPACE` within it (`technical`) and a
   third with the full path, derived; (c) two: `ANFS_ORGANIZATION` and `ANFS_SPACE` (the full
   path), the organisation derived from the space when both are set and a mismatch refused. Rec:
   a: one value cannot disagree with itself, and it is the variable `wsm exec` and the event log
   already use.
5. `ANFS_SPACE` holds a space path, never a bare name (a bare name is the flag's, resolved from
   the directory once); a space id (the ten characters) is accepted too and resolved to its path.
   Rec: yes.
6. `wsm space use <space>` sets it in the shell (a shell function, as `wsm cd`; `use` is core's
   verb "make a site the one the commands act on"); `wsm space use` alone prints the active space
   and where it came from; `wsm space use -` clears it. Rec: yes.
7. Lists: a space named (flag or `ANFS_SPACE`) narrows the typed command's lists whatever
   `ANFS_SCOPE` says; `ANFS_SCOPE` keeps governing the directory alone; a tool another tool runs
   is never narrowed by the environment (scope.sh's "only the command typed"), while a command
   acting on one space follows it in any process (as an event does today). Rec: yes.
8. The directory is one walk in every tool: the logical path first (a source link inside a space
   is in that space), then the canonical; dsm's repository lookup (a governed repo is its store's)
   stays as the store step. Today wsm `path`, `exec`, agm's hooks and cxm take the canonical path
   and fail in `technical/kernel`. Rec: yes.
9. A record id with a store's prefix is read from that store from anywhere (`dsm show
   anfs-pdmzq`, `wim show anfs-pdmzq`, `agm job create --item anfs-todoh` from `~`), before an
   active space is needed; an alias still needs one. Rec: yes.
10. Organisation-level commands (what lives in an organisation's directory: jobs, machines,
    containers; ppm's, psm's and pcm's lists; fleet's nodes) take the active space's organisation
    by the same resolver, and `--organization ORG` where one must be named; pmm's `PMM_ORG` goes.
    Rec: yes.
11. A job pins its space: `agm job create` writes `space:` in `.job.yml` (the active space, or with
    `--item` the item's store's space), and `agm job env`, `agm job run`, the sandbox and a
    headless session export `ANFS_SPACE`, so every command in a job's worktree acts in it. Rec:
    yes.
12. RPC: the rpc runner clears `ANFS_SPACE` and no method resolves from anfsd's directory; every
    method that acts on one space takes `space` as a param, and those that lack it gain it (`agm
    coordinator claim|release`, `agm session create`). Rec: yes.
13. Each package declares its scope in `package.yml` (space, organisation or machine, with a why
    for machine) and every space-scoped command takes `--space` through one cli.sh option; `anfs
    tool validate` gains a row for it. Rec: yes.
14. The words, for a domain-modeling session with the person: "space-aware" for a tool or command
    that takes the active space by this rule, and the word for one that is rightly not
    (organisation- or machine-scoped); and the word for `anfs/technical`, which the code calls a
    space's path (`wsm path`, events' `spacepath`), dsm's and wim's help an "id" (`--space id`),
    while the developers' glossary's space id is the ten-character one. Rec: yes.

## Log

### 2026-12-28

- Built first (the person, 2026-12-28): pigeon, pug and weasel in one job once cowbell's step-9 helpers finish, before Quire's chain (hearth, anfs-vpwr0, waits on all three); the ui on anfs-model runs beside it.
- Reviewed again from the start (the person, 2026-12-28): Q1-Q14 answered; Q4 a and Q5 as pug (anfs-5q0ek) Q8 settled them; Q13 b (a command's scope on the command, nothing in package.yml; the rule that package.yml is for operations and configuration in kernel's AGENTS.md, 51e58e13). Build: with pug's rename and weasel, after cowbell's steps 8 and 9.
- The person (2026-12-28): when pigeon is taken up again, every question is reviewed again, answered ones included.
- The answers of 2026-12-28 to Q2, Q3, Q7, Q11 and Q12 settle the rule, not the name: where they say ANFS_SPACE, read 'the space variable', whose name and shape the environment-variable audit settles with Q4-Q6 (the person, correcting the coordinator).
