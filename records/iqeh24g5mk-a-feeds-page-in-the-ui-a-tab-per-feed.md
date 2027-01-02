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

- state: draft → ready (human:robertroach)
