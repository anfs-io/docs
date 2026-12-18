---
type: item
id: anfs-krb5q
title: "Activity: filter events by domain, level, source and time; events carry a severity"
kind: task
state: draft
unit: ui
after: [anfs-n5llj]
created: 2026-12-18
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
   does; the filter in the URL (REST, the standard `standards/roda-apps.md`), so a filtered view is
   a link.
3. **At a glance:** the page opens with a summary (errors and warnings in the last day, per
   domain), each a link to that filtered list; the noisy `container` domain collapsed or off by
   default if that reads better.

4. **Activity opens on events** (the person, same day): today the Activity tab opens on commands
   (jobs) and events are a second tab. Activity's first view is all events with the filters;
   commands are a filter (or the second tab), not the landing page. Same on phone and desktop.

**Done when:** on the phone, one tap shows today's errors, and another narrows them to packages.
