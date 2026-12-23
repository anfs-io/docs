---
type: item
id: anfs-ytxbm
title: "A hub at default limits takes one device: each staging stream reserves 1 GiB of JetStream's 2 GiB"
kind: bug
state: draft
unit: remote-agents
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T01:22:14+08:00"}
---

# A hub at default limits takes one device: each staging stream reserves 1 GiB of JetStream's 2 GiB

At the defaults (`ANFS_NATS_MAX_FILE` 2 GiB in anfs/nats's `nats.env`, `ANFSD_STREAM_MAX_BYTES`
1 GiB), runtime's `bus.EnsureStream` gives `ANFS` 1 GiB and every device's staging stream
`ANFS_SRC_<device>` the same 1 GiB. JetStream reserves a stream's `max_bytes` at creation, so
with two devices joined the hub's server refuses a stream ("insufficient storage resources
available (10047)"), `NeedsEnsure` stays true and the hub's shipper ships nothing, its own events
included. Measured in the scratchpad (`zz_hub_test.go`, `js-reserve.sh`): 0 and 1 device ok, 2
refused. Not seen live: anfs-u8krt's runbook has not been run.

The fix: a staging stream holds only the duplicate window, so it is sized small (or not
reserved, bounded by age); the limits a setting with the defaults documented; `anfs bus status`
or `fleet show` says when the streams' reservations near the JetStream cap. Target: 20 to 50
devices per hub at the defaults. From [the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 2, "The hub's JetStream").
