---
type: document
kind: research
created_at: "2026-12-24T04:17:28+08:00"
description: "dsm (11,386 lines of bash) audited: 5 bugs to fix, about 2,300 lines to delete or merge, format 1 migration dead now, the rest of migrate.sh only until partitia moves"
generated: {by: claude-code, at: "2026-12-24T04:14:45+08:00"}
---

# Research: dsm audit: what to delete, merge or split (ponytail-audit, 2026-12-24)

For [anfs-2qwi5](anfs-2qwi5-dsm-audit-what-to-delete-merge-or-split.md).

Read against kernel `3b7f03b4` (dsm 0.51.0): `packages/dsm/home/.local/bin/dsm` and
`lib/dsm/**` (11,386 lines), `tests/*.bats` (110 tests), `FORMAT.md`, `README.md`. Read-only: no
code changed, no test run. Paths below are relative to `packages/dsm/home/.local/` unless they
start with `tests/` or name another package. Line numbers are as of that commit.

What this repo does: dsm keeps a space's records (items, units, documents, questions, the
register's notices) as Markdown and YAML in a git repository, the docs store. It reads their
progress from the commits that carry `Dsm-Item:`, keeps a sqlite index of all of it per store, and
is the API the ui calls through `anfs rpc`. Load assumed: one person and a few agents on one
machine, with the ui reading in parallel. The largest store is anfs/docs: 1,042 items and 1,179
lines of commits' map.

Left out on purpose: `show` and `lint` are being moved onto the index by another agent. Its
finding stands and is not repeated here: `show` runs about 443k bash statements, because
`_read_docs`, `_doc_relations` and `_fmt_map_load` loop over every item and every commit. Findings
below that touch those two commands say "after the show and lint rewrite".

## The stores on this machine, and partitia's

| Store | Format | Settings | Commits' map | Found by dsm |
|---|---|---|---|---|
| anfs/docs | 2.1 (`.anfs/store.yml` format: "2.1") | `.anfs/store.yml` | 1,179 lines | yes |
| rws/docs | 2.1 | `.anfs/store.yml` | 8 lines | yes |
| cnfs/partitia/doc | 2 (README's `chorus-format: 2`) | `chorus.yml` (name, prefix, level, repos, planned, priorities, adr) | none | no |

Partitia's store in detail (read only, nothing written under `~/.local/share/anfs/spaces/cnfs`):

- Format 2 already: 143 items in `items/`, no `units/<unit>/<NN>/plan.md`, no `BACKLOG.md`, no
  `MIGRATION.md`. Nothing of format 1 is left.
- Not on dsm's own files: settings in `chorus.yml`, the format line in its README, 19 units with
  the old `<!-- chorus:items ... -->` markers, 0 commits with `Dsm-Item:`, 114 commits with
  `Chorus-Item:` in the doc repo and 41 in partitia's code repo.
- Not in format 2.1: its 6 documents (5 ADRs in Nygard's `- **Status:**` lines, 1 note) have no
  front matter. 2.1 is opt-in, so dsm reads it as 2.
- dsm does not find it as a store at all. Partitia's `space.yml` (in `cnfs/anfs/spaces/partitia`)
  has no `stores:`, and the doc repo is not among its `repositories:`. `dsm lint` on it says "this
  repo is not one anfs knows here". No `cnfs` top space exists to hold it either.
- Its `chorus.yml` `repos:` names `cnfs/appwork/appwork` and `cnfs/apps/testbed`: repos in other
  cnfs spaces whose commits count for its items today. See finding 1.

## migrate.sh's verdict

`lib/dsm/format/migrate.sh` is 1,118 lines in three migrations.

Can go now (about 600 lines of migrate.sh, plus `tests/migrate.bats`, 99):

- Format 1 to 2 (`--to 2`, and the default for a format 1 source): `_mg_title`, `_mg_state`,
  `_mg_unit_state`, `_mg_body`, `_mg_heading`, `_mg_fm`, `_mg_write`, `_mg_id`, `_mg_id_for`,
  `_mg_item_fm`, `_mg_added_dates`, `_mg_plans`, `_mg_plan_item`, `_mg_backlog`,
  `_mg_entry_title`, `_mg_entry_title_plain`, `_mg_units`, `_mg_record`, `_mg_commit`, `MG_TODAY`,
  and `_mg_cmd`'s format 1 detection and `2)` branch (lines 16-31, 43-104, 119-542, 582-623,
  643-741). No store anywhere is in format 1. With it: the format 1 checks in
  `format/format.sh` (`_fmt_require_v2`'s plan.md loop, 76-88; lint's "plan directories", 829)
  and the `migrate --to 2` lines of `bin/dsm`'s help (569-575, 772).
- Onto dsm's files, step 5 and the space.yml half of step 4: reading `stores.also`, `guard.also`
  and `links:` and calling `wsm migrate` (`_mgd_cmd`, 1041-1050 and 1084-1099). No
  space.yml in any source or space on this machine has those keys.

Must stay until partitia moves (about 520 lines):

- Onto dsm's files, steps 1 to 4 (`_mgd_cmd`, `_mgd_set_format`, `_mgd_old_commits`,
  `MGD_HEAD`): partitia needs every one of them (chorus.yml to `.anfs/store.yml`, its README's
  format line, its 19 units' markers, the map of its 155 old-trailer commits). The helpers they
  use stay with them: `_mg21_commit`, `_mg_trailers`, `_mg_items_check`.
- To 2.1 (`_mg21_*`, and `_mg_links`, `_mg_mv`, `_mg_q`, which it uses): only if partitia's 6
  documents are to be typed by front matter, as anfs's and rws's are. If partitia stays at 2,
  this half can go now, and then dsm's 2.0 reading (`FMT_V21` false) can go too, once no store
  is at 2.0.

After partitia moves: the whole file goes, and with it every read of the old names (`DSM_OLD_*`
below), `tests/store-migrate.bats` (122), `docs.bats`'s migrate test (190-227), and the old
settings file's reading in `stores.sh` and `format/format.sh` (about 40 lines). Partitia must move
in this order, first in its space (wsm's, the person's): name the doc repo in a space's
`repositories:` and `stores: {docs: doc}`, and put appwork and testbed in that store's tree (see
finding 1). Then `dsm migrate --commit` in the doc repo, then optionally
`dsm migrate --to 2.1 --commit`.

