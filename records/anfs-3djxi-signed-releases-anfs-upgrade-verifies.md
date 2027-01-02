---
type: item
id: anfs-3djxi
title: "Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls"
kind: plan
state: draft
unit_id: 4s0uotm6r0
tags: [fleet, security, opening-night]
name: crown
created_at: "2026-12-24T01:29:31+08:00"
generated: {by: claude-code, at: "2026-12-24T01:22:22+08:00"}
---

# Signed releases: anfs upgrade verifies the tags of core and of the sources a fleet pulls

Trust in an update is the GitHub accounts behind the sources and the tap: nothing verifies a
signature, a fleet installs whatever its sources' main says, and Homebrew has no way back.

The plan: release tags signed (core, the runtime, the sources a fleet pulls), `anfs upgrade` and
`anfs source update` verifying them against the organisation's keys before they install. From
[the research](anfs-ip65w-anfsd-in-production-what-limits-it-scale.research.md) (section 3, Updates).
