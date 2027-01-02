# ANFS

ANFS (Agent Native Full Stack) makes a machine reproducible from git repositories you control, and gives the agents that work on it the same footing as the people who do: an identity, an event log, an inbox, and work dispatched to them in isolated jobs.

## What it is

ANFS is built in layers, each a small set of tools with one idea of where things come from.

- **The core toolkit.** Small bash tools that read **sources**, git repos listed in priority order: `ppm` for packages (software and dotfiles), `pcm` for podman compose services, `pmm` for virtual machines, `psm` for agent skills, `wsm` for spaces, and `anfs` for the sources and the commands that span them. Your repo sits on top, so you override one file from a shared repo without forking it. A machine is disposable: everything that makes it yours is committed, and `anfs implode` takes it back to vanilla.
- **The stack.** The shared source of packages, containers and skills (shells, editors, languages, agent harnesses, Postgres and friends), grouped by category. An organization ships its own the same way: one repo with `packages/`, `containers/`, `skills/`, `spaces/` and `stacks/`.
- **The bus.** Every tool appends what happened to an event log per space (CloudEvents, one JSON line each). `anfsd`, the daemon, ships the log to NATS JetStream for programs to consume, runs each space's dispatch rules (an event starts an agent in a job of its own, supervised), and lands what an agent committed once a person approves it in `anfs inbox`. The event format is a standalone spec, [anfs-io/events](https://github.com/anfs-io/events), so the layers built on ANFS speak it in production without anfsd.
- **Spaces.** A space is a directory with a `space.yml` and a stable id, linked into `~/spaces/`. It holds an organization's or project's repositories, skills and rules, and it is where agents and people work together: its events, its roles (a Claude Code session can hold its `coordinator` role), its approval policy.

```mermaid
flowchart LR
  S["sources<br/>git repos"] --> T["toolkit<br/>ppm pcm pmm psm wsm"]
  T --> SP["spaces<br/>~/spaces"]
  T -->|events| L[("event log")]
  L --> D["anfsd<br/>bus, dispatch, inbox"]
  D -->|runs agents in jobs| SP
  P["person"] -->|anfs inbox approve| D
```

Each layer serves the ones above it: ANFS is the foundation, and the organizations and products built on it (Roteoh, RWS, LGAT, cnfs) consume it as spaces and sources of their own.

