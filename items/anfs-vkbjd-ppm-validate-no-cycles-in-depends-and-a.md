---
type: item
id: anfs-vkbjd
title: "ppm validate: no cycles in depends, and a tool calls only the packages it declares"
kind: task
state: draft
unit: ppm
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T11:41:46+08:00"}
needs: person
---

# ppm validate: no cycles in depends, and a tool calls only the packages it declares

Found today (2026-12-25): agm calls anfsd's library while anfsd depends on agm, and nothing noticed: agm never declared `depends: anfsd`, and ppm's install resolver has no cycle detection (only implode handles a cycle, by removing the rest in any order).

Two rules, in the validate family (anfs-g2buy: `ppm validate package`, and across packages `ppm validate installed` or a source-wide form):
1. The `depends:` graph across a source's packages (and the installed ones) has no cycle; a cycle is a fail row naming the loop.
2. A package's executables and libraries call or source only tools and libraries of packages it declares in `depends:` (core's always). A ratchet like ownership.sh and layering.sh: lands with today's violations listed in an allow file, each with its item, then worked down.

Starts after the validate family's step 1 (core's group, ppm's `validate package`).
