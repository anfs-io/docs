---
type: item
id: anfs-iaonu
title: "ui: the Spaces page in the filter-sidebar layout, a rail icon, a space's show page with its skills"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-ewljy]
created_at: "2026-12-19T06:30:50+08:00"
closed_at: "2026-12-19T09:21:48+08:00"
generated: {by: claude-code, at: "2026-12-19T06:30:43+08:00"}
---

# ui: the Spaces page in the filter-sidebar layout, a rail icon, a space's show page with its skills

The person (2026-12-19), built on anfs-8fdma's list-page component:

1. /spaces in the Events/Work layout: the list scrolls, the filters scroll and fold.
2. An icon for Spaces on the rail.
3. Clicking a space opens its show page: the full configuration from its space.yml.
4. On it, the space's skills and repos as lists that scroll on their own; no filter section.
5. Clicking one of the space's skills opens it under a nested route
   (/spaces/:space/skills/:skill): a space's skills are not the global skills. It reuses the
   skill show view from anfs-ewljy (DRY).

## Log

### 2026-12-19

- state: draft → done (claude-code)
core@ef60d28 (core/wsm 0.19.0), core@edd2261 (core/ui 0.29.0), core@6c04372 (core/wsm 0.19.1),
core@a16dc47 (core/ui 0.29.1), core@877eee8 (core/ui 0.30.2).

- **wsm show <space>** (`--json`): `wsm ls <id>`'s keys with its files and links, `skills` and
  `repos` (skill ls's and repo ls's rows for it; each list is now one function per space) and
  `space_yml` as written. **wsm skill show <space>/<name>**: skill ls's status, `how` (link,
  npx), `space`, `repo`, `name`, `path` (its directory), `links[path,state]` (each place in the
  space), `skill_md`. Reads under the toolkit API's grant (`show`, `skill show`); core
  AGENTS.md's keys table and wsm's README have them. Installed here with `ppm install core/wsm`.
- **/spaces** is the shared list page (`Anfs::SpaceFilters`, `SpaceSidebar`, `SpaceTable` in
  `views/spaces.rb`); `App::LIST_PAGES` gains spaces (whole-page refresh, the row action's
  answer a refresh). Facets: status (null: not installed), source, note (what wsm's note says is
  wrong, each part with its count dropped: missing, wrong, in the way, leftover, coordinator
  outdated, no id, invalid id, duplicate id; an invalid space's note is its error, not counted),
  coordinator (the lease from `Anfs::Coordinators`: listening, working, expired, none). q takes
  Home's `status:`/`source:` tokens. Default order attention first, by id within a status; every
  column sorts. Status and Note keep the kind's help popovers (`SortHead`'s `help:`). Install and
  Remove are the kind's `RowAction`.
- **/spaces/<space>** is `Views::SpacePage` over `wsm show`: id, status, the row's action, the
  directory; properties (note, id, coordinator holder, policy, containers, machines, files not in
  place); Configuration (`Views::SpaceConfig`: each key and value, a list of records a table, a
  mixed list an item a line; every YAML document merged) and "space.yml as written"; beside it
  `Views::SpaceLists`, Skills and Repositories, each a box that scrolls on its own, no filters.
  The `:space` matcher is an id of any depth with no `skills` segment (`App::SPACE_ID`).
- **/spaces/<space>/skills/<name>** is `Views::SkillPage` over `wsm skill show` (command "wsm
  skill show"), trail Spaces › space › skill, the list's `back` carried through both crumbs.
  `SkillPage` shows Source only for psm's skills (a space's has Space and Repository). A whole
  remote repository's `*` has no page. Exit 1 (not defined, not declared) is a 404.
  `App#skill_action` became `row_action(key, id)`, used by both show pages.
- **wsm 0.19.1**: cnfs/partitia's space.yml is two YAML documents (`id:` above `---`, anfs-a14pw),
  and `wsm ls <id> --json` printed invalid JSON for it; containers/machines now read every
  document. The ui's SpaceConfig merges them too.
- **Checked** in headless Chrome (Playwright from the npx cache, channel chrome) on the live ui
  after `pcm down ui && pcm up ui` (0.30.2), loaded fresh, 1440x900, 1440x600 and 390x844, light
  and dark: the list's count, the page not scrolling while the list pane does (at 1440x600, 170px
  over), ticking a source (1 of 13, Clear), Clear, sorting by Space, the fold hiding the filters,
  the phone's Filters sheet, a row → cnfs/partitia's page (space.yml rendered, Skills 17 in a box
  that scrolls, crumbs), a skill → Spaces › cnfs/partitia › ux-design with its SKILL.md, the
  crumbs back to the space and to the list as it was (?source=cnfs); no page errors. One dark
  phone run timed out on the skill click once (a morph under the click, as anfs-vpi15 4 says);
  it passed run alone and in the full run after. Specs 331 green, RuboCop clean; wsm's
  manage.bats, skills.bats, validate.bats green; `anfs tool check wsm`: detail ok (its
  settings fail, WSM_SCHEMA undocumented, is on main before this).
- Not done: the host's home shows whole in the container (anfs-2n5v5).