This repository is for **developers**, the people who build or extend [anfs](https://github.com/anfs-io/system) and [anfs-extensions](https://github.com/anfs-io/anfs-extensions): their conventions and standards, internals, and how anfs got here: what is being done now, plans, findings, decisions and why. **Consumers**, who use the toolkit, read core's [docs/](https://github.com/anfs-io/system/tree/main/docs): how it works now and how to get it working, kept current with the code; a change to how something works updates it there.

## Contents

### Start here

- [COMMANDS.md](records/ah87250a21-commands.md): every command, by what you want to do: set up a machine, install packages, work in a space, run agents, report a bug, approve in the inbox, watch events, coordinate with Claude Code, troubleshoot; then a reference per tool.
- [AGENT-NATIVE-OVERVIEW.md](records/hnvnmb4si4-agent-native-overview.md): a one-page map of the agent-native work: the bus, how an event flows, who takes part.

### Direction and plans

- [AGENT-NATIVE.md](records/k4jk7bpdln-agent-native.md): what the A in ANFS means: the primitives agents get (work items, events, identity and inbox, dispatch, grants, supervision), principles and decisions.
- [AGENT-NATIVE-REVIEW.md](records/t1aezijdxn-agent-native-review.md): a review of that plan and its first implementation, with recommendations.
- [ROADMAP.md](ROADMAP.md): the master checklist for the toolkit: images, one API, deployment, in order.
- [ROADMAP-apps.md](ROADMAP-apps.md): the second roadmap: apps, infrastructure, components.
- [items/](records/): every piece of work, one file each: plans, bugs, ideas and tasks (`wim list`, `wim list --unit <unit>`, `wim show <id>`). What was BACKLOG.md is here; [MIGRATION.md](MIGRATION.md) maps the old paths and entries to their ids.

### Directories

- [units/](records/): one file per unit of work (`units/<unit>.md`: objective, state, decisions, and a generated list of its items). Good entry points: [agents](records/4oxn1ouk65-agents.md) (the bus, dispatch, inbox, coordinator), [stacks](records/g3hz3eprph-stacks.md), [wsm-spaces](records/5lzols7sd3-wsm-spaces.md), [report](records/rrj1q1u17g-report.md), [tutorial](records/14srfntttz-tutorial.md).
- [notes/](records/): evaluations and one-off investigations: [orchestrators](records/op6dkcqdek-orchestrators-eval.md), [ONCE and ingress](records/vm3qa4rnww-once-eval.md), [shell snippet order](records/b0oglj82jg-shell-sort.md), [package debug mode](records/xw2cq1oji8-dev-debug.md), [herdr and the bus](records/sn52t8b51p-herdr-eval.md), [old names](records/ux1njp9s30-old-names.md), [what will make development go faster](records/roi3zadogj-dev-speed.md). For developers: [a document store's internals](records/36bqb2xr9p-document-store-internals-for-developers.md), [dsmd, the store engine kept resident](records/shjd31brgi-dsmd-for-developers.md), [a job's sandbox](records/b9jp836k47-job-sandbox-for-developers.md), [notifications](records/k1qq3pzrel-notifications-for-developers.md).
- [standards/](records/): the rules developers follow, each owned by a unit: [Roda apps: conventions](records/026wmf03oc-roda-apps.md).
- [adr/](records/): architecture decision records, named `<package>-NNN-<title>.md`: [op-001 remote credential forwarding](records/fnes4st9ev-op-001-remote-credential-forwarding.md).
- [dev-process/](records/faf5g68iqu-readme.md): how anfs itself is developed: the tracking format, the dev loop, the handoff between sessions.
- [reviews/](records/): reviews of the environment the toolkit runs in: [Claude Code settings](records/lxl1qgjydf-claude-settings.md).

## Repository layout

The docs are a dsm docs store, format 2 (documents typed in their front matter: `dsm docs`, `dsm decisions`): core's
[packages/dsm/FORMAT.md](https://github.com/anfs-io/core/blob/main/packages/dsm/FORMAT.md)
holds the rules, and `dsm validate` checks them.

```
units/<unit>.md     a unit: objective, state, decisions (### D<n>.), its items (generated: dsm units sync)
items/<id>-<slug>.md  a piece of work: kind plan, bug, idea or task; state draft, ready, done, dropped;
                    the body is its spec, its log under ## Log or in <id>-<slug>.log.md
MIGRATION.md        format 1's paths and BACKLOG entries, and their ids
notes/              evaluations and one-off investigations
adr/                architecture decision records, named <package>-NNN-<title>.md
reviews/            reviews of tools and settings around the toolkit
dev-process/        how anfs itself is developed: the tracking format, the dev loop (README.md)
```

Ids are `anfs-<base36>` (`anfs-7k3q`), random and permanent. An open item also has an alias, one
plain word (`falcon`) taken wherever its id is, and said for it (`falcon Q3`); an item made from a
format 1 plan keeps its old name there too (`alias:`: `wim show machines/09` finds it). Whether
an item is active or merged comes from git: every commit for it carries the trailer `Dsm-Item:
<id>` (one line per item; commits from before dsm, under the old trailer, through
`.anfs/commits-map.tsv`). New work:
`wim new --kind <kind> --unit <unit> <title>`; commit only your paths
(`git commit --only -- <paths>`).

Docs written before the repos merged use old names: see [records/ux1njp9s30-old-names.md](records/ux1njp9s30-old-names.md).
