---
type: document
kind: review
created_at: "2026-12-16T13:08:16+08:00"
---

# The design as discussed (2026-12-16): an adversarial critique

Attachment of [anfs-m2a6](anfs-m2a6-review-the-agent-workflow-end-to-end.md). Attacks "The design
as discussed (2026-12-16)" and the item's `## Decisions`, checked against the code and docs as
installed on mbp2 on 2026-12-16: core's AGENTS.md (wsm, Events, Leases, The bus, Dispatch),
core/nats's `bus.sh` (the rendered server.conf), stack/chorus's README and FORMAT.md, stack's
harness packages (claude, opencode, pi, antigravity, hermes, herdr), `records/mwuwe6que9-chorus.md`,
`records/4oxn1ouk65-agents.md`, and read-only state (`anfs src ls`, `wsm repo ls`, `wsm ls`, `wsm id`, `chorus
project list`, the 2026-12-11..16 Claude Code transcript of session bb8e0cfc). Sapphire was not
read; anything said of it comes from the item and anfs-5dab. "Unsure" marks what was not verified.

## Findings, by severity

### C1. The strict write gate sees a small minority of the writes (critical)

**Claim attacked:** "the gate is on writes in a managed space; only its lead and the lead's crew
may write" (design 5), found by "the nearest `chorus:` stanza up the tree" (design 3).

**Failure:** a session that is not the lead runs `sed -i`, `git commit`, `chorus new item`, `anfs
report`, `ppm install`: none is a write the hooks see. And where the hooks do see a write, the
path is usually in a job worktree outside `~/spaces`, where "up the tree" finds no stanza, so the
path is unmanaged and allowed.

**Evidence:**
- stack/chorus README, "The harness adapters": "Bash commands that change files are not checked in
  any harness (plan 03)"; Claude Code's handler matches `Edit|Write|MultiEdit|NotebookEdit` only.
- The transcript of the session that produced this design (bb8e0cfc, 2026-12-11 to 12-16, main
  thread and subagents): 245 Edit/Write calls against 11,407 Bash calls, among them 647 `sed -i`,
  147 `git commit`, 80 `git merge`, 58 `git rebase`, 79 `git worktree add`, 76 `chorus new`, 71
  `ppm install`, 7 `chorus state`. Of the 245 Edit/Write paths, **187 (76%) are under `~/work/<job>/`**
  (`~/work/vsm/stack/...`, `~/work/chorus-guard/stack/...`), 46 under `~/spaces`.
- Dispatched runs load no user hooks at all: core AGENTS.md "Dispatch", `claude -p ...
  --setting-sources=` ("loads no user, project or local settings file (no hooks ...)").
- stack/antigravity and stack/hermes are a `package.yml` with `meta.agent` and nothing else: no
  chorus adapter exists for them (`chorus hooks status` lists three harnesses).

**Fix:** decide the threat model in one sentence, then build to it.
- If it is *accidents* (the 2026-12-16 pain: sessions stepping on each other), keep today's
  resolution (path, then git common directory, then the repo's project, as `chorus check` does),
  not a directory walk for a stanza, so worktrees in `~/work` are covered; and accept that it is
  advice with a speed bump, not a guarantee.
- If it is *enforcement*, hooks are the wrong layer. The one mechanism in the system that covers
  Bash too is the sandbox anfsd already gives dispatched runs (`filesystem.allowWrite`); Claude
  Code's sandbox could do the same for an interactive session started by chorus (unsure: whether
  a session's sandbox write list can be set per session at start without breaking the person's
  own settings; Claude Code only).

### C2. A cross-host only-if-empty KV lead record does not fit the bus as built (critical)

**Claim attacked:** design 4: "a JetStream key-value entry per space ... claimed only-if-empty
(so exclusive across hosts), kept by the lease's heartbeat, expiring with it".

