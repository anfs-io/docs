---
type: document
kind: research
created_at: "2026-12-17T17:54:06+08:00"
---

# anfs-mwz3 research: Orca (orca.dev) against anfs

Attachment of [anfs-mwz3](anfs-mwz3-evaluate-orca-orca-dev-vs-anfs-gaps-lift.md). Written
2026-12-17 by claude-code with the project-eval skill (anfs-mwjl). Read from Orca's site, its
repository (`stablyai/orca` at 7755544, a scratch clone, nothing installed or run), its docs
sources (`docs/site/content/docs/`) and GitHub's API, all on 2026-12-17. Baseline on our side:
core AGENTS.md (Events, The bus, Dispatch), CHORUS.md, AGENT-NATIVE.md, units remote-agents,
chorus, agents, toolkit-api, dev-source, firstmate-foundation, `records/op6dkcqdek-orchestrators-eval.md`
(the orchestrator contract, section 2), `records/sn52t8b51p-herdr-eval.md`, anfs-aq89 and anfs-s148. *Unsure*
marks a claim not settled by a primary source.

## 1. What Orca is

- **An "agent development environment"**: an Electron desktop app (macOS, Windows, Linux) that
  runs any CLI coding agent (27 listed: Claude Code, Codex, OpenCode, Pi, Grok, Gemini, Cursor
  ...) in parallel, each in its own git worktree, as a raw terminal or a chat UI over the same
  session. Plus a CLI (`orca`, `orca-ide` on Linux) that agents use to do anything the app does,
  mobile apps (iOS, Android), a headless server (`orca serve`), and "bots".
- **Licence**: MIT, `LICENSE` "Copyright (c) 2026 Lovecast Inc." The relay, push gateway and
  their contracts in `cloud/` are MIT too. **Not in the repo**: the hosted connector service
  (Slack, Linear, GitHub events; "run by Orca and is not in this repository") and the relay's
  and push gateway's deployment (`stablyai/orca-cloud`, private).
- **Stack**: TypeScript, Electron, pnpm workspaces, a React Native/Expo mobile app, PostHog for
  telemetry, Cloud Run for the relay and push.
- **Company**: Lovecast Inc. d/b/a Stably AI, San Francisco, "Backed by Y Combinator" (site).
  Funding amounts: *unsure*. **Pricing**: "Free and open source"; an Enterprise section with no
  prices (MDM policies, org sign-in, central plugin catalogs). No pricing page (`/pricing` 404).
- **Maturity** (GitHub API, 2026-12-17): repo created 2026-03-17; 190,500 stars (a LinkedIn
  page says about 12k: stale or wrong; the API is the figure), 12,286 forks, 14,071 open issues;
  1,156 contributors (top five 10,688 / 4,623 / 3,768 / 3,086 / 3,010 commits, all company
  accounts by appearance, *unsure*); **22,718 commits in the last 90 days**; releases daily
  (v1.4.297 to v1.4.312 between 2026-12-08 and 2026-12-16), Android 0.0.78. Agent-written at
  scale, by the numbers.

### Features, by area (from the README and docs)

