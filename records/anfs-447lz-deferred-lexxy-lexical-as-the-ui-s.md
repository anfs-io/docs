---
type: item
id: anfs-447lz
title: "Deferred: Lexxy (Lexical) as the ui's editor for item bodies, answers and notes"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: hubcap
created_at: "2026-12-19T12:46:16+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:49+08:00"}
---

# Deferred: Lexxy (Lexical) as the ui's editor for item bodies, answers and notes

Deferred by the person (2026-12-19). Lexxy is 37signals' editor on Meta's Lexical, to replace
Trix as Action Text's default. It is a custom element (`<lexxy-editor>`); vendor it like Mermaid;
the Rails gem only matters for Action Text attachments.

The catch: it stores HTML and the store is Markdown. Edit the body only, front matter never in
the editor; fenced blocks (mermaid, code) as opaque nodes; Markdown on save through Lexical's
transformers, with a round-trip spec over the real items. Check its inline styles against the
CSP. Uses: an item's body in place, free-text answers (anfs-nvjor), notes on items and events,
new items from the ui, docs pages for people who will not open an editor (LGAT, RWS staff).
