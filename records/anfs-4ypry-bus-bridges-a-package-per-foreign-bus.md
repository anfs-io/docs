---
type: item
id: anfs-4ypry
title: "Bus bridges: a package per foreign bus (Kafka first) through CloudEvents' bindings, events only"
kind: idea
state: draft
unit_id: 4oxn1ouk65
name: duck
created_at: "2026-12-28T11:07:28+08:00"
generated: {by: claude-code, at: "2026-12-28T11:07:20+08:00"}
---

# Bus bridges: a package per foreign bus (Kafka first) through CloudEvents' bindings, events only

From [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md) Q10 and Q11 (the
person, 2026-12-28): NATS stays the one transport inside anfs; an organisation's own bus is met at
the edge by a bridge package per foreign bus. Built when an organisation asks; Kafka first.

- Through CloudEvents' own protocol bindings (Kafka, AMQP, MQTT, HTTP); a direction and a filter
  per space; dedupe by the event's `id` (events SPEC §8).
- Inbound, the bridge is the attesting publisher of SPEC §4: a NATS user of its own publishing only
  its layer's subjects (§7.2), setting `actor`.
- Events cross; KV state never does (haven Q13).
- Touches anfsd, the ui's reader, `anfs bus` and `kv.sh` only: agents and tools write the spool.
