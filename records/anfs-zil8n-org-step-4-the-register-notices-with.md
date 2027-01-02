---
type: item
id: anfs-zil8n
title: "Org step 4: the register: notices with RACI, in force, responses through Q&A"
kind: plan
state: done
unit_id: mwuwe6que9
blocked_by_ids: [anfs-ivt4w]
created_at: "2026-12-19T17:13:36+08:00"
closed_at: "2026-12-19T19:37:13+08:00"
generated: {by: claude-code, at: "2026-12-19T17:13:35+08:00"}
---

# Org step 4: the register: notices with RACI, in force, responses through Q&A

Design: anfs-ici0c ("Announcements instead of promotion", "The register", "Where the register
lives"). `chorus notice publish` writes a self-contained notice (what, summary, pointer to the
canonical document, audience, RACI: Responsible / Accountable / Consulted / Informed spaces,
optional comment period, supersedes, expiry) to the register resolved for the publishing space
(role lookup, step 1), then an event on the bus. Statuses per addressed space (pending,
acknowledged, commented, acting, done); Consulted respond through Q&A (anfs-nvjor); Responsible
act by an item linked to the notice. Views: the register (chronological) and in force (current,
visible to a space). Who may publish: the default from anfs-ici0c (anyone may inform; naming
Responsible or Consulted needs authority or a policy grant). The ui: a Register page (list), a
notice page with its RACI statuses, the answer panel reused.

## Built

- **Format 2.3** (stack `packages/chorus/FORMAT.md` 2.12): notices are `notices/<id>.yml` in the
  register store (ids with its prefix), responses `notices/<id>.qa.yml` (2.10's shape, one `bool`
  question per Responsible and Consulted space, with `space` and `role`). Fields: type, id, title,
  summary, publisher, published_at, published_by, state (proposed, final, withdrawn as written),
  document `{store, id}`, audience, raci (each role a list of spaces), comment_by, supersedes,
  expires, final_at, withdrawn. `[lint: notice]`.
- **`chorus notice publish|list|show|respond|final|withdraw`** (`format/notice.sh`): one commit per
  write with `Chorus-Item: <notice id>`, then `notice.published|responded|final|withdrawn` in the
  register's space. `list` is the register oldest first (`--in-force`); `show` the RACI statuses,
  responses, uptake (backlinks). Statuses computed: Responsible done / acting (an item in that
  space's docs store whose `refs:` names the notice, from every index's `links`) / commented /
  acknowledged / pending; Consulted commented / acknowledged / pending.
- **Policy**: anyone may inform; naming Responsible or Consulted needs the publisher at or above
  that space, or `policy.notices.demand: [<space>|all]` in its space.yml or one above it (the grant
  covers the grantee's descendants). Refused otherwise, naming the spaces. Final and withdraw are
  the publisher's or an ancestor's.
- **Views**: superseded (by a final successor only), expired (the day after `expires`), in force
  (final and visible: audience all, or the asker is the publisher, or it, an ancestor or a
  descendant is named). The brief's Above line names `chorus notice list --in-force`; the top store
  with `notices/` gets its own line. The orient skill (core) reads in force first, step 0; the
  chorus skill (stack) too.
- **Index** schema 4: a `notices` table and FTS; `chorus search` type `notice`; `chorus show <id>`
  and `refs:` resolve notices (`_ref_exists`, `_ref_record`).
- **UI**: `/register` (NoticeFilters over the list parts: state, published by, my role; sorts),
  `/register/<id>` (RACI table, Named by, properties, the answer panel titled Responses posting to
  `/register/<id>/responses` → `chorus notice respond`), rail entry under Work with the owed count,
  Home's "Notices for you". RPC: read `notice list`, `notice show`; write `notice respond`.

## Decisions

1. YAML, not Markdown: a notice is a record chorus writes, so the docs and link scanners skip it.
2. The asking space is `--space`, else `--repo`'s store's space, else the cwd's: asserted, not
   authenticated; the register repo's access is the guard.
3. A sixth verb, `final`: a proposal is made final by its publisher; it is held while its comment
   period is open and a Consulted space has not responded (no override).
4. Only a final notice supersedes; withdrawing v2 puts v1 back in force.
5. The publisher is excluded from `named` for visibility: an audience-restricted notice from a
   parent is not visible to its other children through it.
6. Notice responses are not in the questions table or the questions inbox: the Register's own
   count and Home section carry them.
7. A register must be a chorus docs store (anfs-4ysxi for one that is not).

## Log

### 2026-12-19

- state: ready → done (claude-code)

- 2026-12-19: built and merged. stack d3bf694 (chorus 0.29.0), core b9ddbbe (orient). Tests:
  `tests/notices.bats` 5/5 (publish, statuses, who may publish, register/in force/supersession/
  expiry/withdraw, search/brief); refs, qa, brief, help, index, hierarchy, stores, docs, write,
  chorus suites pass; ui `bin/plugin-spec` 107 examples (register_spec.rb new), RuboCop clean;
  shellcheck clean on notice.sh, no new findings elsewhere.
- Live: `ppm upgrade stack/chorus` 0.29.0, `pcm down ui && pcm up ui`. anfs: 620 items, lint 1
  warning (anfs-l9vlw, as before); rws: 4 items, lint clean; `chorus notice list` empty in both.
  `/register` renders empty ("Nothing is published in the register yet.") for anfs-dev/docs and
  rws/docs, and `/` renders, in headless Chrome at 1440x900 and 390x844, light and dark: 200, no
  console or page errors, no horizontal overflow, the rail entry present. `chorus check` on core
  and stack main still blocks.

## For step 5 (anfs-kkeka)

- Give the LGAT fixture's top space.yml `policy.notices.demand` for the departments that demand
  of peers; each space needs an id and its docs (or none: it reads up the tree).
- Publish from a department's docs directory (or `--space`); fixtures can pin time with
  `CHORUS_NOW`. Item states are draft/ready/done/dropped: `acting` is draft or ready.
- The test helper has `wsm_space <space> <dir>` (the stub's `wsm ls`) beside `wsm_role` and
  `wsm_repo`; `tests/notices.bats`'s `tree` and `store()` are the shape to copy.
- Findings filed: anfs-xgekb (notice.* event types), anfs-4ysxi (a register that is no docs store).
