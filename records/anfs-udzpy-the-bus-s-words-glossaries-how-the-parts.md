---
type: item
id: anfs-udzpy
title: "The bus's words: glossaries, How the parts talk, and the renames they ask for"
kind: task
state: draft
unit_id: 4oxn1ouk65
name: ermine
created_at: "2026-12-24T01:46:52+08:00"
generated: {by: claude-code, at: "2026-12-24T01:43:02+08:00"}
---

# The bus's words: glossaries, How the parts talk, and the renames they ask for

The words of the bus, settled by the person on 2026-12-24, written into both glossaries and
"How the parts talk", with every other use changed in prose and help. Code, keys, settings,
account names and commands keep their names here: each such rename is a follow-up item, after
this one.

**Decided:** (the person, 2026-12-24)

1. On the bus, an organisation is an organisation, never a "layer": `ANFS_BUS_LAYERS` and
   "one publisher per layer" become organisations (the word now; the setting's rename is a follow-up
   item).
2. host: a computer running anfs, the bus's word for its role (alone, hub or leaf); fleet node
   stays the fleet's word (the developers' glossary, anfs-gu7u9); "device" goes into Avoid (a leaf).
3. consumer (the bus's): a named reader of a stream that keeps its place, in the developers'
   glossary, in the pattern of "stack (the layer)", since "consumers'" is a glossary's audience.
4. "The dashboard's job" (one streaming call) becomes task; agm work's job keeps "job".

**Decided:** (the person, 2026-12-24) "the bus" keeps its present meaning (NATS carrying the event
log) until the anfsd review (anfs-3x19l) decides on messages.

## What is written

- The consumers' glossary (kernel `docs/concepts/glossary.md`, "How the parts talk"): each
  channel's entry with its verbs and the wrong ones in Avoid; anfsd, host, hub, leaf, join,
  request, response, streaming call, grant, task and notification.
- The developers' glossary (`GLOSSARY.md`, "The bus"): stream, subject, consumer (the bus's),
  shipper, recorder, publisher, account, staging stream.
- kernel `docs/architecture/communication.md`: notification as a channel, the dashboard's task,
  and a section on several hosts and one bus.
- `AGENT-NATIVE-OVERVIEW.md`: the library logs with `anfs_event_log` (there is no
  `anfs_publish`).
- The other uses in kernel docs, READMEs, skills and help text, and in the store's open work.
