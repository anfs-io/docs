---
type: item
id: nzcppj0ro0
title: "A diagram that fails to draw in the ui is reported to GlitchTip, and dsm validate catches it"
kind: task
state: draft
unit_id: 6ee2b9sfi6
name: bonnet
created_at: "2027-01-02T20:45:50+08:00"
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
