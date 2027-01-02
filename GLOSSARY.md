---
type: document
kind: glossary
title: Glossary
description: "The developers' words for anfs, one per concept, with where each was settled and its old names; the consumers' words are kernel's docs/concepts/glossary.md"
---

# Glossary

For developers of anfs: the words of its internals, its format and its workflow, one per concept,
with where each was settled. A word a person using anfs meets (source, resource kind, space,
document store, item, unit, epic, the bus, Help, ...) is in the consumers' glossary, kernel's
[`docs/concepts/glossary.md`](https://github.com/anfs-io/system/blob/main/docs/concepts/glossary.md),
and never defined twice. A term is settled by the person: an agent proposes it and writes it here
in the commit of the item that settled it (FORMAT.md 2.13; the `domain-modeling` skill).

## Audiences and layers

### developer

Someone, or an agent, who builds or extends anfs, and reads the document store: its conventions,
internals, plans and decisions.

- Avoid: builder
- Old names: builder
- Decided: anfs-6uzof, anfs-jtecu

### the person

The human a space's agents work for and answer to: the one who approves, merges and pushes. The
consumers' pages say you.

- Avoid: the user, the human
- Decided: anfs-wro23

### opening night

anfs's first public release: the first time people outside its organisations use it. Items it
must have are tagged `opening-night`; security items carry `security` too.

- Avoid: launch, GA, v1
- Decided: anfs-30gku

### core

The layer anfs/kernel holds: the tools, their libraries and the contracts the layer above adapts
to. Core never names the stack layer, a harness or a stack tool.

- Old names: the anfs source, the core source (anfs-io/system)
- See: [old names](records/ux1njp9s30-old-names.md), kernel's docs/architecture/overview.md ("On one machine")

### stack (the layer)

The layer anfs/extensions holds: the harnesses, their adapters and the tools above core, such as
cim and ovm; it may use core.

- Old names: the ai, pde, pdt and utils sources, the stack source (anfs-io/stack, now anfs-io/anfs-extensions)
- See: [old names](records/ux1njp9s30-old-names.md)

### core's package

anfs/core: what of core goes in a home (`anfs.env`, the shell helpers, the git hook pieces); a
person's own source layers over it with a `core` package.

- Old names: anfs/anfs (the package; the source anfs/anfs keeps its name)
- Decided: anfs-mku3m

### layer mark

A package's `meta.layer`, which `ppm validate` checks its dependencies against: `core`, `agents`,
`common`, `agents-extensions`, `fleet`, `fleet-extensions` or `person`.

- Avoid: the anfs layer, the anfs-extensions layer
- Old names: anfs, anfs-extensions (the marks; validate still reads them, with a warning)
- Decided: anfs-k61py, anfs-mku3m

### meta

The `meta:` part of a package's `package.yml`: what its tool is (its kinds, its block and that
block's schema, its RPC, ui and git records, its layer, the document types it keeps and their
defaults), never edited by a person.

- Avoid: manifest (the whole package.yml)
- Decided: anfs-pfjaa Q37, anfs-gzh5w Q16

### rename stub

The package left at a renamed package's old name for a release or more, `meta.renamed` and a
dependency on the new name only, through which an older ppm upgrades and this one folds the old
name's records into the new one.

- Decided: anfs-mku3m

### contract

What core defines and a stack package provides the other side of: an event type, a file format,
a package's `meta:` key or an extension point.

### adapter

A stack package's side of a contract, which core discovers and never names.

### verb

