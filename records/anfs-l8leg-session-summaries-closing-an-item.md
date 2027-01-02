---
type: item
id: anfs-l8leg
title: "Session summaries: closing an item records its decisions and rejected options, harness-neutral"
kind: plan
state: draft
unit_id: 1y234rcrkc
name: lark
created_at: "2026-12-19T12:46:16+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:51+08:00"}
---

# Session summaries: closing an item records its decisions and rejected options, harness-neutral

The reasoning lives in session transcripts that only the harness that wrote them can read (the
`Claude-Session:` trailer points at claude.ai). What a future agent needs from them is the
conclusions and the options turned down.

1. A typed attachment `items/<id>.session.md` (or `--attach findings` with a section shape,
   decide which): decisions taken and why, options rejected and why, open threads, the sessions
   and commits it came from.
2. dsm asks for it when an item goes `done` (`dsm state <id> done` refuses without one unless
   `--no-summary`, or warns: decide), whichever harness is running; agm's session start and the dsm
   skill say so.
3. Optionally, a pointer to an archived transcript in the store when a harness can export one.
4. lint: a done plan without one is a warning.
