---
type: item
id: anfs-fdmwe
title: "anfs src new <owner> [label]: start an org's .anfs (scaffold, origin, the machine's sources.yml)"
kind: plan
state: ready
unit: config
after: [anfs-25m4x]
created: 2026-12-22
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
