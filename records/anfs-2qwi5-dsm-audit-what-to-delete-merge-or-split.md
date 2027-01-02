---
type: item
id: anfs-2qwi5
title: "dsm audit: what to delete, merge or split (ponytail-audit, 2026-12-24)"
kind: task
state: draft
unit_id: 1y234rcrkc
needs: person
name: pickle
created_at: "2026-12-24T04:17:28+08:00"
generated: {by: claude-code, at: "2026-12-24T04:13:30+08:00"}
---

# dsm audit: what to delete, merge or split (ponytail-audit, 2026-12-24)

The ponytail-audit of dsm (kernel `3b7f03b4`, dsm 0.51.0): `bin/dsm` and `lib/dsm/**`, 11,386
lines of bash, its 110 tests and FORMAT.md. Read-only; no test run. The ranked report, 19
findings, migrate.sh's verdict and every `chorus` name left:
[the research](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.research.md). `show` and
`lint` are left to the agent moving them onto the index (its 443k-statement finding stands).

Top findings:

- `dsm migrate` loses partitia's progress in appwork and testbed: their repos are read from
  `chorus.yml`'s `repos:` only while the space has no `stores:`, and it needs `stores:` before
  dsm finds the store.
- Five small bugs: an unquoted `DSM_AGENT` breaks front matter; a new item can take a notice's
  id in anfs/docs; search's temp files have guessable names; `dsm counts` misses `needs:` lists.
- The tests stub a wsm from before 0.23, so the store finder's real path is barely tested, and
  about 900 lines of old shapes and format 1 migration (no store uses them) can go once the
  stubs speak wsm 0.51.

migrate.sh: format 1 to 2 (about 600 lines, and `tests/migrate.bats`) and the space.yml keys
step go now. Onto dsm's files (steps 1 to 4) stay until partitia moves: partitia is format 2 on
`chorus.yml`, with 19 units' old markers and 155 `Chorus-Item:` commits, and dsm does not find it
yet (its space.yml has no `stores:`). `--to 2.1` stays only if partitia's 6 untyped documents are
to be 2.1. Then the whole file goes. Lean: about -2,300 lines in all, no dependency.

**Needs the person:**

1. Where does partitia's store live? Its `chorus.yml` counts commits in `cnfs/appwork/appwork`
   and `cnfs/apps/testbed`, other spaces; there is no `cnfs` top space. Name it there (or in
   partitia's space with those repos as sources) before `dsm migrate`, after finding 1's fix.
2. Partitia's documents: move them to format 2.1 (`dsm migrate --to 2.1`), or leave the store
   at 2 (then `--to 2.1` and dsm's 2.0 reading can go too, once anfs and rws are the only ones)?
3. Approve the order: fix findings 1 to 5; rewrite the test stubs to wsm 0.51 (6); then delete
   the old read paths (7), the format 1 migration (8), search's no-index path (10), and merge
   the commit, id, actor and core-copy helpers (3, 9, 13). About 1,100 lines.
4. `dsm format github` (14): install the forms (anfs-bu4y) or delete the command, its test and
   FORMAT.md 6.1?
5. The files path (`DSM_INDEX=off`, 10): once show and lint read the index, keep it as the
   index's test oracle, or make the index the only reader and test against fixed expectations?
6. `dsm index stats` (18): keep, or delete with its test?

## Log

### 2026-12-24

- The decided work landed in kernel main (e4c0be9c..a2cc2bd8, 13 commits, ff): finding 1 (migrate refuses an old repos: outside the store's tree; name, level, repos go with the old file), 2 to 5 were already in (8d8ca98b, 6026949d, b3017c65, e3887d72); the test stubs speak today's wsm (6); the old read paths (7), the format 1 migration (8), search's no-index fallback (10), dsm format github with its test and FORMAT.md 6.1 (14) and the files reader (5: DSM_INDEX=off and every index-else-files branch; tests to fixed expectations) deleted; one _dsm_commit and _dsm_event (9: refused mid-merge, -rebase, on no branch, a path staged: core's anfs_commit_blocked, now public; a test that failed before); core's anfs_display_reply, anfs_canon_reply and event severities in place of dsm's copies (13); dsm index stats is dsm index show (--json, state only), its sample search the bench's search.common row. packages/dsm: +613 -1762 (home +373 -1310, tests +199 -387); core +22 -6. Suite 131/131; real store's lint the same findings, 0 errors; tool check no new fail (run on its own library); 1k bench, 4 alternating rounds, medians main/branch ms: show 334/325, list 338/333, search 177/171, lint 2132/2143, -h 86/85, search.common 173 (new). Left: the SDK regenerated (dsm.format.github, the store's project field, index stats → show), 13's default branch, cache and YAML-scalar helpers (core APIs to settle), the --at reads from git (no index holds a past commit), questions 1 and 2.
- The four bugs fixed (kernel, each with a test that failed before): an unquoted DSM_AGENT breaking front matter (8d8ca98b, anfs-wck8u), an item taking a notice's id (6026949d, anfs-gdn12), search's guessable /tmp names, now mktemp under dsm's cache (b3017c65, anfs-dtfmd), dsm counts missing needs: lists (e3887d72, anfs-dbsak; search.bats's schema line, 85baa1e3). Each its own bug item, done. The audit's deletions are left: the person picks those.

**Decided:** (the person, 2026-12-25) question 3: the order approved (findings 1 to 5, the test stubs, then the deletions and merges). Question 4: `dsm format github` is deleted, with its test and FORMAT.md 6.1. Question 5: the index is the only reader; the files path (`DSM_INDEX=off`) goes, and tests check fixed expectations. Question 6 is open: Claude now recommends keeping `dsm index stats` renamed `dsm index show` (with `--json`), the one view of where a store's index is, whether it is current, its size and rows. Questions 1 and 2 (partitia) wait on the cnfs decisions.

**Decided:** (the person, 2026-12-25) question 6: `dsm index stats` becomes `dsm index show` (`--json`), the index's state only: where it is, fresh or stale, schema, size, rows, the last build's time and kind. Its sample search is a measurement and moves to vrm perf's bench. `index` is the standard noun for a tool's own index (anfs-qf7y4): `<tool> index show|rebuild`.
