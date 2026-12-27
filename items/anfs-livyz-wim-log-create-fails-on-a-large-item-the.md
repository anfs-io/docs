---
type: item
id: anfs-livyz
title: "wim log create fails on a large item: the front matter read through a pipe gets SIGPIPE"
kind: bug
state: draft
unit: dsm
alias: [parsley]
created: 2026-12-27
generated: {by: claude-code, at: "2026-12-27T15:02:15+08:00"}
---

# wim log create fails on a large item: the front matter read through a pipe gets SIGPIPE

Found by cowbell's sweep (2026-12-27): `wim log create <id> "<text>"` fails on a large item
(anfs-gptfs, over 1,000 lines): its front matter is read with `printf ... | yq
--front-matter=extract`, and yq exits before reading the whole pipe, so printf gets SIGPIPE and the
command fails; the log lines were written by hand. Fix: read the file by path (or a here-string),
never a pipe the reader may close early; a test with an item larger than the pipe buffer (64 KiB).
Look for the same pattern elsewhere in wim and dsm.
