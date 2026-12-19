---
type: item
id: anfs-hgiui
title: "Split chorus: records become dsm in core; notify and dispatch are core; chorus keeps the workflow"
kind: plan
state: draft
unit: chorus
after: [anfs-kkeka]
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T17:22:39+08:00"}
---

# Split chorus: records become dsm in core; notify and dispatch are core; chorus keeps the workflow

The person (2026-12-19), after org steps 1-5: chorus does two jobs. The records are first-class
and other tools need them (the ui, anfsd, anfs report, wsm); the workflow is an opinionated layer
someone may not want. Refined 2026-12-20 (names, notify, dispatch, SQLite).

**Decided:** (the person, 2026-12-20)
1. **dsm**, the document store manager, in core: the records under a core-style name (ppm, pcm,
   pmm, psm, wsm). Core because core already reads them (wsm's `docs`/`register` roles, the ui's
   Items, Search and Register pages, anfsd/rpc), and the records are how agents on different hosts
   talk: the toolkit's job, not an add-on.
2. **chorus keeps its name for the workflow**, in stack, a consumer of core: the guard (`check`),
   the hooks, the brief, skip, reports and their timer, the chorus skill, and a space's policy.
3. **SQLite is a hard dependency of core** (as podman is): no optional-index ceremony.
4. **Notify is core**: the delivery (osascript, notify-send, a command) and the bus reader. Its
   settings are anfs's, not chorus's: `CHORUS_NOTIFY`, `CHORUS_NOTIFY_EVENTS`, `CHORUS_NOTIFY_HOSTS`,
   `CHORUS_NOTIFY_CMD` become `ANFS_NOTIFY*` in core's `anfs.env`; the service
   `io.anfs.chorus-notify` / `chorus-notify.service` gets an anfs name. Which events reach the
   person is policy a consumer (chorus) sets.
5. **Dispatch's capability is core** (anfsd's rules matching, filters, the runner and supervision,
   as built in 02b, anfs-ahq1); chorus is a consumer that writes what a space wants. Supersedes the
   agents unit's decision 16 where it moved dispatch to chorus.

7. **The trailer is `Dsm-Item: <id>`.** Past commits: `dsm migrate` writes a one-time map of
   the old trailer's commits to their items, kept in the store; from then dsm reads only
   `Dsm-Item:` and the map (no chorus name in its parser).
8. **Notifications are off by default.** Core's default is no event types enabled; a space's
   policy (chorus) turns on what it wants. The granularity comes from using it (dogfood), not
   designed up front: not "waits on you" by default, no phone channel for now (the Mac only).
9. **`chorus.yml` disappears.** dsm reads the store's own `.anfs/store.yml` (`prefix:`, `docs:`)
   beside `.anfs/id`; `report.repos` goes to chorus's section of `space.yml`.
10. **chorus is everything that supports the workflows of a space and its subspaces**, its
   settings in one namespaced section of `space.yml` (wsm's file), never in wsm's own keys. So the
   guard and `governs`, now under `policy:`, move there too; what stays under `policy:` is what
   core reads (`notices.demand`, approvals). Reports become the space's: anfs-2h75h.
11. **chorus's settings are one section of `space.yml` that wsm passes through without reading.**
   Its name (`meta.chorus`, or compose's `x-chorus`) waits on anfs-pvkbg.
12. **One `rules:` block** in chorus's section for both kinds of rule (`on: <event>`, then `wake:
   <role>` for dispatch or `notify: person`); core's anfsd carries out both.

What moves to dsm: list, show, docs, decisions, features, units, new, state, set, promote, verify,
next, graph, search, index, ask, answer, wait, questions, notice (the register), store, lint,
format, migrate; FORMAT.md; the index; the orient skill (already in core).

6. **No chorus name in dsm.** dsm never names chorus: not in its trailer, settings, paths, cache
   (`~/.cache/chorus/`), lint messages or docs. The `Chorus-Item:` trailer is renamed for dsm
   (an earlier draft of this item kept it: that was not the person's decision). The layering is
   strict: core never names a stack tool; chorus uses dsm's API, never the reverse.

What moves to core's notify (today in stack/chorus): `lib/chorus/notify/notify.sh`, `chorus
notify handle|run|install|remove|status`, `home/.config/chorus/chorus.env`'s notify settings,
`install.sh`'s post_install service, `tests/notify.bats`, the README's section.

Plan when taken up:
1. The cut: `project/project.sh`'s `_projects_load` both finds stores and loads `policy.guard` /
   `governs`, and `format/`, `index/` call it (`_store_chain`, `_locate`, `_projects_load`): split
   it into a store finder (dsm) and a policy reader (chorus). Lint's guard warnings
   (`format.sh` 672-683) go with the policy.
2. dsm in core: the format, store finder, index, Q&A, register and its CLI; `bin/chorus`'s records
   verbs; a read API (`--json` and the toolkit API's reads); the ui's records pages reading dsm.
3. Notify to core under `ANFS_NOTIFY*`, with the old names read for one release and a lint/doctor
   warning.
4. chorus on top: its verbs call dsm; `chorus list/show` and the records verbs keep working for a
   compatibility window, as aliases.
5. FORMAT.md split the same way; docs (core/docs for consumers, anfs-dev for builders).
