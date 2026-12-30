---
type: item
id: anfs-fk39q
title: "Skills every agent gets: an anfs umbrella, kinds and working tools, at the machine level"
kind: plan
state: draft
unit_id: agents
name: mountain
created_at: "2026-12-30T14:22:02+08:00"
generated: {by: claude, at: "2026-12-30T14:22:03+08:00"}
---

# Skills every agent gets: an anfs umbrella, kinds and working tools, at the machine level

## Why

The person (2026-12-30): every agent working in our context should know what anfs is and what it already has, so it builds on it rather than beside it. roteoh/technical, newly onboarded, set out to provision Google Workspace with its own tofu, not knowing pim and its blueprint library exist; its space has no skills installed at all (anfs's skills reach only anfs's own spaces).

## What is wanted

1. An umbrella skill, `anfs`: what anfs is and its layers (kernel, anfs's extensions, each organisation's `anfs-extensions`, its private `.anfs`, its spaces); a map from a need to its tool and the skill to load next; and one rule: before building, search the catalog (psm, ppm, pim's blueprints...).
2. A skill per resource kind (how to write one: package, container, image, blueprint, stack, report, skill...) and per tool an agent works with day to day (fleet, vsm and secrets, wsm, stm...); none for a tool whose `--help` is enough. Existing: agm, anfs-interactions, anfs-tool, anfs-ui-page, bug-fix, cxm, domain-modeling, dsm, dvm, hrm, orient, pcm-containers, pim-blueprints, pmm-images, project-eval, releases, ruby-ui, ux-design, wim.
3. Delivery: at the machine level (the person: "we already support it"), so any harness and any agent on the machine picks them up, in every organisation's spaces; and the session-start hook points every agent at `anfs` first.

4. The validator checks it (the person, 2026-12-30): `anfs tool validate` (and the kinds' validates where they fit) says whether a tool, and a resource kind, has its skill; how strict (a warning, a fail, an exemption a tool states with why: `--help` is enough) is part of the proposal.

## First: an evaluation and a proposal (the person: check in before any skill is written)

**Needs the person:** the proposal, once written below.
