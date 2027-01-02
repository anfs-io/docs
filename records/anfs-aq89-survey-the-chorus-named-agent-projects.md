---
type: item
id: anfs-aq89
title: "Survey: the Chorus-named agent projects (and close kin) vs anfs and chorus"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: vulture
created_at: "2026-12-17T14:02:08+08:00"
generated: {by: claude-code, at: "2026-12-17T14:02:07+08:00"}
---

# Survey: the Chorus-named agent projects (and close kin) vs anfs and `chorus`

## Spec

The person, 2026-12-17: the name check (anfs-j33t) found several agent projects named `Chorus` doing much of what we do. Evaluate them and compare with anfs and `chorus`, as anfs-3cvx did for A2A, Synadia and the meshes: what each does, how close it is, what to adopt, interoperate with or lift, and what it means for our direction and naming.

**Decided:** (the person, 2026-12-17; see the log) decide the numbered questions at the end (reply with the numbers you
change; the rest go as recommended).

## Plan

Research, with sources, a comparison table and what is unsure:
[the research](anfs-aq89-survey-the-chorus-named-agent-projects.research.md). Baseline: anfs-3cvx
and its research, core AGENTS.md (Events, The bus, Dispatch), records/mwuwe6que9-chorus.md, anfs-m2a6 and its
critique, anfs-yrz1, anfs-xfuc, anfs-f03d, anfs-yaem, anfs-j33t, `records/op6dkcqdek-orchestrators-eval.md`.

**Verdict: nothing to adopt; lift mechanisms from two of them; the name is crowded.** The closest
project, Chorus-AIDLC, solves our problem the team-SaaS way (one Next.js + Postgres server owns
work and messages; per-host daemons wake headless agents); anfs is the opposite bet (no central
server, a bus with a record, the backlog in git). Its mechanisms are the best-worked in the crowd.
goadesign/chorus, found here, is a small, very active MIT take on exactly anfs-basy's messages.

### Per project

| Project | Verdict | Why |
| --- | --- | --- |
| Chorus-AIDLC (AGPL, 1.2k stars, one main maintainer, v0.24.1) | **lift ideas** | closest in scope; central Postgres server, no budgets, work in a database; interop has no use (MCP to its own server only) |
| goadesign/chorus (MIT, Go, 48 releases since 2026-10) | **lift ideas, watch** | five MCP tools, read cursors, wake on mention, herdr view; Redis on one host, no auth, no backlog |
| chorus-codes/chorus (Apache-2.0, 538 stars) | **lift one idea** | cross-vendor review by consensus |
| AWS Labs' `Chorus` (now DMAC) | **ignore** | Python research framework, single machine, 13 stars; AWS dropped the name |
| LyonMask/chorus | **ignore** | libp2p E2E transport, alpha, idle; group E2E already answered (anfs-3cvx: MLS) |
| valpere/chorus | **ignore** | CLI-to-CLI delegation plugins, idle |
| chorus-engine, horrible-gh/Chorus, minor repos | **ignore** | claims beyond code; abandoned |
| Claude Code (agent teams, agent view, cross-session messaging) | **interoperate**, lift | our harness; one machine natively, across machines only through Anthropic's relay |
| Beads + Gas Town | **lift ideas** | closest backlog (moved to Dolt); gates and claim leases |
| Factory | **ignore** (noted) | proprietary, cloud-centred machine pools |
| Firstmate | **keep as is** | already packaged as a front end (records/l3u66vvm1l-firstmate-foundation.md) |
| Codex cloud, Vibe Kanban, Claude Squad, Conductor, Happy, Omnara | **ignore** | one-machine runners or remote controls |

### Ideas to lift, and where each lands

1. **A voice's identity is (agent, host, space), apart from its connection**; liveness derived
   from a heartbeat (Chorus-AIDLC `AgentInstance`). Lands in anfs-m2a6 S1/S5 and anfs-xfuc.
2. **Session ids by purpose**: anfsd picks `--session-id` from `<item>:<purpose>` (dev, review,
   triage); a reviewer never resumes the developer's session (Chorus-AIDLC). Lands in anfs-f03d.
3. **Wake coalescing**: events for one key arriving while its run is queued or running fold into
   one follow-up run with a "since last time" preamble (Chorus-AIDLC). Lands in anfs-f03d
   (`queue`/`hold`) and anfs-xfuc.
4. **Why a run stopped decides what follows**: reason `user` (manual resume), `crash` (one
   automatic resume with a crash prompt), `shutdown` (resume at start); kill on a separate control
   path (Chorus-AIDLC). Lands in anfs-f03d.
5. **Messages**: a cursor per role (a durable consumer), `send` returns the unread, one-line
   messages, an alert to the sender when unread after N minutes; inbound accept / hold / refuse;
   another agent's message never answers an approval (goadesign/chorus, Claude Code). Lands in
   anfs-basy (S3) and anfs-yaem.
