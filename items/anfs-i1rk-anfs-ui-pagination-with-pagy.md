---
type: item
id: anfs-i1rk
title: "anfs-ui: pagination with pagy"
kind: plan
state: done
unit_id: toolkit-api
created_at: "2026-12-16T09:05:17+08:00"
closed_at: "2026-12-16T09:05:18+08:00"
generated: {by: claude-code, at: "2026-12-16T08:43:56+08:00"}
---

# anfs-ui: pagination with pagy

**Asked:** (the person, 2026-12-16) "Does the UI use the pagy gem? If not, it should." It did not: anfs-ui had no pagination; long lists were whole pages, the absent rows of a kind hidden behind "Show all N" (anfs-xhlj), and Items' cost was met by a background-refreshed cache (anfs-xhlj).

## Spec

- **pagy** (the current release, 43.x) in core/containers/ui's Gemfile, Gemfile.lock made in the dev image. Its Rack-free path (`Pagy::Method` with the request as a Hash, `Pagy::Offset` over an array), not the Rails helpers; pagy does the maths (page, count, series, links that keep the query), never the HTML.
- **One component**: `Anfs::Pager` (the maths) and `Views::Pager`, drawn with ruby_ui's `Pagination`, `PaginationContent`, `PaginationItem` (loaded from the gem by lib/anfs/ruby_ui.rb, as every component). The range ("51–100 of 307 items"), Previous, the page numbers, Next; "Page 2 of 7" on a phone; 44 px targets on touch; links reachable by Tab, `[` and `]` for Previous and Next. Nothing when a list fits one page; a page past the last says so and links the last.
- **The query string**: `?page=`, `?per=` (1-200, default 50), kept beside the page's filter params in every link; a changed filter starts at page 1.
- **Where**: every kind's page (Packages etc.), Events and Commands (Activity), the Items list. Items: the filtered list is paged in its grouped order (Active, Ready, Draft, or by unit or area; done and dropped when a state filter shows them), the groups within the page, each header counting the whole group, "continued" when it began on the page before. The board is not paged.
- **Server-side paging** where the source can: `chorus list` and `anfs events ls` have no limit or offset; measure whether one would help, and note it as an item rather than change chorus here.
- **Tests**: specs for the component and each paged page (page 2's rows, params kept, a page past the last), ui rspec, RuboCop, node tests, the plugin's `bin/plugin-spec`; screenshots at 1440 and 390.

## Log

### 2026-12-16

- state: ready → done (claude-code)
- Built (claude-code), in one slice per repo:
  - core 0f79d46, core/ui 0.11.0: pagy 43.8.9 (`Pagy::Method` on a module, `pagy(:offset, rows, request: {base_url:, path:, params:}, limit: 50, client_limit: 200, page_key: "page", limit_key: "per", querify:)`; the series through `data_hash(data_keys: [:series])`, links through `page_url`), `Anfs::Pager` and `Views::Pager` on ruby_ui's Pagination. Paged: every kind's page, Events (the in-memory log now keeps 500), Commands (200). A kind's filter and Show all became the server's (applied before the paging: each word in a row's text or its tokens); typing hides the page's rows at once and fetches the page again after 300 ms (a Turbo morph, the field keeps the focus); the count and Show all are the server's. The event stream renders the page it was opened with (the layout puts `q all page per` on its address; its id names the query so a morph reconnects it), and a row's action answers with its page (`back=`). Sorting by a header sorts the page shown.
  - stack 2d0d4c5, chorus 0.17.0 (after main's 0.16.0): the Items list paged as the spec says; `per` kept by the filters' links and the bar's form; the history (done this week, the link to all) after the last page.
  - **Groups and pages**: the filtered result is paged, in its grouped order; the groups are within the page.
  - **Server-side paging**: none possible without chorus changes, and none would help as chorus is: `chorus list` 2.25 s whole, 1.95 s filtered (reading every item and git's log is the cost), and the bar's counts and the groups need every item. Noted as anfs-q196. Cold (after a restart): `/items` 4.8 s before, 3.2-5.3 s after (chorus's read; noisy), an item 2.0 s both; `/items`' HTML 359 KB to 178 KB, a warm `/items` about 25 ms to 17 ms; Packages 121 KB to 86 KB.
  - Tests: ui rspec 187 examples, 0 failures (8 pending: nats-server, node, AGENTS.md absent in the image), RuboCop clean, node 24 passing; the plugin (`bin/plugin-spec`) 38 examples, 0 failures, RuboCop clean, its node tests passing.
  - Screenshots (not committed, generated): `/private/tmp/claude-501/s/890545998482/scratchpad/ui-pagy/shots/` (`items-p1`, `items-p2`, `items-draft-per20-p2`, `items-beyond`, `packages-p1`, `packages-p2`, `events-p1`, `activity`, desktop 1440 and phone 390, light and dark, `-full` too), `shoot.js` beside them. Probed: the phone's Previous and Next 44x44, `]` goes to page 2, typing `core` on Packages page 2 fetches `?all=1&q=core` (14 of 83, the focus kept), Hide the absent fetches without `all`.
  - Live: `pcm build ui && pcm up ui` (core/ui 0.11.0); every page answers 200 on :9292.
- Left: without JS, Show all does nothing (it never did); the stack/chorus package installed is not upgraded (the ui mounts the plugin from the stack checkout).
