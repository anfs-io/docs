---
type: item
id: anfs-mdzl4
title: "Opaque ids for every record, a name unique in its store, found by id or by address"
kind: plan
state: draft
unit_id: docs-cleanup
name: thistle
created_at: "2027-01-01T11:09:14+08:00"
epic_id: anfs-n69b3
generated: {by: claude, at: "2027-01-01T11:09:15+08:00"}
---

# Opaque ids for every record, a name unique in its store, found by id or by address

## What (decided by the person, 2027-01-01, in conversation; the epic anfs-n69b3)

Every record (item, document of every kind, unit, report, release, context record, a unit's feature and decision, a standalone document) has two handles, and only one is ever stored.

1. **The id**: opaque, the system's primary key. 10 random base36 characters, the grammar of store ids (`vl3fvukzbv`), no prefix: it names nothing (not the store, the kind, a date or an order). Unique across every store, without coordination. Stored everywhere a reference is kept: front matter (`epic_id`, `blocked_by_ids`, `parent_id`, `Decided:`), links in documents, `Dsm-Item:` trailers, the index. A record's store is found through the host's index, never from its id: FORMAT.md 2.4's "an id's prefix says which store it is" and dsm's prefix lookup go.
2. **The name**: for people, unique within its store across all types (so `wim show trinket` in a space is never ambiguous). It may change; the id never does.
3. **The address**: `<org>/<space>[/<child>...]/<type>/<name>`, the type Quire's (`item`, `document`), never the kind. Taken by every command that takes an id (`wim show anfs/technical/item/trinket`, `dsm show roteoh/technical/document/roster`), and the ui's URL (`/anfs/technical/item/trinket`). Nothing stores an address: it is resolved when used, as a URL.
4. **What exists stays**: the existing `<prefix>-<hash>` ids (items, reports, releases, context records; thousands in commit trailers) stay valid as opaque strings; history is never rewritten; nothing parses them any more. Only new records get the new shape.
5. **First ids**: units, standalone documents and parts get ids for the first time, in the new shape; their words (`docs-cleanup`, `catalog`, D2) become their `name:` (a part's D<n> its label inside the unit). Files follow `{id}-{slug}`.
6. **One definition, one check**: Quire's schema has one `$defs/id` for every type and kind, its pattern the store engine's (`id_pattern`, never copied); QUIRE.md says the rule in words (the id is a key and carries no meaning; people use the name and the address); `dsm validate` fails a record whose id does not fit and a reference that holds a name or address instead of an id; a quire test holds the schema to one id definition.
7. **The words**: id, name and address settled here, written to the glossaries (domain-modeling): address the consumers' (commands, URLs), id and name where they already are.

Supersedes document.schema.yml's "a unit's id is its name" and "a standalone document's identity is its path".
