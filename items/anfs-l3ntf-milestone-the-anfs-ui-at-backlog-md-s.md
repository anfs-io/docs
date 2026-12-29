---
type: item
id: anfs-l3ntf
title: "Epic: the anfs ui at Backlog.md's quality for the AI tools"
kind: plan
state: draft
unit_id: ui
blocked_by_ids: [anfs-0326r, anfs-zdd5z, anfs-s8q3a, anfs-7hf2x, anfs-54g1f, anfs-m8uj0, anfs-1vgw0, anfs-l2a6f, anfs-89xei]
name: dill
created_at: "2026-12-28T16:59:28+08:00"
generated: {by: claude-code, at: "2026-12-28T16:59:19+08:00"}
---

# Epic: the anfs ui at Backlog.md's quality for the AI tools

## Spec

The person's roadmap (2026-12-28), its second milestone, after Quire is settled (pasture, anfs-s38n0):
a high-quality ui for the AI tools in the anfs ui app, lifted from what Backlog.md's web ui does well
(its flow, board, statistics and task views; the write-up on elk, anfs-m8uj0). cnfs's ui waits.

- The ui-kit gains the patterns the write-up names (tokens, layout, components, keyboard shortcuts,
  empty and error states), and the anfs ui's pages for wim (the item graph first, Backlog.md's flow
  and the person's favourite; then board, statistics, the task view, search) are built on them.
- Each page is on wim's commands: the command first, then its ui (the space's rule), and on
  pasture's layers (the ui is a consumer; it never reads the store's files).
- The person tests it end to end in the ui.

## Plan

The phases, from this item's log (the person, 2026-12-28) and padlock (anfs-60e8g: Q4, Q5, Q18,
Q19). Each job's agent writes and logs its item's Plan before code, says its undo and takes its
timings (padlock Q12, Q16, Q17: the standard paragraph on pasture's follow-ups).

**Proven** (padlock Q5, as amended): the ui's Minitest in the dev image (the person's podman
exception: kernel `containers/ui/README.md`'s Test section; `bin/plugin-test` for a plugin); the
headless checks and the ui's timings on a job's own ui, on its own port, its state in the job's
scratch, never on the live bus; no test gems on the host.

1. **Phase 1, the plumbing**: one job, merged to main, each step timed before and after.
   - turnip (anfs-s8q3a): the ui's states, priorities and file pattern from wim's commands, after
     hearth (padlock Q13).
   - elk Q2 and Q3 (its step 1's commands): `wim graph show --json`'s `--all`, `ready_next` and
     `in_scope`, and the recommended item.
   - elk Q8 (its step 4's command): `wim stats --json`, which owns the counting; rsm reads `wim
     stats --json` (padlock Q14).
   - peacock (anfs-7hf2x): the ui serving a document's images, on a dsm read of an attachment's
     file (padlock Q15).
   - nectar (anfs-54g1f): `path(record)` over today's results (padlock Q4); cloud (anfs-7dl17),
     after piglet and flicker and outside these phases, makes it final on anfs-model's records.
   - The plain `/items/graph` and `/items/stats` pages (elk steps 1 and 4).
   peacock and nectar start now, beside the rename job (padlock Q4).
2. **Then sagebrush's three** (pasture Q15, padlock Q12), each its own job, after optic: bangle
   (anfs-1vgw0), island (anfs-l2a6f), sagebrush (anfs-89xei); the timings taken again, beside
   pasture's first.
3. **Phase 2a**, one job from that clean main: elk Q4-Q7 and Q9. Built on its branch and **not
   merged**: the person reviews it first. Its brief points at `~/elk` for the screenshots (padlock
   Q19); they stay in the store until peacock has its own fixture and this phase is reviewed.
4. **Phase 2b**, a separate job after 2a's review: elk Q10-Q14, with the chart scales (elk Q6)
   beside the charts (Q11) (padlock Q18).

Elk's Plan steps by phase:

| Step | Phase 1 | Phase 2a | Phase 2b |
|---|---|---|---|
| 1. The item graph | the command's `--all`, `ready_next`, `in_scope`; the recommended item; the plain page | `Anfs::GraphLayout`, `Views::GraphMap`, the Graph tab, drafts, lit paths | |
| 2. The peek | | the dialog | |
| 3. The ui-kit's foundations | | the token roles, caption, radii, motion; Segmented; Empty | the fonts; ChartFrame, the charts, `Anfs::Scales` |
| 4. Stats | `wim stats --json`, rsm reading it; the plain page | | the Stats tab, Home's tiles |
| 5. The board (no drag) | | | all, with the peek's state buttons |
| 6. Search or jump to | | | all |
| 7. Waiting on you | | | all |
| 8. Overlap | | | all |

Steps 7 and 8 answer no question of elk's; they go with 2b, after the review. Then pocket's
milestone (anfs-mhofg's discussions: the ui on the phone, the PWA, push), then fleet.

## Log

### 2026-12-29

- Phase 1 (job dill-1) planned on elk (anfs-m8uj0), all but turnip: elk Q2, Q3, Q8 and the plain pages in three merges; the baseline on main taken; elk Q15-Q18 wait on the person.

### 2026-12-28

- padlock (anfs-60e8g) applied: after: the concrete items (turnip, peacock, nectar, elk, sagebrush's three), not pasture (Q18); the Plan written with the phases from this log: phase 1 the plumbing, then sagebrush's three and the timings again, 2a unmerged for the person's review, 2b; each of elk's steps placed, the chart scales in 2b with the charts (Q18); the ui on anfs-model's records left phase 1 for cloud (anfs-7dl17, Q4); how a ui step is proven (Q5 amended); 2a's brief points at ~/elk (Q19).
- Pasture's (anfs-s38n0) follow-ups placed in this milestone (2026-12-28): turnip (anfs-s8q3a, pasture Q14: the ui's states, priorities and file pattern from wim's commands) is part of phase 1, the plumbing; sagebrush (anfs-89xei, pasture Q15: the document layers' debts refactored, the timings taken again) sits after phase 1 lands and before phase 2 starts.
- Phase 2 split again (the person, 2026-12-28): 2a delivers elk Q4-Q9 (the graph's drafts and lit paths, the layout ported, the peek, the colour roles) on its branch, then a review by the person; 2b, a separate job after, takes Q10-Q14 once they are answered (Q12's ⌘K liked; Q14's drag and drop doubted).
- Built in two jobs (the person, 2026-12-28): phase 1, the plumbing, one job merged to main: wim graph show's --all, ready next and in scope (elk Q2), the recommended item (Q3), wim stats --json (Q8), the ui on anfs-model's records, the path glue (anfs-54g1f), plain /items/graph and /items/stats routes, the ui serving a document's images (anfs-7hf2x), each step timed before and after. Phase 2, the ui, a second job from that clean main: elk Q4-Q7, Q9-Q14.
