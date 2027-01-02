---
type: item
id: anfs-fdmwe
title: "anfs src new <owner> [label]: start an org's .anfs (scaffold, origin, the machine's sources.yml)"
kind: plan
state: ready
unit_id: v2w88ouq21
blocked_by_ids: [anfs-25m4x, anfs-2l8z9, anfs-ky0g6]
name: barber
created_at: "2026-12-22T09:52:44+08:00"
generated: {by: claude-code, at: "2026-12-22T09:52:35+08:00"}
---

# anfs src new <owner> [label]: start an org's .anfs (scaffold, origin, the machine's sources.yml)

There is no command today to start a new organisation's `.anfs`: `anfs src` has add, remove,
set-url, set-ref, rename, ssh, update, push, install. The person created the GitHub organisation
donwunder33 and its empty `.anfs` repo, and cloned it to `~/.local/share/anfs/sources/donwunder33`
(2026-12-22); it is the first test case.

## Proposed (Claude, not decided)

`anfs src new <owner> [label]`:
1. The checkout: `~/.local/share/anfs/sources/<label>` (default label: the owner). If it is missing,
   clone `<owner>/.anfs` when the repo exists, else `git init` with origin `<owner>/.anfs` (the
   person creates the repo on GitHub). If it is an empty clone (no commits), use it in place.
   Anything else with commits: refuse, it is `anfs src add`'s.
2. The scaffold, one first commit: `sources.yml` (the org's declaration, anfs-25m4x: `.anfs` as its
   first repo, nothing else), a README saying what the repo is, and nothing more (the kinds'
   folders appear when the first resource is made, by the tool that makes it).
3. The machine's `sources.yml` gets the org (`resolve: auto` unless `--explicit`), and the
   declaration's link `~/.config/anfs/sources/<owner>.yml` is made, as `anfs src add` does.
4. It never pushes; the next step it prints is `anfs src push <label>`.

**Decided:** the command follows the anfs CLI's verbs, not git's: `anfs src new`, as `wsm new`
(a space) and `dsm new` (a record) create a thing; `init` is the verb that writes a starter file in
the current directory (`pcm init`, `pmm init`). The scaffold holds a README and an `AGENTS.md`, both
placeholder content for now (the person, 2026-12-22).

## Log

### 2026-12-22

- state: draft → ready (claude-code)

**Decided:** it is `anfs organization new <label> [<origin>]`, not `anfs src new` (anfs-25m4x's final
shape, the person, 2026-12-22); it writes `organization.yml`, not `sources.yml`.

## Starting an organisation end to end (the person and Claude, 2026-12-22)

**Decided:** `anfs organization new` starts an organisation; `add` only joins one that exists and
creates nothing (the person, 2026-12-22).

Proposed by Claude (the person agreed with the shape; the layering below is Claude's reading):
1. `anfs organization new <name> [<origin>]` does anfs's part (the `.anfs` checkout with
   `organization.yml`, a placeholder README and `AGENTS.md`; the entry in `organizations.yml`), then
   announces `organization.created` (name, origin, path) through kernel's callbacks, the mechanism
   ppm's `package.installed` uses.
2. Each tool reacts with its own part: wsm creates the organisation's root space; dsm creates its docs
   store (a `docs` repo, `.anfs/store.yml`, its id, a first unit), named as the space's document store
   (anfs-vib02 folds in here). A document store is dsm's and exists without agm.
3. agm reacts too: it puts the new space under its guard, from
   what wsm and dsm made. It orchestrates agents' work; it does not own the store. Kernel names
   neither.
4. One summary of what was made, ending with what cannot be done yet: creating the GitHub repos
   (`<org>/.anfs`, `<org>/docs`), the person's step, shown as links; the GitHub App (anfs-bjxsp) can
   take it over later.
5. The ui: a "New organization" form calls `organization.new` through the SDK as a job, streaming
   each tool's output, ending with the summary and the links: the end-to-end test.

**Decided:** the GitHub repos are the person's step for now, shown as links; the GitHub App
(anfs-bjxsp, on the person's list) automates them later. The space and document store are always
created, the standard (the person, 2026-12-22).

The person's test, 2026-12-22: throwaway organisations made from the ui, to test the workflow: a new
organisation, its docs, a pretend app, and how it flows. So the reverse is needed too:
`anfs organization remove <name> --purge` announces `organization.removed`, and each tool undoes its
part (dsm the store, wsm the space, agm its guard), deleting local checkouts only with
`--purge` and after showing what goes; the GitHub repos stay the person's to delete.
