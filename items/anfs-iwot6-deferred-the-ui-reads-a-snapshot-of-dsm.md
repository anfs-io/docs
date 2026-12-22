---
type: item
id: anfs-iwot6
title: "Deferred: the ui reads a snapshot of dsm's index directly (Sequel), if scoped reads are not enough"
kind: idea
state: draft
unit: ui
after: [anfs-tfja3]
created: 2026-12-22
generated: {by: claude-code, at: "2026-12-22T08:43:49+08:00"}
---

# Deferred: the ui reads a snapshot of dsm's index directly (Sequel), if scoped reads are not enough

Only if anfs-tfja3's numbers say scoped reads are not enough.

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