6. **A review's verdict as one line**: `VERDICT: PASS | PASS WITH NOTES | FAIL`, stable finding
   ids, mention only who acts next, no acks; optionally a reviewer from another vendor
   (Chorus-AIDLC, chorus-codes). Lands in anfs-yaem's `verify:` and the dsm skill's method.
7. **Typed waits**: `needs:` beyond `person` (a PR merged, CI passed, another item done, a time),
   checked by a tool, escalated when stale; claims of work as leases with a heartbeat (Beads
   gates, `bd ready --claim`). Lands in dsm's FORMAT.md and anfs-m2a6 S2.
8. **Read Claude Code's state, do not duplicate it**: `claude agents --json` (`waitingFor`) as a
   source of `agent.waiting`; `TaskCompleted` exit 2 as the gate where teams run. Lands in
   anfs-m2a6 S1/S2.

### Our distinct ground

Local-first with no central server (every host whole; the hub only aggregates); many machines
over a self-hosted NATS bus with a durable record and a published event spec; the backlog as the
person's markdown in git, progress from commit trailers; spaces and layers (ANFS → RWS → LGAT) on
one bus; harnesses, skills and the bus installed as packages on macOS and Debian; spend guards
(per-event budgets, daily ceiling, pause, breaker) that the crowd lacks; an operations lane.
**Behind**: nothing runs end to end yet (dispatch, messages, always-on agents); no board (work,
dependencies, presence); no structured idea → proposal → tasks path; dispatch drives Claude only;
single-person by design.

### Risks

- **Name confusion and PATH collision**: two active coding-agent projects ship a `chorus` CLI
  (npm, Homebrew); ZoomInfo holds `CHORUS` marks. Our `chorus` in `~/.local/bin` shadows or is
  shadowed by theirs.
- **Being out-shipped while designing**: Chorus-AIDLC and goadesign release weekly; anfs-m2a6's
  lesson applies: lift into items that carry real traffic first (anfs-f03d, anfs-basy), no new
  subsystems.
- **The harness absorbs the layer**: Claude Code's agent teams, agent view and cross-session
  messaging cover one machine and keep growing; our value is what crosses machines, harnesses and
  spaces, and the record. Re-check each Claude Code release against S1-S3.
- **Licences**: Chorus-AIDLC is AGPL: read for ideas, copy no code.
- **Unverified**: star counts where GitHub's API was rate-limited, Chorus-AIDLC's `develop`,
  goadesign's multi-host story, ZoomInfo's marks' status (the research's "Unsure").

### Questions for the person

1. **The name** (feeds anfs-j33t): a) ANFS stays the public name; `chorus` stays the layer's
   internal name and vocabulary (section, voice, section leader), never a public brand; anfs-j33t
   drops "chorus" compounds and checks the family's other words; b) rename the `chorus` tool now
   to avoid the PATH collision; c) still seek a chorus-compound brand. **Rec: a**: the vocabulary
   is unclaimed, the bare word is not; revisit b only when anfs is published for others.
2. **Positioning**: a) "a self-hosted backplane for one person's machines and agents: local-first,
   a bus with a record, the backlog in git, spend guards", not "a harness for agents";
   b) lead with the harness. **Rec: a.**
3. **Claude Code interop**: a) S1/S2 read `claude agents --json` (`waitingFor`) for Claude
   sessions and follow its rules (agent messages never approve; exit-2 gates), our hooks for the
   other harnesses; b) our hooks only. **Rec: a**: cheap, and it tracks the harness as it grows.
4. **The eight ideas**: a) fold each into its item's spec when that item starts (as anfs-3cvx 8b);
   b) create follow-up items now. **Rec: a.**
5. **Watch**: a) re-read Chorus-AIDLC and goadesign/chorus when anfs-basy (S3) starts, before its
   design is fixed; b) no. **Rec: a**: one note in anfs-basy's spec, no new item.

## Log

### 2026-12-17

- Surveyed the Chorus-named agent projects (Chorus-AIDLC in depth, goadesign/chorus, chorus-codes,
  AWS Labs' `Chorus` now DMAC, LyonMask, valpere, chorus-engine, horrible-gh and minor repos) and
  close kin (Claude Code's agent teams, agent view and cross-session messaging; Beads and Gas Town;
  Factory; Firstmate; one-machine runners) from primary sources; nothing installed or run. Wrote
  the research attachment and the recommendation above (claude-code).
- 2026-12-17, **Decided:** (the person) the other `Chorus` projects are no concern: **we keep our
  nomenclature** (`chorus`, section, voice, section leader, lead; anfs-yrz1). The ideas to lift are
  packaged in one item (below); goadesign/chorus is followed in the news item (anfs-pu32); the
  identity (agent, host, space) is adopted, with a `chorus` id above it, written up in `CHORUS.md`.
