---
type: item
id: anfs-9w5zq
title: "The next document type after items: reports, the space's first, then a person's on hrm's seats"
kind: plan
state: draft
unit_id: design
needs: person
tags: [kiv]
name: scholar
created_at: "2026-12-30T06:05:52+08:00"
generated: {by: claude, at: "2026-12-30T06:05:53+08:00"}
---

# The next document type after items: reports, the space's first, then a person's on hrm's seats

## Goal

The person (2026-12-30): dsmd and wim have landed for items, with one document type for them
(Quire's item type: hearth anfs-vpwr0, lifeboat anfs-sujq3, keel anfs-klmu0). The release
manager, the reports, the context manager and hrm's people feel as though they would have one too
and follow wim's footsteps. Which tool has enough meat on the bones for a solid one next? The
person's guess is reports. With fleet come people (hrm), people have roles (who is the CEO), and
reports tie in: the CEO receives one by mail (the address on his person record) or on his own
dashboard in the ui; a space's reports are independent of people; hrm would need a type too.

## What the review found

The review is this item's attachment: [the review](anfs-9w5zq-the-next-document-type-after-items.review.md).
Read only: no code changed.

- **Reports (rsm) are the most ready**: 1,900 lines and 32 tests, one writer, a record already
  written seven times in this store (`reports/`, `type: report`) with the richest front matter
  after items, four definitions in core, the entries' JSON Schema in `space.yml` already, and
  plain associations (its items, its store and space, a rollup's reports, and, to come, the people
  it goes to). What it lacks: a place in the toolkit API (rsm has no `rpc: true`, so the ui cannot
  reach it), cowboy's key renames (anfs-stvz8), an id, and an audience that is a role never
  resolved to a person.
- **Releases (vrm) are next**: as rich, two records, but one release and no reader beyond it.
- **hrm's people and seats are the prerequisite, not the next type**: the record is small and
  settled (singer, anfs-ox8dn) and the seats have a JSON Schema already, but no person record
  exists anywhere yet, they are an organisation's records in `.anfs` rather than a document
  store's, and hrm is not in the toolkit API either. A person's report waits on them.
- **Not yet**: cxm's contexts (none kept anywhere), fleet's nodes, fleet devices and fleet
  services (badger, anfs-gu7u9, and wombat, anfs-imyze, still open; no node joined), agm's
  messages (runtime state whose shape is the events spec's), gam (no records: GAM7 for
  Google Workspace, the mail and the accounts later).
- **Two kinds of report, one document type**: a space's report (about a space, for its readers in
  the store, no people) and a person's report (the same record with recipients, seats or people,
  sent by mail or shown on the person's own page in the ui).
- **The order**: the space's report first (cowboy, rsm in the toolkit API, Quire's report type, the
  ui's pages), then hrm's person and seat (a JSON Schema, an `email`, in the toolkit API, the
  records filled with fleet's people), then a person's report (recipients, the signed-in person's
  page after guppy anfs-3u87v, mail through a command gam's package offers).

## Needs the person

**Decided:** (the person, 2026-12-30) Q1: reports next, the space's report first: Quire's second document type, a JSON Schema for reports beside the item's. Q2 deferred (kiv): hrm, people and seats are kept out of the discussion for now, and with them what rests on them (a person's report, recipients, mail: Q3, Q5-Q9 wait).

**Decided:** (the person, 2026-12-30) Q4, reversing its Rec: no meaning in the id. A report gets an id allocated by the store, as an item does (the primary key); its name is derived from its fields, as Rails would: `generated.at` and its report definition ("Release notes, 2026-12-29"), never stored as the key.

**Decided:** (the person, 2026-12-30) Q4's file name: `reports/<id>-<slug>.md`, as items. And a rule for Quire (to write into QUIRE.md): every record a Quire document type keeps in git is `<type's plural>/<id>-<slug>.md`: the type's directory (items, reports, ...), the store-allocated id, then a slug for people browsing; tools go by the front matter's `id`. Q10: cowboy folds into the reports round. Q11: `report definition` a consumers' term, "document type" never "schema" (`recipient` waits with people). Q12: after reports, releases (vrm), then contexts (cxm), then fleet's records; agm's messages stay the events spec's.

**Decided:** (the person, 2026-12-30, "go") Quire's types are stored as JSON: `item.schema.json` (converted from item.schema.yml, its comments moved into `description`, maintainers' notes into `$comment`), `item.json` for its values, `report.schema.json` and `report.json` new; the principle into QUIRE.md: each file in its ecosystem's native format (HCL for OpenTofu, YAML for what people edit, JSON for contracts between programs); the toolkit's settings schemas (`section.schema.yml`, `space.schema.yml`) stay YAML. The reports build goes: cowboy, Quire 2's report type, rsm's report list and show in the toolkit API, rsm's views for dsmd, anfs-model's Report, the 7 reports migrated to ids and `reports/<id>-<slug>.md`; the ui's report pages after dill.

Q3, Q5-Q9 wait with Q2 (deferred). (Q3, Q5-Q9 wait with Q2). The questions as asked:

1. Reports next: the space's report first, a person's once hrm's people and seats are filled.
   Rec: yes.
2. Quire's scope: (a) Quire stays the document stores' types; hrm's person and seat a JSON Schema
   of hrm's own using Quire's association keyword, read by anfs-model the same way; (b)
   Quire grows to the organisation's records. Rec: a.
3. One report type, two kinds by its entry: a report with recipients is a person's; no kind field.
   Rec: yes.
4. A report's id is its file's name (`<date>T<hhmm>-<entry>`), unique in its store, never reused.
   Rec: yes.
5. An entry's `recipients:` names seats or people; the report records the people resolved when it
   is written (`recipient_ids`). Rec: yes.
6. A role stays a seat's word: an organisation's roles (its CEO) are its root space's seats; no
   role record. Rec: yes.
7. The person's page lists the reports naming them, across the stores; no copy, no agm message,
   "inbox" still avoided. Rec: yes.
8. A person's record gets `email`, where mail goes; identities only recognise. Rec: yes.
9. Mail: rsm names no mailer: a command setting as the narrative's, gam's package offering one
   for a Google Workspace organisation (Rotio's). Rec: yes.
10. cowboy (anfs-stvz8) folds into the reports round: rsm's keys renamed once, with its type.
    Rec: yes.
11. The words: `recipient` (consumers'), `report definition` for rsm's resource, "document type"
    not "schema". Rec: yes.
12. After reports: releases, then contexts once a space keeps one, fleet's after badger's first
    piece; agm's messages stay the events spec's. Rec: yes.

## Bears on

hearth (anfs-vpwr0), seaside (anfs-2ie2u), keel (anfs-klmu0), lifeboat (anfs-sujq3), pasture
(anfs-s38n0, section 7), cream (anfs-d9ylx), relic (anfs-esvxe), cowboy (anfs-stvz8), acorn
(anfs-gzh5w), singer (anfs-ox8dn), collie (anfs-pz4sy), guppy (anfs-3u87v), wombat (anfs-imyze),
badger (anfs-gu7u9), oboe (anfs-mh1cm), cowbell (anfs-gptfs), whisk (anfs-lafvf), crag
(anfs-e1zqi).
