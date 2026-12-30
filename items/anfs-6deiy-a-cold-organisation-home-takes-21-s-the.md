---
type: item
id: anfs-6deiy
title: "A cold organisation Home takes 21 s: the tools' serial calls behind it, made fast at their source"
kind: task
state: draft
unit_id: ui
name: jersey
created_at: "2026-12-30T20:28:06+08:00"
generated: {by: claude, at: "2026-12-30T20:28:07+08:00"}
---

# A cold organisation Home takes 21 s: the tools' serial calls behind it, made fast at their source

## Why

The ui agent (dill phase 2c, 2026-12-30): an organisation's Home takes about 21 s cold, just after the ui boots, from serial chains of tool calls (wsm show, then each section's dsm store show, then the workflow models, then wim list), each 1-5 s. Warm it is 0.08 s. A fresh install (confetti anfs-11wbv: the person's Friday demo begins with one) meets the cold case first.

## What

The tools' own speed, not the ui's cache: time each call in the chain, make the slow ones fast at their source (a test each, timings against main), and run what is independent in parallel. Done when a cold Home is under 3 s on a fresh install.

## Log

### 2026-12-30

- Also cold: /<org>/<space>/reports 15.4 s cold, 0.009 s warm (scholar-ui merged, 2026-12-30); waiting 4-9 s, docs 3.9 s, jobs ~4 s cold (dill 2c's timings). The same cause: tool calls slow at their source on a first read.
