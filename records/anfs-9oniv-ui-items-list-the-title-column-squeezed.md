---
type: item
id: anfs-9oniv
title: "ui items list: the Title column squeezed to a character or a few at desktop widths"
kind: bug
state: done
unit_id: 8mw2aomzbf
repo_names: [kernel, sdk]
name: dimple
created_at: "2026-12-26T23:59:30+08:00"
closed_at: "2026-12-27T00:12:00+08:00"
generated: {by: claude-code, at: "2026-12-26T23:59:22+08:00"}
---

# ui items list: the Title column squeezed to a character or a few at desktop widths

On the ui's items list (`/anfs/items`, wim's ui plugin) the Title column is squeezed to a few
characters at a desktop width, and to about one at 1280.

## Cause

`Views::ListTable` (anfs-ui-kit) lays its table out `table-fixed`, and wim's list gave every
column but Title a fixed width: 800 px in all (ID `w-44` since 5aaee1ee, the alias beside the
id). Beside the rail and the filters the list's pane is 874 px at 1440, so Title got 74 px
(about 714 px at 1280: nothing). The same widths were in dsm's plugin before the split
(anfs-rp3dk): it predates it. The kit had no way to say "this column takes the rest, the others
their content's width".

## Decisions

**Decided:** (dimple Q1, the person, 2026-12-27) Waiting on, the column the person acts on, is one
of the last to hide. As the list narrows the columns hide in this order: Kind, then Updated, then
Unit, then Waiting on; ID, Title, State and Priority stay.

## Log

### 2026-12-27

- fixed (dimple Q1): kernel 6274d77b, wim's list hides Kind below a 64rem list, Updated below 56rem, Unit below 48rem, Waiting on below 42rem; ID, Title, State, Priority stay (no ui-kit change: a column's width: already carries its hide). Tests: wim's plugin tests 109 runs, 0 failures (the new one fails before); ownership, layering, calls pass. Headless (Playwright's headless shell) after anfs ui restart, 200: 1440 filters open (876 px list) Waiting on shown, Kind and Updated hidden, Title 270; 1440 folded all columns; 1280 (716) also Unit hidden; 1024 (460) also Waiting on hidden, Title 109; 390 the phone's rows. Screenshots /private/tmp/claude-501/s/890545998482/scratchpad/title-col/order-*.png. Coordinator's agent.
- state: draft → done (claude-code)
- fixed: sdk b83820c (ui-kit: a Column's main: takes the free width, the others their content's; the box a container), kernel fdd056cb (ui, fleet-ui: the ui-kit vendored again), d944c489 (wim's list: Title main, columns hide by the list's width)
  - Predates the split: dsm's plugin at kernel 7e082e14 had the same widths (the id's w-44 since 5aaee1ee, 2026-12-25).
  - Tests: ui-kit test/views/list_table_test.rb (4 runs, 0 failures; fails before: no main:), wim's plugin tests 108 runs, 0 failures (the new one fails before); tests/ownership.sh, layering.sh, calls.sh pass. Run on the host's ruby (no podman), nats stubbed.
  - Headless (Playwright's chromium headless shell) on the live ui after `anfs ui restart`: Title 74 px before at 1440, 0 at 1280 and 1024; after 281 at 1440 (386 with the filters folded, every column), 239 at 1280, 195 at 1024, 123 at 768; the phone's rows (390) as they were; no page errors. Screenshots: /private/tmp/claude-501/s/890545998482/scratchpad/title-col/before-*.png, /private/tmp/claude-501/s/890545998482/scratchpad/title-col/after-*.png.
  - Other lists (Spaces, Skills, Events, dsm's, agm's) keep the fixed layout until they declare a main column.
  - Coordinator's agent, 2026-12-27.
