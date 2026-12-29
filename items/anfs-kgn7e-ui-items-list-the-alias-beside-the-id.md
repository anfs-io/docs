---
type: item
id: anfs-kgn7e
title: "ui Items list: the alias beside the id, and the search matches it"
kind: task
state: done
name: lemur
created_at: "2026-12-25T19:01:10+08:00"
closed_at: "2026-12-25T19:09:16+08:00"
generated: {by: claude-code, at: "2026-12-25T19:01:03+08:00"}
---

# ui Items list: the alias beside the id, and the search matches it

The ui's Items list shows each item's alias (anfs-w6ker) beside its id, and its search (`q`)
matches the alias as well as the id and title. Closed items with no alias show nothing.

## Tasks

- [x] The List's row: the alias beside the id, compact at 390 px
- [x] The words filter (`DsmUi::Filters#text`) over the alias too; the search box says so
- [x] The other places an item's id shows (Board, Waiting, the item page's lists): the alias where it is one line
- [x] Tests (the plugin's Minitest), RuboCop, the headless check

## Log

### 2026-12-25

- state: draft → done (claude-code)

- 2026-12-25: kernel 5aaee1ee. The List's row: the alias after the id (`id` column w-28 → w-44, which fits the
  widest real pair, a five-letter id and a ten-letter alias; a closed item with none shows nothing). The
  Board's and Waiting's cards: the alias beside the id. `DsmUi::Filters#text` over id, alias and title;
  the box says "Search id, alias or title…". Tests: the dsm plugin's Minitest (`items_test.rb`'s
  `DsmItemsAliasTest`; `fixtures/list.json` given dsm list's alias and aliases), 134 runs 0 failures,
  RuboCop clean. Headless (Playwright's headless shell, a trial ui over the fixtures on :9399): the list
  at 1440 and 390, light and dark, the alias on the id's line inside its cell, no page overflow; typing
  "walrus" in the search finds its one item; the board's cards; no console errors.
- Not changed (no alias in what they read, so not one line): the item page's After / Blocked by / Blocks
  links and the board's "Waits on" (ids only), the graph's nodes (`dsm graph show` rows carry no alias),
  the Questions list (`dsm question list` rows), References (show's refs). The global search (Search tab)
  is dsm search's FTS, which already indexes aliases. Each would need the alias in its tool's rows, or a
  lookup from the list.
