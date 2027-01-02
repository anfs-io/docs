---
type: item
id: anfs-ds7iv
title: "A notice's document is a backlink of that document; the ui's document page lists its references"
kind: task
state: draft
unit_id: 1y234rcrkc
name: banyan
created_at: "2026-12-19T20:00:49+08:00"
generated: {by: claude-code, at: "2026-12-19T19:59:38+08:00"}
---

# A notice's document is a backlink of that document; the ui's document page lists its references

Found by anfs-kkeka's LGAT fixture (stack `packages/chorus/tests/org.bats`). Since `chorus` 0.29.1,
`dsm show <doc path>` lists a document's refs and backlinks across stores (an item's `refs:`
naming it). Two gaps remain:

1. A notice's `document: {store, id}` (FORMAT.md 2.12) is not a backlink of that document: the
   index's `links` table holds the scanners' references, and notices are YAML the link scanner
   skips. The brand guideline's page cannot say "the register's lgat-xxxx names this as its
   canonical document". Either index each notice's `document` as a link (via `notice`), or have
   `_ref_backlinks` read the `notices` table too.
2. The ui's document page (`/docs/...`) has no References section; `views/items_refs.rb` is the
   item page's and could be reused with the show JSON's `refs` and `backlinks`.
