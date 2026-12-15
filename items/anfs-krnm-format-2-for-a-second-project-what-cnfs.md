---
type: item
id: anfs-krnm
title: "Format 2 for a second project: what cnfs's feature lists need"
kind: idea
state: draft
unit: chorus
created: 2026-12-16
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
