---
type: item
id: anfs-iwhln
title: "Launch agent did nothing: the ui's secret changes on every restart and its dialogs hide a 403"
kind: bug
state: draft
unit_id: ui
name: spinach
created_at: "2026-12-31T14:40:04+08:00"
generated: {by: claude, at: "2026-12-31T14:40:05+08:00"}
---

# Launch agent did nothing: the ui's secret changes on every restart and its dialogs hide a 403

## Report

The person (2026-12-31, from the remote Mac): on rjayroach/technical, Launch agent, Open Code, Start: the dialog stayed, nothing changed, no sign of anything. The ui log: `POST /rjayroach/technical/sessions 403` after "Not decoding session: HMAC invalid". The ui's session secret is per process (ui_kit/roda.rb: `SecureRandom.random_bytes(64)`), so every `anfs ui restart` (several today) invalidates every open page's cookie and CSRF token; the write gets an empty 403, and the dialog shows nothing.

## Fix

1. A persistent secret: made once, kept in the ui's state (0600, never printed, never in a repo), read at start; a restart keeps open pages working.
2. Every ui write that fails says so where the person acted: the dialog shows the error (403: "This page is out of date: reload and try again", with a Reload button; other errors their message), never silence. Across the ui's forms and dialogs, through the shared part.
3. Launch agent's Start shows progress (starting…, then the session's page or the error).
Tests: a restart between page load and write keeps the write working; a 403 shows the message.
