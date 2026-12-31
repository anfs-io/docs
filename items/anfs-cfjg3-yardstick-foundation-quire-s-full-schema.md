---
type: item
id: anfs-cfjg3
title: "yardstick foundation: Quire's full schema, one core reflection library, its SDK twin, wim on it"
kind: task
state: draft
unit_id: docs-cleanup
name: cove
created_at: "2026-12-31T15:43:05+08:00"
epic_id: anfs-n69b3
generated: {by: claude, at: "2026-12-31T15:43:05+08:00"}
---

# yardstick foundation: Quire's full schema, one core reflection library, its SDK twin, wim on it

## What (yardstick steps 2-3; epic anfs-n69b3)

1. Quire's schema: `type: item|document`; every kind declared (item: task, bug, plan, idea, epic; document: component, feature, report, glossary, adr, note, and the kinds rsm, dsm, vrm and cxm keep: releases, context records); a kind's lifecycle `status`; capabilities (workflow, log, rollup, generated) declared per kind, never keyed by type name; associations (`parent_id` same kind, `<kind>_id`, `blocked_by_ids`). A store's quire.yml stays its model (kinds, enums, defaults, validates), never extending.
2. One reflection library in core (lib/anfs, sourced by every tool): fields, values, required, references and capabilities of (type, kind) at run time; the generic verbs (create, show, list, update, validate, log) built on it; a tool registers only its behaviour verbs.
3. Its SDK twin: `Anfs::Model` reading the same schema at load (no regeneration step for data).
4. Proven on wim: its verbs by reflection; the per-type commands (unit, feature, decision, promote, verify) folded into the verbs or the kinds' capabilities; the type from the record, `--type` only when there is none.
