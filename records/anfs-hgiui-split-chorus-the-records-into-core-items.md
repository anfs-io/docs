---
type: item
id: anfs-hgiui
title: "Split chorus: records become dsm in core; notify and dispatch are core; chorus keeps the workflow"
kind: plan
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-kkeka]
created_at: "2026-12-19T17:22:41+08:00"
closed_at: "2026-12-23T23:59:45+08:00"
generated: {by: claude-code, at: "2026-12-19T17:22:39+08:00"}
refs: [anfs-4ysxi, anfs-jk4ju, anfs-4gg9e, anfs-hwzjc, anfs-7xlta, anfs-dlj3o, anfs-rre5u, anfs-ijkp, anfs-ng2d, anfs-jj5e3, anfs-iu9f, anfs-e79i2, anfs-xgekb, anfs-0l2b, anfs-2erw, anfs-9i7j, anfs-5nld, anfs-18cb, anfs-f03d, anfs-604g, anfs-pvkbg, anfs-2h75h, anfs-w3tnj, anfs-ici0c, anfs-j33t]
---

# Split chorus: records become dsm in core; notify and dispatch are core; chorus keeps the workflow

The person (2026-12-19), after org steps 1-5: chorus does two jobs. The records are first-class
and other tools need them (the ui, anfsd, anfs report, wsm); the workflow is an opinionated layer
someone may not want. Refined 2026-12-20 (names, notify, dispatch, SQLite).

**Decided:** (the person, 2026-12-20)
1. **dsm**, the document store manager, in core: the records under a core-style name (ppm, pcm,
   pmm, psm, wsm). Core because core already reads them (the space's `docs`/`register` stores, the ui's
   Items, Search and Register pages, anfsd/rpc), and the records are how agents on different hosts
   talk: the toolkit's job, not an add-on.
2. **chorus keeps its name for the workflow**, in stack, a consumer of core: the guard (`check`),
   the hooks, the brief, skip, reports and their timer, the chorus skill.
3. **SQLite is a hard dependency of core** (as podman is): no optional-index ceremony.
4. **Notify is core**: the delivery (osascript, notify-send, a command) and the bus reader. Its
   settings are anfs's, not chorus's: `CHORUS_NOTIFY`, `CHORUS_NOTIFY_EVENTS`, `CHORUS_NOTIFY_HOSTS`,
   `CHORUS_NOTIFY_CMD` become `ANFS_NOTIFY*` in core's `anfs.env`; the service
   `io.anfs.chorus-notify` / `chorus-notify.service` gets an anfs name. Which events reach the
   person is the space's `rules:` (decision 12). One notifier: anfsd's notify sink
   (`ANFSD_NOTIFY*`) and chorus notify are two today; they become one (anfs-5nld's follow-ups:
   a log line per notification and per drop, a test through the daemon, terminal-notifier).
5. **Dispatch's capability is core** (anfsd's rules matching, filters, the runner and supervision,
   as built in 02b, anfs-ahq1); a space says what it wants in `rules:` (decision 12). Supersedes the
   agents unit's decision 16 where it moved dispatch to chorus.

