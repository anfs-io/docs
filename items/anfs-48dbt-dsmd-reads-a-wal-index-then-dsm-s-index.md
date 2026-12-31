---
type: item
id: anfs-48dbt
title: "dsmd reads a WAL index, then dsm's index in WAL (readers never delay a refresh)"
kind: task
state: draft
unit_id: docs-cleanup
needs: person
name: chowder
created_at: "2026-12-31T22:11:16+08:00"
generated: {by: claude, at: "2026-12-31T22:11:16+08:00"}
---

# dsmd reads a WAL index, then dsm's index in WAL (readers never delay a refresh)

Follow-up of flannel (anfs-c340b). dsm's index in WAL mode would let a reader never delay a refresh, but dsmd (runtime go/internal/dsmd/sqlite.go, OpenFile: SQLITE_OPEN_READONLY, modernc) fails to open a WAL index ("unable to open database file", seen live 2026-12-31 22:06). To do: dsmd opens the index so it can read WAL (read-write with query_only, or the readonly_shm URI), with a test on a WAL index; then dsm's index.sh puts the index in WAL again (flannel's first cut, kernel efc082ea, has it: _idx_wal, persist_wal on every connection).

**Needs the person:** dsmd's restart once the runtime change lands (dsmd runs live). Rec: do it with the next runtime change that restarts dsmd.
