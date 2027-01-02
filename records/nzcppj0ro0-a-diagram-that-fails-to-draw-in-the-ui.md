---
type: item
id: nzcppj0ro0
title: "A diagram that fails to draw in the ui is reported to GlitchTip, and dsm validate catches it"
kind: task
state: done
unit_id: 6ee2b9sfi6
name: bonnet
created_at: "2027-01-02T20:45:50+08:00"
closed_at: "2027-01-02T21:10:43+08:00"
generated: {by: claude, at: "2027-01-02T20:45:51+08:00"}
---

# A diagram that fails to draw in the ui is reported to GlitchTip, and dsm validate catches it

## What

The person, 2027-01-02: a Mermaid diagram that fails to draw in the ui (guide 08lakq016o showed "Diagram not drawn: Error at line 21, column 45 ...") should be caught and sent to GlitchTip. Today the error is drawn in the page only (the ui kit's public/diagram.js); the ui's server reports its own Ruby errors to GlitchTip through sentry-ruby when ANFS_UI_SENTRY_DSN is set (lib/anfs/errors.rb), which is unset on this Mac; nothing reports browser errors.

Two parts:
1. **In the browser**: diagram.js, on a parse or render failure, posts the error (the message, line and column, the document's path, the ui kit's version; never the document's text) to the ui's own same-origin endpoint, which forwards it through sentry-ruby as an event (tags: kind=diagram, the store, the path), grouped by message. No DSN and no third-party script in the browser; rate-limited per page. The same endpoint takes the ui's other uncaught browser errors (window.onerror, unhandledrejection).
2. **Before the ui**: `dsm validate` (and so the nightly `dsm index validate` routine, bobbin) checks that each Mermaid block in a store's documents parses, with the same parser the ui uses (the ui kit's, run under node), so a broken diagram is caught when it is written.

## Done when

A diagram with a parse error, opened on a preview ui with a test DSN, yields one GlitchTip-shaped event at a fake receiver (tests: the ui kit's node test for diagram.js, the ui's endpoint test); `dsm validate` reports the broken block with its line in a fixture store; the person sets ANFS_UI_SENTRY_DSN for the live ui (theirs: a secret).

## Log

### 2027-01-02

- state: draft → done (claude)
- landed
  - landed 2027-01-02: sdk cf1fb50 (the ui kit's error_reports.js, Anfs::ErrorReports.browser, bin/diagram-check), kernel 3cfea02c (the ui re-vendored, POST /telemetry/errors), 4a992152 (dsm validate [lint: diagram]); pushed; dsm reinstalled, the ui restarted. Tests: node 100/100, error_reports 9/9, organizations 52/52, diagrams.bats 3/3; end to end on a preview ui one event at a fake receiver. Live stores clean after ftkl4's line 150 (docs 3ad8e9e3). Left for the person: ANFS_UI_SENTRY_DSN for the live ui (a secret), then anfs ui restart; until then the browser sends nothing.
