---
type: item
id: anfs-xhlj
title: "anfs-ui UX review: critique and questions for the person"
kind: plan
state: done
unit_id: toolkit-api
priority: 1
repo_names: [kernel, extensions]
created_at: "2026-12-16T07:53:24+08:00"
closed_at: "2026-12-16T08:36:30+08:00"
generated: {by: claude-code, at: "2026-12-16T07:49:59+08:00"}
---

# anfs-ui UX review: critique and questions for the person

**Decided:** (the person, 2026-12-16) accept all recommendations: every question's **Recommended:** answer (1-20), and the structural options S1 B (four places, Home, Work, System, Activity, with a bottom tab bar on the phone), S2 B (needs you first, then a compact row of counts; today's source-by-kind matrix on System), S3 B (Linear-style one-line rows grouped Active, Ready, Draft; the item page body left, properties right) with C's one-item-at-a-time Waiting on you on the phone.

## Spec

A UX review of anfs-ui (core/containers/ui 0.9.2) and its Items plugin (stack/chorus 0.14.0 source, 0.10.0 installed), after anfs-skck's ruby_ui slices (core@cd5727b, core@8a1a354, core@93a538a, stack@1942679, stack@a91d390). Nothing in core or stack was changed. Done with the ux-design, ruby-ui and web-design-guidelines skills: real screenshots of every page at 1440 and 390 wide, light and dark (Playwright, from the copy already in the npx cache; nothing installed), the checklist, and a read of the views.

The full critique (a table, P0 to P3, with the code-level rules) is the attachment `anfs-xhlj-anfs-ui-ux-review-critique-and-questions.review.md`. This page holds the top findings, the questions and the three structural choices, written to be read on the phone.

The screenshots (144 PNGs, 71 MB) are not committed: they are generated and reproducible, and FORMAT.md 1 commits nothing generated. They are in `/private/tmp/claude-501/s/890545998482/scratchpad/ux-review/shots/` (`<page>-<desktop|phone>-<light|dark>[-full].png`), made by `shoot.js` beside them; a scratchpad is cleared by a reboot, so run it again to see them.

## Top findings

The ui works and is consistent: one badge language, the keyboard layer, the URL as the view, local times, help popovers, a good dark mode, kind tables that become cards on a phone. What it lacks is a point of view: every page answers "what exists", none "what needs me", and the phone gets the desktop's pages shrunk.

1. **P0, Items down.** Every Items page (Waiting on you too) answered 500 this morning: chorus 0.14's `ChorusUi.areas?` is in the plugin's `lib/`, which development does not reload. Restarted the ui (`pcm down ui && pcm up ui`) to review it. A plugin's lib should reload as its views do, or the error page should say the restart.
2. **P1, the phone cannot reach Waiting on you.** The nav is one bar 1166 px wide on a 390 px screen; Items, Waiting on you, Events, Activity and the theme switch are off the right edge, with nothing showing that it scrolls.
3. **P1, Waiting on you cuts the ask.** It shows only the first line of the `**Needs the person:**` paragraph: anfs-kk68 ends at "…which host has the docs)," and loses "and choose: (c)…".
4. **P1, Markdown misrenders items.** Kramdown's own syntax, not GFM: a list right after a line runs into the paragraph ("…: - list …; - board …" on anfs-skck), a code span across a line break shows its backticks, and a table widens the whole page on a phone. Items are hard-wrapped, so this is common.
5. **P1, Overview is an inventory.** 6 waiting on you, 30 outdated packages, 2 unpushed sources, 1 dirty, 1 missing repository sit as coloured words in nine equal tiles, under a line about the bus.
6. **P1, Items on the phone.** The list is a 7-column table (the page 661 px wide); the board stacks 4 columns (Draft's 92 cards before Ready, 17,800 px); five keyboard buttons take three rows before any item, on a device with no keyboard.
7. **P1, Items shows everything.** 307 items, 164 of them done, one 10,000 px page; the first load took 19 s. Priority is "–" on almost every row.
8. **P1, the unit catalog page fails** with "refused: chorus features is not in its package's meta.rpc": stack/chorus is installed at 0.10.0 (`ppm upgrade stack/chorus` fixes it). The page should say that, not the refusal.
9. **P2, contrast and phone basics.** Muted text is 4.1:1 on the page background (AA wants 4.5); inputs are 13-14 px, so iOS zooms on focus; tap targets 28-32 px; no web-app manifest, icon, theme-color or safe-area insets, though it is installed on the home screen.
10. **P2, colour says too much.** Green is "running" and also "clean", "installed", "ok" and a ready item; nearly every value is a badge; there is no accent colour (primary is the text colour), so the selected row and the whole item page are outlined in success green.

## Questions for the person

Reply with the numbers you change; the rest stand as recommended.

**1. Who uses the ui?** **Recommended:** you, alone, for now; later one or two people who don't work in chat (anfs-skck's reason for Items). *Changes:* how much the pages explain (hints, empty states) versus assume, and whether "you" in Waiting on you is one person or an assignee.