**Failures:**
1. **Where the bucket lives.** Each host's NATS is its own JetStream domain (core AGENTS.md "The
   bus"; bus.sh renders `domain: <host>`). A KV bucket lives in one domain, so "exclusive across
   hosts" means every host claims in the hub's domain, mbp2's. Sapphire's claims cross the leaf
   link as `$JS.mbp2.API.>` requests (not denied: the leaf's remote denies only `anfs.>`). Unsure
   whether KV puts (`$KV.<bucket>.<key>`) from a domain-qualified client route correctly through
   the leaf: T1 tests it.
2. **Who may write it.** No NATS user fits: `reader` and every layer user may publish only the
   consumer API (`ANFS_BUS_CONSUMER_API`, bus.sh); `anfsd` and `admin` have no permission block
   (everything). A hook would need the person's `admin` password or a new user, on every host.
3. **Partition.** The hub is a laptop (mbp2; unsure it is a MacBook, the name says so). Lid shut,
   Wi-Fi change, or Sapphire's link down (`ANFS_NATS_UNREAD`: 1Password locked or Touch ID timed
   out at `anfs bus restart nats`, anfs-x8pq): no claim can be made. Fail closed and Sapphire
   cannot write in any managed space while mbp2 sleeps; fail open (chorus's adapters fail open by
   design, README) and exclusivity is gone exactly when the hosts are apart, the only time it was
   needed.
