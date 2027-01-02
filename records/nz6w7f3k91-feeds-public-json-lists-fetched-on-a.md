---
type: item
id: nz6w7f3k91
title: "Feeds: public JSON lists fetched on a schedule into one machine SQLite database"
kind: plan
state: draft
unit_id: 6ee2b9sfi6
name: rhino
created_at: "2027-01-02T18:16:23+08:00"
generated: {by: claude, at: "2027-01-02T18:16:23+08:00"}
---

# Feeds: public JSON lists fetched on a schedule into one machine SQLite database

## What

The person, 2027-01-02 (basin 99da0b2c6m Q15): a reusable library function that fetches a public JSON list on a schedule (conditional on its ETag) and loads it into SQLite in the same step; one database per machine, a table per thing cached, not a database each. First users: models.dev (the model catalog for roles' `model:`), then Hugging Face's models (for local MLX models, searched in our own app, not oMLX's interface, once oMLX runs on Sapphire), then oMLX's own list.

## Measured 2027-01-02 (anonymous GETs, no key)

- models.dev `https://models.dev/api.json`: 7.6 MB (0.8 MB gzipped), 330 providers, ~11,000 models; one document; strong ETag, `cache-control: max-age=0, must-revalidate`; a jq lookup 0.1 s.
- Hugging Face `https://huggingface.co/api/models?author=mlx-community&limit=1000`: JSON array, 1.1 MB a page of 1000, cursor pagination in the `Link` header (rel next), weak ETag per page; mlx-community has 6,053 models (7 pages, ~7 s); `library=mlx` also filters. Fields: id, author, downloads, likes, trendingScore, tags (mlx, quantization, base_model:..., pipeline), pipeline_tag, library_name, createdAt, lastModified, gated, private, sha, siblings. Sizes need `expand[]` or a per-model call.

## Shape (proposed, not decided)

- A feed is declared by the package that uses it (agm: models.dev; a future mlx package: Hugging Face): URL, pagination (none, or Link-header cursor), schedule (default the updater's ANFS_UPDATE_CACHE_DURATION), and the mapping of JSON to rows (a jq program giving one object per row) with the table's columns.
- Core does the rest: fetch with If-None-Match, follow pages, map, load into its table in one transaction (the old rows stay until the new load commits), record the ETag and time; offline, the last load stands.
- One database on the machine, a cache (derived, rebuildable), its path from the paths register; a table per feed, named for it.
- Commands (names for the person): `anfs feed list|show|refresh [<feed>]`; readers query the table (agm model list, the ui's pickers).

## Log

### 2027-01-02

- rhino-refresh (kernel 05682847, a9bd1532, b681250d; not merged): the mlx feed's URL, the row check in jq, feed validate by directory
  - huggingface-mlx: library=mlx is ignored by the Hub's API (the whole Hub, >100 pages; the cursor did not loop); filter=mlx is the tag, 35,787 models in 36 pages, and expand[] brings author, lastModified, gated. Live in a temp HOME: 35,787 rows in 35 s.
  - the row check in one jq pass (lib/anfs/schema.sh anfs_schema_check_json: anfs_schema_check's subset, words and order, for JSON): models-dev 60 s to 4.3 s wall, 10,980 rows, the check 2.1 s.
  - feed validate takes a feed's directory: the pre-commit hook passes one, and every commit touching feeds/ failed.
  - feed.bats 21/21, schema.bats 11/11.
- feeds landed
  - landed 2027-01-02: kernel cec24ed8 (the feeds paths-register entry, machine scope; roots.sh takes a file as a root), dfd0e1ee (anfs feed list|show|refresh|create|remove|path|cd|validate, feed-fetch.sh's helpers, schemas anfs/model and anfs/huggingface-model, feeds models-dev and huggingface-mlx, routines/feeds every 1d), 6a5827a6 (rpc.bats: anfs.feed.validate among the validate methods); pushed. feed.bats 14/14; a live models-dev refresh in a temp HOME: 10,982 rows from 330 providers in 62.5 s (the row check ~4 ms a row). Open for the person: the row check's speed (accept for a daily routine, or a jq pass), the schemas kind moving into core when dsm merges, anfs feed row list <feed> --json as the sdk/ui stage's reader.
- built on kernel branch rhino-build (cec24ed8, dfd0e1ee; not merged): anfs feed list|show|refresh|create|remove|path|cd|validate, ~/.cache/anfs/feeds.sqlite3 (paths register feeds), schemas anfs/model and anfs/huggingface-model, feeds models-dev and huggingface-mlx, routines/feeds; feed.bats 14/14; live models-dev: 10,982 rows, 330 providers, 62 s (row checks by lib/anfs/schema.sh are nearly all of it)
- the cache's paths show the scope
  - The person, 2027-01-02: the cache's paths show each database's scope, as config/, share/ and state/ do: the root of ~/.cache/anfs is the machine (feeds.sqlite3, beside images/ and isos/), organizations/<org>/ an organisation (stores.sqlite3), tools/<tool>/ a tool's own. One name at every scope: an organisation's own feeds later are organizations/<org>/feeds.sqlite3. Both go in the paths register.
- feeds a resource kind with create and remove
  - The person, 2027-01-02: feeds are a resource kind: `anfs feed create|remove` writes a feed's record (its URL and what kind of thing it is: models for agents, MLX models), anfs ships a couple; `anfs feed refresh` goes through each, creates and updates its table; agm only references a feed by name and knows nothing of fetching. An organisation has feeds of its own too: the news idea almond (anfs-pu32), curated to its interests (healthcare...), works the same way: the feed is the wrapper giving one interface, today only getting one URL.
