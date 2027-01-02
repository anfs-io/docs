---
type: item
id: anfs-0y7yr
title: "anfsd without event runs: the run supervisor, outcomes, landing and harnesses removed"
kind: plan
state: draft
unit_id: 4oxn1ouk65
blocked_by_ids: [anfs-k3ehi, anfs-591ku, anfs-cmkek, anfs-iwpr3, anfs-9h15d, anfs-zf3vi, anfs-d3bd6, anfs-6o1zb]
name: noodle
created_at: "2026-12-24T02:38:12+08:00"
generated: {by: claude-code, at: "2026-12-24T02:37:34+08:00"}
---

# anfsd without event runs: the run supervisor, outcomes, landing and harnesses removed

From anfs-3x19l: [the research](anfs-3x19l-review-anfsd-s-jobs-the-bus-daemon.research.md)'s recommendations 2 and 9 and the migration's step 11.5, following the
person's Decided of 2026-12-24 (recommendations 1-12 taken). After the first eight follow-ups.

What: a runtime release without event runs: jobs 5, 6, 7, 8 and 10 of §1 go
(`internal/harness`, `land`, `postmerge`, `render`, `inbox`); agm's `run`, `unhandled` and
`redispatch` retire, `rules` and `match` stay for wake and notify rules; the run keys of
`rules:` are warned for one release, then invalid; `dispatcher:` and `access:` go; the
kernel's "Dispatch" section, COMMANDS.md and AGENT-NATIVE-OVERVIEW.md §2.2 rewritten. The pause
flag then holds residents only. `ANFSD_MAX_RUNS` and the breaker go; the daily ceiling counts
residents only.

Why: anfsd is the bus (the first Decided); its work halves have moved to the tools.
