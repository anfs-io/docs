---
type: item
id: anfs-krnm
title: "Format 2 for a second project: what cnfs's feature lists need"
kind: idea
state: done
unit_id: mwuwe6que9
created_at: "2026-12-16T03:55:13+08:00"
closed_at: "2026-12-16T06:29:22+08:00"
generated: {by: claude-code, at: "2026-12-16T03:55:13+08:00"}
---

# Format 2 for a second project: what cnfs's feature lists need

## Spec

Found 2026-12-16 (asked cnfs's appwork session, read-only): cnfs plans as **per-engine feature
lists** (appwork `crm/FEATURES.md` ~85 rows, `marketing/FEATURES.md` ~94; tables per product area:
`| P | Feature | What | Where |`, P1-P3 with stated definitions, ✓ for done, Deferred, a "Not
planned" section, a numbered build order separate from priority, a "where the engine stops"
boundary section, provenance per row (Twenty, HubSpot, Mautic: features only, never code), dated
decisions in prose) plus ROADMAP.md checklists (appwork 39, partitia 89). Read by the person in
Obsidian and by agents; no ids, issues or scripts.

How it maps to format 2: engine → unit; "Where" (the owning gem) → `repos:`; P1-P3 → `priority`
(the unit states the definitions); ✓ → `state: done`; Not planned → `dropped` or the unit's
decisions; boundary and decisions → the unit's body and `**Decided:**`. Gaps to close before a
second project adopts it:
1. **A rank (build order)** separate from priority, with the dependencies in `after:`: a `rank:`
   field or an ordered list in the unit's Plan section that lint checks against `after:`.
2. **Provenance:** a field for where a feature was surveyed from (`ref:` / `source:`), since unknown
   keys are lint errors.
3. **Grouping within a unit** (product areas): `tags: [area-records]` works; a unit could declare
   its areas so lint checks them and the ui groups by them.
4. **"Deferred":** `state: draft` plus a tag, or a defined meaning; decide.
5. **A compact view:** 180 rows become 180 files; the person reads them as one table today. The
   unit's generated item list (or `chorus ls --unit X --columns ...`, and the ui) must give the
   same one-page table.
6. Also: a feature catalog is partly a product document, not only a backlog: consider keeping
   FEATURES.md as the unit's spec and making rows items when they're scheduled.
Prerequisite: anfs-daqw (a project defined in its docs repo, with its id prefix).
Noticed too: appwork had 26 + 16 unpushed commits on that Mac (anfs-ox8c's concern).

**Decided:** (the person, 2026-12-16) anfs and cnfs adopt the same approach. A feature catalog
(cnfs's FEATURES.md) is kept only as a way format 2 supports for every project, optional, not a
cnfs-only shape. And stay OKF-compliant: use OKF's own fields where they fit, `tags` above all.

Shape to build (with the gaps above):
- **A unit MAY carry a feature catalog**: a `## Features` section in `units/<unit>.md` (or a sibling
  `units/<unit>.features.md`, OKF `type: note`), one table row per feature: priority, feature,
  what, and an item link once it's scheduled. Rows become items when work is planned; lint checks
  each linked item exists and that a done item's row says so. anfs's units may use it too.
- **Product areas and provenance as OKF `tags`** (format 2 already takes OKF's `tags` on every
  document): `tags: [area/records, ref/twenty]`, a namespace convention (`area/`, `ref/`, ...)
  documented in FORMAT.md, so no new keys; a unit may list its areas (`tags` on the unit) for
  lint and the ui to group by. "Deferred" likewise as a tag on a `draft` item, unless the person
  wants it as a state.
- **Rank** stays the one new field to decide (OKF has none): `rank:` per item, or the order of the
  feature catalog's rows (the catalog *is* the order: no new key at all). Prefer the latter.

**Decided:** (the person, 2026-12-16) cnfs comes into line with anfs: a separate docs repo (like
anfs-dev/docs; cnfs-io/docs, which already holds its ADRs, is the natural one), so its catalogs and
roadmaps move into that docs repo. Catalogs beside the code in the code repos, and a docs root
inside a code repo, are not taken (the design below records them).

## Design: docs inside a code repo

What chorus assumes today (stack 8c23fe7): `chorus.yml` at a repo's root makes that repo a
project's source, found among `anfs src ls` and `wsm repo list`; `items/` and `units/` sit at that
root; progress is read from trailers on the governed code repos (never from the source, so the
commit writing an item is not its progress); docs are committed on the source's main, which the
guard leaves alone unless `repos:` names the source.

cnfs's layout (appwork's answer, forwarded 2026-12-16): code repos (appwork, partitia, testbed)
with docs beside the code (README, ARCHITECTURE, ROADMAP.md, per-gem progress.md,
`<engine>/FEATURES.md`, the latter only on survey branches, each in its own worktree under
`~/work/<topic>-survey/`), plus one docs repo (cnfs-io/docs: `adrs/NNNN-title.md`, notes,
archive). appwork wanted catalogs and roadmaps to stay beside the code (the code change and its
row in one commit, gems extracted with their catalog).

Options considered:

1. **A docs root inside a code repo** (`chorus.yml` with `docs: docs/`, or the directory holding
   `chorus.yml` is the root): the source is a subdirectory; progress would have to exclude that
   subtree's commits but count the rest of the same repo, and the guard would block docs edits on
   the code repo's main. Not taken: the person chose a separate docs repo.
2. **Catalogs declared in chorus.yml, living in the code repos** (`catalogs:
   [appwork:crm/FEATURES.md]`, OKF `type: catalog`), read from the default branch as the record,
   a worktree's copy when chorus runs in it: needs a rule for which checkout is the truth, and
   docs only on unpushed branches are invisible to every other host. Not taken (the person's
   decision above).
3. **One docs repo per project, catalogs in its units** (anfs's shape): `chorus.yml` in
   cnfs-io/docs, a unit per engine, its catalog `units/<engine>.features.md` (or its `##
   Features`), rows addressed by slug and promoted to item files only when needed, ADRs kept
   under their published names. **Taken** (recommended, and the person's decision): nothing in
   chorus changes for where the docs are; what cnfs needed is format additions, built below.

Branch-only docs (a survey in a worktree) are a draft until merged, as any docs branch is: lint
runs in the worktree (`chorus lint <dir>`), main is the record.

Built (stack 0.14.0, the friction appwork listed, point by point):
- one record per file vs ~400 rows: feature catalogs, a row is the record until promoted
  (FORMAT.md 2.7); `chorus promote <unit>#<slug>` keeps the slug in `aka`;
- priority is product priority, not urgency: `priorities:` in chorus.yml says what each means;
  build order is the rows' order; status out of the P column: `✓` and `Deferred` are read there,
  and a promoted row's item carries `state` (lint keeps them in step);
- a "Where" naming a repo that does not exist yet: `planned:` in chorus.yml;
- ids before an item file exists: the row slug `<unit>#<slug>` is a valid `Chorus-Item:` value;
  branch names are not read for slugs (topic branches carry several rows);
- provenance and areas: `ref/`, `area/` tags, a `Ref` and an `Area` column; `deferred` a tag on a
  draft;
- ADRs under their published names: `adr: {dir, pattern}` in chorus.yml;
- `verified` rarely set: `chorus verify <id>` (the person's; refused for an agent);
- ROADMAP migration (history into item logs and unit decisions) and FEATURES.md into unit
  catalogs: stack/packages/chorus/CONVERTING.md. No importer: the tables paste in unchanged and
  the rest needs reading (the guide says why).
- Not built: markers stay items' and units' only (§4: catalogs are units' attachments or
  sections, out of the marker rule's scope as appwork asked); one project `cnfs` with engines as
  units is the guide's recommendation (a prefix per engine is not needed: rows have slugs).

## Log

### 2026-12-16

- state: draft → done (claude-code): built in chorus 0.14.0 (stack a91d390); cnfs's conversion handed to appwork 2026-12-16 (cnfs-dev space reusing cnfs-io/docs)
- Built in stack@a91d390 (chorus 0.14.0): feature catalogs (FORMAT.md 2.7) with `chorus
  features`, `show <unit>#<slug>`, `promote <unit>#<slug>`, slugs as trailers; tags with a meaning
  (2.8); chorus.yml's `planned`, `priorities`, `adr`; `chorus verify`; lint rules `features`,
  `tags`, `adr`; the ui's catalog page and group-by-area; CONVERTING.md. Tests:
  `tests/features.bats` (9), the ui's specs (30), the package's other suites unchanged.
