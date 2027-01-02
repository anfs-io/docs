---
type: item
id: anfs-k85i
title: "pcm postgres in production: backups to the NAS (schedule, restore drill, what cim declares)"
kind: plan
state: dropped
unit_id: mgjj62c0y0
name: tiger
created_at: "2026-12-17T21:06:15+08:00"
closed_at: "2026-12-29T11:25:18+08:00"
generated: {by: claude-code, at: "2026-12-17T21:06:14+08:00"}
---

# pcm postgres in production: backups to the NAS (schedule, restore drill, what cim declares)

The person, 2026-12-17: the shared pcm `postgres` is promoted to production (anfs-8om8 point 6,
revised: databases `authentik`, `cim`, `ctm`), with its backup to the NAS, "an interesting
implementation we need to consider". To work out: the method (pg_dump per database vs
`pg_basebackup` plus WAL archiving for point-in-time recovery; pcm's `upgrade` already dumps with
`pg_dumpall`), where on the NAS (a dataset over NFS, or the S3 service with a tool such as
pgBackRest or WAL-G that speaks S3), the schedule and retention, who runs it (a pcm hook, a timer
on the site host, or cim's services layer), encryption at rest on the NAS (keys from OpenBao,
anfs-avta), and a restore drill in the lab that is part of verify. Also covers what else on the
site host needs the same treatment (OpenBao's Raft snapshots).

## Log

### 2026-12-29

- state: ready → dropped (claude)
- Moved to rws/technical as rws-41j1 (the person, 2026-12-29: rws/technical owns cim); closed here as moved.
