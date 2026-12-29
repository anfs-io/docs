---
type: item
id: anfs-zj4i
title: "Reports and hosts in the ui: the first operational views"
kind: idea
state: draft
unit_id: toolkit-api
name: thrush
created_at: "2026-12-16T01:37:49+08:00"
generated: {by: claude-code, at: "2026-12-16T01:37:37+08:00"}
---

# Reports and hosts in the ui: the first operational views

## Spec

**The person's request, 2026-12-16 (the first feature request in format 2).** Not designed yet:
noted so it isn't lost.

anfs-ui (core/ui) shows the toolkit's lists today; this makes it operationally useful, on the one
bus (anfs-l00k), in this order:

1. **Reports.** Every report from every host (`report.filed` / `report.closed` events, which carry
   the report text, and each host's records): a list to filter (host, package, status, date, text)
   and sort, and a report's page. The first thing the ui does that a person would open it for.
2. **Hosts.** An overview of the hosts on the bus (the hub and its leaves: link up or down, last
   seen, behind, anfsd version), from `anfs bus status`'s rows and the `host` extension.
3. **Agents per host.** Drill into a host: its agents, their runs, leases, the inbox
   (`anfs agents`, `anfs inbox`, the coordinator leases), and later what they are working on.

Open questions for the design: whether the ui reads reports from the bus alone (the hub holds every
host's) or also from the records (a host's file target, GitHub issues: workflow/01-report's "Next"
already adds GitHub issues to the reports); whether actions (close a report, answer an approval)
come in the first cut or only views; and how this relates to rsm's own report (the daily
tech/summary/direction reports), which could be a page beside the list.
