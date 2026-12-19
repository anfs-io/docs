---
type: item
id: anfs-nvjor
title: "Q&A beside the document: a sidecar per item, chorus ask/answer/wait, the ui's answer panel and inbox"
kind: plan
state: ready
unit: chorus
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T12:42:50+08:00"}
---

# Q&A beside the document: a sidecar per item, chorus ask/answer/wait, the ui's answer panel and inbox

A long proposal today is a link plus numbered questions in chat; the answers come back in chat
and the agent only knows when told. Instead the questions are records beside the item, answered
in the ui, and the asking agent is woken.

1. **The sidecar** `items/<id>.qa.yml` (a typed attachment beside the item, its own lifecycle):
   rounds of questions, each `id`, `prompt`, `type: bool|select|multi|text`, `options`,
   `asked_by` (session, harness), `asked_at`, and the answer: `value`, `note`, `answered_by`,
   `answered_at`, `state: open|answered|discuss|withdrawn`. Every question can take a free-text
   note and `discuss` (send it back to a conversation). The item's prose refers to Q1, Q2.
   chorus lint validates it. The document never holds form state.
2. **chorus ask** `<id>` (from a YAML/flags; prints the item's ui link), **chorus answer**
   `<id> <q> <value>` (the same write path the ui uses), **chorus wait** `<id> [--answered all|any]
   [--timeout]`, built to run as a background command (exit 0 when answered), like `anfs report
   wait`. Each answer is a commit with `Chorus-Item:`; after the commit lands, a
   `question.answered` event on the bus (git is the truth, the event only the trigger).
3. **The ui's answer panel** on the item's show page, beside the document, not in it: a checkbox
   for bool, a select, checkboxes for multi, a textarea for text; partial saves; answered
   questions shown with who and when. POST writes through chorus (no second write path).
4. **The inbox**: a list page (Anfs::Facets, Views::ListPage) of every open question across
   items and sources, with a rail entry and a Home count. It reads the files now; on the index
   once anfs-adru2 lands.
5. The `chorus` skill and the proposal habit change: a long proposal is `chorus ask` plus the
   link; the agent runs `chorus wait` in the background. Related: anfs-interactions.

Only what can be rebuilt from git goes in an index; half-typed answers may sit in browser or
session state.
