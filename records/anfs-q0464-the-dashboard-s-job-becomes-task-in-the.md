---
type: item
id: anfs-q0464
title: "The dashboard's job becomes task in the ui: Anfs::Jobs, its pages, labels and the old /jobs routes"
kind: task
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-udzpy]
name: muskrat
created_at: "2026-12-24T02:03:42+08:00"
generated: {by: claude-code, at: "2026-12-24T02:02:38+08:00"}
---

# The dashboard's job becomes task in the ui: Anfs::Jobs, its pages, labels and the old /jobs routes

From anfs-udzpy (the person, 2026-12-24): "the dashboard's job", one streaming call followed from
start to end, is a task; agm work's job keeps "job". The docs say task now (How the parts talk,
the ui's README); the ui's code says job, and its pages say command.

## What to rename

- `Anfs::Jobs` (the ui kit's `lib/anfs/jobs.rb`, its fake `fake_jobs.rb`), `opts[:jobs]`, the
  views' `jobs:` and `job:` (RowAction, JobPanel, PluginNav, Overview), the watch keys
  `job-<id>` and `jobs`, in both containers (ui, fleet-ui) and the ui kit.
- The page `/commands/<id>` and its title "Command": one word for the person's view of it (task,
  as the glossary has it), the old `/jobs` and `/commands` answering 301.
- What a person reads: each label, title and message that says job or command for one.
