---
type: document
kind: research
id: sn52t8b51p
title: "herdr: what it offers, and what it means for the anfs bus and chorus"
created_at: "2026-12-11T20:42:46+08:00"
---

# herdr: what it offers, and what it means for the anfs bus and chorus

Written 2026-12-11, ahead of moving from tmux to herdr. From herdr's and herdr-core's own READMEs,
changelogs, docs pages and the socket API page (sources at the end); some pages were read only in
part, and what is inferred is marked. Nothing here is decided: it is the input to an ADR on
herdr and the bus, and to the tmux migration.

## What herdr is (December 2026)

- **Two projects, Apache-2.0.** **herdr** is the terminal app: a background server that owns the
  panes and processes, and clients that draw them (latest release 0.9.5, 2026-10-14; a preview
  build 2026-12-05). **herdr-core** (`hc`) is a headless runtime, "core draws nothing": first
  public release 0.1.10 on 2026-10-23, weekly since (0.1.23 on 2026-12-01; 0.1.18 made the macOS
  core an app of its own). *Inferred:* the "refactor" is the app moving onto herdr-core (its
  changelog names a `herdr-app` repo); not confirmed.
- **APIs.** herdr: newline-delimited JSON over a Unix socket (`~/.config/herdr/herdr.sock`; named
  sessions under `sessions/<name>/`), methods `workspace.* tab.* pane.* agent.* events.*
  session.snapshot notification.show integration.install worktree.* layout.* plugin.*`. herdr-core:
  JSON-RPC 2.0, one message a line, binary framing for attach and uploads, OpenRPC schema (`hc
  schema`, `rpc.discover`). **No authentication is documented on either socket** (herdr-core's
  `docs/security.md` not read).
- **Events.** Pushed on the subscribing connection: workspace, tab, pane, layout and worktree
  lifecycle, and `pane.agent_status_changed`. Ordered only within one subscription; on overflow
  `events_lost` and the subscription closes; recovery is a fresh `session.snapshot`. herdr-core:
  `event` notifications (`created`, `status`, `finished`), a heartbeat every 15 s, `missed` with a
  snapshot. No durable log.
- **Agent state**: `working`, `blocked`, `done` (finished, not yet looked at), `idle`, `unknown`,
  for 20+ harnesses. Pi, OpenCode (and others) report it through hooks or plugins; Claude Code's is
  read from the screen (its hook only records the session id, for resume).
- **Agents talking to agents** is writing into the other's terminal input: herdr's `agent.prompt`
  (with an optional wait; refused with `agent_blocked` when the target is blocked) and
  `agent.wait`. herdr-core adds parent and child agents with notes between them, held while the
  person has an unfinished draft (up to 60 s), and runs on other machines over SSH (`hc run --on
  <machine>`, `hc machine add`). No topics, no mailboxes, no documented persistence.
- **Projects and the screen**: a workspace is "the top-level project container", one per repo,
  task or investigation; worktrees group under workspaces. No tasks or work items. No status
  line; per-pane and per-workspace sidebar text (`pane.report_metadata`,
  `workspace.report_metadata`), the terminal's title, desktop notifications (`notification.show`).
- **Integrations** (`herdr integration install <agent>`) write into the harness's own places:
  Claude Code, `~/.claude/hooks/herdr-agent-state.sh` and a `SessionStart` entry in
  `settings.json`; OpenCode, `~/.config/opencode/plugins/herdr-agent-state.js` and
  `herdr-tui-session.js`, `herdr-opencode/tui.js`, entries in `tui.jsonc` or `cli.json` (OpenCode
  1.18.29+ or 2.x); Pi, `~/.pi/agent/extensions/herdr-agent-state.ts`.
- **Install**: brew, mise, or its install script; herdr-core by its install script (no brew).
  stack/herdr exists (brew) but is not installed on this Mac.

## The anfs bus is not Claude-specific; one adapter is

Core's side is harness-neutral by design (core AGENTS.md, "Leases" and "Claude Code settings"):
the JSONL event log, anfsd shipping it to NATS, leases, `wsm listen`, dispatch rules, the inbox,
approvals. What exists only for Claude Code is stack/claude's adapter, which wakes an idle
coordinator session through Claude's asynchronous hooks, and the status line. No OpenCode or Pi
adapter was built. The gap is that waking a session needs a per-harness adapter.

## Against the anfs bus

| Need | anfs | herdr | Proposed |
| --- | --- | --- | --- |
| A durable log, pub/sub, dispatch, approvals, an audit trail | yes | no | anfs stays the bus |
| Which state each agent is in | no (leases say who holds a role) | yes, across harnesses | herdr as a **producer**: stack/herdr subscribes and emits agent state into anfs events (AGENT-NATIVE-OVERVIEW already lists herdr as "producer, wrapped") |
| Waking an idle session | Claude only | `agent.prompt` into any harness in a herdr pane | herdr as a **delivery channel**: `wsm listen` or anfsd prompts the coordinator's pane, so OpenCode and Pi wake without adapters of their own |
| Starting agents | anfsd runs dispatched agents headless, with a budget and access rules | `hc run`, remote machines, attach to watch | open: anfsd starting its runs in herdr-core, so the person can watch and step in |

Risks: anything local can type into any agent's input (no documented socket authentication), so
herdr's socket is a way in beside our approvals, not under them; and both projects change weekly,
so stack/herdr pins a version, as stack/opencode and stack/pi now do.

## Against chorus

- **The guard and the brief** do not change: they run inside each harness; herdr does not see
  tool calls.
- **Harness drop-ins** (`records/cwsm3qeznf-harnesses.md`): herdr's integrations write where chorus's adapters
  do. Their file names do not clash; the unit's rule that only the harness's package writes its
  config has to admit tools that install themselves (stack/herdr runs `herdr integration
  install`), after checking that herdr's edit of `settings.json` keeps other owners' entries.
- **chorus/07, the status line**: herdr's sidebar is a second place for "plan X active" or "no
  plan", per workspace; a chorus block could be a herdr notification.
- **chorus/06, jobs**: a herdr workspace with its worktrees is close to a chorus job;
  `chorus job new` could open one (decision 8: worktrees are a project's option).

## To find out before deciding

1. herdr-core's security model (`docs/security.md`), and whether the app now runs on herdr-core.
2. Whether `herdr integration install claude` merges into `settings.json` or rewrites it.
3. How herdr finds which pane a given session is in (for delivery to the coordinator), and whether
   `agent.prompt` to an idle Claude Code reliably starts a turn.

## Sources

- herdr: https://github.com/herdrdev/herdr (README, CHANGELOG.md, releases), herdr.dev docs
  (concepts, integrations, socket API)
- herdr-core: https://github.com/herdrdev/herdr-core (README, CHANGELOG.md, docs/machines.md,
  schema/README.md)
- Secondary: https://www.gradually.ai/en/changelogs/herdr/,
  https://codex.danielvaughan.com/2026/07/28/herdr-terminal-level-agent-orchestration-socket-api-codex-cli-multi-agent-multiplexer/
