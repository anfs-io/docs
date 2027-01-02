---
type: item
id: iqeh24g5mk
title: "A Feeds page in the ui: a tab per feed, search across fields, the usual table"
kind: plan
state: ready
unit_id: 6ee2b9sfi6
name: giant
created_at: "2027-01-02T20:00:51+08:00"
blocked_by_ids: [nz6w7f3k91, anfs-bk802]
generated: {by: claude, at: "2027-01-02T20:00:51+08:00"}
---

# A Feeds page in the ui: a tab per feed, search across fields, the usual table

## What

The person, 2027-01-02: once the feeds for models and skills are in, a **Feeds** page in the ui's rail, with a tab per feed: models (models-dev), mlx (huggingface-mlx), skills (skills-sh, herring anfs-bk802). Each tab: a search box over several of the feed's fields at once, and the usual list table (Views::ListTable, the anfs-ui-page skill's parts): sortable columns, results filtered by the search, paginated.

CLI first, then the ui (the space's rule): `anfs feed row list <feed>` (rhino's follow-up, not yet built) with `--search <words>` across the fields the feed's schema marks searchable, `--sort <field>[:desc]`, `--limit`/`--offset` (or a page), `--json`, reading ~/.cache/anfs/feeds.sqlite3 only; its RPC read method with its grant; then the ui plugin on it, calling only that method. The tabs and their columns come from each feed's schema (no per-feed code in the ui). The skills tab fills as searches are made (herring Q1): a search there also calls psm search, which caches the rows, then shows them.

## Done when

`anfs feed row list` with search, sort and paging, tested on fixture feeds; the Feeds page with one tab per installed feed, search across fields, sortable columns and pages, checked in a headless browser on a preview ui; the person tests it end to end in the ui.

## Log

### 2027-01-02

- Built: anfs feed row list and the ui's Feeds page (kernel giant-build, sdk giant-build); checked as below
  - CLI: `anfs feed row list <feed> [--search] [--sort f|-f|f:desc] [--limit] [--offset] [--json]`, read-only on feeds.sqlite3 (`-readonly`), RPC anfs.feed.row.list (read); schema marks `x-anfs-searchable` (a field) and `x-anfs-summary` (the default columns) on model, huggingface-model and skill-listing (its new description searchable too). Measured on the real models.dev rows (10,982, a scratch HOME): the LIKE scan 4-8 ms, the whole command ~0.25 s; no index or FTS5 needed.
  - Tests: feed.bats 20/20, rpc.bats discover 6/6, psm search.bats 11/11, layering/ownership/calls ok, dsm schema validate ok; sdk ruby 107/0 (drift against the job's anfs), model 191 (its report_test error main's); core's ui plugin 27 runs 0 failures, RuboCop clean; the ui suite's 4 fails are main's too (app_test 595, 774; help_contents 58; kinds_test stm).
  - ui: core's plugin's Feeds (rail Toolkit; /admin/feeds, /<org>/feeds, /feeds/<name>), the shared list page, columns from the schema, no per-feed code; any feed `anfs feed list` returns gets a tab (skills-sh once herring Q2 lands).
  - Headless check (Playwright's headless shell, a preview of the job's app on 9367 over the scratch HOME, never the live ui): 1440x900 and 390x844, light and dark: tabs, the search (qwen 8b: 27 of 10982), a header's sort keeping the words, the Next page, the filters folded and back, the phone's Filters sheet and Sort select, the list pane scrolling on its own (the sidebar still), the not-loaded tab's hint, /anfs/feeds; no console errors, no overflow.
- state: draft → ready (human:robertroach)
