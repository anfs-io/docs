---
type: item
id: anfs-g4rko
title: "Opaque ids and a central registry: id to store to path, kept in memory by dsmd"
kind: idea
state: draft
unit_id: 1y234rcrkc
name: quill
created_at: "2026-12-28T20:14:50+08:00"
generated: {by: claude-code, at: "2026-12-28T20:14:39+08:00"}
---

# Opaque ids and a central registry: id to store to path, kept in memory by dsmd

## Spec

The person (2026-12-28), after padlock (anfs-60e8g) Q3 kept today's ids: ids should be purely
relational, pointing at a record and meaning nothing else. A central registry maps each id to
where its record lives (a store, and the repository that holds it); if dsmd (pasture, anfs-s38n0,
Q12) comes, it keeps the registry in memory, so a lookup costs nothing.

- What it fixes: moving a record between stores keeps its id (one registry entry changes); renaming
  a store's prefix breaks nothing; two stores cannot collide on a prefix.
- The registry is derived, never the authority: git holds the records, and the registry is rebuilt
  from the stores (dsm's index already maps ids to files within a store; this joins the stores).
- What it has to answer: completeness (an id from a store this machine has never seen does not
  resolve: rws's items pointing at anfs's, LGAT's Mac, fleet's machines), and a lookup with no
  dsmd (a job's worktree, a fresh clone: the index, or a scan).
- Repositories and stores get ids of their own, as spaces have (`tkj76y3nfx`), so the registry maps
  id to store id to path, and a path can change.
- Ids become opaque (a ULID or today's hash), people keep using aliases; today's prefixed ids stay
  valid, read as opaque strings.
- **A store's id derives from its space** (the person, 2026-12-28): space.yml's `dsm.stores` names each store of the space (`docs: docs`), so a store's id is the space's id and that name (`tkj76y3nfx/docs`): unique, the same on every machine (space.yml is in the organisation's source), there as soon as `wsm install` is, and resolved to a path by the space register wsm already keeps. No registry of stores is needed. A child document store adds its path; a store renamed or moved to another space changes its id.
- That settles store to path; item to store still needs one of: (a) the per-id index above, each machine's across the stores it has; or (b) references that leave their store carry the store's id (`tkj76y3nfx/docs:l3ntf`, and `Dsm-Item:` trailers), bare inside it, so ids stay opaque and only the space register is needed; a move then breaks the cross-store references alone. (b) with (a) as a cache is the coordinator's lean.
- When: with dsmd and fleet (badger, anfs-gu7u9), where cross-machine lookup is needed anyway.

## Log

### 2026-12-28

- Readability in commits (the person, 2026-12-28): a second trailer for people, beside the key: Dsm-Item: l3ntf, Dsm-Alias: dill (and Dsm-Store: when it crosses stores). Tools key off Dsm-Item alone; Dsm-Alias is a hint, written at commit time, never resolved (an alias can be renamed, as four were today).
- Cross-store references as foreign keys (the person, 2026-12-28): a reference never carries its store inside the id; the store is its own field, as a composite foreign key (store id, record id). A reference field holds ids of its own store (after: [l3ntf]); its outside counterpart holds pairs (e.g. after_outside: [{store: <store id>, id: 1o1r}]); Quire's schema declares each field's target kind, so the constraint, not the value, says what it points at. Commit trailers likewise: Dsm-Item: <id>, with a Dsm-Store: <store id> beside it only when the commit's repo is not in the store's space. Field names to the domain-modeling session; references are Quire's in a later round (padlock Q6 a).
- Settled shape (the person, 2026-12-28): ids opaque, resolved in their own store (the space knows its store; references between Quire types stay in one store); a store writes its own id at its root when created (its store.yml), carried by every clone, found by scanning the stores wsm lists, and surviving a move to another space (better than deriving it from the space id); only a reference that leaves its store (a Dsm-Item: trailer in a code repo, another space's or organisation's item, a link opened elsewhere) carries <store id>:<id>. No per-id registry; dsmd may cache.
