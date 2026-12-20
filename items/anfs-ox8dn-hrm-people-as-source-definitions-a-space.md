---
type: item
id: anfs-ox8dn
title: "hrm: people as source definitions, a space's seats, identity resolution, then invite and revoke"
kind: plan
state: draft
unit: catalog
created: 2026-12-21
generated: {by: claude-code, at: "2026-12-21T05:56:53+08:00"}
---
# hrm: people as source definitions, a space's seats, identity resolution, then invite and revoke

The person and Claude, 2026-12-21, from the rsm plan's audiences (anfs-esvxe) and the co-creator
plan (anfs-zzmqe). **hrm** (human resource manager) is core's tool for people. It supersedes
anfs-vbp1v's records and zzmqe's `members:` key, and follows the definition standard (anfs-tq2dn).

## Decided

**Decided:** (the person, 2026-12-21)

1. hrm is core and owns both the `people/` definition type and `space.yml`'s `people:` key (a
   space's seats). rsm, dsm, anfsd and the ui ask hrm; none reads the records or the key itself.
2. A folder per person: `people/<handle>/person.yml`, as the standard has every definition.
3. The first slice is the records, the seats and identity resolution; invite and revoke come
   after, with anfs-zzmqe.

## The record

```yaml
# people/jdoe/person.yml (a made-up person: core's docs and fixtures never use real ones)
name: Jane Doe
identities:
  git: [jane@example.com]
  github: janedoe
  tailscale: jane@example.com
level: employee        # anfs-zzmqe's presets: consultant, employee, trusted
timezone: Asia/Singapore
```

Never secrets. Records live in the organisation's root source (for example `lgat/people/`) and are
seen by its spaces. A person in two organisations has a record in each, at that organisation's
level. Source priority settles duplicates; `from:` adjusts a shared preset. Real names live only in
an organisation's private repo.

## The seats

```yaml
# space.yml
people:
  - role: CEO
    person: jdoe
    owner: true          # the seat accountable for the space (RACI's Accountable)
  - role: EA
    person: asmith
```

`role` is organisational and the space's own vocabulary (CEO, EA, CMO); a person's access is their
`level`, never a role. A subspace is separate work; a seat is another person at the same work. The
owner seat is a report's default audience (anfs-esvxe) and the seat the coordinator acts for
(anfs-b5z1z). Agents are not people: an agent acts for a seat, its settings in `coordinator:`; a
standing agent identity would be a separate type later.

## Commands

| Command | Does |
|---|---|
| `hrm ls`, `hrm show <handle>` | the people; a person's record and seats across spaces |
| `hrm add <handle>` | write a record |
| `hrm seat <space> <role> <handle> [--owner]` | fill a seat (and `unseat`) |
| `hrm whoami`, `hrm resolve <identity>` | a git email, GitHub or Tailscale login to a handle |
| `hrm lint` (or dsm's lint calling it) | a seat or `answered_by` naming no record; two owners |
| later: `hrm invite <handle> --level <preset> --space <s>`, `hrm revoke <handle>` | anfs-zzmqe's on- and offboarding in one step |

`resolve` is what the rest needs: dsm records `answered_by: jdoe` rather than a login; lint can
check that a `**Decided:**` names a person who may decide there; the ui knows who is signed in;
anfsd can attest who sent an event.

## Layering

Core holds the records, the seats, resolution and the invite contract. `invite` and `revoke` touch
providers (GitHub, Tailscale, the bus account, authentik): core runs the configured steps, stack
ships an adapter per provider; each step is recorded as an event.

## Slices

1. hrm 0.1: the `people/` type, `space.yml`'s `people:`, `ls`, `show`, `add`, `seat`, `whoami`,
   `resolve`, lint; the hrm skill (how agents write records and seats); a made-up fixture
   organisation. wsm's `migrate` learns nothing (no space has `people:` yet).
2. Consumers: rsm's audience from the seats (anfs-esvxe); dsm's `answered_by` through `resolve`
   (old logins kept as they are); the ui's signed-in person.
3. `invite` and `revoke` with anfs-zzmqe, and the provider adapters in stack.

## Open, not decided

1. The handle's form and who picks it (the person's GitHub login by default?).
2. Whether `level` sits on the record (one level per organisation) or on the seat (a level per
   space).
3. The lint of `**Decided:**` by person: a warning first, or only once every store has people?
