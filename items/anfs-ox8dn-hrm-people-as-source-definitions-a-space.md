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

## Slice 1: delivered (2026-12-21)

hrm 0.1 in core (`packages/hrm`, the `hrm` skill; core ec03cad, and fcef185 for wsm's schema; `Dsm-Item: anfs-ox8dn`):

- The `people/` type: `people/<handle>/person.yml` (`name`, `identities` {`git` a list, `github`,
  `tailscale`}, `level`, `timezone`), found with resolve.sh (`anfs_sources people`, marker
  `person.yml`): a bare handle the highest-priority active source's, a lower one `shadowed`.
  Read in place: hrm is not in `ANFS_TOOLS`, `anfs src install` does nothing for `people/`.
- `space.yml`'s `people:` (seats: `role`, `person`, one `owner: true`), read only by hrm; the
  spaces come from `wsm ls --json`. wsm's schema declares the key `x-anfs-owner: hrm`.
- Commands: `hrm ls`, `show`, `add`, `seats` (a list of every seat, with the record each
  resolves to: the JSON the consumers in slice 2 read), `seat [--owner] [-f]`, `unseat`,
  `whoami`, `resolve`, `lint`; `--json` throughout. Writes go into the source (atomic, hrm's run
  lock), never committed.
- Lint: a record that does not parse or is not a map, a bad handle, an unknown level, a key named
  like a secret, an identity two people claim; a seat naming no record, no role or person,
  `people:` not a list, `owner:` not a boolean, two owners (errors); no name, an unknown key, an
  unknown timezone, a seat twice (warnings).
- Settings: `HRM_LEVELS` (lowest first; default `consultant employee trusted`), `HRM_ME`.
- Tests: `packages/hrm/tests/{hrm,seats,identity,lint}.bats` on a made-up organisation
  (`tests/fixtures/acme`). Docs: core AGENTS.md "hrm: people", the concepts page's kinds, the
  reference index.

Not done here (slice 2 and 3): no consumer asks hrm yet (dsm's `answered_by`, rsm, the ui), no
invite or revoke.

## Open, not decided

1. The handle's form and who picks it (the person's GitHub login by default?).
   Proposed (Claude, 2026-12-21; built that way in slice 1, for the person to confirm): a handle
   is `[a-z0-9]` with inner hyphens, the directory's name; `hrm add` with no handle takes the
   GitHub login, lowered; whoever writes the record picks it otherwise.
2. Whether `level` sits on the record (one level per organisation) or on the seat (a level per
   space).
   Proposed (Claude, 2026-12-21; built that way): on the record, one per organisation; a record
   without one is at the lowest level (`HRM_LEVELS`'s first, `consultant`), the safe default.
3. The lint of `**Decided:**` by person: a warning first, or only once every store has people?
4. Added (Claude, 2026-12-21): which record a bare handle in a seat names. Proposed (built that
   way): the space's own source's record when it has one (the organisation's), else the
   highest-priority one; `source/handle` names one exactly.
5. Added (Claude, 2026-12-21): where `hrm add` writes. Proposed (built that way): the person's
   own source (as `anfs tool new`), `--source` for an organisation's.
6. Added (Claude, 2026-12-21): `hrm whoami`. Proposed (built that way): `HRM_ME` (a handle or an
   identity) when set, else `git config user.email`, resolved; no GitHub or Tailscale lookup
   (no network, no credentials read).
7. Added (Claude, 2026-12-21): `hrm seats` (a list of every seat) is a command beyond the plan's
   table, so the consumers in slice 2 have a `--json` to read instead of `people:`.
