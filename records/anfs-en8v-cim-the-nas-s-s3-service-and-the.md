---
type: item
id: anfs-en8v
title: "cim: the NAS's S3 service and the operator's buckets (cim's and ctm's tofu state)"
kind: plan
state: dropped
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-xd44]
tags: [deferred]
name: gateway
created_at: "2026-12-17T20:43:04+08:00"
closed_at: "2026-12-29T11:22:55+08:00"
generated: {by: claude-code, at: "2026-12-17T20:43:03+08:00"}
---

# cim: the NAS's S3 service and the operator's buckets (cim's and ctm's tofu state)

From anfs-8om8 (ctm), the person's answers 2-12 of 2026-12-17: the design, the research and the
answers are there; this is one of its slices. Layering: ctm depends on cim, never the reverse.

The NAS's S3 server (a TrueNAS app: Garage, SeaweedFS or MinIO's community edition, checked first:
maintained, licence, free), declared in cim's cluster.yml `storage:` and applied by `cim cluster
apply` through TrueNAS's API; (superseded: tofu state is in Postgres) the operator's buckets (OpenTofu's
s3 backend with `use_lockfile`), the keys into the secrets store (the OpenBao evaluation) or vsm
meanwhile. Not Postgres (the person: too big a dependency). The lab first (anfs-xd44's site).

Deferred by the person, 2026-12-17: no S3 until tenants need buckets (cim and ctm need none:
tofu state is in Postgres; backups go to an NFS dataset on the NAS).

## Log

### 2026-12-29

- state: draft → dropped (claude)
- Moved to rws/technical as rws-nhdi (the person, 2026-12-29: rws/technical owns cim); closed here as moved.

### 2026-12-17

- state: ready → draft (claude-code)
