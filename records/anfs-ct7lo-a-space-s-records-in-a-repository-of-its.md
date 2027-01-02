---
type: item
id: anfs-ct7lo
title: "A space's records in a repository of its own (the escape hatch), after 1.0"
kind: idea
state: draft
unit_id: 5lzols7sd3
name: coffee
created_at: "2026-12-30T19:16:41+08:00"
tags: [post-curtain]
generated: {by: claude, at: "2026-12-30T19:16:44+08:00"}
---

# A space's records in a repository of its own (the escape hatch), after 1.0

## Why

The person (2026-12-30, wombat anfs-imyze R3): "that capability ... could prove to be valuable, but not now": a space keeping its records in a repository of its own (the spike's escape hatch, `instances: true` on a repository entry: hr/payroll's people in `payroll-records`, with access of its own). Taken out of wombat's merge to keep it simple; every record lives in the `.anfs`'s `spaces/<space>/resources/<kind>/`, declared in `space.yml` (R4). After release 1.0 (post curtain).

## What exists

The spike's code and tests for flagged repositories, kept on a tag when wombat merges without them (the tag named in wombat's log). R3 (where kinds sit inside such a repository) is this item's first question; the person leaned to the same shape as the `.anfs` (`<repo>/resources/<kind>/`).