4. **The TTL has no right value.** The local lease frees a dead holder at once by checking its pid
   and start time (Leases: "Live when ... the pid runs with its `pstart`"). Another host cannot
   check a pid, so it has only the TTL. The lease's renewals come from `wsm listen`, which **exits
   when it wakes** and leaves the lease `working`, unrenewed, for `work_ttl` 2 h (Leases). So
   either the KV TTL is about 2 h (a crashed or slept lead blocks its space on every other host
   for 2 h) or about 90 s (a lead loses its role during any long tool call, build, or laptop
   sleep, then finds its own writes refused mid-task). Only Claude Code has a listener at all
   (stack/claude's adapter); OpenCode, Pi and the rest would never renew.
5. **Split brain on heal.** During a partition each host's local lease is live; when the link
   returns, one renewal's compare-and-set fails. The loser is mid-work with uncommitted edits, and
   strict starts refusing its writes. Two sources of truth (the lease file, the KV entry) also
   disagree whenever a write to one succeeds and the other fails (the 10 s SessionStart budget,
   stack/claude README).
6. **The need is weak.** Two hosts never share a working tree; their sessions collide only at
   `git push`/`pull`, which already refuses a non-fast-forward. And the existing per-host
   exclusivity is unused today: "`wsm lease ls`: none" on the hub (flows.md), 3 of 6 installed
   spaces `coordinator outdated` (`wsm ls`, 2026-12-16), and nobody noticed.

**Fix:** drop cross-host exclusivity. Keep leases host-local; their `lease.claimed`/`.released`
events already reach the hub, so the hub can *show* "anfs-dev led on mbp2 and on sapphire" as a
warning in the queue. If it is ever needed: anfsd on each host is the only KV writer, mirroring
its host's live (pid-checked) leases with a short TTL renewed by anfsd, not by the session; a
partition is a visible warning, never a refusal.

### C3. "Work tied to repos by remote URL, leads derived" has no answer for the repos worked most (critical)

**Claim attacked:** design 6 and the decision of 2026-12-16: "a unit names the repos it concerns by
identity (the remote URL, resolved by wsm to wherever it is cloned) ... the lead of a piece of
work is derived (the repo's space now, then the nearest stanza)".

**Failures:**
- **Sources are in no space.** core (`git@github.com:anfs-io/system.git`) and stack are anfs
  sources under `~/.local/share/anfs/sources`, not repositories of any `space.yml` (`anfs src
  ls`, `wsm repo ls`). "The repo's space now" is undefined for the two repos that took most of
  this week's work. The anfs-dev *source* repo (`anfs-io/dev-anfs`) is worse: it defines the
  spaces (`spaces/anfs-dev/space.yml`) and is cloned in none of them.
- **Derived is per host, so not deterministic.** The inputs are each host's source checkouts
  (pulled at different times: `fetched 23h ago` vs `4h ago` on mbp2 alone) and each host's clones.
  mbp2 has no `cnfs/cnfs-dev` space at all, while cnfs's converted backlog lives in
  `~/spaces/cnfs/cnfs-dev/docs` on Sapphire (anfs-5dab); `cnfs/appwork/appwork` and `rws/infra`
  are `not installed` on mbp2. `wsm move` commits in two sources (AGENTS.md "Moving a resource");
  until both are pulled on the other host, the two hosts derive different leads for the same repo.
- **URLs are not identities as written.** On one host: `anfs-io/system.git` (with `.git`) and
  `anfs-io/docs` (without); `wsm repo ssh` rewrites a clone's origin from https to ssh while
  `space.yml` keeps https (wsm: "an https URL in it is noted"); core's GitHub name is already
  `system`, a rename that happened. A fork (origin is the fork, upstream the original), a mirror,
  or a clone with a second remote gives another URL for the same work.
- **Shapes it cannot place:** one repo declared in two spaces (nothing forbids it; none today);
  a monorepo with several units (fine: units name the same repo; but then every item in it has
  the same derived lead, so units cannot be split between leads); a unit spanning repos in two
  spaces with different leads (two derived leads for one item: undefined); a repo not cloned on
  this host (no space here, so no lead here, while the other host has one).
- Three repo vocabularies would coexist: `chorus.yml`'s `repos:` (anfs aliases and wsm ids,
  FORMAT.md 2.6), an item's `repos:` ("repo names", 2.3) and units' URLs (new).

**Fix:** identity is a name declared once in the backlog: `chorus.yml`'s `repos:` (as today), each
with an optional `url:` used only to *match* a clone (normalized: host, owner and name,
lower-cased, `.git` stripped, ssh and https equal) and an `aka:` list for renames. The lead of a
unit is **declared** in the unit (`lead: anfs-admin`, a space), not derived from where a clone
happens to be; a unit with no `lead:` is the backlog's default. Deterministic on every host that
has pulled the docs; a move or rename is a one-line docs edit, which is visible and reviewable.

### H4. Two leads on one backlog contradicts strict (high)

**Claim attacked:** "anfs keeps two roots (anfs-dev, anfs-admin), each with its lead, sharing one
backlog" together with strict ("only its lead and the lead's crew may write").

**Failure:** the backlog is `anfs-dev/docs`, a repository of the space anfs-dev (`wsm repo ls`).
anfs-admin's lead writing an item about the website writes in anfs-dev's space: refused under
strict. The same holds for every cross-space report the design wants ("a bug another space's agent
hits is one message to the owning space's lead": the owning lead must then write the item in its
own backlog, fine; but `anfs report` already writes into the target space, via Bash, unseen, C1).
Also "units with no repo belong to the lead of the docs repo's space" gives anfs-admin nothing.

**Fix:** a backlog repo is shared by every lead whose stanza names it: always writable by them.
Gate code repos only.

### H5. Strict first, before the escape hatch exists, blocks the person's real pattern (high)

**Claim attacked:** "chorus starts strict ... loosen only where real friction shows" and "a
session asked to work in another space restarts there (or hands the work to that space's lead)".

**Failure:** the session that wrote this design edited core, stack, anfs-dev/docs and
anfs-admin/website: two spaces with separate leads and two repos in no space (C3). Under strict it
would have been refused at the website, with a restart (losing the context that made the edit
cheap) as the only path, because the hand-off ("over the bus", S3) is a later slice. "Loosen where
friction shows" turns each refusal into one more low-value ask of the person: the pain the design
starts from ("caught in the middle of low-value asks").

**Fix:** ship the gate in *report* mode first: every would-be refusal an `agent.gate.blocked`
event (S1 already proposes it) and a line to the agent, nothing refused. After a week, count them
per space (`anfs events ls --type agent.gate.*`), and turn strict on per space where the count is
low and the blocks were right.

### H6. "The lead's crew" cannot be recognized, only claimed (high)

**Claim attacked:** "crew acting for a first mate (its subagents; another host's session asked
over the bus) may write".

**Failure:**
- Subagents: in Claude Code a subagent's hook input carries the parent's `session_id` plus an
  `agent_id` (stack/claude's adapter skips inputs with `agent_id`), so "same session" works there.
  OpenCode's subagents are child sessions with their own id (unsure: whether its plugin API gives
  the parent id); Pi has no subagents of its own (unsure). Not one rule across harnesses.
- Another host's session: there is no identity on the bus. Events' `actor`, `actorspace` and
  `actorrole` are "what the writer says: a claim" (AGENTS.md "Events"), attested only for
  dispatched runs; a leaf's user on the hub has no permissions block (bus.sh). A session becomes
  crew by saying so (some `chorus crew <msg>` it runs itself), which any agent can do. So the
  machinery buys nothing over the agent reading the message.

**Fix:** drop "crew" as an identity. Gate on the *work*, not the actor: a write is in order when
the session declared an item (its branch, or `Chorus-Item:`) whose unit's lead covers the path.
A crew member on another host works on that item's branch; the lead stays the one who merges.

### H7. "Spaces only" and renaming "project" break shipped interfaces for a word (high)

**Claim attacked:** design 1: "chorus's 'project' becomes 'a space's backlog'".

**Failure:** a backlog is not a space's: `anfs` serves anfs-dev, anfs-admin and core and stack,
which are in no space (`chorus project list`: one project, governing two sources and four space
repos). The rename touches: `chorus project list|show|add|remove`; stack/chorus's `meta.rpc`
(`read: [... "project list", "project show"]`), which core's `anfs rpc` matches as exact verbs
(AGENTS.md "The toolkit API": anything else is `refused: chorus <verb> is not in its package's
meta.rpc`), so the ui's Project select breaks unless chorus and the ui ship together;
`CHORUS_LEVEL='anfs=warn'` keyed by project name; FORMAT.md 2.6 and CONVERTING.md; cnfs's converted
docs on Sapphire (cnfs-6gmi) and the open fixes for them (anfs-5dab). It also adds a second knob:
the stanza's `strict` beside `chorus.yml`'s `level` beside the machine's `CHORUS_LEVEL`.

**Fix:** keep "project" (or "backlog") as chorus's own concept, N spaces to 1 backlog. "Spaces
only" can hold for wsm and the person's vocabulary without renaming chorus's CLI.

### M8. The stanza and its keys are underspecified (medium)

- **Keyed by what?** Leases are by space `id:` (survive `wsm move`); anfs-admin has **no id**
  (`wsm id anfs-admin/`: `no id`), so it can have no lease, no events scope, no KV key by id. Keyed
  by path, a `wsm move` orphans the record and every message addressed to the old path.
- **Read at session start, changed mid-session.** A pull that adds a stanza carves a subtree out
  of a running lead. Its crew's writes there start failing; the KV entries must be released by the
  old lead, which learns of it only through a `source.updated` wake, Claude Code only. The gate's
  budget is one `git rev-parse` and reads from chorus's cache (README "check": about 35 ms), whose
  invalidation stats `chorus.yml` files, not `space.yml`s: a new input.
- **Two coordinators during the migration:** stack/claude's adapter still claims `coordinator` at
  every installed space's root by default (`coordinator:` absent is `claude`), beside a new lead.
  `wsm ls` already shows the recorded policy going stale (`coordinator outdated` on lgat/next,
  cnfs/orig, anfs-dev).
- **The trigger:** design 4 says the lead "at start" works out its spaces; the notes say the claim
  happens "at the first write in the space". A session started in `~` or `~/work` has no space at
  start. Pick one.

### M9. The bus as the agent channel (medium)

- **No lead yet:** a message to a space with no holder sits in the stream, but a role's cursor that
  does not exist starts "at the ends of the current files" (AGENTS.md "Events", `--cursor`), so
  the first lead to claim never sees messages sent before its claim.
- **Hub down:** a leaf's message waits in its own `ANFS` until the hub sources it, then the
  recorders copy it; delivery is eventual, fine, but "reaches its lead wherever it runs" has no
  bound and no sender-side signal.
- **Privacy:** every message is recorded into every host's `.bus.jsonl` for good (the recorder,
  "files keep everything") and readable by `reader`, whose password the ui's container mounts;
  there is no per-space ACL. Agents will paste stack traces, env dumps and tokens into a "line".
  Open question 5 ("never prompts or file contents") is not answered for messages.
