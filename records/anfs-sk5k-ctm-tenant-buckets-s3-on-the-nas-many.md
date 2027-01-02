---
type: item
id: anfs-sk5k
title: "ctm: tenant buckets (S3 on the NAS: many per tenant, keys, within quota)"
kind: plan
state: dropped
unit_id: mgjj62c0y0
blocked_by_ids: [anfs-xwuo, anfs-en8v]
tags: [deferred]
name: tram
created_at: "2026-12-17T20:43:04+08:00"
closed_at: "2026-12-30T10:18:09+08:00"
generated: {by: claude-code, at: "2026-12-17T20:43:02+08:00"}
---

# ctm: tenant buckets (S3 on the NAS: many per tenant, keys, within quota)

From anfs-8om8 (ctm), the person's answers 2-12 of 2026-12-17: the design, the research and the
answers are there; this is one of its slices. Layering: ctm depends on cim, never the reverse.

The person, 2026-12-17: tenants make buckets as on AWS, many of them, not one per tenant. A
`bucket` resource kind in ctm (`ctm bucket new|list|show|rm`, keys per bucket or per tenant,
counted in the tenant's quota: buckets and bytes), against the S3 service cim runs (its sibling
item). Through ctm only; tenants never get the S3 server's admin.

Deferred by the person, 2026-12-17: no S3 until tenants need buckets (cim and ctm need none:
tofu state is in Postgres; backups go to an NFS dataset on the NAS).

## Log

### 2026-12-30

- state: draft → dropped (claude): moved to rws's store: rws-ab1y (ctm is RWS's, the person 2026-12-30, rws-ohnw Q1; note 6ff3b07a)

### 2026-12-17

- state: ready → draft (claude-code)
