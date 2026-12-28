---
type: item
id: anfs-l3ntf
title: "Milestone: the anfs ui at Backlog.md's quality for the AI tools"
kind: plan
state: draft
unit: ui
after: [anfs-0326r, anfs-s38n0, anfs-zdd5z]
alias: [dill]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T16:59:19+08:00"}
---

# Milestone: the anfs ui at Backlog.md's quality for the AI tools

## Spec

The person's roadmap (2026-12-28), its second milestone, after Quire is settled (pasture, anfs-s38n0):
a high-quality ui for the AI tools in the anfs ui app, lifted from what Backlog.md's web ui does well
(its flow, board, statistics and task views; the write-up on elk, anfs-m8uj0). cnfs's ui waits.

- The ui-kit gains the patterns the write-up names (tokens, layout, components, keyboard shortcuts,
  empty and error states), and the anfs ui's pages for wim (flow first, the person's favourite;
  then board, statistics, the task view, search) are built on them.
- Each page is on wim's commands: the command first, then its ui (the space's rule), and on
  pasture's layers (the ui is a consumer; it never reads the store's files).
- The person tests it end to end in the ui.

## Plan

Filled in from elk's write-up and its answers. Then pocket's milestone (anfs-mhofg's discussions:
the ui on the phone, the PWA, push), then fleet.

## Log

### 2026-12-28

- Pasture's (anfs-s38n0) follow-ups placed in this milestone (2026-12-28): turnip (anfs-s8q3a, pasture Q14: the ui's states, priorities and file pattern from wim's commands) is part of phase 1, the plumbing; sagebrush (anfs-89xei, pasture Q15: the document layers' debts refactored, the timings taken again) sits after phase 1 lands and before phase 2 starts.
- Phase 2 split again (the person, 2026-12-28): 2a delivers elk Q4-Q9 (the graph's drafts and lit paths, the layout ported, the peek, the colour roles) on its branch, then a review by the person; 2b, a separate job after, takes Q10-Q14 once they are answered (Q12's ⌘K liked; Q14's drag and drop doubted).
- Built in two jobs (the person, 2026-12-28): phase 1, the plumbing, one job merged to main: wim graph show's --all, ready next and in scope (elk Q2), the recommended item (Q3), wim stats --json (Q8), the ui on anfs-model's records, the path glue (anfs-54g1f), plain /items/graph and /items/stats routes, the ui serving a document's images (anfs-7hf2x), each step timed before and after. Phase 2, the ui, a second job from that clean main: elk Q4-Q7, Q9-Q14.
