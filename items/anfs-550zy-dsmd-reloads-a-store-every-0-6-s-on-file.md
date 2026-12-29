---
type: item
id: anfs-550zy
title: "dsmd reloads a store every ~0.6 s on file events its own refresh causes (.anfs/commits-map.tsv)"
kind: bug
state: draft
unit_id: dsm
name: chive
created_at: "2026-12-30T04:58:27+08:00"
generated: {by: claude, at: "2026-12-30T04:58:29+08:00"}
---

# dsmd reloads a store every ~0.6 s on file events its own refresh causes (.anfs/commits-map.tsv)

## What was seen

The live dsmd's log (`~/.local/state/anfs/tools/dsmd/dsmd.log`, runtime 300529b, scope host),
2026-12-30 04:34:37-04:34:56: after one real change (`items/anfs-boxs0-...`), the store
vl3fvukzbv was loaded again 30 times in 20 s, each `loaded (file events:
.anfs/commits-map.tsv)`, the version unchanged (`ee9dee0...:03b8a71ac565`), `dsm index` ~350 ms and
the load ~590 ms each, back to back. It ended only when keel's live check stopped dsmd (`launchctl
bootout`); since the restart at 04:34:59 no store has been asked for, so it has not been seen
again. `.anfs/commits-map.tsv`'s mtime is 2026-12-20: nothing writes it. `dsm index` only reads
it (`index/index.sh`: `git hash-object` and awk).

## Likely cause

fsnotify's kqueue backend (macOS) watches each file of a watched directory and reports a read's
attribute change (NOTE_ATTRIB: an access time) as a Chmod event; `go/internal/dsmd/watch.go`
treats every event outside `.git` as a change. dsmd's own refresh runs `dsm index`, which reads
the file, which is an event, which is a refresh: a loop at the load's pace, against runtime's "No
loops" rule. inotify on Linux reports no event for a read, so Linux may not loop.

## The fix

In `watch.go`: drop Chmod-only events (or keep only Write, Create, Remove, Rename), and a test in
`watch_test.go` that a read of a store file (and a refresh's own `dsm index`) makes no refresh: the
store's `Refreshes` stays put for 2 s after a load. Confirm on macOS first by a read of a file
(`cat`) in a sandbox store while dsmd runs in `dsmdtest`.
