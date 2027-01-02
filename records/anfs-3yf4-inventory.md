---
type: item
id: anfs-3yf4
title: "inventory"
kind: plan
state: done
unit_id: shqle1y94k
created_at: "2026-12-13T06:02:55+08:00"
objective: "The facts, per tool, of where its definitions come from and how they resolve, to decide records/shqle1y94k-catalog.md's test and rule against"
---

# Plan 01: inventory

Facts only, no recommendations beyond a short "observations" section. Output: `anfs-3yf4-inventory.inventory.md` beside
this plan.

For each tool (core: anfs incl. stacks and iso, ppm, pcm, pmm, psm, wsm; stack tools with their own
definitions or catalogs: vsm, ovm, cim, chorus, tsm, ventoy, and any other found):
- what kinds of thing it manages, and for each:
  - every origin of definitions (a source's top-level dir, the tool's local config dir, a project
    file, an outside registry or CLI, a generated file), with the path or command;
  - how a name resolves across origins (priority, shadowing, layering, first-match);
  - what it records as installed (state) and where; what is the person's settings (config);
  - whether anything names it from elsewhere (depends, stacks, from:, extends:, other tools);
  - whether layering across sources is implemented and used.
- the four-part test from records/shqle1y94k-catalog.md applied as facts (yes/no with the evidence).
- where the same idea is done differently in two tools (lists, local sources, remote origins).