6. **No chorus name in dsm.** dsm never names chorus: not in its trailer, settings, paths, cache
   (`~/.cache/chorus/`), lint messages or docs. The `Chorus-Item:` trailer is renamed for dsm
   (an earlier draft of this item kept it: that was not the person's decision). The layering is
   strict: core never names a stack tool; chorus uses dsm's API, never the reverse.
7. **The trailer is `Dsm-Item: <id>`.** Past commits: `dsm migrate` writes a one-time map of
   the old trailer's commits to their items, kept in the store; from then dsm reads only
   `Dsm-Item:` and the map (no chorus name in its parser).
8. **Notifications are off by default.** Core's default is no event types enabled; a space turns
   on what it wants (its `rules:`, below). The granularity comes from using it (dogfood), not
   designed up front: not "waits on you" by default, no phone channel for now (the Mac only).
9. **`chorus.yml` disappears.** dsm reads the store's own `.anfs/store.yml` (`prefix:`, `docs:`)
   beside `.anfs/id`; `report.repos` becomes a report's `include:` in `space.yml`'s `reports:`.
10. **chorus is everything that supports the workflows of a space and its subspaces**: the guard,
   hooks, brief, skip, reports and the skill. Reports become the space's: anfs-2h75h.
11. **`space.yml`'s top-level keys are resources, each read by one tool** (anfs-pvkbg): `id` (the
   space's), `repositories` (wsm: `name`, `url`, no `role:`), `links` (wsm), `skills` (psm),
   `stores` (dsm: which repo is `docs`, which `register`), `notices` (dsm: was
   `policy.notices`), `guard` (chorus: `level`, `except`, `also`; was `policy.guard`, `governs`
   and `role: reference`), `reports` (chorus), `rules` and `approvals` (anfsd). `policy:` goes.
   A tool names a repo by its `name`, learnt through `wsm repo list --json`, never by reading
   wsm's keys. Nothing declares which tool owns a key (each validates its own); the list is
   reviewed as we go.
   Done (2026-12-20): wsm 0.23.0 (core@78b9700: `name`, `wsm ls`'s `file`, `wsm show` without
   roles or policy, `wsm validate` warns of the old shape, `wsm migrate`), chorus 0.33.0 reads
   `stores`, `notices`, `guard` (the old shape with lint warnings), anfsd v0.9.0 reads `rules`
   and top-level `approvals` (runtime@22240c4, not pinned yet: anfs-jk4ju), the ui's space page
   shows stores and guard. anfs-dev (anfs-dev@a2c5db0) and rws (rws@465d7c0) migrated;
   anfs-dev keeps `dispatch:` until v0.9.0 is pinned; cnfs runs it itself (anfs-jj5e3).
12. **One `rules:` key, anfsd's**, for both kinds of rule (`on: <event>`, then `wake: <role>` or
   `notify: person`): core reads it, so it is not chorus's (an earlier draft put it in chorus's
   section; core reading chorus's keys breaks the layering).
13. **Role lookup moves from wsm to dsm** (`stores:`): `wsm role ls` and the space page's roles
   read dsm.

What moves to dsm: list, show, docs, decisions, features, units, new, state, set, promote, verify,
next, graph, search, index, ask, answer, wait, questions, notice (the register), store, lint,
format, migrate; FORMAT.md; the index; the orient skill (already in core).

