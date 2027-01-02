---
type: document
kind: research
created_at: "2026-12-16T11:48:11+08:00"
---

# The agent workflow as it runs (2026-12-16): the walk-throughs

Attachment of [anfs-m2a6](anfs-m2a6-review-the-agent-workflow-end-to-end.md). Read on mbp2 (the
hub) on 2026-12-16 with anfs's own tools: `anfs bus status`, `wsm lease ls`, `anfs inbox ls`,
`anfs agents rules --json`, `chorus hooks status`, `chorus notify status`, `chorus list --needs
person`, `~/.claude/settings.json`'s hooks; core AGENTS.md (Leases, The bus, Dispatch), stack/claude's
and stack/chorus's READMEs, the chorus ui plugin (stack/chorus 0.18.0). Sapphire was not read
directly: what is said of it comes from the one-bus log (anfs-l00k), anfs-wliw and the person.

## What was running at the time

| | mbp2 (hub) |
| --- | --- |
| bus | nats ok; `link sapphire ok up` (a leaf, its ANFS sourced, 0 behind); anfsd v0.6.1 (release) |
| dispatch | **fail: 0 rules loaded, 2 invalid** (`fix-core-report`, `fix-stack-report`: `job: needs anfs work, which is not installed (ppm install anfs-dev/dev)`) |
| notify | anfsd's: `ok osascript, 0 sent today`; chorus-notify: running, consumer `chorus-notify-mbp2` |
| inbox | `0 waiting` |
| leases | `wsm lease ls`: none (no space has a coordinator held right now) |
| Claude Code hooks | two owners in `~/.claude/settings.json`: `wsm.d/claude/hook` (SessionStart x2, Stop, UserPromptSubmit, SessionEnd, the status line) and `chorus/claude/hook` (SessionStart, PreToolUse) |
| other harnesses | `chorus hooks status`: opencode ok (2.5.1), **pi untested** (1.10.0 outside `>=1.9.0 <1.10.0`); neither has a coordinator adapter or an inbox line |
| items | 12 with `needs: person` (`chorus list --needs person`) |
| post-merge | `core failed at 066a667: 14 failed` (since 2026-12-15) |

## Flow 1: work arrives

| Source | What exists | Where | What the person sees | Friction |
| --- | --- | --- | --- | --- |
| A report (`anfs report new`) | `report.filed` in the space's spool; anfsd ships it; the hub sources the leaf's | core events.sh, anfsd shipper, NATS star | chorus-notify's OS notification on the hub (every host's `report.filed`, `report.closed`, `site.failed`); the report in BACKLOG.md (anfsd's sink: still format 1, anfs-yanr) or `anfs report list` (reads BACKLOG.md's headings: empty for a chorus target, anfs-2erw) | A report is not an item: it never reaches Waiting on you unless an agent turns it into one |
| An event (`source.updated`, `run.*`, `approval.*`, `container.*`) | the event log, every host's on the hub | spool, `.bus.jsonl` | the ui's Events and Activity; notifications only for `approval.requested`, `run.resolved` (anfsd, this host only) | Nothing says which events want the person |
| The person's ask | a chat in a session the person starts (Mac terminal, herdr, or Remote Control from the phone or the other Mac); or an item written by an agent (`chorus new item`) | the session; the docs repo | the chat; the item in the ui after a commit (and, on the other Mac, after a pull) | The ask lives in a transcript until an agent writes it down |
| Another session's ask (2026-12-16: mbp2, sapphire-main, appwork, solana-spike) | Claude Code's Remote Control | Anthropic's relay, outside anfs | the chat in the receiving session | No receipt, only Claude sessions, nothing in the event log (anfs-basy) |

## Flow 2: an agent picks it up

| Route | What exists | State today | Friction |
| --- | --- | --- | --- |
| The coordinator lease | `wsm lease`/`wsm listen` (core); stack/claude's `wsm.d/claude/hook` claims `coordinator` for a Claude session at a space's root, arms `wsm listen --hook` on SessionStart and Stop (`asyncRewake`), wakes on `ANFS_LEASE_WAKE` (report.filed, run.*, approval.*); `coordinator: claude\|none` and `anfs: enabled\|none` in `space.yml`, recorded by `wsm install` as `coordinator.policy`/`anfs.policy` in STATE, `coordinator outdated` until reinstalled | no lease held on mbp2 | Claude Code only; per host (files in STATE): two Macs give one space two coordinators that do not know each other; the policy is three things in two places (space.yml, two STATE files, `WSM_ANFS`) and goes stale silently until `wsm install`; "every installed space has a coordinator" by default |
| A dispatch rule | anfsd's rules in `space.yml` (`dispatch:`, `agents:`, `land:`, `verify:`), runs in jobs, sandboxed claude | **both rules invalid on mbp2** (`anfs work` not installed); nothing has been dispatched here | Dispatch has been dead on the hub without anyone noticing but `bus status`; it depends on anfs-dev's `anfs work`, which decision 16 moves to the workflow package |
| A session the person starts | chorus's hooks: the brief at SessionStart, the gate on every edit (Claude, OpenCode, Pi); the chorus skill; `chorus list` | the way nearly all work is done | It holds no role unless it started at a space's root; nothing on the bus says it exists |
| A session another session asked (Remote Control) | the receiving session acts on chat | sapphire-main does all git network on Sapphire (a convention, held in memory notes) | The convention is a role nobody records; Remote Control cannot address a role, only a named session |