## The chorus names still in dsm

The code names chorus in exactly one place, and everything else is built from it:

- `lib/dsm/dsm.sh:39-40`: `DSM_OLD_FILE=chorus.yml`, `DSM_OLD_TOOL=chorus`.

Built from those two:

- `lib/dsm/format/format.sh:32-33`: the units' old markers,
  `<!-- chorus:items: generated by chorus units sync; edits here are lost -->` and
  `<!-- /chorus:items -->`, read as dsm's own (`_fmt_unit_block`, `_fmt_unit_rewrite`, 397, 418).
- `lib/dsm/format/format.sh:661-669`: `_fmt_store_file` falls back to `chorus.yml`.
- `lib/dsm/format/docs.sh:42`: the README's `chorus-format:` line as the declared format.
- `lib/dsm/format/docs.sh:600`: `_doc_lint_frozen` finds when 2.1 was declared with
  `git log -S"chorus-format: 2.1"` over the README's history (lint's: after the rewrite).
- `lib/dsm/stores.sh:22-25, 513-523`: a store with no `.anfs/store.yml` is read from
  `chorus.yml`, and `chorus.yml` is watched for the cache.
- `lib/dsm/format/migrate.sh:946` and 960-1080: the `Chorus-Item` trailer
  (`${DSM_OLD_TOOL^}-Item`) and every step of the move off `chorus.yml`.

In the tests and the docs:

- `tests/store-migrate.bats:17-28, 36, 57-59, 92`: a fixture store with `chorus.yml`,
  `chorus-format: 2.1`, the old markers and `Chorus-Item:` commits.
- `tests/helper.bash:209-251`: `project_v1` and `_ids_yaml` write a `chorus.yml`. No test calls
  them: dead.
- `README.md:137-138`; `FORMAT.md`: 30 mentions, at 248, 895, and the 2.1 to 2.4 entries of
  section 11's history (991-1049: `chorus next`, `chorus.yml`, `CHORUS_UI_URL`, ...).
- The ui plugin (`packages/dsm/ui`) and the SDK's generated `dsm.rb` have none.

