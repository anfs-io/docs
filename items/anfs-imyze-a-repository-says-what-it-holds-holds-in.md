---
type: item
id: anfs-imyze
title: "A repository holds a kind by having its directory: instances: true, no space-name convention"
kind: plan
state: ready
unit_id: wsm-spaces
name: wombat
created_at: "2026-12-30T05:28:14+08:00"
generated: {by: claude, at: "2026-12-30T05:28:15+08:00"}
---

# A repository holds a kind by having its directory: instances: true, no space-name convention

## Why

A space's name carries no meaning to a tool (the person, 2026-12-30: "a space is meant to be completely flexible and make no assumptions about how the end user wants to use it"). fleet's change (kernel 2d32fb55, anfs-gu7u9) found its home by the name `<organisation>/operations` or a per-machine `ANFS_FLEET_REPOSITORY`: both go. A repository says what it holds instead; an organisation may keep its people in an hr repository, its fleet in the technical team's, each in its own space.

## Spec

1. **The declaration**: a repository entry in a `space.yml` (in the organisation's `.anfs`, said once for every machine) has an optional `holds:` list: `holds: [fleet, deployments]`. A list, since one repository often holds several (anfs's `infra`: Cloudflare's deployments, the fleet, the tailnet's). The key's word goes through the glossary (not "type": dsm's types, wim's item types, the catalog's kinds).
2. **Packages declare what they keep**, in `package.yml` (fleet: `fleet`, in `fleet/`; pim: `deployments`; hrm: `people`), and its default holder, if any.
3. **wsm** validates a `holds:` value against the installed packages' declarations; enforces one holder per thing per organisation; answers `wsm repo holder <thing> [--org O]` and `wsm repo list --holds <thing>`.
4. **No holder**: the package's default (people: `.anfs`, Q3), or none: the tool refuses and says to declare one (fleet). No name is guessed.
5. **Reverses**: kernel 2d32fb55's `<org>/operations` default and `ANFS_FLEET_REPOSITORY`; oboe (anfs-mh1cm) Q2's "rooster's setting names it"; badger (anfs-gu7u9) Q2's home through wsm now means through wsm's holder. roteoh/operations stays, a name only. Nothing is joined: no data moves.

## Questions

Q1. The shape above (holds: on a repository entry, packages declaring what they keep, wsm answering, no name convention). **Decided** (the person, 2026-12-30: "certainly the right direction for the shape").
Q2. A holder in another organisation's space? **Decided: no** (the person, 2026-12-30), as kb17o.
Q3. **Decided** (the person, 2026-12-30, revised in discussion; reverses Q1's `holds:` list): presence, not a declaration. A repository holds a kind when the kind's directory is in it, laid out as in `.anfs` (`fleet/nodes/`, `people/<handle>/`, `deployments/`); a repository entry's `instances: true` says which repositories are scanned (fast, and a code repository's own `people/` or `deployments/` is never read as the organisation's). Packages declare their directory in package.yml (Q1's part stands). The organisation (`organization.yml`) and its spaces are `.anfs`'s alone: wsm refuses them elsewhere. A kind with a default holder (people: `.anfs`) needs nothing; the first write of a kind found nowhere names its repository once (`--repository`), and creating the directory is the declaration. wsm shows what each flagged repository holds (`wsm repo list --instances`), derived. The word `instances` goes through the glossary.
Q4. **Decided: c** (the person, 2026-12-30): several repositories may hold a kind, for departments or regions as spaces: at most one flagged repository with a kind per space; a write goes to the nearest repository up the space tree that has the kind, else the organisation's only one, else it names its place (`--repository`); a read takes the union of those installed here (`--space` narrows it to a subtree); the same record in two is an error. Who sees what is git's access to each repository, not anfs's policy.

Every question is answered.

## Log

### 2026-12-30

- state: draft → ready (claude): Q1-Q4 decided
