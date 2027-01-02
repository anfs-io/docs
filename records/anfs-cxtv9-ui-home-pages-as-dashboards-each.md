---
type: item
id: anfs-cxtv9
title: "UI home pages as dashboards: each organisation or space picks its widgets"
kind: idea
state: draft
tags: [christmas-2026]
name: vineyard
created_at: "2026-12-23T02:45:31+08:00"
generated: {by: claude-code, at: "2026-12-23T02:45:46+08:00"}
---

# UI home pages as dashboards: each organisation or space picks its widgets

The person's idea (2026-12-23), as Claude summarised it back:

The use case: cnfs's technical space holds two large projects, Partitia and AppWork. Selecting
cnfs, then technical, the person wants each project's development progress: its repositories,
its deployments, and the tickets being worked on (a filter on cnfs's document store). Generic, not
cnfs's: any tenant can use it.

"Project": maybe no new concept. A document store's units already group items; if a unit can name its
repos and its deployments, a unit is a project (Claude's suggestion, not decided).

The big idea: an organisation's or space's home page is a dashboard of the widgets it picks:
recent reports, an items summary, a project's progress, deployments' health (anfs-trr5c), the
feed (anfs-3cypa). E.g. cnfs's technical space picks project progress and deployments; a marketing
space picks reports and the feed. The widgets are generic; the choice is declared with the space
(perhaps in space.yml), each widget backed by a CLI command over RPC (CLI then ui).

Open: a project as a unit, or its own thing; where the choice of widgets is declared and who
edits it (the ui, or the file only); which widgets first.
Related: anfs-0qri9 (navigation, space home pages), anfs-w6g78 (the organisation switcher),
anfs-aa3l4.

## Log

### 2026-12-30

- gathered by anfs-s6o0e (the person, 2026-12-30): the organisation's and spaces' home pages redesigned for people after dill, with the design tools' integration (toolbox) as the precursor.
