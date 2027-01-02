---
type: document
kind: standard
id: 90rkc1rg62
name: maturity-tiers
title: "Maturity tiers: foundation, production, platform"
description: "Most projects grow through three units in order: foundation (it works), production (you can trust it), platform (you can build on it)"
status: stable
unit_id: or86xqjq7t
generated: {by: claude-code, at: "2026-12-18T14:05:31+08:00"}
created_at: "2026-12-18T14:05:49+08:00"
---

# Maturity tiers: foundation, production, platform

For developers of a project with a dsm document store: how its work is grouped into units by maturity.

A project (or a tool within one) grows through three units, in order. Each is a unit with its
objective in that tier's words; its items are the work that gets the project there.

| Unit | Objective | Question it answers |
|---|---|---|
| `foundation` | It works | Does the core functionality work correctly? |
| `production` | You can trust it | Does it fail gracefully, validate input, handle the edge cases? |
| `platform` | You can build on it | Can others extend it, integrate with it, build on top of it? |

- The tiers are sequential: an item in `production` assumes `foundation` holds.
- Not every project needs all three, and a large project keeps its other units (by area or tool)
  beside them; the tiers are for a project whose main question is how mature it is.
- A unit's objective names the tier and what it means for that project, e.g. "It works: ppm
  script is modular, metadata exists, dependencies resolved from YAML".
- The tiers grow a thing that is already a tool; whether it should be one at all, or stay a skill,
  is the anfs-tool skill's test ("0. Is it a tool?", anfs-rcld0).