All of them go when partitia has moved, but the history in FORMAT.md section 11 (a record of
what was, not a name in use). Until then they are the one thing that lets dsm read partitia.

## Findings

Numbered across the groups. 19 findings; 4 smaller ones are left out.

### Must fix

1. `dsm migrate` drops partitia's other repos (`lib/dsm/format/migrate.sh:973-1000, 1038-1050`;
   `lib/dsm/stores.sh:421-433`)
   - What this is: moving a store onto dsm's files copies `prefix`, `docs`, `adr`, `planned` and
     `priorities` out of `chorus.yml`, and maps the old-trailer commits of the store's repos.
   - Problem: the store's repos are read from `chorus.yml`'s `repos:` only while its space has no
     `stores:`. Partitia's space must get `stores:` before dsm finds the store, so `repos:` is
     already ignored when migrate runs. The commits in appwork and testbed are never mapped, and
     their progress is lost. `chorus.yml` is then kept with `name`, `level` and `repos`, reported
     as "another tool's", though they were chorus's own keys.
   - Fix: in `_mgd_cmd`, refuse (exit 1, naming the repos) while `chorus.yml`'s `repos:` has an id
     that is not in the store's tree, so the space is fixed first. Treat `name`, `level` and
     `repos` as dsm's old keys: delete them, and the file when nothing else is left.
   - If we skip it: partitia's items that were worked in appwork and testbed show no progress
     after the move, and no lint says why.

2. Front matter breaks on an agent name with a comma (`lib/dsm/format/format.sh:1816-1818`,
   `lib/dsm/format/write.sh:369`, `lib/dsm/format/docs.sh:825-827, 865-867`)
   - What this is: `new item`, `new doc`, `new item --attach` and `promote` write
     `generated: {by: $DSM_AGENT, at: "..."}`.
   - Problem: `DSM_AGENT` goes in unquoted and unchecked. `DSM_AGENT="claude, opus"` writes
     `{by: claude, opus, at: ...}`: `opus` becomes a key, and a `#` cuts the line. Only `_qa_by`
     (`qa.sh:154-157`) checks an actor, and only for `--by`.
   - Fix: one `_dsm_actor` in `dsm.sh` with `_qa_by`'s check, used by `_fmt_actor`, `_nt_by`,
     `_qa_by` and one `_fmt_generated_line` for the four copies.
   - If we skip it: a harness whose name has a comma writes items dsm reads wrong.

3. A new item can take a notice's id (`lib/dsm/format/format.sh:345-361`,
   `lib/dsm/format/notice.sh:375-393`)
   - What this is: two id generators, one for items and one for notices.
   - Problem: `_fmt_new_id` does not look in `notices/`. anfs/docs is both a docs store and the
     register, so an item can get an existing notice's id; `_ref_exists` then resolves the id to
     the item. The two also size ids differently.
   - Fix: one `_fmt_new_id` that checks `items/`, `notices/` and `MIGRATION.md`; notices call it.
   - If we skip it: a rare clash, and a reference to the notice silently opens the item.

4. Search's temporary files have guessable names (`lib/dsm/index/search.sh:322, 537`)
   - What this is: search writes its SQL to `${TMPDIR:-/tmp}/dsm-search.$$.sql` and runs it with
     the sqlite3 command line.
   - Problem: on a Linux host with a shared `/tmp`, another user can create that file first; the
     sqlite3 command line runs what is in it, `.shell` included. Debian's `protected_regular`
     mostly blocks this; macOS's per-user `TMPDIR` does. `index.sh` and `counts.sh` already use
     `mktemp`.
   - Fix: `tmp=$(mktemp "${TMPDIR:-/tmp}/dsm-search.XXXXXX")` in both places. Two lines.
   - If we skip it: a code-execution hole on a shared server without that setting.

5. `dsm counts` misses an item whose `needs:` is a list (`lib/dsm/index/counts.sh:29-32`)
   - What this is: the count behind the ui's "waiting on you" in the rail and on Home.
   - Problem: it matches `needs = 'person'`. FORMAT.md 2.3 allows `person` "or a list holding
     it", which the index stores space-joined, so `needs: [person, anfs-abcd]` is not counted,
     while lint counts it (`format.sh:1128`). No store has such an item yet.
   - Fix: `instr(' ' || needs || ' ', ' person ') > 0` in both places; check `dsm list --needs
     person` the same way.
   - If we skip it: the person is not shown a step only they can take.

