---
type: item
id: 74gp2bj4v7
title: "Publish and subscribe between spaces: dsm's publishes: and subscribes:, the notice that wakes"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: nacho
created_at: "2027-01-02T13:57:06+08:00"
blocked_by_ids: [1z8u88k7lm]
generated: {by: claude, at: "2027-01-02T13:57:07+08:00"}
---

# Publish and subscribe between spaces: dsm's publishes: and subscribes:, the notice that wakes

Stage 2 can start now. The rest waits on beret (1z8u88k7lm) stages 1, 3 and 5, named stage by
stage under Plan. It builds on the register (FORMAT.md 2.12) and agm's wake, and adds no new
channel.

## What

The person, 2027-01-02 (caddy zn8kdngoc6 Q16, Q17): a record written in one space should reach
the spaces that want it. The example is technical's weekly summary reaching marketing. It should
get there with no person in either space and no seat, only the coordinator every space has.

A space says in its `space.yml` `dsm:` block what it **publishes**: the records of a schema,
narrowed by tag or by the routine that wrote them. It also says what it **subscribes** to from
other spaces. When a published record is written, the register gets one notice naming every
subscribed space. Each of those spaces gets an event in its own event log, and that event wakes
its coordinator. What the coordinator does next is up to its instructions or a routine
triggered by the event.

## Decided

1. Publish and subscribe are declared by the space, never by a seat. A space needs no person
   (a seat is hrm's and needs one), only its coordinator (caddy Q16; replaces withdrawn Q14, Q15).
2. A space publishes some of what its store writes (a kind, and which records of it) and
   subscribes to what it wants from another space. Only what a space publishes can be subscribed
   to, so the publisher keeps the gate, as the register's grants do now (Q16).
3. Writing a published record posts a notice in the register to each subscribed space, with the
   record as its document. There is no new channel, only the register and agm's wake (Q16).
4. The subscriber's coordinator is woken because a notice for the space joins
   `agm.coordinator.wake`'s default set. It acts as its instructions say, and a person is told
   only where the space has one and its instructions say so (Q16).
5. Both are written in the space's `dsm:` block, as `publishes:` and `subscribes:`, because the
   register and its grants are dsm's. An organisation-wide default comes later, if several spaces
   want the same (Q17 a).
6. hrm and fleet produce records only for what people read, as document kinds of their own. Their
   state stays instances (caddy Q4). Their records are published like any other kind.
7. A routine's output is written through dsm and published to its audience, a space (swallow
   anfs-9h15d Q3, Q4; beret Decided 27, 28). A routine's `on: event:` can be a published record
   arriving (swallow Q6).
8. A schema is named by its address, `<org>/<name>` (beret Decided 1). A space's routines run on
   its home host (swallow Q2; beret Decided 30).
9. Reports travel like any other record. rsm's own delivery is gone because rsm retires (swallow
   Q5; caddy Q3, withdrawn).

## Spec

Paths are the kernel's (`~/.local/share/anfs/sources/anfs/kernel`) unless another is named; the
events repo is this space's `events` (anfs-io/events).

### The declarations

- dsm's section schema (`packages/dsm/section.schema.yml`) shall take `publishes:` and
  `subscribes:`, beside `stores:` and `notices:`, written with `wsm section set`, never by hand:

```yaml
# anfs/technical's space.yml
dsm:
  publishes:
    - schema: anfs/report
      tags: [weekly-summary]       # any of; left out, every record of the schema
      to: [anfs/marketing]         # the spaces that may subscribe; left out, the organisation's (Open 5)
# anfs/marketing's space.yml
dsm:
  subscribes:
    - from: anfs/technical         # a space id
      schema: anfs/report
      tags: [weekly-summary]
```

