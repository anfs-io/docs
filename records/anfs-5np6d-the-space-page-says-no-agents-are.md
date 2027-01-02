---
type: item
id: anfs-5np6d
title: "The space page says no agents are running while its coordinator is live"
kind: bug
state: done
unit_id: 8mw2aomzbf
name: firefly
created_at: "2026-12-31T13:09:46+08:00"
closed_at: "2026-12-31T14:15:51+08:00"
generated: {by: claude, at: "2026-12-31T13:09:47+08:00"}
---

# The space page says no agents are running while its coordinator is live

## Why

The person (2026-12-31, screenshot): rjayroach/technical's page says "No agents are running here yet" under Launch agent while an agent started ten minutes before is running, the same page saying "Coordinator: claude (live)". The list reads only agm session list (herdr sessions agm started); an agent started in a terminal (plain claude, its start hook registering it as coordinator) is not in it.

## What

The Agents list shows every live agent of the space: herdr sessions, and the agents the start hook knows (the coordinator and other sessions, from agm's own record of them), each with how it was started and whether the ui can talk to it (attach or open only for herdr's); never "no agents" while the coordinator is live. Through the CLI first (agm session list, or the command that lists them), then the ui.

## Log

### 2026-12-31

- state: draft → done (claude)
- Fixed: agm session list and the ui's Agents show the live sessions agm did not start (start hook's record, coordinator lease)
  Cause: the Agents list read only agm session list, which listed the session host's sessions and the headless ones; a harness run in a terminal (its own hook holding the coordinator) was in neither.

  - kernel fe5b196b: agm records a session it did not start at its start hook (`agm hook run start --pid <harness process>`, `$ANFS_AGM_STATE_HOME/sessions/<actor>`; stop takes it away) and reads the coordinator leases held by such a session (lib/anfs/tools/agm/terminal.sh). `agm session list` shows each live one (HOST terminal, SESSION its actor, STATUS unknown; liveness as the coordinator's: its pid with the same start time); `--json` gains attach, pid, remote_control_name for every row; `session show <actor>` gives one; attach and open refuse it (joined where it runs). The ui's Agents lists it as "Agent started in a terminal", never linked, with where to talk to it (by agm's host word: the SDK's typed list carries attach and pid only after its next schema export).
  - extensions 9c70894: agm.d/claude/hook's start passes Claude Code's process (wsm.d's walk) as --pid. guard.bats's wsm stub takes agm's --columns again (4 tests failed on main for it).
  - Tests: agm.bats (records live, dead, reused pid; lease-only coordinator; dedupe; show; attach refused; stop), claude guard.bats (the fake claude's pid recorded), agm plugin 31 runs 0 failures, RuboCop clean; `anfs tool validate agm`: only grammar's fail, as on main; kernel fix suite: 8 files fail, each also on main or known (registry, isolation, rpc-declared, path, system, job, settings, repo-move), every agm file passes; claude's suite: hook.bats "wsm.anfs beats" fails, as on main.
  - Live (after `anfs ui restart`, headless chromium 1440x900, light and dark, no page errors): rjayroach/technical's Agents shows "Agent started in a terminal · Claude Code · Running · started 89m ago · the space's coordinator"; `agm session list` lists the five spaces' terminal coordinators.
