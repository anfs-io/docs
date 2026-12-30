---
type: item
id: anfs-0pksx
title: "The ui's Launch agent: start an agent in a space and talk to it, no terminal"
kind: task
state: draft
unit_id: ui
name: rugby
created_at: "2026-12-31T06:53:21+08:00"
generated: {by: claude, at: "2026-12-31T06:53:22+08:00"}
---

# The ui's Launch agent: start an agent in a space and talk to it, no terminal

## Why

confetti (anfs-11wbv): on Friday 2027-01-01 a first internal person installs anfs and, in the ui, creates her organisation and its space. She is not a terminal person: from there she must start an agent and talk to it without a terminal. The person (2026-12-31): a button on the console, "Launch agent", in a space; the agent runs in the background; she has Claude Code with a subscription; OpenCode with its default model as the fallback if Claude Code's login is a problem.

## What

The CLI exists: `agm session create [claude|opencode] --space <org>/<space>` starts a session in the session host (herdr); `agm session logs`, `send`, `show`, `remove` read and drive it. What's missing is the ui, for a person with no terminal (the space's rule: the command first, its ui on top through RPC, never its own logic).

1. **A space's page: "Launch agent"**, a button opening a dialog: the harness (Claude Code by default; OpenCode; each shown only when installed and ready, `agm harness ls`), then start. It calls `agm.session.create` through RPC (a write, the person's click its consent; its grant added if missing).
2. **The session's page: talk to it.** Its screen (`agm session logs`, refreshed or streamed), a message box (`agm session send`), its status, Stop (`agm session remove`), and "Open in Terminal" for those who want it (`agm session attach` in a Terminal window, macOS). Listed on the space's page and in the rail.
3. **Ready checks before the button works**, each with what to do in plain words: the harness installed (`ppm install anfs/claude`), Claude Code logged in with her subscription (if not: the login, in plain words, or OpenCode), herdr running.
4. Any gap in the CLI or RPC it meets (a read the ui needs, a status, the login check) fixed in the tool first, with tests.

Tested with fakes only on this Mac (no real agent started: dispatch is paused here); the person tests it end to end in the ui.
