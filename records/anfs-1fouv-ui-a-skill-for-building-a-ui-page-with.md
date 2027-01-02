---
type: item
id: anfs-1fouv
title: "ui: a skill for building a ui page with the shared list-page components"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-8fdma]
created_at: "2026-12-19T06:30:50+08:00"
closed_at: "2026-12-19T07:19:21+08:00"
generated: {by: claude-code, at: "2026-12-19T06:30:42+08:00"}
---

# ui: a skill for building a ui page with the shared list-page components

The person (2026-12-19), after anfs-8fdma's shared filter class and list-page component land: a
short skill (anfs-ui-page) on how to build a ui page: the list and the filters each scroll on
their own, the filters fold away, the shared components are used rather than hand-rolled. It
points at records/026wmf03oc-roda-apps.md, which keeps the rules; packaged and installed the way the
other anfs skills are.

## Log

### 2026-12-19

- state: draft → done (claude-code)
- (claude-code) Done: core 6358f37 (`skills/anfs-ui-page/SKILL.md`; the skill lists in README,
  AGENTS.md, docs/reference), stack 33292f9 (stacks/chorus 0.4.0 links it: `skills: [stack/chorus,
  core/anfs-ui-page]`, its README). Where: core's `skills/`, beside the tools' own; no package or
  container can ask for a skill yet (catalog/03-skills step 5), so the stack that runs core/ui asks,
  as core/system does for its two. psm links it into ~/.agents/skills and each installed harness's
  folder (claude's ~/.claude/skills; pi and opencode read ~/.agents). The skill: core or plugin, a
  list page (Facets, FilterSidebar `facet_list`/`not_fields`/`order_fields`, ListTable, ListPage;
  list_page_spec.rb the example), a show page, a rail `nav` (section:, icon:, children), the specs
  in the dev image, the headless Chrome check; pointers, not code. The standard roda-apps.md gains
  "A list page: the shared parts", "The rail: sections and a plugin's nav" and "Tests".
  **Verified**: `psm install core/anfs-ui-page` and `anfs show stack/chorus` from the worktrees in a
  temp HOME (XDG inside it, claude/pi/opencode installed): linked in .agents and .claude, the stack
  lists it. On this Mac `anfs install --build -y chorus` (packages and skills only, the ui
  container untouched): `core/anfs-ui-page ok link stack:stack/chorus`, in ~/.claude/skills.