- **Ordering and duplicates:** delivery is at-least-once (a new holder's batch "comes again",
  Leases); `--after` is id order and skips late lines (Events). "No acks" in the protocol vs
  anfs-basy's receipts: one of them is wrong.
- **Fix:** a message is a pointer by schema (an item, report or run id and a title, nothing
  free-form), so the cap and the privacy rule are the same rule; a role's cursor is created with
  the space (or at the first message), not at the first claim.

### M10. Harness capability levels: only one level enforces anything (medium)

- **Hooks** (Claude Code, OpenCode, Pi): edit tools only (C1). Pi's adapter is `untested` today
  (1.10.0 outside `>=1.9.0 <1.10.0`, flows.md): adapter drift is the normal state.
- **No hooks** (antigravity, hermes): "git pre-commit and the brief". The pre-commit backstop is
  not built (plans 03 and 06), is skipped by `--no-verify`, fires after the work is done, and
  cannot tell which session committed unless the harness was launched with an identifying
  environment (a wrapper: then it is "driven from outside", not "no hooks"). The brief is advice.
- **Driven from outside** (herdr): herdr-core runs terminals and offers list, attach, read, send
  and wait; agents report their state by OSC 7501 (stack/herdr README). It cannot see or refuse a
  tool call. It can hold a lease (a wrapper's pid) and wake an agent (`hc send`, typing into its
  prompt). So: lease and wake, no gate. Note its socket is "run commands ... as you" for anyone
  who connects.
