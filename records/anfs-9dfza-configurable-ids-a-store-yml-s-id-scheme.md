---
type: item
id: anfs-9dfza
title: "Configurable ids: a store.yml's id scheme, allocated by the store engine, its 13 copies gone"
kind: plan
state: dropped
unit_id: 1y234rcrkc
blocked_by_ids: [anfs-o3ny7]
name: pendant
created_at: "2026-12-28T18:20:48+08:00"
closed_at: "2026-12-28T18:47:06+08:00"
generated: {by: claude-code, at: "2026-12-28T18:20:40+08:00"}
---

# Configurable ids: a store.yml's id scheme, allocated by the store engine, its 13 copies gone

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the fifth of its nine, in order.

## Spec

The id scheme is a document store's setting, and the store engine its one definition (pasture
Q13).

- **Configurable**: the scheme set in each document store's `store.yml`; today's (its prefix, a
  dash, five of base 36) the default; sequential integers, UUID or ULID the others.
- **The store engine allocates** every record kind's ids and resolves them, and gives out the
  pattern through its command (`dsm store show --json`); every other layer asks it.
- **The copies removed**: the two definitions and the thirteen copies in three shapes pasture's
  section 3 lists (`format.sh:21-22`, `wim.sh:26-27`, `dsm/bin/dsm:612`, `stores.sh:393`, wim's
  `lint.sh:363`, rsm's `report.sh:628`, `:630` and `facts.sh:252`, the ui's `events.rb:502`,
  `refs.sh:28`, `:61`, `migrate.sh:160`, `wim_ui.rb:15`, `dsm_ui.rb:14`, `paths.rb:47`,
  `docs.rb:48`): each reads the engine's pattern, so the ui accepts no id the engine would never
  allocate and refs.sh resolves none the loader would never read.
- **Never reused**: Quire's one rule for an id, unique in its document store, stable, never reused.

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.

## Log

### 2026-12-28

- state: ready → dropped (claude-code): the person, 2026-12-28 (padlock Q3): ids stay as they are, not configurable; the one definition of the id grammar stays with the store engine, taken by whichever item touches it (optic or sagebrush)
