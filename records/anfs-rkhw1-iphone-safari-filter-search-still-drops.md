---
type: item
id: anfs-rkhw1
title: "iPhone Safari: filter search still drops the keyboard per key; the x doesn't clear; no way to submit"
kind: bug
state: draft
unit_id: 8mw2aomzbf
name: cocoon
created_at: "2026-12-20T08:57:16+08:00"
generated: {by: claude-code, at: "2026-12-20T08:57:09+08:00"}
refs: [anfs-2zvbq]
---

# iPhone Safari: filter search still drops the keyboard per key; the x doesn't clear; no way to submit

The person (2026-12-20, iPhone Safari, ui 0.37.0, Items > List, the Filters sheet), after
anfs-2zvbq's fix, which was checked only in headless Chrome at a phone's size:

1. **The keyboard drops on every key.** Several letters can be typed now, but each keypress
   makes the iPhone keyboard disappear and come back. Something still blurs or re-renders the
   field per key (the 300 ms reload's morph, a focus restore, or the sheet's own handling).
2. **The x does not clear the box.** It shows, but tapping it leaves the text.
3. **No way to submit.** Typing an id (an item or unit id) gives no way to search: the keyboard's
   search/enter key does nothing, and there is no button.

**Decided:** (the person) not now: fix later, and test on a real iPhone (Safari's Web Inspector
from the Mac, or a device), not only headless Chrome's emulation. Expected: typing keeps the
keyboard up; the x clears and refreshes; enter (and a visible button) runs the search.
