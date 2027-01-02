---
type: document
kind: review
created_at: "2026-12-16T07:53:24+08:00"
---

# anfs-ui UX review: the critique (anfs-xhlj)

The item (`anfs-xhlj-anfs-ui-ux-review-critique-and-questions.md`) has the top findings, the questions and the structural options. This is the whole critique.

**What was looked at.** The running ui at http://localhost:9292 on 2026-12-16: core/containers/ui 0.9.2 (dev target, core main live), the Items plugin from stack's checkout (chorus 0.14.0; the installed stack/chorus package is 0.10.0). Every page: Overview, Sources, Stacks, Packages, Containers, Images, Machines, Spaces, Repositories, Skills, Events, Activity, Items list (by state and by unit), Board, an item (anfs-skck), Waiting on you, a unit catalog (toolkit-api). At 1440x900 (desktop, DPR 1) and 390x844 (phone, DPR 2, touch), light and dark (`localStorage.theme`, as the ThemeToggle keeps it), the viewport and the full page; then the ? keys list, ⌘K, the S menu, Add filter (F), Tab focus, and a probe of tap targets, page width, input font sizes and the head's tags on the phone. Playwright 1.60 and its Chromium were already in the npx cache; nothing was installed.

**Screenshots.** Not committed (generated, 71 MB; FORMAT.md 1). `/private/tmp/claude-501/s/890545998482/scratchpad/ux-review/shots/`, named `<page>-<desktop|phone>-<light|dark>[-full].png`, and the interaction shots (`items-palette-…`, `items-keys-help-…`, `items-state-menu-…`, `items-add-filter-…`, `containers-focus-…`, `item-lists-…`, `item-timeline-…`). `shoot.js` and `probe.js` beside them make them again: `node shoot.js <dir>` with the ui up. The ones the findings below rest on most: `overview-desktop-light-full.png`, `overview-phone-light.png`, `waiting-phone-light.png`, `items-list-phone-light.png`, `items-board-phone-light.png`, `item-desktop-light.png`, `item-lists-desktop-light.png`, `unit-catalog-desktop-light.png`.

## First impression (two seconds)

- **Desktop.** A clean, calm, neutral admin: good type, consistent tables, one badge style, a sticky nav. But the Overview's first line is about the bus, then nine tiles of equal weight; nothing says what to do. The eye goes to the biggest numbers (82 packages, 32 repositories), which are the least useful.
- **Phone.** The nav shows anfs, Sources, Stacks, Packages, Containers; the rest is off-screen. A tile grid two wide, each tile 130 px tall for three words. Items pages start with three rows of keyboard buttons.
- **Dark.** Good: every surface, badge and bar reads; the status colours are brighter and work. No change needed beyond the shared findings.

## Kept as they are (good)

One status language through `Views::Badge` (rule 4 of ruby-ui, held on every page and the plugin); the keyboard layer (J/K, Enter, /, ?, Esc, data-key) and its ? list; filters in the URL (`?q=` on kinds, `?state=…` on Items); kind tables turning into cards under 700 px with a Sort select; local times through `Intl`; help popovers on the browser's `popover`; tabular numbers on counts; visible focus (`focus-visible` outline on headers and buttons); dark mode chosen or the system's, set before paint; Turbo morph keeping the scroll.

## The critique

Most severe first. Severity as the ux-design checklist: P0 blocks the task, P1 slows or confuses the main task, P2 inconsistency or polish, P3 nice to have.

