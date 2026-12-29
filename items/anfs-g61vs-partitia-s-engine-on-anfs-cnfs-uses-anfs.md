---
type: item
id: anfs-g61vs
title: "Partitia's engine on anfs: cnfs uses anfs's tools through one contract, so a business runs on them"
kind: idea
state: draft
unit_id: toolkit-api
name: flute
created_at: "2026-12-21T08:40:42+08:00"
generated: {by: claude-code, at: "2026-12-21T08:40:34+08:00"}
---
# Partitia's engine on anfs: cnfs uses anfs's tools through one contract, so a business runs on them

The person, 2026-12-21, the complement to anfs-3ykjw (the human seam): Roteoh runs its business on
cnfs's tools. When its marketing department adopts, it has seams with the rest of the company and
wants to create spaces, seat people, file requests, read reports: everything anfs does, from
cnfs's apps, not only from a terminal. cnfs is deployed with anfs's tools and also *uses* them, so
it needs an engine (a Partitia engine, cnfs's) that talks to anfs directly.

## Evaluation (Claude, 2026-12-21)

- **The contract already exists in outline: the toolkit API** (`anfs rpc`, core): a local
  listener with read and write tokens, serving only the verbs packages declare. The anfs ui is its
  first client. Partitia's engine would be the second, so the work is mostly verbs, not a new
  interface.
- **The layering holds.** cnfs consumes anfs; anfs never knows cnfs. anfs ships the contract and a
  plain Ruby client for it (anfs's own apps are Ruby too); the engine is cnfs's (a Rails engine in
  Partitia) and wraps that client in Rails' idioms (models for spaces, people, items, reports). We
  write the anfs side and a pointer for AppWork; cnfs's agents write the engine.
- **The verbs a business needs first** follow today's tools: spaces (wsm: create from a template,
  anfs-yn1ip), people and seats (hrm), records and requests to a person (dsm: items, Q&A `to:`,
  documents with an author), reports (rsm), releases (vrm, read-only at first). Events (the bus)
  for apps that react, such as a portal showing a new question at once.
- **It is versioned with the release.** The rpc reports its version (anfs 0.50's About reads it);
  a client checks it, so Partitia pins the anfs release it was built for.
- **Where it runs is the hard part.** The rpc listens on localhost with a token. A Rails app on the
  same host is easy; one on another host (a cnfs app on RWS, anfs on the business's machines) needs
  authenticated remote access: over the tailnet, or through the bus with per-account permissions
  (anfs-ceeb), which is layer 5 of the consultant work (anfs-zzmqe).

## Questions for the person

1. The toolkit API as the one contract, with a Ruby client shipped by anfs and the engine cnfs's?
2. Same host first (localhost and a token), or remote from the start?
3. The first verbs: spaces, people, records and reports, in that order?
4. Events for Partitia now, or verbs only at first?
5. Send AppWork a pointer now, or once the anfs side's first verbs exist?

## Log

### 2026-12-25

- cnfs's follow-up, the engine itself (partitia-anfs): cnfs-w3o9 in cnfs/technical's store (moved from anfs-qprbt); this item keeps anfs's side, the contract and its questions