| Area | What Orca does |
|---|---|
| Parallel worktrees | one worktree per task; `orca.yaml` (setup and archive scripts, default tabs, `setupAgentStartupPolicy`), `.worktreeinclude` (ignored files carried into new worktrees), shared directories |
| Agents | any CLI agent; chat UI or terminal, switchable; status hooks it manages per agent (working, waiting, done), endpoint written to disk and re-sourced on each hook call so sessions survive an app restart; Claude Code launched with a status-line hook that emits OSC titles; subagents and Agent Teams shown as child rows |
| Orchestration (experimental) | `orca orchestration`: a Run (namespace and coordinator inbox), Tasks (pending, ready, dispatched, completed, failed, blocked; a DAG), Dispatches (one attempt of a task on a terminal; the completion authority), Messages (`status`, `worker_done`, `escalation`, `question`, `heartbeat`), Decision gates (a coordinator's question blocking a task); nested worker depth (default 4); "after starting workers, end your turn: Orca wakes the coordinator" |
| Run anywhere | local; SSH hosts (Orca installs its own server there); a Remote Orca Server (`orca serve`, paired by link, Tailscale recommended); per-worktree Cloud VMs from a repo recipe (create, suspend, resume, destroy; returns a pairing URL or SSH details; Vercel Sandbox, Fly, Modal, Docker; experimental). "Orca does not sell managed VPS hosting" |
| Mobile | status of every worktree on every paired host, chat UI, terminal input, files, diffs, accounts; pairing by code; **Orca Relay** (hosted, needs an Orca sign-in) or **Local only** (LAN or Tailscale, no sign-in); revocation host-side; the desktop serves the mobile web UI (hash-checked) |
| Bots | an agent in a folder with `SOUL.md` and `MEMORY.md`, on your own Claude Code or Codex login; asked from Slack, GitHub, Linear, Gmail, webhooks; schedules and triggers (PR opened, check failed, webhook); "Who can ask" list checked in Orca Cloud; a nightly memory tidy-up with no tools; **default permission Full access** |
| Automations | `orca automations create`: a prompt on a cron or RRULE schedule against a repo, with prechecks |
| Review and git | line notes on a diff sent back to the agent; commit and PR drafts; failing checks and review comments sent to an agent; GitHub and Linear tasks listed, a workspace started per task |
| Usage and accounts | per-provider plan usage (5-hour, weekly windows), reset times, 80% warning, credit balances; Claude's via `api.anthropic.com/api/oauth/usage` with Claude Code's own token (on by default) or the status line's rate-limit data; account switching |
| Browser, design mode, computer use, emulators | an embedded browser whose elements are copied to an agent; desktop-app control; iOS Simulator and Android emulator for the agent |
| Plugins | themes, editors, languages, panels; official and community catalogs |
| Admin | MDM policy (macOS plist, Windows registry, `/etc/orca/managed-policy.json`), fail-closed when malformed; `requireSignIn`, `allowedOrgIds`, `disableTelemetry` |
| Telemetry | on by default, PostHog, pseudonymous ids, no content (by design); off with `DO_NOT_TRACK=1`, `ORCA_TELEMETRY_DISABLED=1`, `CI`, Settings → Privacy, or MDM |

## 2. Where it meets anfs

| Orca | anfs now | anfs planned |
|---|---|---|
| Parallel worktrees, `orca.yaml` setup | `anfs work`, `ANFS_WORK` (anfs-ca1h done), worktrees by convention (`~/work`) | anfs-0sn2, anfs-t8hc |
| Agent status from hooks | herdr's agent state (anfs-koe9 done); chorus hooks put sessions on the bus | anfs-m2a6 S1/S2 |
| Orchestration: Run, Task, Dispatch, gates | Firstmate as a front end (firstmate-foundation, done); chorus items in git | anfs-m2a6, anfs-basy, anfs-s148 |
| Remote server, SSH hosts | herdr-core over SSH, tsm, anfs on every host | anfs-n9lr (ui across the tailnet), anfs-xfuc |
| Mobile | herdr mobile over SSH and Tailscale, no relay (remote-agents) | anfs-4ojg (phone read-only?) |
| Bots from Slack, GitHub, Linear; triggers | anfsd dispatch rules on bus events (no rule loaded yet) | anfs-f03d, anfs-xfuc, anfs-ytez's webhook receiver |
| Automations on a schedule | none running | anfs-f03d, Partitia S3 |
| Usage windows, accounts | spend guards designed in dollars | anfs-f03d budgets and breaker |
| Cloud VM per worktree | pmm machines and images; pcm containers | anfs-i7wc (boxed runs), factory-vm |
| Diff review, line notes | none in the ui | anfs-2ywq |
| Telemetry | none; OTel to our own Tempo | |
| Admin policy | `<tool>.env`, `CHORUS_LEVEL` | config unit |
| None | the bus with a durable record across hosts; the backlog in git (chorus); packages on macOS and Debian; spaces and layers; approvals and spend guards on by default | |

## 3. Notes on the comparison

- **Philosophy.** Orca is a product: a GUI-first IDE from a funded company, with an optional
  hosted cloud (relay, push, connectors) for the parts that need one. anfs is a toolkit: CLI
  first, everything self-hosted, the record (events, the backlog) owned by the person. Orca's
  state lives in its app's storage on each host; ours in JSONL and git.
- **What our assumption missed.** The agent front-end layer we have been designing (anfs-m2a6's
  coordination, anfs-xfuc's always-on agents, anfs-f03d's triggers, remote-agents' phone) ships
  in Orca today, daily, used at scale. Our distinct ground is under it (install, bus, record,
  backlog, guards), not in it. That matches `records/op6dkcqdek-orchestrators-eval.md`'s line: front ends are
  interchangeable, anfs owns what they consume.
- **Defaults differ on safety.** Orca's default chat permission is Full access, bots included;
  anfs keeps approvals on (remote-agents' security, dispatch's `merge/install/push: person`).
- **Integration surfaces exist**: the CLI with `--json` everywhere, `orca serve` headless,
  `orca orchestration task-create` (a chorus item could become an Orca task), status hooks.
  Firstmate already has an `orca` session backend (`bin/backends/orca.sh`,
  orchestrators-eval 4.1).

## 4. Licence and lift

MIT: ideas and code may be taken, with the copyright notice. In practice the code is TypeScript
and Electron; nothing in anfs is, so ideas, contracts and file formats are what lift. The relay
contract (`cloud/packages/relay-contract`) is a candidate reference if anfs ever relays a phone
without a tailnet; the hosted connector service is not open.

## 5. Risks

- **Hosted dependencies**: bots' Slack, GitHub and Linear events and the relay go through Orca
  Cloud (held up to a day; some text retained "for a while"); the connector service is closed.
  Using bots or the relay puts Stably AI between the person and their agents.
- **Terms of service** (*unsure*): bots and automations run unattended on a personal Claude Code
  or Codex subscription; usage polling uses Claude Code's OAuth token against an undocumented
  endpoint; account switching. Whether each sits within the providers' consumer terms is not
  settled here.
- **Telemetry on by default**; a package must set `DO_NOT_TRACK=1` and
  `ORCA_TELEMETRY_DISABLED=1` (orchestrator contract item 8).
- **Full access by default**; a paired phone gets terminal input and files on every host it
  reaches ("not an enterprise read-only or per-repository sandbox").
- **Churn**: 22k commits a quarter, daily releases, legacy commands retired within months
  (`orca orchestration run` now does nothing); anything wrapping its CLI will break often.
- **Company risk**: one startup; MIT keeps the code, not the cloud.
- *Unsure*: funding, whether `ORCA_CLOUD_*` overrides allow a self-hosted relay outside MDM,
  where Orca writes Claude Code's status hooks (launch flags or `~/.claude/settings.json`).

## Sources (read 2026-12-17)

- https://orca.dev (home; onorca.dev redirects to it)
- https://github.com/stablyai/orca: README.md, LICENSE, `cloud/README.md`,
  `cloud/docs/relay-security-2026-10-21.md`, `orca.yaml`, `skills/`
- Docs sources under `docs/site/content/docs/` (served at https://orca.dev/docs/...):
  `ways-to-run.mdx`, `remote-servers.mdx`, `mobile.mdx`, `bots/security.mdx`, `telemetry.mdx`,
  `managed-configuration.mdx`, `agents/usage-tracking.mdx`, `agents/hooks-memory.mdx`,
  `agents/claude-code.mdx`, `cli/orchestration.mdx`, `cli/automations.mdx`, `model/orca-yaml.mdx`
- GitHub API: `repos/stablyai/orca`, `/releases`, `/contributors`, `/commits?since=2026-09-18`
- Secondary, not relied on: a LinkedIn company page (stars), topai.tools and serchen listings