- A `publishes:` entry shall have `schema:` (an address) and may have `tags:` (any of, the
  records' grammar), `routine:` (an address: only records a run of that routine wrote) and `to:`
  (space ids). A `subscribes:` entry shall have `from:` and `schema:`, and may have `tags:` and
  `routine:`.
- A subscription **matches** a publication when `from:` is the publishing space, the schemas are
  equal, every narrowing the subscription gives falls within the publication's (its tags within
  the publication's, when the publication gives tags; its routine the same), and the subscriber is
  in `to:`.
- `wsm validate` (through dsm's section check) and `dsm validate` shall fail when an entry's schema
  does not resolve (`dsm schema resolve`), or when `from:` or `to:` names a space of another
  organisation (Open 4). They shall warn when a subscription matches no publication (the
  publisher may add one later) and when `to:` names a space that is not installed.
- `dsm subscription list [--space <space>|-a] [--json]` shall list, for a space, what it publishes
  and who subscribes (`PUBLISHER SCHEMA TAGS SUBSCRIBERS`) and what it subscribes to and whether
  it matches (`SUBSCRIBER FROM SCHEMA TAGS MATCHES`). `dsm subscription check <record>` shall say
  which spaces a record would go to and why.
- dsm shall read every space's declarations through wsm (`wsm ls --json`'s sections, the bus's
  projection of the installed spaces when the bus is up), never a `space.yml` itself (anfs-860hm).

### Publishing

- When a record is created through dsm (`dsm item create`, `dsm document create`, beret stage 5)
  in a space whose `publishes:` it matches, dsm shall publish it (Open 1 says when a routine's
  record goes). `--no-publish` skips that. `dsm publish <id> [-n]` publishes a record by hand, and
  publishing twice is a no-op, said. An update never publishes again.
- Publishing shall post one notice to the publishing space's register (`dsm notice post`'s path).
  Its fields: `poster_id` the publishing space; `title` the record's title; `summary` its
  description and where it came from; `document` `{store_id, record_id}`; `audience` and
  `informed_ids` the recipients (the matching subscribers, plus a routine's audience: Open 2);
  state final. It needs no demand grant, because informing needs none (FORMAT.md 2.12).
- The notice shall carry a new key, `published: {schema, kind, tags, routine}`, so a reader and a
  route can filter without opening the document. FORMAT.md 2.12 and its `[lint: notice]` shall say
  so.
- A record with no recipient shall post nothing.

### Delivery, the wake, the bus

- When a notice is posted (any notice, not only a published one), dsm shall log the event
  `notice.delivered` in the event log of each space named in its `audience` list or its RACI
  (`anfs_event_log --at <that space's directory>`), with the subject the notice's id and data
  `{register, poster, published}`. `notice.posted` stays in the register's space. An audience of
  all logs no `notice.delivered` (Open 3).
- `ANFS_LEASE_WAKE` (`distro/lib/anfs/lease.sh`) shall add `notice.delivered`, so a space with no
  `agm.coordinator.wake` of its own wakes on it. A space that sets its own wake list adds it there.
- The shipper puts the event on the bus as any other, under `anfs.<space id>.anfs.notice.delivered`.
  With no coordinator session live, a route (`agm.routes`, `on: notice.delivered, wake:
  coordinator`) starts a headless run through dispatch (paused today: it waits, with nothing
  dropped). The agm skill shows the route.
- `notice.posted`, `notice.responded`, `notice.final`, `notice.withdrawn` and `notice.delivered`
  shall be in the events repo's `REGISTRY.md` and its schema, where none of them is today.
- With fleet, a subscriber's home host may be another host. The event then reaches it over the
  bus's subject in the space's scope, recorded there by its recorder. Until fleet, one host has
  every space.

### Routines publish

- A routine run's output record shall be published when the run ends with every step passed
  (Open 1). A failed run publishes nothing, and the record stays where it was written.
- A routine's `audience:` (beret Decided 27) shall add its spaces to the notice's recipients
  (Open 2). A space's `routines:` entry may change it, as beret's spec says.
- A routine may trigger on arrival: `on: {event: notice.delivered, match: {from, schema, tags}}`,
  routed as agm's routes are (beret stage 3, T021). The run's inputs then include the notice and
  its document. A product space's roll-up reading technical's summary runs this way, with no
  schedule.
- `agm routine show` shall say, for a routine whose output a space publishes, who gets it.

### What crosses the organisation

- A publication's recipients and a subscription's `from:` shall be spaces of the publishing
  space's organisation, whose register they share (FORMAT.md 2.12: found up the tree). Crossing
  organisations is refused in this build (Open 4). A record of another organisation's store is
  never copied, only pointed to by the notice's `document`.

## Plan

Each stage lands alone (`agm job merge`), its tests green: dsm's `bats packages/dsm/tests
</dev/null`, agm's for agm, core's `bats packages/core/tests </dev/null` when `distro/lib`
changes, the events repo's own checks. Each stage's job is `pubsub-<n>`.

**Parallel.** Stage 2 (the events repo) can start now, alone in its repository. Stage 1 waits on
beret stage 1 (schema addresses resolve). Stage 3 waits on stage 2, and can run beside stage 1
in a separate job, since they touch different files (dsm's notice code and core's `lease.sh`
against dsm's section schema). Stage 4 waits on stages 1 and 3 and on beret stage 5 (the record
write path of `dsm item` and `dsm document`). Stage 5 waits on stage 4 and beret stage 3, and
goes one after the other with agent definitions' stage 8 (both change `agm routine run`). Stage 6
comes last, after beret stage 6 (docs name dsm's commands), beside beret stage 11, with glossary
commits merged in order.

### Stage 1: `publishes:` and `subscribes:`

- Read first: `packages/dsm/section.schema.yml`, `distro/lib/anfs/sections.sh`, dsm's notice code
  (`format/notice.sh`: how it finds a space's register and grants), `wsm ls --json`'s sections,
  beret stage 1 (`dsm schema resolve`).
- Waits: beret stage 1.
- Moves: the two keys; the match rule; `wsm validate`'s and `dsm validate`'s rows;
  `dsm subscription list|check`.
- Tests: `packages/dsm/tests/subscriptions.bats` (a match, a narrower one, a tag outside, a `to:`
  gate, a schema that does not resolve, another organisation refused, a subscription matching
  nothing warned), two spaces in a temp HOME.

### Stage 2: the notice events registered

- Read first: the events repo's `SPEC.md`, `REGISTRY.md`, `schema/`, `AGENTS.md`; dsm's
  `_dsm_event` calls in `format/notice.sh`.
- Moves: the five `notice.*` types, their subjects and data.
- Tests: the events repo's registry checks.

### Stage 3: `notice.delivered` and the wake

- Read first: `format/notice.sh` (post, the RACI), `distro/lib/anfs/{events,lease}.sh`, agm's
  `coordinator.sh` (`__listen`, `_co_wake_of`), agm's routes.
- Waits: stage 2.
- Moves: `notice.delivered` in each named space's log; `ANFS_LEASE_WAKE`; the route in the agm
  skill.
- Tests: dsm's `notices.bats` extended (an event per named space, none for all); agm's listener
  test (a `notice.delivered` wakes a listening coordinator; the poster's own does not: the holder
  rule); a route check with `agm route check`.

### Stage 4: publishing on write

- Read first: beret stage 5's `commands/{item,document}.sh` and the write path; stage 1's match.
- Waits: stages 1 and 3; beret stage 5.
- Moves: the publish on creation; `--no-publish`; `dsm publish <id>`; the notice's `published:`
  key, FORMAT.md 2.12 and its lint.
- Tests: `packages/dsm/tests/publish.bats` (a matching record posts one notice naming every
  subscriber; none posts nothing; twice a no-op; an update silent; the lint on `published:`); an
  end-to-end run in a temp HOME: technical writes a weekly summary, marketing's listener wakes.

### Stage 5: routines publish and trigger on arrival

- Read first: beret stage 3's `agm routine run`, the run's record, agm's dispatch of events.
- Waits: stage 4; beret stage 3. One after the other with agent definitions' stage 8.
- Moves: publishing at the run's end; the audience's spaces added; `on: event: notice.delivered`
  with `match:`; `agm routine show`'s recipients.
- Tests: beret's `routines.bats` extended (a passed run publishes, a failed one does not, the
  audience added, a run started by a notice with the notice as input).

### Stage 6: docs and glossaries

- Waits: stages 4 and 5; beret stage 6; beside beret stage 11.
- Moves: the dsm guide (`docs/guides/dsm.md`: publishing and subscribing), the communication page
  (`docs/architecture/communication.md`: the notice, the event, the wake), the glossary terms the
  person settles (Open 6).
- Tests: `dsm validate` (glossary and vocabulary rows) here and on the kernel's docs.

## Open

Each one is asked on this item with `dsm ask`, and each blocks only the statements that cite it.

1. **When a record is published.** Rec: a direct write publishes on creation. A routine's record
   is published when its run ends with every step passed (after its checks). An update never
   publishes again.
2. **A routine's audience and the subscriptions.** Rec: both go into one notice. The audience
   names spaces it informs (no grant needed, no subscription needed), and the matching
   subscribers are added to it.
3. **Notices for all.** Rec: `notice.delivered` goes only to a space named in the audience list
   or the RACI. An audience of all shows in Home and the register and wakes no coordinator.
4. **Across organisations.** Rec: refused in this build. Recipients and `from:` stay within the
   organisation whose register they share. Crossing organisations comes later as its own item,
   through the organisations' bus link: the publisher's organisation exports the subject, the
   subscriber's imports it (with fleet and the scoped link between the two Macs).
5. **The publisher's `to:` gate.** Rec: optional, and left out it means every space of the
   organisation, as a notice's audience of all does.
6. **The term subscription** (consumers'): "A space's standing request, in its `space.yml`, for the
   records another space publishes of a schema; each one reaches it as a notice." Avoid: feed,
   topic, follow. Rec: yes.

## Tasks

### Stage 1
- [ ] T001 `publishes:` and `subscribes:` in dsm's section schema; the match rule
- [ ] T002 `wsm validate` and `dsm validate` rows; `dsm subscription list|check`; `subscriptions.bats`

### Stage 2
- [ ] T003 the `notice.*` types in the events repo's registry and schema

### Stage 3
- [ ] T004 `notice.delivered` in each named space's event log
- [ ] T005 `ANFS_LEASE_WAKE`; the route in the agm skill; the listener and route tests

### Stage 4
- [ ] T006 publishing on creation; `--no-publish`; `dsm publish <id>`
- [ ] T007 the notice's `published:` key; FORMAT.md 2.12 and its lint; `publish.bats`; end to end

### Stage 5
- [ ] T008 a routine run publishes at its end; its audience added
- [ ] T009 `on: event: notice.delivered` with `match:`; `agm routine show`'s recipients

### Stage 6
- [ ] T010 the dsm guide, the communication page, the glossary (Open 6); `dsm validate` green
