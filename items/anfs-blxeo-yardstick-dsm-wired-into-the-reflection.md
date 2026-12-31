---
type: item
id: anfs-blxeo
title: "yardstick: dsm wired into the reflection library"
kind: task
state: draft
unit_id: docs-cleanup
name: okra
created_at: "2026-12-31T15:43:23+08:00"
epic_id: anfs-n69b3
blocked_by_ids: [anfs-cfjg3]
generated: {by: claude, at: "2026-12-31T15:43:24+08:00"}
---

# yardstick: dsm wired into the reflection library

## What (epic anfs-n69b3)

dsm reads and writes its records through the core reflection library (and the ui through the SDK twin): its kinds in Quire's schema, its own field definitions and parsing removed, only its behaviour verbs kept; its tests and its records unchanged on disk except where the schema says otherwise (a migration then, once). Starts when the foundation lands.
