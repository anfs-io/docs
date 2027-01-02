---
type: item
id: anfs-yntw1
title: "Search and orientation: chorus search over the index, the ui's search, an orient skill"
kind: plan
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-adru2]
created_at: "2026-12-19T12:46:16+08:00"
closed_at: "2026-12-19T18:35:09+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:52+08:00"}
---

# Search and orientation: chorus search over the index, the ui's search, an orient skill

Retrieval is how an agent knows a domain such as LGAT: it never holds the whole store, it asks.

1. `chorus search <query> [--kind --unit --since --type item|qa|event|commit|doc]` over the
   index's FTS5 (anfs-adru2), results with ids, a snippet and links; `--json` for agents.
2. The ui's search: a box in the top bar, a results list page from the shared parts.
3. An `orient` skill (core/skills): how an agent learns a space it has never seen: the latest
   digest (anfs-dmmqr), the units' objectives, open items and questions, then search;
   superseded items (anfs-wfuad) excluded unless asked.
4. Later, not here: embeddings, measured against FTS first.

## Done in anfs-hw0r8

Built as part of anfs-hw0r8 (chorus 0.27.0, ui 0.31.0, core skills/orient): `chorus search` over
the visible tree's indexes, the ui's Search tab and top-bar box, and the orient skill. See that
item's Built and Decisions.

## Log

### 2026-12-19

- state: draft → done (claude-code)
