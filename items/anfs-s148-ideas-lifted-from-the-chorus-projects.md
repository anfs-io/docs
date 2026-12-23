---
type: item
id: anfs-s148
title: "Ideas lifted from the Chorus projects survey (identity, sessions, wakes, messages, verdicts, waits)"
kind: plan
state: draft
unit: chorus
created: 2026-12-17
generated: {by: claude-code, at: "2026-12-17T14:15:36+08:00"}
---

# Ideas lifted from the Chorus projects survey (identity, sessions, wakes, messages, verdicts, waits)

## Spec

From anfs-aq89 (the person, 2026-12-17: "package up all those ideas we can lift into a ticket").
Each lands in its item when that item starts; this item tracks them.

- [ ] T001 **Identity:** an agent's identity is (agent, host, space), separate from its connection;
  in chorus terms (voice, section, space), under a chorus id ([CHORUS.md](https://github.com/anfs-io/docs/blob/40ccd2307c184aace1a2d10b3d4b764b9da33461/CHORUS.md), anfs-wcj6). → anfs-m2a6 S1/S5,
  anfs-xfuc, anfs-ceeb.
- [ ] T002 **Session ids per item and purpose:** a reviewer never resumes the developer's session.
  → anfs-f03d.
- [ ] T003 **Wake coalescing:** events arriving while a run is queued fold into one follow-up run.
  → anfs-f03d.
- [ ] T004 **Stop reasons decide resumption:** user stop, crash or shutdown. → anfs-f03d.
- [ ] T005 **Messages:** a read cursor per role; `send` returns what is unread; an alert when a
  message sits unread; another agent's message never answers an approval. → anfs-basy, anfs-yaem.
- [ ] T006 **A one-line review verdict:** `VERDICT: PASS | PASS WITH NOTES | FAIL`, for
  anfs-yaem's `verify:` step (dispatch's fix verdicts already use this shape).
- [ ] T007 **Typed waits** beyond `needs: person` (a PR merged, CI passed, another item done), and
  claim leases with a heartbeat (from Beads). → FORMAT.md, anfs-m2a6 S2.
- [ ] T008 **Read Claude Code's agent view** (`claude agents --json`, `waitingFor`) for Claude
  sessions instead of duplicating it; our hooks for the other harnesses. → anfs-m2a6 S1/S2.

Sources: anfs-aq89's research file (Chorus-AIDLC, goadesign/chorus, chorus-codes, Beads, Gas
Town, Claude Code).
