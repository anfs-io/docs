---
type: item
id: anfs-bu4y
title: "Install the GitHub issue forms (dsm format github) into the governed repos"
kind: task
state: draft
unit_id: 1y234rcrkc
tags: [opening-night]
name: knapsack
created_at: "2026-12-15T19:37:20+08:00"
generated: {by: claude-code, at: "2026-12-15T19:36:47+08:00"}
---

# Install the GitHub issue forms (dsm format github) into the governed repos

`dsm format github --out <repo>/.github/ISSUE_TEMPLATE` writes the forms: bug, idea or task, plan, and config.yml. Run it in each repo that takes issues (core, stack, events). Commit the forms on a branch of that repo. Run it again when the units change.
