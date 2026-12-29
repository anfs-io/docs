---
type: item
id: anfs-niugp
title: "The runtime README's words: host and leaf for device, organisation for layer, logs for emits"
kind: task
state: draft
unit_id: remote-agents
blocked_by_ids: [anfs-udzpy]
name: lambda
created_at: "2026-12-24T02:03:42+08:00"
generated: {by: claude-code, at: "2026-12-24T02:02:39+08:00"}
---

# The runtime README's words: host and leaf for device, organisation for layer, logs for emits

From anfs-udzpy (the person, 2026-12-24). anfs-io/runtime's README was left as it is there (read
only for that item); its uses of the words the glossaries now avoid:

- "device" (a leaf, or a host's record): lines 286, 290, 296-308, 313, 315 ("Several hosts, one
  bus": "a device's own key", "the devices and each one's spaces", "a hub stages each device's
  ANFS", "64 devices", "a device that slept catches up"); keep `ANFS_SRC_<device>` until
  anfs-m5qb3 renames it.
- layer, for an organisation: lines 10 ("every layer, anfs, cnfs, lgat"), 16 ("any layer's
  producer"), 24 ("a layer may also publish to NATS directly"), 47 ("another layer's").
- emit, for an event logged: lines 145, 151 and 169 ("emits `approval.done`"), and 295 ("as the
  kernel's emitter does"): anfsd logs events; emit is for signals only.
