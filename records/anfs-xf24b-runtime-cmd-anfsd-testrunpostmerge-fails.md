---
type: item
id: anfs-xf24b
title: "runtime: cmd/anfsd TestRunPostMerge fails on main (rules: [])"
kind: bug
state: draft
unit_id: i1bzyccu4i
name: pebble
created_at: "2026-12-30T05:34:35+08:00"
generated: {by: claude, at: "2026-12-30T05:34:35+08:00"}
---

# runtime: cmd/anfsd TestRunPostMerge fails on main (rules: [])

Found by chive's fix (anfs-550zy, 2026-12-30): in the runtime, `CGO_ENABLED=0 go test ./...` fails `cmd/anfsd TestRunPostMerge` ("rules: []", anfsd routes' post_merge) on main, before chive's change too. Find what changed under it (anfsd's routes or the test's fixture), fix it with the test green.
