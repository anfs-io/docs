---
type: item
id: anfs-krb5q
title: "Activity: filter events by domain, level, source and time; events carry a severity"
kind: task
state: done
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-n5llj]
created_at: "2026-12-18T14:15:44+08:00"
repo_names: [kernel, extensions]
generated: {by: claude-code, at: "2026-12-18T14:15:38+08:00"}
---

# Activity: filter events by domain, level, source and time; events carry a severity

The person (2026-12-18, on the phone and the desktop): Activity is one long list with no way to
filter, and events have no level, so "is anything in bad shape?" can't be answered.

Today: events are CloudEvents (`io.anfs.<domain>.<verb>`, `source`, `subject`, `actor`, `time`,
`data`); this host's log holds ~12k, 11k of them `container`, then `package`, `pod`, `source`,
`report`, `run`, `lease`, `podman`, `tests`, `approval`. No severity: failures show only in the
type's verb (`package.failed`, `run.failed`, `tests.failed`, `approval.failed`).

**Do:**
1. **A severity on every event:** a CloudEvents extension attribute `severity` (`debug`, `info`,
   `warn`, `error`; the OpenTelemetry log levels' names), in core's event spec and
   `anfs events validate`. Emitters set it; when absent it is derived from the verb (`failed`,
   `refused`, `denied` -> error), so old events get one too.
2. **Filters** in the ui's Activity page and `anfs events ls`: domain (from the type), severity
   (at or above: "warn+" shows warn and error), source/host, space, actor, subject, and time
   (last hour, day, week). Counts per facet beside each filter, as the items list's filter bar
   does; the filter in the URL (REST, the standard `records/026wmf03oc-roda-apps.md`), so a filtered view is
   a link.
3. **A proper event log** (the person): a table, not tiles: columns time, severity, domain, type,
   subject, source/host, space, actor; every column sortable and filterable, like the items list.
   Nothing hidden by default: all events show, and the person filters. A row opens the event's
   page (`/events/<id>`): every attribute and its `data`, and links to what it names (the item,
   the run, the job, the package) where the ui has a page for it. Paged, as the items list is.
   The summary of errors and warnings in the last day, each a link to that filtered list, may sit
   above the table.

4. **Activity opens on events** (the person, same day): today the Activity tab opens on commands
   (jobs) and events are a second tab. Activity's first view is all events with the filters;
   commands are a filter (or the second tab), not the landing page. Same on phone and desktop.

**Done when:** on the phone, one tap shows today's errors, and another narrows them to packages.

## Log

### 2026-12-18

- (claude-code) Done. The severity: anfs-io/events SPEC.md 1.4.0 (b162c70, not tagged) adds the
  `severity` extension (`debug`, `info`, `warn`, `error`, OpenTelemetry's names; rule
  `severity.value`; absent: the verb's, `failed`/`refused`/`denied` error, else info), schema,
  REGISTRY, examples `site-failed-severity`, `severity-bad`. core anfs 0.44.0 (core 52f2d24):
  `anfs_publish --severity LEVEL`, else the verb's, always written after `host` (so ppm's
  `package.failed` and cim's `site.failed` are error with no change of theirs; `lease.expired`
  warn); the reader derives it for old events; `anfs events ls` (and `wsm events ls`) gain
  `--domain`, `--severity` (`warn+`: warn and above) and `--source` beside `--subject`, `--space`,
  `--actor`, `--host`, `--since`; the spec vendored at 1.4.0. core/ui 0.17.0 (core be75c08):
  Activity opens on `/events` (Commands the second tab), every event in a table (time, severity,
  domain, type, subject, host, space, actor), every column sorted and filtered in the URL
  (`Anfs::EventFilters`, the Items bar's pattern mirrored, not shared: chorus's FilterBar is bound
  to its items), counts per choice, time presets, paged; the last day's errors and warnings by
  domain above it; `/events/<id>` with every attribute, the data, links to the package, container,
  source, space or item it names, the event as stored. The log is read from the mounted files at
  start (12k events here, ~0.1 s a page), then the bus's. On a phone a row is two lines and opens
  on a tap. Tests: ui rspec 250 (0 failures), RuboCop clean; bats events, lease, report,
  shell-events, ppm events, wsm listen. Left: anfsd's validator and emitters (anfs-l9vlw).