| Sev | Where | Now | Change to | Why |
| --- | --- | --- | --- | --- |
| P0 | Items, all pages | 500: `undefined method 'areas?' for module ChorusUi` (views/items.rb:350); chorus 0.14 added it in `ui/lib/chorus_ui.rb`, which the dev reloader does not watch. Fixed for now by `pcm down ui && pcm up ui` | Reload a plugin's `lib/` with its `views/` in development (rack-unreloader's list), or catch a plugin page's error and say "the plugin changed: pcm down ui && pcm up ui" | The phone's one page (Waiting on you) was down; the person was told nothing |
| P1 | Nav, phone | One bar 1166 px wide in 390 px, `overflow-x: auto`, no fade or arrow; Items, Waiting on you, Events, Activity, theme off-screen | A bottom tab bar of four places (item S1-B); the top bar keeps the brand and the theme | The most used page on the phone is unreachable without knowing to swipe the bar |
| P1 | Waiting on you | The needs line is the paragraph's first line only (`needs_line`): anfs-kk68 "…(or say which host has the docs)," | The whole paragraph after `**Needs the person:**` (to the blank line), clamped to 4 lines with "more" | The ask is the page's content; cutting it mid-sentence loses the choice being asked |
| P1 | Markdown (`Views::Markdown`, kramdown input) | A list straight after a line is run into the paragraph (anfs-skck Spec: "…: - list …; - board …"); a code span broken by a hard wrap shows its backticks (anfs-skck Log: "`–space `"); `--` becomes an en dash | `kramdown-parser-gfm` (input `GFM`, `hard_wrap: false`), so a list needs no blank line and spans join; it is one pure-Ruby gem beside kramdown (decision (d)'s kind) | Items are written hard-wrapped at ~100 columns: nearly every long item misrenders somewhere |
| P1 | Overview | Nine equal tiles (counts and coloured status words) and a source × kind matrix; 6 waiting, 30 outdated, 2 unpushed, 1 dirty, 1 missing are found by reading | "Needs you" first: waiting, broken, behind, each a line linking to the filtered list; counts per kind as one compact row; the matrix on a System page (item S2-B) | Task 2 ("anything for me?") takes reading every tile; the answer should take two seconds |
| P1 | Items list, phone | A 7-column table, page 661 px wide (the whole page scrolls sideways), titles squeezed to ~40% | Two-line rows: id, state, unit, mark on the first; the title on the second; no table on touch | The kinds already do this; Items does not |
| P1 | Board, phone | 4 columns stacked: Draft (92) before Ready, 17,800 px | One column at a time (a segmented control, Ready first), or no Board on the phone | Nobody scrolls 92 drafts to reach Ready |
| P1 | Items toolbar | Five buttons (Set state, Set priority, Commands, Copy the id, Copy the branch name) always shown, "Select an item (J/K)" first; three rows on the phone, before any item | Desktop: a selection bar that appears with a selection (Linear's); ? lists the keys. Touch: no toolbar; the item page has a ⋯ menu | Five secondary actions compete with the content; on touch J/K and ⌘ do not exist |
| P1 | Items list, desktop | 307 rows (164 done), one 10,000 px page; 19 s to the first paint of the list (cold read, measured); priority "–" on almost every row | Default filter: not done or dropped, "done this week" folded at the bottom; the priority column only when an item in view has one | Done items are history; the default view should be the work |
| P1 | Unit catalog (`/items/units/<unit>`) | Red Alert "chorus did not answer: refused: chorus features is not in its package's meta.rpc" | Say what to do: "This page needs chorus 0.14: ppm upgrade stack/chorus"; or the plugin hides links to pages its installed tool cannot serve | A refusal in the tool's words is not an instruction (checklist: errors say how to fix) |
| P1 | Items writes on a remote viewer | Kind pages hide their actions when `may_act?` is false; Items shows Set state, Set priority, ⌘K's writes, which answer 403 from the phone (unless tailscale serve makes it loopback) | Hide the writes, and say "read-only from this device", when the viewer may not act | Buttons that fail are worse than none |
| P1 | Item page | The whole article has a 2 px green outline (it is `aria-selected` for the keys layer, styled as the selected row) | No visible selection on the item page; the selection style an accent, not success green | It reads as "valid" or "focused", and doubles the border |
| P2 | Contrast, light | `--muted` #75777c on `--bg` #f6f6f4 is 4.14:1 (on white 4.48:1): "Last changed", tab labels, counts, "Select an item", table headers | #6b6d72 (about 4.9:1 on #f6f6f4) | WCAG AA 4.5:1 for small text; dark mode passes (4.9-5.5:1) |
| P2 | Inputs, phone | Filter, search, Project and Sort selects at 13-14 px | 16 px on `(pointer: coarse)` | iOS Safari zooms the page on focusing an input under 16 px |
| P2 | Tap targets, phone | Nav links 32 px, tabs 28 px, toolbar 28 px, Overview legend links 15 px, sort select 30 px (probe: 76 of 77 interactive elements on the Overview under 44 px tall) | 44 px on coarse pointers (padding, not font) | Apple HIG and the skill's mobile rule |
| P2 | Web app on the home screen | No `manifest`, `apple-touch-icon`, `theme-color`, `env(safe-area-inset-*)` | A manifest (standalone), a 180 px icon, `theme-color` per scheme, safe-area padding on the nav and the bottom bar | A generic icon, a white status bar in dark mode, content under the home indicator |
| P2 | Status colour | Green for running and also for clean, installed, ok, built, a ready item and merged; red, amber, green as text in tiles; almost every value a badge | Green only for alive or good-and-notable; normal states as plain muted text; a badge only for what needs attention (outdated, dirty, failed, needs you) | When everything is coloured, colour says nothing (the skill: colour has roles) |
| P2 | Accent | `--color-primary` is the text colour; selection is `--good`; current nav is a grey fill | One accent (indigo or blue) for selection, focus ring, links, the current page | Selection and success are different things |
| P2 | Kind pages | 16 of 17 containers "not created" at the running one's weight; 7 spaces not installed; 17 repositories not installed; 28 available packages | Present first; the absent behind "show all N" (in the URL); the heading "1 of 17" | The rows that exist are the ones you act on |
| P2 | Packages | Every source group closed in a fresh browser; 30 outdated behind six clicks | Open the groups with something to do (outdated, gone) by default; remember the person's choice as now | The useful rows are hidden by default |
| P2 | Markdown tables, phone | A table in an item widens the page (anfs-skck's "Design" table: page 485 px) | Wrap `.markdown table` in its own scroll box (`display: block; overflow-x: auto`) | The page should never scroll sideways |
| P2 | Events and Activity | Two nav entries for "what happened"; Activity is empty after every restart (it was today) | One Activity page with Commands and Events tabs; keep jobs on disk | Fewer places; a history that survives |
| P2 | Page heads | The command beside every title (`ppm list --json`), "Last changed 07:39:57 AM" under every table, the bus URL on the Overview | The command in the "?" help, the time as the title's tooltip, the bus as a dot (words when down) | Developer detail in the place of the glance |
| P2 | Board cards | "id – kind" with "–" for no priority; every Done card has a "merged" badge | No priority mark when none; no progress badge in Done | Repeated marks are noise |
| P2 | Item timeline | Every commit with its own "merged" badge (11 identical) | "11 commits, all merged", opened on a click; a badge only on "not merged" | The exception is the information |
| P2 | Item page, phone | Header, project select, tabs and three rows of toolbar before the title; facts as a two-column list | Title first; facts folded under it ("Properties"); the toolbar in a ⋯ menu | The title should be in the first screen |
| P2 | Waiting on you | Cards have id, state, unit; no age or project; "The inbox" heading shown when empty | Sort by how long it has waited (or priority), show "3 days", hide an empty inbox's heading (one line: "nothing in the inbox") | Waiting is a queue: age is its order |
| P3 | Item page | The needs paragraph twice: the amber box under the title (`needs_line`) and the body's own `**Needs the person:**` paragraph right after the facts | Show the box, and leave the body's paragraph out (or the reverse) | Seen on this item at 390 px |
| P3 | Theme toggle | Two states; once chosen, "the system's" cannot be chosen again | Light, dark, system | Small |
| P3 | Overview | No `h1`; no skip link anywhere | An h1 (visually hidden is fine), a skip link to `main` | Screen readers, keyboard |
| P3 | Items head | The Project select is the first control though there are one or two projects | Move it to the right, or into ⌘K | Rarely changed |
| P3 | Group by | "state unit" as plain words | A segmented control, as the tabs | Looks like text, not a choice |
| P3 | Touch | No `touch-action: manipulation`, no `-webkit-tap-highlight-color` | Both, on `html` | web-design-guidelines, Touch |
| P3 | Placeholders | "Filter, e.g. source:stack status:dirty" | End with "…" | web-design-guidelines, Typography |
| P3 | Bars | The "mute" segment #b4b6ba on white is 2.0:1 | A darker grey (3:1 for UI parts) | WCAG 1.4.11 |

**Top 3 fixes:** 1) the phone's navigation and Waiting on you (the bottom bar, the whole needs paragraph, GFM Markdown): the person's daily phone page; 2) the Overview as "needs you" first; 3) the Items list's default (the work, not the history) and its phone rows.

