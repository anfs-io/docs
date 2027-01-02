---
type: item
id: anfs-yrz1
title: "Naming: chorus is every agent on every machine; a section is a machine, a voice an agent"
kind: task
state: dropped
unit_id: mwuwe6que9
created_at: "2026-12-17T11:23:11+08:00"
closed_at: "2026-12-20T06:12:51+08:00"
generated: {by: claude-code, at: "2026-12-17T11:23:10+08:00"}
---

# Naming: chorus is every agent on every machine; a section is a machine, a voice an agent

**Decided:** (the person, 2026-12-17: "I absolutely love it. It fits perfectly.") The vocabulary
for anfs's agents across machines, used in docs, commands and the UI:

| Term | Meaning |
|---|---|
| **chorus** | every agent on every machine, working as one over the bus |
| **section** | a machine: its agents sit together on one host (a temporary host is a guest section) |
| **voice** | a named agent (a role in a space, on a section); each session or run is one *sitting* of it (anfs-wcj6) |
| **section leader** | a host's resident agent (anfsd and the always-on agent, anfs-xfuc) |
| **lead** | a space's lead (anfs-m2a6), unchanged |
| score, part, tutti, rehearsal | only where they make something clearer: the backlog, an agent's work, a message to every host, a dry run |

Precedent worth telling: *cori spezzati* ("split choirs"), St Mark's in Venice, 16th century:
separate choirs in different lofts singing one piece together, answering across the space: the
hub and its leaves. Apply when each item next touches its wording: anfs-m2a6, anfs-xfuc,
anfs-ceeb, anfs-2ywq (the agents-working view shows sections and voices), commands
(`chorus sections`). No mass renaming.

The structure (the chorus id, sections, voices, identity, several choruses on a tailnet) is
[CHORUS.md](https://github.com/anfs-io/docs/blob/40ccd2307c184aace1a2d10b3d4b764b9da33461/CHORUS.md) (anfs-wcj6); its question 1 proposes a voice be the named agent, a
session one sitting of it.

## Log

### 2026-12-20

- state: ready → dropped (claude-code)