- **Fix:** two levels, named for what they are: *guarded* (hooks on edit tools) and *advised*
  (brief, and after-the-fact detection: a `post-commit` that emits an event when a commit lands in
  a repo whose lead is another session). Do not promise exclusivity for the second.

### M11. Most of the design is not aimed at the person's stated pain (medium)

| Pain (the item, 2026-12-16) | What the design builds | What would relieve it |
| --- | --- | --- |
| Too many places to watch (Sapphire's `anfs inbox`) | the queue (good) plus leads, KV, stanza, crew | chorus-notify already consumes every host's events at the hub: add `approval.requested` and `run.resolved outcome=inbox` to it, and the ui's Waiting on you reads them from the hub's stream; anfsd's notify off |
| Low-value approvals, Touch ID on every push | **parked** | push credentials that do not prompt per push (an ssh key in the agent for the session's lifetime, or a deploy key on sapphire-main: unsure which fits the person's 1Password setup); `approvals: push: auto` for docs repos; the skill's rule "don't ask to push, say it's ready" |
| Sessions stepping on each other | strict gate, leads, cross-host KV | they collide in one working tree on one host: a host-local "who is editing this work tree" marker (written at a session's first edit there, warned about to a second session). Cross-host, git already refuses |
| Cross-space bug reports | messages to a space's lead | `anfs report` already files into the target space and emits `report.filed`, which is in `ANFS_LEASE_WAKE`: the missing piece is that no lead holds the lease (flows.md), not a new channel |

Deferrable without loss: cross-host KV (C2), URL identity (C3), the "project" rename (H7), crew
(H6), herdr as a level (M10), the operations lane.

### L12. Smaller points (low)

- `strict` is per space, but the person's decision says chorus "starts strict": a global default
  for opted-in spaces. Say which wins.
- "Reading any space is always fine": `chorus brief` and the stanza read are cheap, but a crew
  member on another host reads that host's clone, possibly stale (C3's per-host inputs).
- "One lead per space group; a session holds at most one lead lease": with nested stanzas a lead
  of `lgat` and a carved-out `lgat/next` lead are two sessions; the person's single "one agent to
  talk to" then is several again. Unsure whether the person wants nested carve-outs at all today
  (none exists: no `chorus:` stanza in any `space.yml`).

## The minimal-viable alternative

1. **One queue at the hub** (S2 as written, minus leads): items with `needs: person` from the
   docs repos the hub has, plus every host's `approval.requested` and unhandled runs from the
   hub's stream; one notifier (chorus-notify); one prompt line. Nothing new on the bus.
2. **Leads are today's coordinator lease, renamed, host-local**, claimed at a space's root
   (unchanged), made harness-neutral later; their events already reach the hub, which shows who
   leads what on which host and flags two holders of one space as a queue entry. No KV.
3. **The gate warns, then counts**: today's branch rule unchanged; a second rule, "another live
   session leads this work tree's space on this host", warns and emits `agent.gate.blocked`;
   strict per space only after the counts say it is cheap. Backlog repos never gated.
4. **Identity stays declared**: `chorus.yml`'s `repos:` ids, an optional normalized `url:` to
   match clones, `lead:` on a unit. No rename of "project".
5. **Messages are pointers** (`chorus msg <space> <item|report id> "<title>"`) as events into the
   target space's scope, waking its lease holder through `wsm listen`; cursor made with the space.
6. **The parked pain first**: push credentials and the "can I push?" asks, before S3.

## The falsifying test plan (two Macs, cheapest first)

Each test names the assumption it can break. T1-T3 need no code and under an hour together.

| # | Assumption | How | Breaks it if |
| --- | --- | --- | --- |
| T1 | A KV in the hub's domain gives Sapphire only-if-empty claims | mbp2: `anfs bus nats -- kv add lead --ttl 2m` (per-key TTL needs the stream's `allow_msg_ttl`; unsure natscli 0.5.0 sets it). Sapphire: `anfs bus nats -- --js-domain mbp2 kv create lead anfs-dev sapphire`; mbp2: `anfs bus nats -- kv create lead anfs-dev mbp2` | Sapphire's create fails or times out (routing, permissions), or mbp2's create succeeds (no exclusivity) |
| T2 | Claims survive a partition and a sleep | After T1: turn Wi-Fi off on Sapphire 3 min; time a `kv create` from Sapphire (fails how fast?); on mbp2 watch the key expire and create it; restore Wi-Fi and `kv update` with Sapphire's old revision. Then close mbp2's lid 5 min and try from Sapphire | Any of: Sapphire's call blocks longer than a hook's 5-10 s; after heal both hosts believe they hold it; no claim possible while the hub sleeps |
| T3 | "Derived" leads agree across hosts | On each Mac, read-only: `anfs src ls --json` and `wsm repo ls --json`, normalize each URL (host/owner/name, lower-case, no `.git`), map URL → space (or `none`); `diff` the two outputs | Any repo maps to different spaces, or to `none` (core and stack will: C3) |
| T4 | A PreToolUse write gate sees the writes that matter | Already run on bb8e0cfc (C1): repeat on Sapphire's sessions (appwork, sapphire-main) with the same `jq` over `~/.claude/projects/*/*.jsonl`: Edit/Write vs Bash writes, and paths inside vs outside `~/spaces` | Bash writes outnumber edit-tool writes, or most edit paths have no stanza above them |
| T5 | Strict costs little friction | Replay: for each Edit/Write path in the last week's transcripts, compute the path's space and the session's start space; count would-be refusals per day | More than a handful a day for the person's normal sessions |
| T6 | Crew is recognizable | One Claude Code session with a subagent that edits a file, one OpenCode session with a subagent, a Pi session: log each PreToolUse input's session id fields | Any harness gives a subagent a session id unrelated to its parent with no parent field |
| T7 | Messages to a space reach a lead that claims later, once, in order | mbp2: no holder for a test space; Sapphire: emit three events into it with the link down; restore; claim on mbp2 and `wsm listen`; kill the listener mid-batch and claim again | The first claim misses messages (the cursor starts at the end), or a message arrives twice with no way to tell |

Run T1-T3 before any of S1-S5 is written as items: if T1 or T2 breaks, design 4 goes; if T3
shows disagreement, design 6 needs declared leads (C3's fix) before the gate can use it.
