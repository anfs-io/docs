---
type: item
id: anfs-ts6zw
title: "Rebuild the SDK once the REST grammar and validate step 1 have landed"
kind: task
state: draft
unit: toolkit-api
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T12:27:30+08:00"}
after: [anfs-gptfs, anfs-g2buy]
---

# Rebuild the SDK once the REST grammar and validate step 1 have landed

The person (2026-12-25): after the REST grammar's renames (anfs-gptfs) and the validate family's step 1 (anfs-g2buy) land, the SDK (anfs/sdk) is regenerated once from the tools' final method names, before the ui framework moves to it and before new ui plugins (tsm, anfs-qu9s8) are built. It drops what today's regenerations left: `anfs.bug.*`, `dsm.format.github`, the per-command-group git methods (anfs.bus.git.*, ...), wsm run's `__ cmd` parameter.
