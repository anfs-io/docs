---
type: item
id: anfs-dmmqr
title: "Digests: chorus digest writes a periodic roll-up per unit and space, an agent's starting point"
kind: plan
state: dropped
unit_id: mwuwe6que9
blocked_by_ids: [anfs-adru2]
created_at: "2026-12-19T12:46:16+08:00"
closed_at: "2026-12-20T06:13:33+08:00"
generated: {by: claude-code, at: "2026-12-19T12:42:51+08:00"}
---

# Digests: chorus digest writes a periodic roll-up per unit and space, an agent's starting point

A new agent should not have to read history from the start. A digest is the starting point.

1. `chorus digest [--unit U] [--since DATE]` writes `digests/<yyyy-mm>[-<unit>].md`: what was
   done, decided (with links to items, session summaries anfs-l8leg, Q&A anfs-nvjor), dropped,
   superseded (anfs-wfuad), open; drafted from the index and git, edited by the agent that runs
   it, committed.
2. A monthly digest for the source, and one per active unit; a schedule (a chorus job) proposes
   it.
3. The ui shows digests on the resource hub and a unit's page.

Merged into anfs-2h75h (2026-12-20): a digest is a report format whose reader is an agent; the
schedule, scope and store are the space's reports'.

## Log

### 2026-12-20

- state: draft → dropped (claude-code)
