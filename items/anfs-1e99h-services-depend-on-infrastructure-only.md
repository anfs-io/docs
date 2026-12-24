---
type: item
id: anfs-1e99h
title: "Services depend on infrastructure only: agm and anfsd talk over the bus, not each other"
kind: plan
state: ready
unit: agents
alias: [haven]
created: 2026-12-24
generated: {by: claude-code, at: "2026-12-24T11:41:45+08:00"}
---

# Services depend on infrastructure only: agm and anfsd talk over the bus, not each other

**Decided:** (the person, 2026-12-25) the principle: a service (anfsd) depends only on infrastructure (core, the bus). Tools sit on top. A service learns what it needs through the bus, never by calling a tool, and runs what is declared as work (a CI runner running a script is not a dependency). Tools tell it two things by declaration: what to run on which event (callbacks), and the state it needs (published on the bus). anfsd knows no tool.

Found today: anfsd `depends: [nats, agm, linger]` because it runs `agm status --json` at each start and SIGHUP for the agent declarations; since anfs-72pd1's library (kernel 64c0f656) agm calls anfsd's functions (pause, runs, up/down, redispatch) without declaring it: a cycle ppm never saw (agm broke until `ppm install anfs/anfsd`). The commands belong in agm (the person's command for agents); how the two talk is what changes.

The design, to settle:
- agm publishes each agent's declaration on the bus when it changes, as last-known state (one subject per agent; JetStream's last message per subject, or a KV bucket); anfsd reads the last state of every agent at start, so it needs agm neither running nor installed.
- agm's requests (pause, resume, up, down, redispatch) are events on the durable stream (`dispatch.pause.requested`, by whom, why); anfsd consumes, acts, publishes the result (`dispatch.paused`). A request sent while anfsd is down is applied when it starts (the property the pause flag has today).
- agm's reads (run ls, show, logs, agent state) are NATS request/reply to anfsd; anfsd down answers "anfsd isn't running".
- Result: agm depends on nats, anfsd on nats and core; neither on the other. Today's library (`~/.local/lib/anfsd/anfsd.sh`) goes.

Asked (answered below):

1. The subjects and their names follow the REST grammar's bus mapping (anfs-gptfs: `<noun>.<past>` for what happened, a request form for what is asked): yes?
2. Agent state as last-message-per-subject on the ANFS stream (no new bucket), rather than a KV bucket: yes?
3. The pause is durable on the bus alone (the flag file goes), once a test proves a pause sent while anfsd is stopped holds after its start: yes?
4. Order: after the REST grammar is decided, before anfsd's Go commands (anfs-72pd1's later step, now not needed): yes?

**Decided:** (the person, 2026-12-25) anfsd's remaining migration folds into this item and herdr (anfs-t1eky), one design not three: anfs-9h15d (handlers on the bus: a package declares the events or clock it takes, anfsd runs its command) is this item's callbacks; anfs-0y7yr (anfsd without event runs) and anfs-rbutu (fenced headless work through agm) are herdr's. anfs-fz216's remainder goes with the space.yml migration (anfs-98gdy); anfs-d3bd6 (the suite after a merge as the developer package's handler) waits for the developer package's name (anfs-lgdqk).

**Decided:** (the person, 2026-12-25) Q1: yes, the subjects follow the REST grammar's bus mapping (`<noun>.<past>` for what happened, a request form such as `agent.pause` for what is asked), in whatever exact form anfs-gptfs settles.

**Decided:** (the person, 2026-12-25) Q2: a KV bucket, not the ANFS stream: the stream keeps 90 days and 1 GiB, discarding the oldest, so an unchanged declaration would vanish. Events stay on the stream; current state (each agent's declaration, and the pause: Q3) goes in KV, watched by anfsd. The bucket's name is the build's (one per owner, e.g. agm's, as the ownership principle has it).

**Decided:** (the person, 2026-12-25) Q3: yes, the pause lives in the KV bucket alone and the flag file goes, once a test proves a pause sent while anfsd is stopped holds after its start; anfsd fails closed: if it cannot read the bucket, it does not dispatch.

**Decided:** (the person, 2026-12-25) Q4: yes, built after the REST grammar (anfs-gptfs) is decided (its names only; not its implementation); anfsd's Go commands (anfs-72pd1's later step) are not needed. All four answered.

## Log

### 2026-12-24

