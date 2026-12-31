---
type: item
id: anfs-ts6zw
title: "Rebuild the SDK once the REST grammar and validate step 1 have landed"
kind: task
state: draft
unit_id: toolkit-api
created_at: "2026-12-24T12:27:30+08:00"
generated: {by: claude-code, at: "2026-12-24T12:27:30+08:00"}
blocked_by_ids: [anfs-gptfs, anfs-g2buy, anfs-1e99h, anfs-l0jgc, anfs-98gdy]
name: flicker
---

# Rebuild the SDK once the REST grammar and validate step 1 have landed

The person (2026-12-25): after the REST grammar's renames (anfs-gptfs) and the validate family's step 1 (anfs-g2buy) land, the SDK (anfs/sdk) is regenerated once from the tools' final method names, before the ui framework moves to it and before new ui plugins (tsm, anfs-qu9s8) are built. It drops what today's regenerations left: `anfs.bug.*`, `dsm.format.github`, the per-command-group git methods (anfs.bus.git.*, ...), wsm run's `__ cmd` parameter.

**Decided:** (the person, 2026-12-25) "current" means after the core work is implemented, not decided: every rename of the REST grammar (anfs-gptfs's jobs), the whole validate family (not only step 1), agm and anfsd on the bus (anfs-1e99h), anfsd's declared callbacks (anfs-l0jgc) and the space.yml format (anfs-98gdy). An item listed in `after:` here counts only when its implementation has landed. Then the SDK is rebuilt once, then the ui framework (anfs-02x3x), then tsm's plugin (anfs-qu9s8).

## Log

### 2026-12-31

- The SDK exported and generated again from main (sdk 177c077, vendored into the ui at kernel 68f28e74): agm session show's remote_control and remote_control_name (rugby-remote, anfs-0pksx), wim's effective_epic_id and rollup counts (crag). Left open: this item's rebuild waits on anfs-gptfs, anfs-g2buy, anfs-1e99h and anfs-l0jgc, still open.
