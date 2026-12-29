---
type: item
id: anfs-sujq3
title: "dsmd: the store engine kept resident, reads in milliseconds, with wim's rules, grants and events"
kind: plan
state: draft
unit_id: dsm
name: lifeboat
created_at: "2026-12-29T19:48:14+08:00"
generated: {by: claude, at: "2026-12-29T19:48:15+08:00"}
---

# dsmd: the store engine kept resident, reads in milliseconds, with wim's rules, grants and events

## Goal

The person (2026-12-29): a page that takes 20 seconds is impossible, even for 10 or 20 rows. The store engine is kept resident: dsmd, a service that holds each document store's index in memory and answers the tools' reads and writes in milliseconds, keeping wim's rules, the toolkit API's grants and the bus's events. The quire-orm spike measured the gap: through the tools a warm find is 153 ms, a where over every item 167 ms, a save 1.6 s (about 6 s after another write, wim's re-index), the ui's /items 14-16 s cold; the files adapter's cache design opens a store in 12 ms and answers in under 1 ms (spike README, "The numbers").

## Design first, then built in the spike

1. Design (this item's Spec and numbered questions for the person): what dsmd owns and what stays in dsm and wim; how the tools reach it (anfsd's fast path, a socket of its own, or in-process in anfsd); the index in memory and how it stays true (git as the source; a write's commit; another writer, a pull, a hand edit: file events or a check by mtime as the files adapter does); wim's computed rules (progress from trailers, blocked, aliases) served warm; writes (validation, the commit and its trailer, the event); start, stop and its unit (linger, launchd/systemd, as anfsd and nats); what happens with dsmd down (the tools as today, slower, never wrong); fleet (a store on another host answers through its dsmd); the budget (a list page's reads under 100 ms, a save under 200 ms) and how it is measured.
2. Then built in the quire-orm spike as a vertical slice: dsmd, the models over it (the tools adapter), and the ui's items list and item page on the models, measured against today's.

Prior art in the store: quill (anfs-g4rko, a registry kept in memory by dsmd), d9ylx (dsm, a tool or a service), zinc (anfs-o3ny7, the write boundary), pasture (anfs-s38n0), seaside (anfs-2ie2u) and the spike's README.