## Code-level (web-design-guidelines)

Over `core/containers/ui/views/*.rb`, `public/app.css`, `public/*.js`, and `stack/packages/chorus/ui/{views/items.rb,public/*}`. Terse; line numbers as of core 5de32be and stack f69a6c3.

```
## core/containers/ui/views/layout.rb
layout.rb:33 - head: no <meta name="theme-color">, no <link rel="manifest">, no apple-touch-icon
layout.rb:54 - no skip link to <main>
layout.rb:68 - nav overflow-x-auto: no affordance that it scrolls (phone)

## core/containers/ui/public/app.css
app.css:7 - --muted light #75777c on --bg 4.14:1 (< 4.5)
app.css:11 - --mute #b4b6ba (bar segment) 2.0:1 on white (< 3:1 for UI parts)
app.css:73 - .sort-control select: font 14px inherited (13px label): < 16px on iOS zooms
app.css:257 - [data-keys-row][aria-selected] outline uses --good (success colour as selection)
app.css:281 - .markdown table: no own scroll container: page overflow on phone
app.css - no prefers-reduced-motion (transitions: chevron .15s, card border .15s; small)
app.css - no touch-action: manipulation / -webkit-tap-highlight-color
app.css - no env(safe-area-inset-*) for the installed web app

## core/containers/ui/views/markdown.rb
markdown.rb:32 - input: "kramdown": lists need a blank line, code spans break on hard wraps; GFM parser
markdown.rb:32 - smart typography turns "--" in prose into an en dash (and in a broken code span)

## core/containers/ui/views/panel.rb
panel.rb:260 - placeholder "Filter, e.g. …" → end with "…"

## core/containers/ui/assets/app.tailwind.css
app.tailwind.css:36 - --color-primary: var(--text): no accent; selection and focus have no role colour

## stack/packages/chorus/ui/views/items.rb
items.rb:143 - toolbar always rendered; on touch its keys do not exist; render on selection / not on coarse pointers
items.rb:163 - menus and ⌘K writes rendered regardless of may_act? (403 from a remote viewer)
items.rb:494 - Item article aria_selected: "true" → styled as a selected row (green outline)
items.rb:754 - Waiting card: needs_line is the first line only; render the whole paragraph (show --json sections, or a needs_text in list --json)
items.rb:377 - List: a <table> with 7 columns, no phone layout (page 661px wide at 390)

## stack/packages/chorus/ui/public/plugin.css
plugin.css:53 - .items-board: 1 column under 900px stacks 4 columns (Draft first)
plugin.css:10 - .items-list td: 5px padding: 28-30px rows on touch
```

## How this item renders on the phone

Checked after it was written, on the running ui at 390x844, light and dark (`xhlj-waiting-phone-*.png`, `xhlj-item-phone-*-full.png`, `xhlj-item-questions-phone-*.png`, `xhlj-item-options-phone-*.png`, `xhlj-item-mock-phone-*.png` in the screenshots directory). It reads well: the card on Waiting on you carries the whole ask, the page is 390 px wide (no sideways scroll), the questions read as numbered bold leads, the mockups fit their box, dark mode is as legible as light. Three things the findings above already cover show on it: the toolbar's three rows and the project select come before the title, the article has the green outline, and the ask appears twice (the box and the body's paragraph: the P3 row above). The questions start about eight screens down; the ask's first line says where they are. The item avoids what the findings above describe: its `**Needs the person:**` paragraph is one line (Waiting shows the first line only), every list has a blank line before it, no code span crosses a line break, the questions are paragraphs (no table: a table would widen the page), and the mockups are at most 40 columns, inside the code block's own scroll.