A command's last word, a standard method or an action, declared once in core's `lib/anfs/verbs`
with its grant, whether it takes `-n`, its inverse and its past tense (its event's).

- Avoid: verb register (the register is the notices'), subcommand
- Decided: anfs-gptfs

## Fleets

### fleet

The fleet nodes one organisation holds, written down in its organisation's operations space's
repository with the services they run and the fleet devices that reach them.

- Avoid: estate, the machine level
- Old names: the organisation's `.fleet` repository (anfs-k61py); a kind in its sources (anfs-e1qgw)
- Decided: anfs-gu7u9, anfs-e1qgw, anfs-mh1cm

### fleet node

A physical computer in a fleet: one organisation, one operator, an id within its fleet, and an
entry in its organisation's operations space's repository that says what anfs runs on it; a
cluster's physical nodes are its fleet's.

- Avoid: physical machine, fleet machine (a machine is pmm's virtual machine)
- Decided: anfs-gu7u9, anfs-e1qgw

### fleet service

A container a fleet node runs for the fleet, reached on its tailnet by name and port by the nodes
and people its access names; apart from core's service, a background program on a host.

- Avoid: app, endpoint
- Decided: anfs-gu7u9

### fleet device

A person's phone, tablet or computer that reaches a fleet's services over its tailnet without being
one of its fleet nodes; filed under the person in the operations space's repository.

- Avoid: endpoint, user device (a leaf is a host, never a device)
- Decided: anfs-gu7u9, anfs-mh1cm

## The bus

The parts of the bus inside anfsd and NATS. The bus itself, anfsd, host, hub, leaf and join are
the consumers' words (kernel's `docs/concepts/glossary.md`, "How the parts talk").

### stream

A named, bounded store of messages in NATS JetStream: `ANFS` holds the events for programs (90
days, at most 1 GiB), the event log's files staying the complete record.

- Decided: anfs-udzpy
- See: anfs/nats's README (kernel `packages/nats/README.md`)

### subject

The name a message is published under, `anfs.<scope>.<type without io.>`
(`anfs.<space id>.anfs.report.created`), which consumers, a publisher's permissions and a hub's
filters match.

- Decided: anfs-udzpy
- See: the event spec (anfs-io/events SPEC.md, "Subjects on NATS")

### consumer (the bus's)

A named reader of a stream that keeps its place, so a reader that was away catches up: anfsd's
`anfsd-recorder`, `anfsd-dispatch` and `anfsd-notify`, the ui's `ui`.

- Decided: anfs-udzpy
- See: the runtime's README (anfs-io/runtime)

### shipper

anfsd's part that tails the event log's files and publishes each new line, as it is, to the
stream `ANFS`, once (`Nats-Msg-Id` the event's id).

- Decided: anfs-udzpy
- See: the runtime's README (anfs-io/runtime)

### recorder

anfsd's part that writes into the event log, through its consumer, the events that reached the
bus another way (a publisher's, a leaf's, a hub's), as `<scope>/<YYYY-MM>.bus.jsonl`.

- Decided: anfs-udzpy
- See: the runtime's README (anfs-io/runtime)

### publisher

An organisation's own NATS user, which publishes its events to the bus directly, on its own
subjects only (`anfs.*.<organisation>.>`); `ANFS_BUS_LAYERS` names them.

- Avoid: publisher per layer, publisher user per layer, the layer's publisher, the layer's user
- Decided: anfs-udzpy
- See: anfs/nats's README (kernel `packages/nats/README.md`)

### account

A NATS account on a hub, a namespace of users and subjects: the hub's own (`HOST`) and one for
each leaf with an active join (`DEVICE_<name>`), nothing crossing between them but what one
exports and the other imports.

- Decided: anfs-udzpy
- See: anfs/nats's README (kernel `packages/nats/README.md`)

### staging stream

A stream on a hub that holds one leaf's `ANFS` as the hub sources it (`ANFS_SRC_<name>`, kept for
the duplicate window, at most `ANFSD_STAGING_MAX_BYTES`), from which the hub's `ANFS` takes only
that leaf's spaces.

- Decided: anfs-udzpy
- See: the runtime's README (anfs-io/runtime)

### state (the bus's)

A value whose only home is a key in its owner's KV bucket on the bus: what holds until it changes
(dispatch's pause, the breaker, anfsd's records of approvals and runs), as against an event, which
says what happened. Its owner alone writes it; a reader that cannot read it fails closed.

- Decided: anfs-1e99h Q13
- See: the events spec, SPEC.md §13 (anfs-io/events)

### projection

The owner's copy, on the bus, of a file that stays the truth: a key in its KV bucket that another
tool reads instead of the file, since a block is read only by its package (wsm's of the installed
spaces, `wsm projection apply`; agm's of each space's coordinator and routes, `agm route apply`).
Published in full on a change, when the bus is installed or anfsd starts, and on request; one that
is missing describes nothing (failing closed).

- Decided: anfs-1e99h Q5, Q6, Q13
- See: the events spec, SPEC.md §13 and REGISTRY.md (anfs-io/events)

## Where data lives

### record

What happened or what is known, written over time by a tool or an agent into a document store: items,
reports' output, notices, contexts. dsm's noun for any of them (`dsm show`, `dsm list`, `dsm
record create`), whose files dsm keeps and whose fields the tool that declares its type owns.

- Decided: anfs-x11ls, anfs-rp3dk

### id (a record's)

A record's primary key: ten random characters of `0-9a-z` the store engine gives it, unique across
every store, never changed and meaning nothing; ids given before (`<prefix>-<hash>`) stay valid as
opaque strings. References hold it alone; its store is found through the stores' indexes, never read
out of it.

- Decided: anfs-mdzl4

### record kind

A kind of the kinds register's class `record`: a type of record a tool declares and dsm keeps in
a document store, such as items, units or notices.

- Decided: anfs-x11ls, anfs-pfjaa Q39

### state kind

A kind of the kinds register's class `state`: a collection a tool keeps and its commands name,
with no files of a source or a document store of its own, such as sources or an item's log.

- Decided: anfs-gptfs, anfs-pfjaa Q39

### XDG state

Working data on a machine, under its XDG state and cache directories: disposable and rebuildable,
such as leases, caches, an index or a run's log.

- Avoid: machine state
- Old names: state (the developers' word)
- Decided: anfs-x11ls, anfs-pfjaa Q39

### instance directory

The directory a package's instances take at the top of a repository flagged `instances: true`
(fleet's `fleet/`, pim's `deployments/`), declared in its `package.yml`'s `meta.instances` with a
default holder where it has one (hrm's `people/`: `.anfs`); its being there is the declaration.

- Avoid: instance kind, holds list
- Decided: anfs-imyze
- See: the consumers' instances (kernel docs/concepts/glossary.md)

### manifest

A resource kind's one YAML file, `<kind>.yml`, or a standard format with an `x-` extension where
one exists (pcm's `compose.yml` with `x-pcm`).

- Decided: anfs-x11ls

### cascade

The five layers a setting or a hook is read through, the later winning (a policy only where it
is stricter): the machine's defaults, the organisation, the spaces above, the space, the
machine's overrides.

- Decided: anfs-1msga, anfs-5pzvj, anfs-r43pk
- See: the consumers' inherit and policy (kernel docs/concepts/glossary.md)

## Agents at work

### space id

A space's stable id, ten characters of `a-z0-9` (`id:` in its `space.yml`): it never changes,
survives `wsm move`, and files the space's events.

### actor

Who acted, `<kind>[:<name>]` on every event: `claude:2e9431a0`, `shell:rob`, `anfsd`.


### scope

The second token of an event's subject (`anfs.<scope>.…`): a space's id, or `host` for this
host's events.

### spool

The JSONL files an event log is kept in, under `~/.local/state/anfs/events/<scope>/`: the way in
and the permanent record.

### bus participant

Anything that acts on the bus by its public conventions alone, anfsd's own dispatcher included.

- Avoid: tenant (a tenant is a product's customer)
- Old names: tenant
- Decided: anfs-wro23

### run

One agent execution that dispatch started, with a record under anfsd's state and `run.*` events.

### lease

The mechanism by which an agent session holds a space's coordinator: a claim in
`$ANFS_STATE_HOME/leases/<space id>/coordinator.json`, renewed while its holder lives, so two never
act as it at once. `agm coordinator claim|release|show` are its commands, `agm __listen` its holder's
wait (`wsm lease` and `wsm wait` until anfs-5biq8).

- Decided: anfs-wro23, anfs-5biq8

### lifecycle hook

A point of an agent session (`start`, `idle`, `waiting`, `before-edit`, `stop`) and the actions
declared for it in a space's `agm: hooks:` (`read`, `run`, `deliver`, `notify`, `guard`).

- Decided: anfs-1msga

### agm

The agent manager, anfs/agm: the agents a space defines, their sessions, and the lifecycle hooks
every harness runs. Its guard stops an edit on a governed repository's default branch, and only
the person skips it.

- Avoid: chorus
- Old names: chorus (the guard, the skips and a session's brief, until anfs-1cmao)
- Decided: anfs-1cmao, anfs-ov2uo, anfs-yf77n
- See: [A job's sandbox, for developers](records/b9jp836k47-job-sandbox-for-developers.md)

## The document store's format

Item, unit, epic and child epic are the consumers' words (kernel's `docs/concepts/glossary.md`,
"Where you work"): a unit a part of the project, an epic an outcome across units, two axes and
never a hierarchy (anfs-pfjaa Q30). So are document store, document type, item kind, workflow
state, resource kind and child space (anfs-pfjaa Q33, Q35, Q39, Q40; their old names in
[old names](records/ux1njp9s30-old-names.md)), and setting, widened to the person's level (Q38). An epic was a milestone of DELIVERABLE.md (`M<n>`); its
record is anfs-e1zqi.

### dsm

The document store manager, anfs/dsm: a space's document stores, every record's files in them, its
documents, questions and notices, and `dsm validate` over the store. The items and units are
wim's.

- Old names: chorus (the records' commands, until anfs-hgiui; the trailer was Chorus-Item), the docs store manager
- Decided: anfs-hgiui, anfs-ov2uo, anfs-rp3dk, anfs-pfjaa Q33

### wim

The work item manager, anfs/wim: a document store's items and units, their catalogs, the
`blocked_by_ids` graph and their progress, read from the commits whose trailer names them; dsm
keeps their files.

- Decided: anfs-rp3dk

### the document layers

The four layers a document store's records pass through at run time, client, tool, Quire and the
store engine, each calling only the one below; a call rule inside one layer mark, not the package
layering.

- Decided: anfs-s38n0 Q10, Q17, Q24
- See: [The document layers](https://github.com/anfs-io/system/blob/main/docs/architecture/document-layers.md)

### store engine

dsm's record layer under Quire (`dsm record`, the index, the commits, over git and Markdown): it
allocates and resolves ids and keeps a record's encoding, never what a field means.

- Avoid: store layer
- Decided: anfs-s38n0 Q11, Q22

### gateway

anfs-model's one way to the toolkit API: a model's reads and writes as the tools' methods
(`dsm.record.list` with wim's view, `wim.item.update`); which service answers is anfsd's choice.
Not an adapter, which is a stack package's side of a contract.

- Avoid: transport, backend
- Decided: anfs-klmu0

### format

The rules a document store follows, FORMAT.md in anfs/dsm, its version declared in the store's
`.anfs/store.yml`.

- Decided: anfs-v19zc

### front matter

What a person, or an agent for them, writes at the top of a record or a document: the YAML that is
the store's truth, Quire's types and wim's and dsm's fields, named by the naming standard.

- Avoid: header, frontmatter
- Decided: anfs-gzh5w Q16
- See: [Naming](records/zrh8r64lhz-naming.md), [a document store's internals](records/36bqb2xr9p-document-store-internals-for-developers.md)

### metadata

What dsm derives from a store's files and git into its index (progress, blocked, backlinks, a
field's history), kept in SQLite only and never written to a file.

- Avoid: derived data, the index's data
- Decided: anfs-gzh5w Q16
- See: [a document store's internals](records/36bqb2xr9p-document-store-internals-for-developers.md)

### prefix

A store's name, its label in `dsm store list` and `--store`. Ids given before format 3.3 start with
it; it names no id now and a store is never found from one.

- Decided: anfs-mdzl4

### tree

The repositories whose commits count for a document store's items: its space's, and those of the
spaces below it with no document store of their own.

- Decided: anfs-49apq, anfs-mtsyn

### trailer

`Dsm-Item: <id>` on a commit: how an item's progress is known from git.

### marker

One of the three bold labels allowed at a line's start in an item or a unit: Needs the person,
Waiting on (a wait on something that is no item, in words), Decided.

- Old names: Blocked by (the marker Waiting on, FORMAT 3.1)
- Decided: anfs-2zt2u

### attachment

A file beside an item's or a unit's own, named for it: its research, a review, its findings, its
log.

### snapshot

A document written once, dated, then read-only: research, a review or findings.

- Decided: anfs-v19zc

### ADR

A decision that crosses units, layers or projects, in `adr/` (MADR 4), its body frozen once
accepted.

- Decided: anfs-v19zc

### standard

A living rule developers follow, in `standards/`, owned by its unit.

- Decided: anfs-v19zc

### research

An evaluation, a survey or a comparison of things outside ours, attached to its item.

- Decided: anfs-v19zc

### review

An assessment of something of ours, attached to its item.

- Decided: anfs-v19zc

### glossary

A store's words, one per concept, for one audience: `GLOSSARY.md` for developers, a page of the
user docs for consumers.

- Decided: anfs-ix0ql