What moves to core's notify (today in stack/chorus): `lib/chorus/notify/notify.sh`, `chorus
notify handle|run|install|remove|status`, `home/.config/chorus/chorus.env`'s notify settings,
`install.sh`'s post_install service, `tests/notify.bats`, the README's section.

Folded in (done as steps of this plan; each closed when its step lands):
- The store finder (step 1): anfs-4gg9e (`--repo` through `wsm repo list`, 0.6 s a ui read),
  anfs-hwzjc (the space page's 3 s on `wsm show`), anfs-7xlta and anfs-dlj3o (check.bats's cache
  tests, failing on main, in the code being cut).
- `space.yml`'s new keys (anfs-pvkbg): anfs-jk4ju (`approvals:` at the top, not `policy.`),
  anfs-4ysxi (a register-only store), anfs-jj5e3 (cnfs's two-document space.yml files), anfs-iu9f
  (`skills:`'s map form, now psm's key).
- Names: anfs-rre5u (store, not project, in check and skip), anfs-ijkp ("manages no project"),
  anfs-ng2d (core AGENTS.md still on format 1), anfs-e79i2 and anfs-xgekb (`question.*` and
  `notice.*` event types: dsm's, registered under dsm).
- Core using core: anfs-0l2b and anfs-2erw (`anfs report`'s file backend writes an item: through
  dsm, no longer core writing chorus's format).
- Notify: anfs-9i7j (other hosts' approvals, without doubling), anfs-5nld's follow-ups.

Related (their own items, touched by this): anfs-18cb (space.yml forms: the schema changes),
anfs-f03d (dispatch on: its rules are anfsd's `rules:`), anfs-604g (the coordinator: chorus's),
anfs-2h75h (reports by space, after this), anfs-w3tnj (repo ids; names are the interim),
anfs-ici0c (the org design, which still says `policy:`), anfs-j33t (the public brand: chorus is no
longer the core).

Plan when taken up:
1. The cut: `project/project.sh`'s `_projects_load` both finds stores and loads the guard
   settings, and `format/`, `index/` call it (`_store_chain`, `_locate`, `_projects_load`): split
   it into a store finder (dsm) and a policy reader (chorus). Lint's guard warnings
   (`format.sh` 672-683) go with the policy.
   Done (2026-12-20, chorus 0.33.0, stack@97a2765): `project/stores.sh` (the finder, `stores.tsv`;
   format/ and index/ call only it) and `project/guard.sh` (the guard, `projects.tsv`, lint's
   guard warnings); anfs-4gg9e, anfs-7xlta, anfs-dlj3o, anfs-rre5u, anfs-ijkp with it.
2. dsm in core: the format, store finder, index, Q&A, register and its CLI; `bin/chorus`'s records
   verbs; a read API (`--json` and the toolkit API's reads); the ui's records pages reading dsm.
   Done, the dsm part (2026-12-20, core@ab8026f: dsm 0.1.0, wsm 0.24.0): core/dsm has the format,
   the finder, the index and search, Q&A, the register and the records verbs, with `--json` and its
   `meta.rpc` reads and writes. It keeps `.anfs/store.yml` and `Dsm-Item:` with
   `.anfs/commits-map.tsv` (`dsm migrate`), `stores.also` (wsm migrate fills it from guard.also),
   and `dsm store spaces` for the role lookup. A register-only store counts (anfs-4ysxi).
   anfs-dev/docs and rws/docs are migrated; cnfs's wait on anfs-yka2u.
   Done, the ui (2026-12-20, core@1a0dd5d: dsm 0.2.0, ui 0.37.1; stack@5ef60e0: chorus 0.35.0):
   the records pages are core/dsm's ui plugin (`core/packages/dsm/ui`), reading dsm, at the same
   URLs and rail entries; the space page's Records section is dsm's, its Guard section chorus's
   (the plugin keeps only that). The Documents filter box has the shared ×. `anfs report` files
   and lists through dsm (core@b8fcf05, anfs 0.48.0: anfs-0l2b, anfs-2erw), and `dsm migrate
   --commit --item <id>` writes the trailer.
3. Notify to core under `ANFS_NOTIFY*`, with the old names read for one release and a lint/doctor
   warning.
   Done (2026-12-20, core@d31b454: anfs 0.49.0, anfsd 0.12.0, wsm 0.24.1; stack@ce83b4a: chorus
   0.36.0, stacks/chorus 0.6.1; runtime@a36c097: anfsd v0.10.0, untagged): `anfs notify` in
   core/anfs is the one notifier (terminal-notifier, osascript, notify-send or `ANFS_NOTIFY_CMD`;
   a log line per send and drop); anfsd's bus reader delivers through it, only for a space's
   `- {on: <type>, notify: person}` rules (off by default), on the hub for every host's
   (anfs-9i7j); `anfs bus notify-test` proves it through the daemon. chorus notify is gone:
   `report --notify` calls `anfs notify`, and install.sh deletes the old service and reads
   `CHORUS_NOTIFY*` once. anfsd warns of `ANFSD_NOTIFY*` and a top-level `notify:`. The follow-ups
   of anfs-5nld land here. Left: the release and the pin (anfs-xqfz8).
4. chorus on top: its verbs call dsm; `chorus list/show` and the records verbs keep working for a
   compatibility window, as aliases.
   Done (2026-12-20, stack@18d4b85: chorus 0.34.0): stack/chorus depends on core/dsm and sources
   its library. The records verbs exec dsm (a note on stderr with -v only). The guard, brief,
   skips, hooks and reports are chorus's, and the brief and hooks say `Dsm-Item:` and dsm's
   commands. chorus.yml is read only for `report:` (and the old `level:`).
5. FORMAT.md split the same way; docs (core/docs for consumers, anfs-dev for builders).
   Done, the docs and skills (2026-12-20, core@b184f52 and core@972b21d: core/system 0.3.0;
   stack@ed6275a: stacks/chorus 0.6.0): core/skills/dsm, the chorus skill trimmed to the workflow,
   orient and project-eval on dsm; core/docs's dsm guide, the chorus guide trimmed, README's
   sections; core AGENTS.md's Development section on dsm (anfs-ng2d).

## Log

### 2026-12-23

- state: draft → done (claude-code): its plan is built (dsm, core's notify, anfsd's dispatch); what was left of chorus is anfs-ov2uo's cleanup
