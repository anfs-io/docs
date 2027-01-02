---
type: item
id: anfs-ewljy
title: "ui: the Skills page in the filter-sidebar layout, a rail icon, a skill's show page"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-1fouv]
created_at: "2026-12-19T06:30:50+08:00"
closed_at: "2026-12-19T07:39:09+08:00"
generated: {by: claude-code, at: "2026-12-19T06:30:43+08:00"}
---

# ui: the Skills page in the filter-sidebar layout, a rail icon, a skill's show page

The person (2026-12-19), built on anfs-8fdma's list-page component:

1. /skills in the Events/Work layout (the UniFi-style look): the list scrolls, the filters
   scroll and fold.
2. An icon for Skills on the rail.
3. Clicking a skill opens its show page: the skill's contents (SKILL.md rendered). Write the
   show view so a space's skill page (the Spaces item, after this) reuses it.

## Log

### 2026-12-19

- state: draft → done (claude-code)
core@e9293cd (core/psm 0.8.0), core@3e156ce (core/ui 0.27.0), core@24f0271 (core/ui 0.27.1).

- **/skills** is the shared list page (`Views::ListPage`, `Anfs::SkillFilters`, `SkillSidebar`,
  `SkillTable` in `views/skills.rb`): facets status, source (a linked skill's alias, an npx
  skill's repo), installed by (link, npx), asked for by (each claim of `by`); q also takes Home's
  `status:`/`source:` tokens; default order attention first, by name within a status. Every column
  sorts. The kind stays (poller, Home, rail entry and icon unchanged); `App::LIST_PAGES` marks it
  as on the list page: its event stream refreshes the page whole, and a row's action (Install, the
  kind's, now `Views::RowAction`, which the Panel uses too) answers with a Turbo refresh.
- **/skills/<address>** is `Views::SkillPage` over `psm show <address> --json`, new in psm 0.8.0
  (the ui runs in a container: it cannot read a SKILL.md, so a tool has to hand it over; `show` is
  a read under the toolkit API's grant). The SKILL.md rendered (front matter's description as the
  lead, other keys among the properties), beside source, how, who asked, asked as, commit,
  directory, and each place it is linked with the link's state. 404 for a skill psm has no record
  of. Crumbs back to the list as it was (`Anfs::Back`).
- **For anfs-iaonu:** `Views::SkillPage.new(trail:, skill:, error: nil, action: nil)`. `skill` is
  a Hash of `psm show`'s keys (skill, status, how, by[], name, path, asked[], ref,
  links[{path,state}], skill_md); a space's skill passes what it has of them plus `space` and
  `repo`; a key it lacks is left out. `trail` is `Views::Crumbs`' (Spaces › space › skill).
  `wsm skill list` has no SKILL.md or links: the Spaces item needs a `wsm skill show` (or reads
  `psm show`'s shape some other way) to fill it.
- **Skills' statuses** gain psm's `moved` (warn), which the kind lacked.
- **Checked** in headless Chrome (Playwright from the npx cache, channel chrome) on a trial ui
  (the branch, port 9393) and again on the live ui after `pcm down ui && pcm up ui`, loaded
  fresh: 1440x900 and 390x844, light and dark. Styles applied; the panes scroll each on its own
  and the page does not; ticking a source changes the count and brings Clear, the sidebar keeping
  its scroll (at 1440x420, where it scrolls); a header sorts; paging (per=3); the fold hides the
  filters; the phone's Filters opens the sheet; a row opens the skill page, SKILL.md rendered with
  its links, the crumb goes back; no page errors. Specs 315 green, RuboCop clean; psm bats 32
  green, `anfs tool check psm` ok.
