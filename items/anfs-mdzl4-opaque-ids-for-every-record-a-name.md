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

## Log

### 2027-01-01

- landed: job thistle-ids, kernel 082e0df1..c9adffa3, sdk 4ba41e4
  Fix round (kernel c9adffa3): references read under LC_ALL=C (the towc break), warnings never written into the index SQL in JSON mode, a bare word a link only if id-shaped with a digit and a letter or an old prefix the host uses, moved-directory links followed. Verified on copies of all four real stores, then live after the merge: wim list 0-2 s warm (anfs first list 18 s, the one-time schema 18->19 rebuild); ui items page 200 in 4 s. refs, scale, migrate33, ids bats rerun: all ok. Pushed kernel c9adffa3, sdk 4ba41e4. The live migration to 3.3 waits on the go. coordinator, 2027-01-01.
- thistle (job thistle-ids): built, tests as on main; the merge waits on the person (the live ui)
  Built on the job thistle-ids (kernel 7436591c..7b4ce216 on 1bcdf07a, sdk 4ba41e4 on 4bdbda1), not merged (`agm job merge -n thistle-ids` would ff kernel 6 and sdk 1):

  - **Ids**: every new record's id is 10 random base36 (`DSM_ID_PAT`, the one grammar; `id: engine` for items, units, reports); a record's store is the one whose index has it (`_store_of_id`, `dsm record resolve`), never its prefix; old `<prefix>-<hash>` ids stay valid.
  - **Names**: unique in the store across types (`_rec_alias_taken` with the docs' names); units' and standalone documents' `name:`; `dsm record create --name` on a unit is its name.
  - **Addresses**: `<space>/(item|document)/<name>` taken by `dsm show`, `wim show`, `dsm record show`; the ui's `/<org>/<space>/item/<name>` and `/document/<name>` redirect to the record's page (`item`, `document` reserved as a space's resources).
  - **validate**: an id off the grammar fails; a reference holding a name (`unit_id: catalog`) or an address fails, naming the id; a 3.2 store's units named before ids are an info row, a fail at 3.3.
  - **`dsm migrate --to 3.3`**: units get ids (files `units/<id>-<name>...`), standalone documents ids and names (notes, guides, standards renamed `{id}-{slug}`), decisions a `<!-- id: -->` line (their `part_id`), every reference and link rewritten; one commit.
  - **Dry run on a copy of this store** (temp HOME, 3.1 → 3.2 → wim migrate → 3.3): 47 units, 26 documents, 94 decisions given ids; 1586 references rewritten in 1264 files; 66 renamed. After it: `wim validate` 0 fails; `dsm validate` the 4 link fails 3.2 already has (stale backticked paths in reports anfs-b9br6 and anfs-z1p4t).
  - **Quire**: one `$defs/id` (`x-quire-pattern: id_pattern`), a document's `name`; QUIRE.md, FORMAT.md 2.4, 2.11, 11.
  - **SDK**: schema spliced from the job's tools (wim decisions' `part_id`, record create's `--name`), regenerated, vendored into the ui.
  - **Left**: feature rows get no id (their slug stays their handle); the ui's fixtures keep the recorded old `id_pattern`; fleet-ui's vendored SDK untouched; `address` not in the consumers' glossary (it clashes: columns.yml's ADDRESS, a machine's).

  **Needs the person:** the go to merge (the live ui caches its reserved names, so its wim and dsm plugins fail to reload with the new `item`/`document` pages until `anfs ui restart`), then `anfs ui restart` and push kernel and sdk; the go to run `dsm migrate --to 3.3 --commit` on the live docs store (after 3.2 and `wim migrate`); and whether `address (a record's)` goes into the consumers' glossary beside the machine's ADDRESS.
