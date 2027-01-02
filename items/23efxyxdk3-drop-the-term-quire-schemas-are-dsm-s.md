---
type: item
id: 23efxyxdk3
title: "Drop the term Quire: schemas are dsm's (package, library, keys, format, docs, glossaries)"
kind: task
state: draft
unit_id: docs-cleanup
name: cornet
created_at: "2027-01-02T10:20:20+08:00"
blocked_by_ids: [43zj1tmiuo]
generated: {by: claude, at: "2027-01-02T10:20:21+08:00"}
---

# Drop the term Quire: schemas are dsm's (package, library, keys, format, docs, glossaries)

## What

The person (2027-01-02, caddy zn8kdngoc6 Q24): the term Quire is dropped entirely; the word is
schema, and dsm manages schemas (a catalog resource kind, installed into a store). Nothing new is
named Quire from today; this item removes the old name.

## Scope

- The quire package goes: its files become dsm's schemas (one manifest per schema: sage
  ndtesnoyxz Q4), in the kernel's schemas/.
- lib/anfs/quire.sh, QQ_* variables, `quire show`, x-quire-* keys, 'Quire 3' in the format's
  version, a store's quire.yml (its settings into store.yml: spigot Q8), the docs, skills and tests:
  3,155 mentions in 693 files (2027-01-02).
- The glossaries: the consumers' (kernel docs/concepts/glossary.md) replaces its Quire entry with
  schema; Quire into Avoid, and into Old names in the builders' GLOSSARY.md.
- After spigot (43zj1tmiuo) lands, with the wim fold (caddy Q25) or just before it.
