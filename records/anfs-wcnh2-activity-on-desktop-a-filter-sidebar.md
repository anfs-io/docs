---
type: item
id: anfs-wcnh2
title: "Activity on desktop: a filter sidebar beside the table; an icon rail for the areas (a trial)"
kind: task
state: done
repo_names: [kernel]
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-krb5q]
created_at: "2026-12-18T14:53:25+08:00"
generated: {by: claude-code, at: "2026-12-18T14:53:19+08:00"}
---

# Activity on desktop: a filter sidebar beside the table; an icon rail for the areas (a trial)

The person (2026-12-18), after anfs-krb5q: Activity reads much better; now the desktop layout of a
good network controller's event log (their reference: a screenshot of UniFi's; the pattern, not its
look).

**Do (desktop):**
1. **A filter sidebar** left of the events table, replacing the filter bar above it:
   - search over the events (type, subject, data);
   - time presets as a segmented control (1D, 3D, 1W, 2W, 1M) plus a custom range;
   - severity as four toggle buttons, each a short coloured bar (info, notice/warn, error…; the
     scale the table's severity column draws), several at once;
   - domains as checkboxes with counts (container, package, pod, source, report, run…);
   - an "Events" section: event types as a searchable checkbox list with counts;
   - a "group similar" toggle: repeated events (same type and subject) folded into one row with a
     count and the time range;
   - collapsible (a button folds the sidebar away), the state kept per browser.
   Every choice stays in the URL, as now (REST; records/026wmf03oc-roda-apps.md).
2. **The table:** columns domain, event (the type in words), description (a one-line summary from
   the type and data: "ppm installed core/anfs 0.44.0", "container ui died (exit 1)"), severity as
   the bar glyph, and time ("Today at 14:15", older as dates); host, space and actor remain as
   optional columns. A row opens the event's page, as now.
3. **An icon rail, as a trial:** the areas (today the bar across the top) as icons down the far
   left, with tooltips, behind a setting or a per-browser toggle, so the person can compare; the
   top bar stays.
4. **Phone:** unchanged in spirit: the sidebar becomes a filter sheet opened from a button; the
   rail never shows.

**Done when:** on the desktop the person filters from the sidebar as on the reference, folds
repeats, and can switch the rail on and off.

## Log

### 2026-12-18

- (claude-code) Done: core/ui 0.18.0 (core ff13522). Activity's filters are a sidebar beside the
  table (`Views::EventSidebar`): the search (the data's values too), time presets 1D 3D 1W 2W 1M
  (`since=1d|3d|7d|14d|30d`) and a custom range (`from`, `to`; a date is sent as that day in the
  viewer's zone), severity as four toggles drawn as coloured bars (several at once), domains and a
  searchable event-type list as checkboxes with counts, Group similar (`group=1`: same type and
  subject one row, ×N as a link to them, first to last time), optional host/space/actor columns
  (`col=`), a cell's filter as a chip; « folds it away (per browser), Filters brings it back; on a
  phone it is a sheet from the Filters button. Every choice in the URL. Found and fixed: a repeated
  query key kept only its last value (Rack's `request.GET`), so krb5q's "any of, repeated" worked
  only as a comma list; the app now reads the query itself. The table: domain, event in words,
  description (`Anfs::EventDescription`: a line per type anfs emits, a generic fallback), severity
  bar, time "Today at 14:15" / "Yesterday at …" / the date. The icon rail: Home, Work (per plugin:
  "Work: Items"), System, Activity as icons with tooltips, off until the top bar's rail button (or
  `?rail=on`, `?rail=off`), kept in localStorage, never below 768 px; the top bar stays. ~0.08-0.12 s
  a page at 12.2k events. Tests: ui rspec 262 (0 failures, 8 pending as before), node --test spec/js
  36, RuboCop clean. Not seen in a browser by me: the sheet, the fold and the rail's switch are
  checked by markup, compiled CSS and the JS unit tests.
