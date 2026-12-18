---
type: item
id: anfs-8fdma
title: "ui: one list-page component (filters model, table, pager), a SQLite index, a page skill"
kind: idea
state: draft
unit: ui
needs: person
created: 2026-12-19
generated: {by: claude-code, at: "2026-12-19T06:18:57+08:00"}
---

# ui: one list-page component (filters model, table, pager), a SQLite index, a page skill

**Needs the person:** 

The person (2026-12-19): how are the list and filter sections built, and can they be DRY'd up?
Should a SQLite index serve filtering and ordering, with the item or event read from its source
on click (the idea behind the person's okf gem: SQLite for speed, content on disk)? Should a skill
say how to build a ui page?

What is shared now: the views (Views::FilterSidebar, FilterLayout, FilterFold, Pager, Anfs::Sort).
What is written twice: the filter model (core's Anfs::EventFilters, ~300 lines, and chorus's
ChorusUi::Filters, ~200: parse, select, negate, counts, href, clear) and each page's assembly
(header, layout, sortable table, pager: events.rb is 679 lines, chorus's items_list.rb 446).

Proposal, to settle:
1. A core Anfs::Facets base (declared facets, parse, match, counts, links) both models subclass.
2. A Views::ListPage that composes header, sidebar, sortable table and pager from declared
   columns and a row; events and items become declarations.
3. (Deferred by the person 2026-12-19: not a performance problem; split out.) The index belongs to the data's owner, not the ui: chorus keeps a rebuildable SQLite index of
   its items (chorus list gains it too), the event log keeps events in SQLite; facet counts are
   GROUP BYs, search FTS5. Measure first: 12k events and 552 items are filtered in Ruby today.
4. After 1-2 land, a short skill (anfs-ui-page) pointing at standards/roda-apps.md and the
   components; the standard keeps the rules.

The person (2026-12-19): build 1 and 2 next, after anfs-pl69r; 3 is deferred (its own item);
4 is its own item; the okf gem is not a reference.
