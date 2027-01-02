---
type: item
id: anfs-q78qb
title: "The organisation's root pages ask dsm.store.show for a space with no store: 2.7-7.7 s each"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: compost
created_at: "2026-12-30T05:44:42+08:00"
closed_at: "2026-12-30T05:55:58+08:00"
generated: {by: claude, at: "2026-12-30T05:44:43+08:00"}
---

# The organisation's root pages ask dsm.store.show for a space with no store: 2.7-7.7 s each

Found by keel's ui fix (anfs-klmu0, 2026-12-30): every organisation root page (/anfs/items, /anfs/questions, /anfs/docs) first asks `dsm.store.show {space: "anfs"}`; the root space keeps no store, so the call fails, after 2.7-7.7 s through anfsd, and the SDK's cache keeps no failure, so every request pays it (/anfs/items 2.7-6 s against 0.08 s for /anfs/technical/items). Fix: the failure answered fast (dsmd or anfsd: a space with no store is known from the store list) and/or the ui finds the place from `dsm store list`'s spaces before asking; a budget test on a root page.

## Log

### 2026-12-30

- state: draft → done (claude)
- Fixed (kernel c3f6b5db, ff-merged, the live ui restarted): the place of a page is the store whose dsm store list spaces name it, else the nearest up the path, else the one below; no dsm.store.show of the space. Tests: plugin-test wim/ui 128 runs, dsm/ui 43, each 1 failure also on main (hides kind first; questions inbox); the new no-store-show tests pass. budget_test ANFS_UI_BUDGET_ROOT=/anfs on the job's ui: /anfs/items 42.5 ms, docs 5.3, questions 7.8 (budget 100). Live after the restart, warm: /anfs/items 39-66 ms, /anfs/docs 8-20, /anfs/questions 9-24 (before 2.7-7.7 s each).