**2. What are your top tasks, most frequent first?** **Recommended:** (1) see what waits on you and answer it, (2) see whether something needs doing on this machine (outdated, unpushed, dirty, missing, failed), (3) find an item and read it, (4) start or stop a container or machine. *Changes:* what the Overview shows, the nav's order, and what the phone keeps.

**3. How often, and how long?** **Recommended:** several short glances a day, mostly on the phone; a longer desk session a few times a week. *Changes:* glance pages (counts, one line per thing, problems first) over workbench pages (every column, every row).

**4. What is the phone for?** **Recommended:** read and answer: Waiting on you, an item, the Overview's attention list. Tables, the board and actions stay on the desk. *Changes:* a phone nav of four places (S1), list rows as two-line cards, the board's columns one at a time, the keyboard toolbar gone on touch.

**5. Should the phone run commands (Up, Remove, Push, Set state)?** **Recommended:** not yet; the phone is read-only and says so, instead of showing buttons that answer 403 (Items does today; kind pages already hide theirs). *Changes:* Items hides its writes when the viewer may not act; turning on `ANFS_UI_REMOTE_ACTIONS` later is a security decision of its own.

**6. How dense?** **Recommended:** desktop dense, as Linear: one line per row (about 36 px), several hundred rows usable; phone comfortable (44 px targets, two lines per row). *Changes:* row heights, the toolbar, whether the item page uses two columns.

**7. What must the Overview show at a glance?** **Recommended:** what needs you, in order: waiting on you (count and the first three), what is broken (a failed job, the bus down, a missing repository), what is behind (outdated, unpushed, dirty), each a link to the filtered list; the inventory (counts per kind) after it, smaller. *Changes:* the Overview's layout (S2).

**8. On a kind's page (Packages, Containers…), what first?** **Recommended:** rows needing attention first (outdated, dirty, missing, failed), healthy ones quieter; Packages opens the groups that have something to do. *Changes:* default sort and which accordion groups start open.

**9. Which rows are noise by default?** **Recommended:** the absent ones: 16 not-created containers, 28 available packages, 7 not-installed spaces, 17 not-installed repositories, behind a "show all 17" switch kept in the URL. *Changes:* a default filter per kind; the counts in the heading say "1 of 17".

**10. Which page furniture is noise?** **Recommended:** the command under each title (`ppm list --json`) moves into the "?" help; "Last changed" moves to a tooltip on the title; the bus line becomes a dot in the nav, in words only when the bus is down. *Changes:* each page's head and the Overview's first line.

**11. What should Items show at a glance?** **Recommended:** what is moving and what is next: active, then ready by priority, then draft; needs-you marked; done and dropped hidden, with a "done this week" group closed at the bottom. *Changes:* the list's and the board's default filter (it stays in the URL, so the full list is a link away), and the first load gets much smaller.

**12. Do you use priority?** **Recommended:** not yet (almost every item has none): hide the column when no item in view has one, and show P0-P1 only as a mark. *Changes:* one column fewer; P becomes useful when you start setting it.

**13. What comes first on an item's page?** **Recommended:** the title, then what it needs from you, then the body; the facts (unit, dates, tasks, branch, repos) in a side column on the desk and folded under the title on the phone; the commit list folded to "11 commits, all merged". *Changes:* the item page's layout (S3).

