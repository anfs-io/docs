---
type: item
id: 43zj1tmiuo
title: "A store's id and settings in store.yml at its root; child stores inside one repository"
kind: plan
state: draft
unit_id: docs-cleanup
name: spigot
created_at: "2027-01-02T04:15:08+08:00"
generated: {by: claude, at: "2027-01-02T04:15:09+08:00"}
---

# A store's id and settings in store.yml at its root; child stores inside one repository

## What

The person, 2027-01-02: a store is described as a space is. `space.yml` at a space's root holds its
id; a store's `store.yml` should sit at the store's root with its id in it, not in `.anfs/`, which
is not a standard place. A repository can then hold more than one store: a directory with its own
`store.yml` is a child document store (the words of anfs-s38n0 Q26), for example `backend/` and
`frontend/` beside the root store's own records.

## Today (FORMAT.md 3.2, sections 1 and 2.6)

- `.anfs/id` (the store's id, which names its index and its cross-store references),
  `.anfs/store.yml` (prefix, format, glossary settings), `.anfs/commits-map.tsv` (written once by
  an old migration).
- The record directories are declared by each kind in its package.yml (the kinds register):
  `items/` and `units/` (wim), `reports/` (rsm), `releases/` (vrm), `notices/` (the register),
  `adr/` and `standards/` (the document types with a home). Other documents live anywhere
  (`notes/`, `guides/`, the root). There is no `documents/` directory.
- `.anfs/` exists in the five docs stores on this host and in rjayroach's infra repository:
  `wsm repo create` writes `.anfs/id` into every repository it makes, and only dsm reads it.

## Questions

See anfs-836z7 Q7 for the remote's name (`docs-<id>`, the store's id), which this keeps.
