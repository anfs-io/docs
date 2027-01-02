---
type: item
id: anfs-r353
title: "Catalog vocabulary (a): core and stack AGENTS.md say catalog, definition, kind"
kind: plan
state: done
unit_id: shqle1y94k
created_at: "2026-12-17T17:44:42+08:00"
closed_at: "2026-12-17T18:12:43+08:00"
generated: {by: claude-code, at: "2026-12-17T17:41:09+08:00"}
---

# Catalog vocabulary (a): core and stack AGENTS.md say catalog, definition, kind

## Spec

From anfs-vkaq's decision (2026-12-17): core and stack AGENTS.md, CLAUDE.md and READMEs say source, the catalog, definition and kind (the "resource" table, "Lists and --json"'s "first column the resource", "Moving a resource", `anfs <resource>`), list images, roles and resources among the kinds, and say ISOs are entries; the code's own names are the later slices'.

## Log

### 2026-12-17

- state: draft → done (claude-code)
Landed: core@ab9cbde (AGENTS.md, README, the anfs-tool skill, core/system 0.2.2: a comment),
stack@5d3df7e (AGENTS.md, README), anfs-dev@6b41b15 (AGENTS.md, dev 0.2.3: README, the acme
fixture's README). Core's opening now defines source, definition, kind and the catalog; its kinds
table lists `images/` (to come, anfs-fxou), `roles/` and `resources/` (shared libraries, no
owning tool, no `anfs role|resource`), and ISOs as entries. Umbrella "resource" became
definition (stacks, `anfs src install`, list rule 1 and 5, "Moving a definition between sources",
`anfs <kind>`, rename). Left: code names (the stack record's `resources:`, `anfs show`'s
`RESOURCE`, `src show`'s "Resources", the hooks' `meta_resources`: slice (f)), ppm's declared
resources (slice (b)), and `iso catalog` commands (the rename to `iso entry` is its own work).
`plan resources/NN` references became `plan catalog/NN` (the unit's rename).
- 2026-12-19, `after: anfs-vkaq` taken out: this is slice (a) of anfs-vkaq's plan, which ends when
  its slices do; a slice cannot wait on its own plan. It needed vkaq's decision (2026-12-17), made.
