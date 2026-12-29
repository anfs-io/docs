---
type: item
id: anfs-ytxbm
title: "A hub at default limits takes one device: each staging stream reserves 1 GiB of JetStream's 2 GiB"
kind: bug
state: draft
unit_id: remote-agents
tags: [fleet]
name: pizza
created_at: "2026-12-24T01:29:31+08:00"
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

## Fix

Branches `anfs-ytxbm` in runtime (`~/work/anfs-ytxbm-runtime`) and kernel
(`~/work/anfs-ytxbm-kernel`), off main; not merged, no release.

- runtime: each staging stream is made at `ANFSD_STAGING_MAX_BYTES` (16MiB, never more than
  `ANFSD_STREAM_MAX_BYTES`), not at ANFS's 1GiB: at the defaults (2GiB, 1GiB for ANFS) 64 devices
  fit. An existing hub's staging streams shrink at its next ensure. A refusal (JetStream's 10047)
  says what the streams reserve and which settings size them.
- kernel: `anfs bus status`'s jetstream row says what the streams reserve of the cap and how many
  more devices fit; a soft `jetstream store` row (near) at 80% or when the next join's staging
  stream would not fit; a device up whose staging stream is missing is a fail, no longer
  "sourced". anfsd.env documents `ANFSD_STAGING_MAX_BYTES`, nats.env how `ANFS_NATS_MAX_FILE` is
  sized.

Claude's choice, not confirmed by the person:

1. A small reservation (16MiB a device), not none. A staging stream with no `max_bytes` reserves
   nothing, but a flooding device could then fill the store past the cap, and JetStream refuses
   writes to every stream on the server, ANFS included. 16MiB holds about 50,000 events in flight;
   ANFS takes from it at once on the same server. The cost: if a device's first sourcing (its
   whole ANFS) outruns ANFS's local take by more than that, the hub's window misses the oldest
   (the device keeps them).
2. A refusal still stops the hub's shipper, as before (EnsureStream fails, Drain retries). Not
   changed to skipping the device that does not fit: the status row warns before the join that
   would not fit.
3. The near row is soft (exit 0): nothing fails until a stream is refused; a device up and not
   staged is a fail.

Without a release: a hub on anfsd v0.51.0 takes N devices with `ANFS_NATS_MAX_FILE` at (N+1)
times `ANFSD_STREAM_MAX_BYTES` in nats.local.env (`anfs bus restart nats`), or a lower
`ANFSD_STREAM_MAX_BYTES` in anfsd.local.env. Checked on a scratch nats-server v2.15.1: a 3GiB cap
holds ANFS and 2 staging streams of 1GiB, refuses a third; a cap above the disk (100TB) starts and
preallocates nothing. The runtime fix and the status rows reach Sapphire with the next release.

## Log

### 2026-12-24

- (claude-code) Fixed on the branches above. Tests, in temp HOMEs: runtime `go test ./...` passes,
  `-race` on bus, shipper, config and cmd/anfsd passes; the hub at the defaults with 0, 1, 2 and 50
  devices staged (`internal/bus/hub_test.go`), and with 2 devices connected over leaf nodes and
  48 asleep (2 and 50 in all) the hub's shipper still sends and both devices' shared events
  arrive (`internal/shipper/hub_test.go`); the same test at the old size fails as measured (the
  second device's staging stream refused). kernel: `bats packages/anfsd/tests/bus.bats
  packages/anfsd/tests/anfsd.bats packages/nats/tests/nats.bats` 57 ok, after the rebase on main.