### Should fix

6. The tests run the old wsm path, not the one wsm 0.51 takes (`tests/helper.bash:85,
   122-128`; `tests/counts.bats:44-47`, `notices.bats:39-42`, `graph.bats:26`, `refs.bats:26`;
   `tests/notices.bats:46`)
   - What this is: the stub wsm answers `wsm role list` (wsm before 0.23) and gives `wsm ls` no
     `file`, and `project` marks the store `role: docs`.
   - Problem: so the store finder takes its "older wsm" and "old shape" branches
     (`stores.sh:191-232`) in nearly every test. The branch real machines take (`wsm ls --json`
     with each `file`, then `stores:`) is tested only in `store-migrate.bats:111`. Likewise the
     notice authority test writes the old `policy: {notices: {demand: ...}}`, so the current
     `notices.demand` has no test.
   - Fix: make the stubs speak wsm 0.51 (`wsm ls --json` with `file`, `stores:` in each
     `space.yml`), write `notices: {demand: [...]}`, and delete `wsm_role`, `project_v1`,
     `_ids_yaml`. Do this first: it is what lets finding 7 delete safely.
   - If we skip it: the code real machines run can break with every test green.

7. Delete the old read paths no space uses (`lib/dsm/stores.sh:5-25, 155-232, 307-320, 365-372,
   375-436, 487-523`; `lib/dsm/dsm.sh:41-44, 287-297, 451-460, 509-518`;
   `lib/dsm/format/notice.sh:20, 155-178, 189-196`; `lib/dsm/format/format.sh:754-776, 1075`;
   `bin/dsm:602-620, 683-684, 933, 958`)
   - What this is: the finder still reads a repository's `role: docs` (the old shape), an older
     wsm's `wsm role list`, an "old project" (`name:` in `chorus.yml` in a repo no space calls a
     store), `stores.also` (to lint it), `policy.notices.demand`, and two caches from before
     the `#t` lines (`_stores_load`'s rebuild, `_nt_tree`'s second tree builder).
   - Problem: no space.yml in any source or space on this machine has `role:`, `also:`,
     `links:` or `policy:`, wsm is 0.51, and every organisation is in development (no legacy
     kept). `_project_index_any` (`dsm.sh:509-518`) has no caller at all.
   - Fix: delete them; bump `STORES_HEAD` to `#dsm stores v2` so an old cache is rebuilt once
     instead of being detected line by line. `store show`'s `project` and `deprecated` fields go
     with them (an SDK regeneration).
   - If we skip it: about 200 lines of branches that only the stale stubs exercise.

