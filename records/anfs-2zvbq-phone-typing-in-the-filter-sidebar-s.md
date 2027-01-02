---
type: item
id: anfs-2zvbq
title: "Phone: typing in the filter sidebar's search closes the sheet; no clear (x) button"
kind: bug
state: done
unit_id: 8mw2aomzbf
created_at: "2026-12-20T08:51:35+08:00"
closed_at: "2026-12-20T08:51:35+08:00"
generated: {by: claude-code, at: "2026-12-20T08:39:34+08:00"}
---

# Phone: typing in the filter sidebar's search closes the sheet; no clear (x) button

Reported from an iPhone (Safari, dark) on Work > Items with the Filters sheet open: typing in the
search closed the sheet after a keypress or two, and the field had no way to clear it.

## Cause

- The sidebar's form has `data-turbo-action="advance"`, so Turbo promotes each frame reload (the
  search sends after a 300 ms pause) to a page visit with `willRender: false`. That visit renders
  no body but still fires `turbo:before-render`, where `filter_sidebar_controller.js` closed the
  sheet.
- The frame reload replaced the form, and the field in it: the focus went (on a phone, the
  keyboard too), and anything typed during the fetch was lost.

## Fix (ui 0.37.0, core a52620a)

- The sheet closes only when a page's body really goes in: `closingOnRender` (public/facets.js)
  wraps the event's `render`, which the promoted visit never calls. A morph keeps the sheet.
- While the focus is in the sidebar's search, the frame's reload is morphed in around the field
  (`keepTyped`, Turbo's `morphChildren`), leaving the field untouched. The list and the facet counts
  still update after the 300 ms pause, on a desktop as before and now on a phone too. A tick, a
  link or Back still replaces the frame.
- `Views::SearchClear`: a × inside the field while it has words. It empties the field, keeps the
  focus and sends an input event, so the list reloads as for an emptied query. It is on the
  sidebar's search (every `Views::FilterSidebar` page) and on the top bar's search, which is a
  separate form.

## Log

### 2026-12-20

- state: draft → done (claude-code)

- 2026-12-20: reproduced in headless Chrome at 390x844 (touch, dark), with key events one at a
  time 500 ms apart: the sheet closed and the field was replaced at the first pause. After the fix,
  checked on a trial ui and then on the live URL at 390 and 1440, light and dark. Items, Questions,
  Register, Search, Events and Skills all checked. Typing kept the same element, its focus and the
  sheet, and the list and counts changed. The × showed with text, cleared the field, kept the
  focus and restored the list. A tick still filtered with the sheet open, and a visit to another
  page closed the sheet. The top bar's × also worked. Documents (chorus's own form, no sidebar)
  still filters, but has no × because that is chorus's markup. ui rspec 360/0, plugin-spec 118/0,
  node --test spec/js 58/0, rubocop clean.
