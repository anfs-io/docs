---
type: item
id: anfs-ootps
title: "Unit renamed component, with display labels a store overrides (crag Q11, deferred)"
kind: idea
state: draft
unit_id: 1y234rcrkc
name: siren
created_at: "2026-12-30T22:50:55+08:00"
tags: [deferred]
generated: {by: claude, at: "2026-12-30T22:50:55+08:00"}
---

# Unit renamed component, with display labels a store overrides (crag Q11, deferred)

## Why

crag (anfs-e1zqi) Q11, the person (2026-12-30): "unit" is ours alone; the industry says component (Jira) or area (Azure DevOps, GitHub labels), and "area" clashes with our `area/<x>` tags. Deferred by the person: no value added now; the value is reflection (crag Q10), which makes this rename cheap later.

## What

- "unit" becomes `component` in the schema, front matter and code (dsm migrates the stores: ours, cnfs's, rws's).
- Display labels: core's configuration holds the defaults for every type, kind and field (item, component, epic, plurals); a store overrides them in `.anfs/store.yml`; the ui and the CLI's output show the store's labels. Commands, flags, fields and RPC keep the canonical names.
- The glossaries: both.

After crag Q10's reflection lands: with no per-type commands, the rename is a schema, a migration and labels.

## Log

### 2026-12-31

- The person (2026-12-31): the word is decided, component (the industry's, Jira's); only the rename is deferred, a maintenance chore in its own job.