- What the build settled, and what is left
  What the build settled within the answers:
  - One KV bucket per owner (`agm`, `ppm`, anfsd's own `anfsd`), a NATS user each that writes its bucket only and reads every bucket; anfsd names none but its own and watches every bucket (listed every 10 s and at each reconnect).
  - `dispatch.pause` = `{"paused","since","by","reason"}`; the newest by `since` holds, a pause winning a tie; `agm resume` writes one a second past the newest. Fail closed: NATS away, a bucket not yet read, no key anywhere, or a bad value, and no run starts.
  - Handlers' declarations: `handler.<org>.<name>` = `{"package","schedule"}` in ppm's bucket, published by anfs/anfsd's ppm callback (ppm itself is core and has no bus); a change on the bus steps the clock at once.
  - The inbox's subjects follow the grammar's mapping of the commands: `agm message answer` is `message.answered`, `agm message send --ask` is `message.sent` (kind approval, its subject the new approval's id, agm's). anfsd acts only on its host's lines that no run wrote (no `actorrun`) and whose actor is no claim; it acks before acting (a step outlasts any ack wait; a second answer is refused as not waiting).
  Still to do: the reads (approvals, unhandled work, runs, the summary, redispatch's request) go through anfsd's library still: the next step is anfsd publishing them as state in its bucket, then the library goes. anfsd still calls `wsm ls --json` and `wsm policy ls` (spaces' declarations: wsm's bucket) and agm (`agm work path|new|env` for a run's job, `agm session watch`). anfs-9h15d's event handlers (a declared event, the event on stdin) are not built: only its clock.
- The build (an agent of the coordinator): the pause, the handlers' declarations and the inbox on the bus
  Merged (ff-only), each leaving main working:
  - runtime 6a83a99, dcea15f, dbc2b96, 18b2bcb: `internal/kv` (every owner's bucket watched; `dispatch.pause`, failing closed), `anfsd migrate` (the flag file into anfsd's bucket), the breaker writes anfsd's bucket, dispatch.json's `paused`; the clock's jobs from `handler.<org>.<name>` keys (no `ppm list` call); the inbox on the bus (consumer `anfsd-inbox`: `message.answered`, `message.sent` kind approval), `anfsd inbox`, `answer.json` and `dismiss.json` gone, the record's `outcome`.
  - kernel abbb2aa3, 50dd81b6, 0075e324, 51384a1b, 94eeeae2: nats's user per KV owner (agm, ppm) and `kv.sh`; `agm pause|resume|paused` on KV, anfsd's pause functions gone; anfsd's ppm callback publishes `meta.schedule` into ppm's bucket; `anfs_event_log --strict`; `agm message answer` and `send --ask` write the events (the terminal's id typed back in agm), `--wait` reads the record's outcome.
  - events e31f396: REGISTRY.md and SPEC.md §4 (the inbox's events; `approval.failed` reason `invalid`).
  - The stream's limits were already 90 days, 1 GiB, discard old (runtime config.go): nothing to change.
  - The test the pause's answer asked for: runtime `TestPauseWhileStoppedHoldsAfterStart` (a pause written while anfsd is stopped holds after its start; no flag file).
- anfs-iwpr3's agm message adds to what goes: agm sources ~/.local/lib/anfsd for the messages (anfsd_approvals, anfsd_approval_find/read/where, anfsd_policy_where, anfsd_unhandled, anfsd_run_read record|event|verify|dismissed, anfsd_inbox_summary, the last also on agm's hot path) and execs anfsd inbox answer (approve, refuse, dismiss) and anfsd inbox ask; redispatch stays anfsd_redispatch_request + SIGHUP
  On the bus instead: the approvals and unhandled work as reads by request/reply (or anfsd
  publishing them as last-known state), an answer as a request event anfsd consumes (the result
  approval.given/done/failed as today), the summary from those. anfs-bus's inbox row counts
  through the same library (anfsd's own package: fine).
- state: draft → ready (claude-code)

The REST grammar was decided 2026-12-25 (its names are all this item needs, Q4), so `after: anfs-gptfs` is dropped.

The person (2026-12-25): `anfsd inbox` (agm message answer and send --ask's transport today) is removed by this work, not kept: the bus delivers answers, then the command and answer.json go (anfs-5biq8).

**Needs the person:** agm and the bus. The item says agm depends on nats; the person said the base has no bus (2026-12-15), and agm is in the base. As built, agm uses anfs/nats's `kv.sh` when it is installed and says so (exit 69, "the bus (anfs/nats) is not installed here") for `pause`, `resume` and `paused` without it; `agm message answer` and `send --ask` need only the event log; agm's package.yml does not depend on anfs/nats. Recommendation: keep it so (the bus optional for agm, needed only by what talks to anfsd).
