---
type: item
id: anfs-vpi15
title: "ui: the anfs-ui-page skill's gaps found building Skills; ppm list statuses with no meaning"
kind: task
state: draft
unit_id: 8mw2aomzbf
name: hacksaw
created_at: "2026-12-19T07:39:08+08:00"
generated: {by: claude-code, at: "2026-12-19T07:38:58+08:00"}
---

# ui: the anfs-ui-page skill's gaps found building Skills; ppm list statuses with no meaning

Found building anfs-ewljy (the Skills page), 2026-12-19.

1. **A show page's data.** The ui runs in a container and reaches the host only through the
   toolkit API: a show page that needs more than a polled list (a file's content, per-link
   state) needs a tool's `show` (a read under the grant). The skill does not say so; Skills
   needed a new `psm show`. Add it to the skill's "A show page", and to anfs-iaonu's plan
   (`wsm skill show` for a space's skill, and `wsm show` for space.yml).
2. **A kind moved onto the list page.** A kind's page is a `Views::Panel` the event stream
   replaces by id, and a row action answers with that Panel. On the list page neither holds:
   the watch has to be a whole-page refresh (`Watch.new(nil, [key], nil)`) and the action has to
   answer with a refresh (`App::LIST_PAGES` does both now). The skill should say so, and point at
   `Views::RowAction` for a kind's action.
3. **Facets does not sort.** `Anfs::Facets#apply` filters only; `sorts` declares the columns,
   but a subclass must override `apply` to `sort.apply(super)` (Events and Skills do). Either
   the base sorts or the skill and the header say it.
4. **The Chrome check.** `waitUntil: "networkidle"` never settles (the page's event stream is
   held open): wait for `load`. On the live ui a refresh can morph the page under a click: use a
   locator, not an element handle. The sidebar "keeps its scroll" is only testable where it
   scrolls (a short viewport).
5. **ppm list's statuses.** `spec/anfs/kinds_spec.rb` (run with core's AGENTS.md mounted at
   /AGENTS.md; skipped in the container otherwise) fails on main: `ppm list: ["failed", "gone"]
   have no meaning` in `Anfs::KINDS["packages"]`. psm's `moved` was the same gap (fixed in
   ui 0.27.0). Worth running that spec with AGENTS.md in the documented test command.

Found building anfs-iaonu (Spaces), 2026-12-19:

6. **A show page's tool read is versioned on the host.** The ui's `cli.read` runs the host's
   installed tool through the toolkit API, so a page over a new `show` (wsm show) answers 404 or
   fails until the tool is merged and installed (`ppm install core/<tool>`); a trial ui beside
   the live one cannot check it before. The skill's Chrome check should say: merge and install
   the tool first, then restart the ui.
7. **`missing?` is exit 1.** The tools' not-found is exit 1 (EX_NOTFOUND), and a show page's
   404 should key on that, not on a message's words (Skills' page matches "not installed").
8. **The help popovers on a list page.** `Views::ListTable` drops a kind's Status/column help;
   `SortHead` takes `help:` and `Views::Help` renders the popovers in `after`. The skill should
   say how to keep a kind's help when moving it to the list page (SpaceTable does).
9. **Phlex's `it`.** A Phlex element's block is yielded the component: `th { it.to_s }` inside
   `keys.each { ... }` prints the component, not the key. Name block params in views.
10. **Dir.home in the container** is `/root`: the specs' fixtures use `Dir.home`, so a path
    shortened to `~` passes the specs and never shortens live (anfs-2n5v5).
