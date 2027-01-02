---
type: item
id: anfs-9qapf
title: "The phone's Shortcuts: anfs rpc over SSH, anfs phone, four Shortcuts, the Phone page"
kind: plan
state: draft
unit_id: 8mw2aomzbf
blocked_by_ids: [anfs-mhofg]
name: eggshell
created_at: "2026-12-27T11:31:09+08:00"
generated: {by: claude-code, at: "2026-12-27T11:31:01+08:00"}
---

# The phone's Shortcuts: anfs rpc over SSH, anfs phone, four Shortcuts, the Phone page

Decided on pocket (anfs-mhofg) Q3, Q7 and Q8 (the person, 2026-12-27): the phone reaches anfs
through Shortcuts calling the CLI over SSH on the tailnet, anfs's own channel, harness-neutral.

## Spec

- **The command first**: `anfs rpc` behind a forced-command SSH key, one key per grant (read,
  write), restricted to the tailnet (`from=`), no pty, no agent or port forwarding; `anfs phone`
  pairs a phone (the key Shortcuts generates on it, sent to the ui under the person's tailnet login,
  installed as such a key; `anfs phone list|remove` to see and revoke) and builds the signed
  Shortcuts (`shortcuts sign`, macOS's own), versioned with anfs.
- **Four Shortcuts**: "What's open" (Siri speaks the asks by alias and the counts); "Tell the
  coordinator" (dictated, `agm message send` to a chosen space); "Capture" in the share sheet (a
  link, text or image to a space's coordinator, who files it); the Action button opening the
  coordinator's session (`mx` finds it, then `claude://code/<id>`; an extra, never required: Q8).
  Answering an ask by voice ("venture Q29 yes") follows once these are in use.
- **The ui's Phone page** on top: Add buttons (each opens Shortcuts' Add sheet), pairing first,
  which are out of date, and the two manual steps for automations (a time, a Focus, a place), the
  Action button and Back Tap.

## Plan

A spike first: whether a Shortcut can be compiled from text (the file format is Apple's,
undocumented) or is authored once by hand and its export kept in the repo; then the command and
its tests, the Shortcuts, the page.

## Log

### 2026-12-27

- The person (2026-12-27): building this does not wait on fleet, but the person's own testing of it comes after fleet (the push keys, the phone's pairing, a host's state are fleet's).
