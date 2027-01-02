---
type: item
id: anfs-iwot6
title: "Deferred: read replicas of dsm's index: one writer per store's host, read-only copies for readers"
kind: idea
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-tfja3]
name: crater
created_at: "2026-12-22T08:44:27+08:00"
generated: {by: claude-code, at: "2026-12-22T08:43:49+08:00"}
---

# Deferred: read replicas of dsm's index: one writer per store's host, read-only copies for readers

Only if anfs-tfja3's numbers say scoped reads are not enough.

**Decided:** the replicas live on one host, the NATS hub's, beside the authoritative index it builds
from git; shipping copies to other hosts and cloud SQL are deferred until further notice, YAGNI
(anfs-r8v6b; the person, 2026-12-22).

A distributed read replica of a derived database. Each store's index has one writer, dsm on the host
that holds the store's clone; every other reader (the ui, another host's ui, any client that can live
with a copy a little behind) reads a read-only replica. Git stays the truth: the index and every
replica of it can be deleted and built again, so a replica that is lost or behind is never data lost.
Replication is snapshot shipping (a whole consistent copy, renamed into place), not a stream of
changes; at 6–20 MB a store that is enough until it is not, and then a streaming replicator
(Litestream, LiteFS) is the next step, not a design change.

## Measured (2026-12-22, this Mac, anfs-dev's store, 695 items)

| Path | Time |
|---|---|
| `dsm.list` over the RPC (the ui's read) | 0.75–0.78 s |
| `dsm list` | 0.62–0.65 s, of which bringing the index current 0.22 s |
| Ruby `sqlite3`, every item as the list needs it | 1.5 ms |
| Ruby, counts by unit and state | 0.3 ms |
| Ruby, a full-text search | 0.08 ms |

## The shape

- dsm writes a consistent copy of each index after a rebuild (`VACUUM INTO`) into a folder mounted into
  the ui's container and renames it into place, so the container never opens the file dsm writes (SQLite's
  locks do not cross a macOS bind mount: `core/packages/dsm/ui/plugin.rb:27`).
- The ui opens the copy read-only with Sequel. Writes stay RPCs through the SDK.
- dsm publishes the index as a contract: a schema version (`PRAGMA user_version`) and SQL views for what
  it works out at read time (`progress`), so dsm and the ui share one definition.
- A remote host ships its copy (rsync, an RPC fetch, later the bus's object store); the ui reads a local
  replica. Reads are always local, changes always RPCs.