8. Delete the format 1 migration (`lib/dsm/format/migrate.sh`, the lines in "migrate.sh's
   verdict"; `tests/migrate.bats`)
   - What this is: `dsm migrate --to 2`, from plan directories and `BACKLOG.md` to `items/`.
   - Problem: no store anywhere is in format 1; partitia is format 2. It is the largest dead part.
   - Fix: delete it and the format 1 checks in `format.sh`; `_mg_cmd` keeps two cases (onto dsm's
     files, `--to 2.1`) until partitia moves.
   - If we skip it: about 700 lines to read, keep passing and keep shellcheck-clean for nothing.

9. Three copies of the commit code, and none refuses a commit mid-rebase
   (`lib/dsm/format/qa.sh:123-141`, `notice.sh:414-432`, `write.sh:143-162`;
   `migrate.sh:643-656, 915-930`)
   - What this is: each write commits its files with `git add` and `git commit --only`, adds
     `Dsm-Item:` and `--trailer`, and handles `--no-commit` and "not a git repository".
   - Problem: near copies that must change together. Core's `anfs_commit_end`
     (`distro/lib/anfs/commit.sh:85-160`, `_anfs_commit_blocked`) refuses mid-rebase, mid-merge
     and detached HEAD; these do not. `dsm state X done` in a store stopped in a rebase commits
     into the rebase.
   - Fix: one `_dsm_commit <id> <msg> <path>...` in `dsm.sh` that calls core's check first, or
     move these commands onto core's `--writes-source` with `ANFS_COMMIT_TRAILERS`. The two
     event-log wrappers (`qa.sh:143-151`, `notice.sh:435-443`) become one `_dsm_event` beside it.
   - If we skip it: every commit rule is fixed in three places, and a rebase can pick up a stray
     record commit.

10. Every read rule is written twice: from the index and from the files
    (`lib/dsm/format/format.sh:220-300, 1333-1415`; `notice.sh:283-302`; `graph.sh:56`;
    `search.sh:493-570`; `tests/index.bats:42-56`, `graph.bats:68-99`, `notices.bats:222-226`)
    - What this is: with `DSM_INDEX=off` (or no sqlite3, or a failed refresh) `list`, `next`,
      `notice` and `search` read the files instead; the tests compare both outputs.
    - Problem: sqlite3 is already a hard dependency (`package.yml`). The files path is a second
      implementation of progress (FORMAT.md 7), blocking (7.1) and list's columns, kept as the
      index's test oracle. Search's no-index path is a third query language (OR dropped
      silently) that nothing needs.
    - Fix: delete search's fallback now (exit 69, suggesting `--grep`). Once show and lint read
      the index, decide whether the files path stays as the oracle or goes, with the tests
      comparing against fixed expectations.
    - If we skip it: each rule of FORMAT.md 7 changes in two places, and parity tests catch only
      what their fixtures hold.

11. `search --grep` has its own file rules and front matter reader (`lib/dsm/index/search.sh:395-480`)
    - What this is: an awk program that types each path and reads id, title, kind and state.
    - Problem: its `kindof` copies `_idx_kind` (`index.sh:443-460`), and its `meta()` stops at
      line 400 and does not unquote values as `_FM_AWK` does, so `search` and `search --grep` can
      give one item two titles. It is the fourth front matter reader (`_FM_AWK` in `dsm.sh`,
      `_IDX_AWK_BODY` copying `_fmt_body_of`, this, migrate's).
    - Fix: let rg give path, line and text only, and take each row's columns from the index,
      which search has just refreshed.
    - If we skip it: about 90 lines that drift from the index.

12. A full index rebuild renames over a live database (`lib/dsm/index/index.sh:416-432`)
    - What this is: a full build is made aside, then moved over `<id>.sqlite3`, and its journal
      deleted.
    - Problem: a full build also runs when the stores' prefixes or the commits' map change, not
      only on `--rebuild`. If the ui's refresh has the old file open and starts its journal just
      after the `rm`, then is killed, the next opener rolls that journal into the new file. Reads
      then fall back to the files with a warning until `dsm index --rebuild`. The window is small.
    - Fix: when an index exists, rebuild in place inside the same `BEGIN IMMEDIATE` and gen check
      (drop and recreate the tables).
    - If we skip it: a rare corrupt index, found as slow reads with a warning.

13. Copies of core's helpers (`lib/dsm/dsm.sh:331-346, 366-396, 578-599, 676-684`;
    `lib/dsm/index/index.sh:300-302, 609-614, 1053-1055, 1415-1422`; `write.sh:19-27`,
    `migrate.sh:36-40`, `stores.sh:284-288`)
    - What this is: `_disp` is `anfs_display` without the fork; `_canon` is `anfs_canon` without
      it; `_default_branch` is `anfs_repo_default_branch` reading the refs files; `_cache_fresh`
      and `_cache_open` are a generic watched-files cache ("a tool above keeps its own the same
      way"); the index's event severity copies `anfs_event_severity`'s lists; it reads a space's
      id with awk beside `anfs_space_id_read`, formats ages beside `anfs_ago`, and calls core's
      private `_anfs_json_str` in `$(...)` (473 forks on a full build of anfs/docs) beside
      `_anfs_jstr`; YAML quoting is done four ways.
    - Problem: two of a rule drift: if core adds an error verb, `dsm search` and `anfs event ls`
      disagree on an event's severity.
    - Fix: give core REPLY forms of `anfs_display`, `anfs_canon` and the default branch (no
      fork), and a public `anfs_cache_open`; call them, and build the severity lists from
      `ANFS_EVENT_SEVERITIES` and `ANFS_EVENT_ERROR_VERBS`. One YAML-scalar helper that maps
      newlines too (a title with a newline now writes a broken heading: `format.sh:1793`).
    - If we skip it: about 60 lines kept twice, rsm sourcing dsm's library for path helpers.

14. `dsm format github` writes forms nobody installed (`lib/dsm/format/format.sh:1870-1955`;
    `bin/dsm:547-555`; `tests/records.bats`; FORMAT.md 6.1)
    - What this is: GitHub issue forms generated from the format, "read back" by their headings.
    - Problem: no repository on this machine has them, nothing reads an issue back, and the task
      to install them (anfs-bu4y) has been a draft since 2026-12-15.
    - Fix: the person's call: install them (anfs-bu4y), or delete the command, its test and 6.1.
    - If we skip it: about 140 lines of a feature with no user.

15. `format.sh` mixes the model with every command (`lib/dsm/format/format.sh`, 1,955 lines)
    - What this is: loading, ids, progress and settings sit beside list, show, feature, unit,
      new item, the GitHub forms and about 600 lines of lint.
    - Problem: every write and the report source all of it; lint's rules are spread over seven
      files (`_fmt_lint*`, `_doc_lint`, `_gl_lint`, `_ref_lint`, `_gr_lint`, `_fmt_lint_notices`,
      `_fmt_lint_qa`).
    - Fix: after the show and lint rewrite, move lint's rules to `format/lint.sh` and the
      commands' rendering out of the model, by job, not by size.
    - If we skip it: harder to see what a change to the model touches.

### Nice to have

16. The graph's searches copy their queue on every step (`lib/dsm/format/graph.sh:285-310,
    463-485`)
    - What this is: `_gr_reach` and `_gr_would_cycle` walk `after:` breadth first.
    - Problem: `q=("${q[@]:1}")` copies the whole queue at each pop: O(n²) in items.
    - Fix: read the queue by an index.
    - If we skip it: a small cost at 1,042 items, growing.

17. Event search folds case two ways (`lib/dsm/index/search.sh:90-110`)
    - What this is: the term is lowercased in bash, the text with SQLite's `lower()`.
    - Problem: bash folds Unicode, SQLite only ASCII, so `dsm search Über` never matches "Über".
    - Fix: `instr(lower(hay), lower(term))` on both sides.
    - If we skip it: missed matches on non-ASCII words.

18. `dsm index stats` is a benchmark with no caller (`lib/dsm/index/index.sh:1363-1450`;
    `tests/search.bats:165-185`)
    - What this is: rows, size, build time and a sample query's time per store.
    - Problem: `bench/profile` does not use it, nor the ui.
    - Fix: keep it if the person reads it; else delete it and its test.
    - If we skip it: about 95 lines.

19. No test for two writers on one `.qa.yml` (`tests/qa.bats`, `tests/notices.bats`)
    - What this is: the lock (core's `anfs_lock`, which breaks a dead pid's) exists so the ui's
      answer and an agent's ask cannot interleave.
    - Problem: no test runs two at once.
    - Fix: one bats test starting `dsm ask` and `dsm answer` together, checking both rounds are
      in the file.
    - If we skip it: a broken lock is found by a lost answer.

Checked and fine: values reach sqlite3 quoted (`_idx_q`, printf arguments, FTS5 phrases quoted
twice, filter keys a fixed list); the index's refresh is one `BEGIN IMMEDIATE` with a gen check
and its race is tested (`index.bats:218`); qa and notice write YAML through jq, yq and
`anfs_write_atomic`; their locks recover from a dead holder. Every function in `bin/dsm` and
`lib/dsm` has a caller but `_project_index_any` (the `cmd_*`, `topic_*`, `section_*` and
`complete_*` ones are dispatched by cli.sh by name).

Verdict: fix 1 before partitia moves, then 2 to 5 (each a few lines); then 6, which unlocks the
deletions in 7 and 8.

Lean: -2,300 lines, -0 dependencies possible. About 1,100 now (7, 8, 9, 10's search part, 11, 13,
2, 3), about 700 after partitia moves (the rest of migrate.sh, its tests, the old names' reads),
about 500 on the person's calls (14, 18, and 10's files path).

Not checked: `show` and `lint` themselves (the other agent's), the ui plugin (`packages/dsm/ui`,
Ruby), `bench/profile`, `_ref_scan`'s awk in depth, the mermaid output, notice respond, final and
withdraw past their commit, glossary lint's speed on large documents. No test suite was run.
