---
type: item
id: anfs-5hi9
title: "Review pjm: what it is, where it lives (rjayroach's source), keep, move or remove"
kind: task
state: draft
unit_id: ebotqd2g6g
tags: [opening-night]
name: comet
created_at: "2026-12-16T16:42:24+08:00"
generated: {by: claude-code, at: "2026-12-16T16:42:15+08:00"}
---

# Review pjm: what it is, where it lives (rjayroach's source), keep, move or remove

## Spec

The person, 2026-12-16: review `pjm` and where it lives; it might just be removed, but the spike
had ideas worth keeping.

What is known:
- **Where:** `rjayroach/packages/pjm` (0.1.3): the person's own source, not core or stack.
  `home/.local/bin/pjm`, config in `~/.config/pjm/` (config.yml, questions.json, never-send).
  Depends on obsidian and fnox (the model's key), brew jq; `pjm dispatch` hands notes to
  firstmate (stack/firstmate).
- **What:** pulls work items from commands that print JSON; its one source so far is ovm
  (`ovm items --json`, plan 02 / anfs-v5b1 "`ovm tasks`: the open tasks of a vault, the source
  `pjm` pulls from"). Mentioned in anfs-ca1h (work switch: the `ANFS_LIB=` preamble) and anfs-jg01.
- Installed on mbp2 (records only: `pjm` is not on PATH here) and on Sapphire (rjayroach/pjm,
  runs: 0.1.3).

To decide: (1) which of its ideas are worth keeping, and whether agm and dsm now cover them (an agent
layer that pulls work items: `dsm next`, the one queue in anfs-m2a6; Obsidian tasks as a
dsm source or adapter); (2) keep in rjayroach, move to stack (generic), fold into agm, dsm or
ovm, or remove (`ppm remove rjayroach/pjm` on both Macs, then delete the package); (3) firstmate:
pjm is its only caller here, and the name was dropped in anfs-m2a6 ("lead"): review stack/firstmate
at the same time.
