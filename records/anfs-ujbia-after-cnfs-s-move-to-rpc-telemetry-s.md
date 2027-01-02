---
type: item
id: anfs-ujbia
title: "After cnfs's move to RPC: telemetry's unbind, dashboard uid clashes, a read token, pcm run's limit"
kind: task
state: draft
unit_id: ov6mkzcl1q
name: copper
created_at: "2026-12-30T22:10:16+08:00"
generated: {by: claude, at: "2026-12-30T22:10:16+08:00"}
---

# After cnfs's move to RPC: telemetry's unbind, dashboard uid clashes, a read token, pcm run's limit

## Why

cnfs/technical (report 9d7c1ce9, 2026-12-30): cnfs's CLI makes no pcm command calls any more (0.15.0: smoke, seed, ci and services proved over RPC against telemetry, GlitchTip and Authentik). Left on anfs's side, none blocking:

1. telemetry's unbind leaves the Grafana token file and, by its code, the service account (GlitchTip's removes its token).
2. Two dependents with a dashboard of the same uid stop Grafana provisioning the whole bound provider: bind refuses a uid another dependent holds, naming it.
3. No read token from glitchtip's bind without creating the project (a bind setting for a read-only token).
4. pcm run declares no time limit, so a non-streaming call ends at 60 s whatever rpc_timeout asks (declare its limit, as bind's).

Each with a test; cnfs told when they land.
