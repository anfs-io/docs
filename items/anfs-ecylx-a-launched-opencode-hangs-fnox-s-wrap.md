---
type: item
id: anfs-ecylx
title: "A launched OpenCode hangs: fnox's wrap blocks on the secrets backend, unseen by a remote person"
kind: bug
state: draft
unit_id: agents
name: newt
created_at: "2026-12-31T14:48:28+08:00"
generated: {by: claude, at: "2026-12-31T14:48:29+08:00"}
---

# A launched OpenCode hangs: fnox's wrap blocks on the secrets backend, unseen by a remote person

## Report

The person (2026-12-31): Launch agent (OpenCode) in rjayroach/technical; attached from the remote Mac (ssh, `agm session attach rjayroach/technical/1`): the pane shows mise's warning, the start hook's text and cxm's context JSON, then hangs. `agm session logs`: "fnox: ANTHROPIC_API_KEY did not resolve; opencode runs without it". No opencode process runs; a fnox process started at the launch (06:45Z) is still waiting, detached: anfs/fnox's wrap of `opencode` (opencode's meta.fnox.wrap; 10-lib/opencode.sh) blocks on the secrets backend (likely a 1Password approval or unlock on this Mac's screen, which the person, remote, cannot see).

## Fix

1. A launched agent never blocks on secrets: the wrap resolves with a timeout and never prompts when the session was started for the person (agm session create, the ui), saying in the pane what did not resolve and starting the harness without it; a `fnox check` hint.
2. A harness that signs in by subscription (opencode, claude) does not need an API key: the wrap asks for none unless the person declared one for it.
3. The start hook's and cxm's output do not fill the pane before the harness (mise's deprecation warning, the context JSON): they go to the hook's log.
4. The ui's session page shows "starting" until the harness runs, and the reason when it does not.
Tests with fakes (a fnox that never answers; agents never run real fnox or op).
