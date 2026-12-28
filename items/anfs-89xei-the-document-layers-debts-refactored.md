---
type: item
id: anfs-89xei
title: "The document layers' debts refactored, between dill's phase 1 and phase 2, timings taken again"
kind: plan
state: ready
unit: dsm
after: [anfs-s8q3a]
alias: [sagebrush]
created: 2026-12-28
generated: {by: claude-code, at: "2026-12-28T18:21:28+08:00"}
---

# The document layers' debts refactored, between dill's phase 1 and phase 2, timings taken again

A follow-up of [pasture (anfs-s38n0)](anfs-s38n0-quire-and-what-it-means-for-dsm-and-wim.md), the eighth of its nine, in order: after
[dill (anfs-l3ntf)](anfs-l3ntf-milestone-the-anfs-ui-at-backlog-md-s.md)'s phase 1 lands and
before its phase 2 starts.

## Spec

Today's breaks of the document layers are debts, refactored in this item of their own (pasture Q15:
the person, "fix stuff that's clearly broken instead of waiting for later"), never copied as a
pattern meanwhile (Q10).

- **What it moves** (pasture section 3), those its earlier follow-ups and optic (anfs-akuyt) leave:
  the store engine holding Quire's meaning (the loader's second parse of items in `_fmt_load`, the
  alias rule and "active", the feature catalog parsed in both packages, a notice's state from its
  items' `state`); dsm knowing a family's content (the ADRs' statuses and numbering in `docs.sh`,
  the units read for their decisions, `glossary.sh`'s vocabulary check choosing items by state)
  as far as no family tool is needed for it; and any reader still going to files.
- **The timings taken again** (Q15, Q27): the same measures as on main before, reported beside
  pasture's first ones.
- Done, the ratchet (the ninth follow-up) has an empty allow-list (Q16).

**Measured** (pasture Q27, its Plan step 5): on main first, then on its branch, on the same machine: `wim list`, `wim show`, `dsm show`, `dsm search` and `dsm validate` on this document store's items, agm's prompt hook, and the ui's item pages (the list and an item's page); the before and after in its log and its merge.