## Flow 3: it needs the person

Five places, each with its own rules:

1. **Items** with `needs: person` and the `**Needs the person:**` paragraph (chorus). The ui's
   Waiting on you lists them across projects, longest waiting first; the nav count counts only
   these.
2. **`anfs inbox`** (core/anfsd's `anfs-inbox`): approvals (merge, install, push, policy) and
   unhandled dispatch work, from this host's anfsd records. Shown read-only under "The inbox" on
   the same ui page (this host's only), as the inbox line in Claude prompts of every space
   (stack/claude's hook, from `summary.json`), as `anfs bus status`'s `inbox` row. Sapphire's
   inbox is on Sapphire; that is where "you have a message in `anfs inbox`" came from.
3. **The chat**: an agent asks in the session; the person answers there; the agent records
   `**Decided:**` lines in the item (anfs-0cdi). A session waiting for an answer is visible only
   in its terminal (or herdr's "waiting" state, or the phone's Remote Control list).
4. **OS notifications**: two notifiers split by type: anfsd's (`approval.requested`,
   `run.resolved`, a space's `notify:`; this host's events only, 0 ever seen on screen, anfs-5nld)
   and chorus-notify (`report.filed`, `report.closed`, `site.failed`; every host's, on the hub).
   A leaf's approvals reach no notifier on the hub (anfs-9i7j).
5. **The status line**: `space: <path> role: coordinator|none`. Information, not a queue.

anfs-basy, as written, adds a sixth: messages to `person` in the inbox, the ui and notify.

## Flow 4: the person answers

| Where | Items | Approvals | A session's question |
| --- | --- | --- | --- |
| Phone (the ui over `tailscale serve`) | read; set state (allowed because the proxy looks local: anfs-4ojg); no way to answer a question (anfs-0cdi) | read only (this host's) | not in the ui; Remote Control in the Claude app |
| Phone (Remote Control) | through a session | a session may run `anfs inbox approve -y` for merge and install (recorded as its actor) | the chat |
| Mac terminal | chat, or editing the item | `anfs inbox approve` (push and policy only here, the id typed back) | the chat |

## Flow 5: it lands

- **Dispatched work**: `land: [merge, install, push]` after `verify:`; anfsd performs each given
  step with fixed argv (ff-only merge into the live clones, `ppm install` of changed packages,
  `git push origin main`), closes the report. Sound, tested, and unused while dispatch is off.
- **A person-started session's work** (the common case): commits on a branch with `Chorus-Item:`;
  merged by the session or the person by hand, or through `anfs inbox request merge --job`
  (records it, same ff-only); pushed by hand. On Sapphire, every pull and push goes through
  sapphire-main, which other sessions reach by Remote Control.
- **Docs**: committed on main (`git commit --only`, the trailer), never pushed by an agent unless
  asked; another host sees an item only after a push and a pull, so Waiting on you on each host
  shows that host's clone of the docs.

## Flow 6: another host or harness

- **The bus is one** (since 2026-12-15): Sapphire's events are on mbp2 within seconds
  (`source.updated` seen end to end today). The hub sees everything; the leaf sees the hub's.
- **Nothing else is**: leases, the inbox, the policy records, notify state, the ui and Waiting on
  you are per host. The unified ui plan (anfs-n9lr, deferred) aggregates by `ssh host anfs
  connect`, designed before the bus spanned hosts.
- **Harnesses**: OpenCode and Pi get the brief and the gate; they get no role, no wake, no inbox
  line, no notification of their waiting. Remote Control is Claude's only; another harness (pi,
  opencode, agy) and the ui cannot join a conversation.
- **Cross-host git**: one session per host owns the network (sapphire-main), by convention.

## Where the built does not match the design

| Design | Built |
| --- | --- |
| D13: one dispatcher per harness, gate and report | two owners on Claude Code (stack/claude's coordinator hook, stack/chorus's gate hook); no report role: no `io.anfs.agent.*` type in the registry |
| D12: chorus the one manager of harness drop-ins | not built; stack/claude's settings merge is the shared mechanism (records/cwsm3qeznf-harnesses.md's decision 1 is what exists) |
| D16: dispatch, the inbox and the coordinator move into chorus | D20 put `anfs agents`/`anfs inbox` in core/anfsd (only there with the bus); the coordinator adapter went to stack/claude (`wsm.d/claude`, Oct); `coordinator:`/`anfs:` are wsm's keys. "wsm stops writing harness settings" is done (agents/06 to-stack, wsm-d) |
| D20: the chorus package installs light, no bus | stack/chorus ships `chorus notify` and its user service, which need the bus (optional, installed by `chorus notify install`) |
| D14: reports are the workflow package's | `chorus report` lives in stack/chorus "until that package exists" |
| agents/06: the coordinator is a companion; reliability is dispatch plus the inbox | dispatch is off on the hub; the companion has no lease now; what the person actually relies on is items and the ui |
| anfs-n9lr: one ui via ssh aggregation | the hub already holds every host's events |
