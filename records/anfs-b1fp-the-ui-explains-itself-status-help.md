---
type: item
id: anfs-b1fp
title: "The ui explains itself: status help, package descriptions, packages grouped by source"
kind: plan
state: done
unit_id: 4oxn1ouk65
created_at: "2026-10-25T14:00:00+08:00"
closed_at: "2026-10-25T14:00:00+08:00"
generated: {by: claude-code, at: "2026-12-15T19:54:11+08:00"}
---

Part of [anfs-ghqz](anfs-ghqz-ui.md).

# The ui explains itself: status help, package descriptions, packages grouped by source

2026-10-25, the person's request. Job `ui-help`, repos core, stack, anfs-dev, docs. The ui is core's `containers/ui` (Roda, Phlex 2, Stimulus; specs in `spec/`).

## 1. Help for status values

- Every column header that shows a status (Images' "Status" with values like `stale`, the other kinds' Status columns, Sources, Jobs) gets a `?` in a circle beside its label. Clicking it opens a small popover listing each value the column can show and what it means (`stale`: what makes an image stale, and what to do about it). Click outside or Esc closes it; keyboard reachable; works in dark mode.
- The same for the Spaces page's Note column: what each note means.
- The values and meanings come from one place per kind (beside where the status is computed), so the help can't drift from the code; a spec checks that every value the code can produce has a meaning.

## 2. `description:` in package.yml

- A new optional key, `description:`, one short line (under ~80 characters, what the package is for, not how). Documented where package.yml's keys are (core AGENTS.md, and wherever ppm validates or lists keys: registry/manifest checks must accept it). `ppm show` (or the closest command that prints a package's metadata) prints it.
- Write a description for every package in core, stack and anfs-dev (read each package's files to say what it really does). Not the person's user repo: never edit it; its packages show no description until the person adds them.

## 3. The Packages page

- Grouped by source with an accordion: the page first shows one row per source (name, count of packages, and a summary such as how many are installed or outdated); clicking a source expands it to its packages. Try the ruby_ui (rubyui.com) Accordion component. ruby_ui targets Rails with Tailwind; if it needs either, take its markup and Stimulus controller pattern into the ui's own components instead of pulling in Rails or Tailwind, and say what you did and why in the log. Filtering (the search box's `source:` and `status:` tokens) still works and opens the groups that match.
- Hovering a package's name shows its description in a tooltip (and the native `title` as a fallback).
- A Categories column: the package's `categories:` from package.yml (e.g. `pde`, `pdt`, `ai`), as small badges; filterable as `category:<name>`.

## Done when

- The ui's specs pass (with the new ones), core's full suite passes once, stack's and anfs-dev's suites that check manifests pass, and `help-log.md` beside this file says what was built, with screenshots or a description of each change for the person to check in the browser, and the by-hand steps (rebuild and restart the ui container).