**14. Should you answer a question from the ui?** **Recommended:** yes, as the next step after this review: a reply box on Waiting on you and the item page that writes a Log entry through a new chorus write verb (one commit, the trailer), so "accept all but 3" can be typed on the phone. Until then you answer in chat. *Changes:* a chorus verb (say `chorus reply <id> <text>`) in `meta.rpc`'s writes, and a form on two pages.

**15. Should Waiting on you cover every project?** **Recommended:** yes: what waits on you across anfs and cnfs on one page, each card naming its project; the other Items pages stay one project at a time. *Changes:* one `chorus list --needs person` per project, and the nav's count is the total.

**16. Is Linear the look to aim for?** **Recommended:** Linear's density, keyboard model, list grouping and item layout, on the current neutral palette, with one accent colour (an indigo or blue) for selection, focus, links and the current page; green, amber and red only for status. *Changes:* the `--primary` and selection tokens, and fewer badges (plain text for normal states, a badge only for what needs attention).

**17. Accessibility floor?** **Recommended:** WCAG 2.2 AA. *Changes:* muted text darker in light mode (about #6b6d72), 16 px inputs on touch, 44 px targets on touch, a skip link and an h1 on the Overview.

**18. Installed as a web app on the phone: make it a real one?** **Recommended:** yes: a manifest (name, icons, standalone display), an apple-touch-icon, `theme-color` for light and dark, and safe-area insets. *Changes:* a few static files and head tags; the home-screen icon and status bar look right.

**19. Events and Activity: both in the nav?** **Recommended:** no: one "Activity" page with two tabs, Commands (what you started here) and Events (the bus), since both are "what happened"; and Commands kept across restarts (today a restart empties it). *Changes:* one nav entry fewer; jobs written to disk.

**20. Who else sees it?** **Recommended:** nobody else now; no login, no branding, no print. *Changes:* nothing to build; revisit with anfs-n9lr's tailnet ui.

## Structural choices

The mockups use today's data where it was at hand and are sketches otherwise; each is at most 40 columns wide, for the phone.

### S1. Navigation

**A. One top bar, as now.** Thirteen links in a row. Nothing to learn, and it fits a desk; on a phone most of it is off-screen, and it grows with every plugin.

**B. Four places: Home, Work, System, Activity.** System opens a menu of the nine kinds. On the phone a bottom tab bar with the same four, Waiting's count on Work. Fits a person who glances on the phone and works on the desk; one more click to reach a kind on the desk.

**C. A sidebar, as Linear.** Every page listed down the left, grouped; on the phone a drawer behind a menu button, plus a bottom bar. Room for many plugins; takes 220 px of the desk and is the most to build.

Recommend **B**: few enough pages that a sidebar is more than they need, and the phone gets Waiting on you under the thumb. C when plugins (reports, hosts, news) make System long.

```
Desktop (B)
anfs Home Work 6 System▾ Activity ◐

Phone (B), bottom bar
+------------------------------------+
| ⌂ Home  ✓ Work 6  ▤ System  ↻ Log |
+------------------------------------+
```

### S2. What the Overview is for

**A. Inventory, as now.** A tile per kind and the source matrix. Complete and stable; you have to read nine tiles to find the three things that matter.

**B. Needs you, then the inventory.** First what waits on you, then what is broken, then what is behind, each a line with a link; then one compact row of counts per kind; the matrix moves to System. Answers "anything for me?" in two seconds; on a quiet day it is short (and says "nothing needs you").

**C. Two pages.** Home (B's attention list only) and a System overview (today's page). The clearest split; one more page to keep up.

Recommend **B**, with today's matrix on the System page so nothing is lost.

```
Home (B), phone
Waiting on you  6
 anfs-yanr tag a runtime release
 anfs-dj40 move runtime main…
 anfs-kk68 run the searches…  +3
Broken  1
 repo lgat/… missing       Clone
Behind  33
 30 packages outdated          ›
 2 sources unpushed            ›
 1 source dirty (rjayroach)    ›
---------------------------------
Sources 8  Packages 82  Conts 17
Machines 4  Spaces 12  Repos 32
```

### S3. The Items experience next to Linear

**A. Polish what is there.** Today's table, board and card page, with the fixes above (default filter, phone cards, Markdown, no green outline). Least work; still reads as a table of everything.

**B. Linear's list and item page.** One-line rows (state icon, id, title, unit, needs-you mark, age), grouped Active, Ready, Draft, done folded; the toolbar appears only with a selection; Space opens a side peek on the desk; the item page puts the body left and its properties right; on the phone two-line rows and a full-screen item. The most familiar to someone who knows Linear; more CSS and one Stimulus controller (the peek).

**C. Triage first.** Waiting on you is the home of Items: one card at a time with the ask, the body folded, and Next/Previous (J/K), later a reply box (question 14). Fastest for answering; the list and board become secondary.

Recommend **B for the list and the item page, with C's one-at-a-time view as Waiting on you on the phone.**

```
List (B), desktop, narrowed here
Active 2
 ◐ ox8c Guard against syncing…  r-a
Ready 51
 ○ 2erw anfs report list shows… r-a
 ○ yanr anfsd's report sink… ●you r-a
Draft 92                          ▸
Done this week 23                 ▸

Item (B), phone
anfs-yanr · ready · remote-agents
anfsd's report sink still writes
BACKLOG.md (format 1) into docs
┃ Needs you: tag a runtime release
┃ (CHANGELOG's Unreleased: …)
[ Reply ]           Properties ▸
---------------------------------
Spec …
```

## Plan

1. The person answers the questions and picks S1-S3 (this item's `needs`).
2. The fixes no answer changes, first: the plugin lib reload (or the restart message), Waiting's whole needs paragraph, GFM Markdown with tables in their own scroll box, the catalog's "upgrade chorus" message, contrast, 16 px inputs, 44 px targets, the manifest, no outline on the item page, Items' writes hidden from a viewer who may not act.
3. Then the answers, as slices like anfs-skck's: the navigation, the Overview, the Items list and item page, the phone layouts; each checked again with screenshots at both widths and both themes.

## Tasks

- [x] T001 Screenshots of every page, desktop and phone, light and dark; the critique (the attachment)
- [x] T002 The person's answers and choices
- [x] T003 [P] The fixes no answer changes (Plan 2)
- [x] T004 The structural slices (Plan 3), after T002

## Log

### 2026-12-16

- state: ready → done (claude-code)
- state: draft → ready (claude-code)
- The review, from screenshots of the running ui (core/ui 0.9.2, stack/chorus plugin from the stack checkout) and the views. Restarted the ui once (`pcm down ui && pcm up ui`) because every Items page answered 500; no code changed. This page itself was checked on Waiting on you at 390 px, light and dark (the attachment's last section).
- Built, all recommendations as decided, in two slices (claude-code):
  - core e9141b8, core/ui 0.10.0: four places (Home, Work, System, Activity; a tab bar on the phone), Home is what needs you (the plugins' `attention`, Broken, Behind, then the counts), the kind matrix moved to System; GFM Markdown (kramdown-parser-gfm) with tables in their own scroll box; a plugin's lib/ reloads in development and a failing plugin page names the restart or rebuild; plugin reads served stale while read again (a cold /items 4.6 s, then about 20 ms); contrast at 4.5:1 or more, an accent colour, 16 px inputs and 44 px targets on touch, a web-app manifest, icons and theme-color; absent rows hidden behind Show all; a status is quiet text unless it needs attention.
  - stack 4c6ba59, chorus 0.15.0: Items is one line per item grouped Active, Ready, Draft, done left out (this week's folded, all a link away); the board Active first, one column at a time on the phone; the item page body left and properties right, the whole ask once, commits folded; Waiting on you every project's, the longest waiting first, the whole ask, one at a time on the phone; writes only for a viewer who may act; needs_line is the whole needs paragraph.
  - Tests: ui rspec 169 examples, 0 failures, RuboCop clean, node 19 passing; the plugin's specs 34 examples, 0 failures, RuboCop clean, its node tests passing; chorus's bats all passing.
  - Live: `ppm upgrade stack/chorus` (0.15.0), `pcm build ui && pcm up ui`; every page answers 200 on :9292 and over the tailnet.
