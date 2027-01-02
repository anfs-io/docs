---
type: item
id: anfs-1e99h
title: "Services depend on infrastructure only: agm and anfsd talk over the bus, not each other"
kind: plan
state: ready
unit_id: 4oxn1ouk65
name: haven
created_at: "2026-12-24T11:41:45+08:00"
generated: {by: claude-code, at: "2026-12-24T11:41:45+08:00"}
needs: person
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

## The review of 2026-12-27, against what was decided since

The review (attached, docs 1f5d342): Q1-Q4 hold and are built (the KV bucket per owner, the pause
in KV failing closed, with its test); spec bullets 1 and 2 were done another way (roles retired,
kernel 2515632b; the pause a key agm writes, 50dd81b6). Not built: anfsd's reads through its
library (agm sources it, on every prompt), anfsd's calls to wsm (`ls`, `policy ls`) and agm (`job
path`, `session watch`), and `depends: [nats, agm, linger]`. The coordinator's additions: Q5 and Q6
are one rule (a block is read only by its package, so another learns it from the owner's bucket);
the bus has two kinds of value (state whose only home is KV, and projections of files); and the
fleet (tomorrow's epic) puts several hosts on one bus.

Asked (answered below) (5-11 from the review, 12-14 the coordinator's; each worded so yes takes the Rec).

**Decided** (the person, 2026-12-28): y all, Q5-14 as recommended, Q7 a. Order: Q10's space.yml fix after
planet's phase 2 (planet-2 fast-forwards anfs/anfs to a pinned commit); Q5 with cowbell's step 4; Q11 after
cowbell's agm work; the rest a build job after planet.

5. Dispatch routes (cowbell Q33, `agm.routes`) and the coordinator reach anfsd from agm's KV
   bucket: agm reads its own block and publishes each space's into its bucket when it changes;
   anfsd watches it as it watches the pause; `agm route check` keeps anfsd's one matcher. Built in
   one job with cowbell's step 4 (the routes' move), so anfsd never reads agm's block. Rec: yes.
6. The spaces, anfsd's own block (notify routes, approvals) and the merged policies reach anfsd from
   wsm's bucket, so anfsd stops calling `wsm ls` and `wsm policy ls`. With Q5 the rule: a block is
   read only by its package; any other learns it from its owner's bucket. Rec: yes.
7. anfsd's reads (approvals, unhandled work, runs, the summary, redispatch): a) state in anfsd's
   bucket, read with anfsd down, redispatch a key, the library and agm's 18 stubs gone; b) NATS
   request/reply, failing while anfsd is down; c) its RPC socket. Rec: a (Q2's rule: current
   state in KV, events on the stream); the prompt hook's KV read is measured first.
8. `agm session watch` is agm's own user service, not anfsd's child. Rec: yes.
9. An ask's `message.sent` carries its job's directory and repos, so anfsd stops calling `agm job
   path`. Rec: yes.
10. Pocket's two routes tell the person twice of every ask (`message.sent` kind approval, then
    `approval.requested`): the `message.sent` route narrows to kinds note and report. A live fix
    of anfs/anfs's space.yml, then `anfs bus reload` (the person's). Rec: yes.
11. In a job's sandbox the acts that are events (`agm message answer`, `send --ask`) and agm's KV
    writes (`agm dispatch pause`) refuse in one line, as the host's services do (anfs-xdfw1),
    instead of being lost in the sandbox's spool. Rec: yes.
12. (the open ask) The bus stays optional for agm and wsm: each publishes to its bucket only when
    anfs/nats is installed, and needs it only for what talks to anfsd (exit 69 otherwise), the base
    keeping no bus (2026-12-15). Rec: yes.
13. Two kinds of value on the bus, named: **state** whose only home is KV (the pause, the breaker,
    anfsd's reads of Q7) and **projections** of a file that stays the truth (routes, spaces,
    policies, handlers: space.yml and package.yml in git). A projection is republished in full by
    its owner on a change, when the bus is installed or anfsd starts (a ppm callback, as the
    handlers' is), and on request; anfsd with a projection missing dispatches nothing for it
    (failing closed, as the pause); validate compares each projection with its file. Rec: yes.
14. The fleet puts several hosts on one bus: a key whose value is one host's (the pause, a run, a
    session watch) carries the host (`dispatch.pause.<host>`), a fleet-wide one does not; which is
    which decided in the fleet epic, haven's keys built host-ready now. Rec: yes.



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

**Answered** (Q12, the person, 2026-12-28: yes; it was numbered 2026-12-27): agm and the bus. The item says agm depends on nats; the person said the base has no bus (2026-12-15), and agm is in the base. As built, agm uses anfs/nats's `kv.sh` when it is installed and says so (exit 69, "the bus (anfs/nats) is not installed here") for `pause`, `resume` and `paused` without it; `agm message answer` and `send --ask` need only the event log; agm's package.yml does not depend on anfs/nats. Recommendation: keep it so (the bus optional for agm, needed only by what talks to anfsd).

## Q7: the prompt hook's KV read, measured (2026-12-28)

Measured on this Mac against a throwaway nats-server (the pinned v2.15.1, a temp HOME), 20 reads
each: the prompt hook today (`agm message count --json`, reading anfsd's `inbox/summary.json`)
takes 29 ms a prompt in all, its file read 0.16 ms. The same summary as a key in anfsd's bucket,
read through kv.sh (`anfs_kv_get`: the nats CLI, a temp file, the port and password read): 36 ms
(the nats CLI alone 16 ms). Q7 a as written puts that on every prompt: about 65 ms where it is 29.

Asked (answered below): Q7 a with the read where? (a) as decided: the hook reads anfsd's key on
every prompt (+36 ms a prompt); (b) anfsd's state in its bucket as decided, and agm's session
watch (its own service, Q8) mirrors the summary key into agm's own state file as it changes, so
the hook reads agm's file (0.2 ms) and anfsd's library still goes; (c) keep anfsd's summary file
for the hook alone. Rec: b (Q7 a's rule kept, the hook as fast as today; it needs Q8 landed).
Q7's build waits for this answer; Q5, Q6 and Q9 are landed, Q8 and Q13's validate go on.

**Decided:** (the person, 2026-12-28) b: agm's watch mirrors anfsd's summary key into agm's own state file; the hook reads agm's file.

## Q8: the session watch moved, held for the go (2026-12-28)

Built on the job cowbell-routes, not merged: kernel d9cb6c18 (anfs/agm's install writes and loads
`io.anfs.agm-watch` / `anfs-agm-watch.service`, running `agm __watch`, with the backoff anfsd's
sessionwatch had; `agm validate installed` has its row; `anfs bus status` loses its row and
anfsd.env `ANFSD_WATCH`), runtime c5172db (`internal/sessionwatch` and `ANFSD_WATCH` gone). Suites
ok: agm.bats 26, upgrade.bats 8, headless.bats 22, bus.bats 30, anfsd.bats 12, `go test ./...`.
It moves a live service: merged and anfsd rebuilt, nothing runs the watch until `ppm install -r
anfs/agm` loads the new one (the pid lock, 75, lets the two run side by side in between).

Asked (answered below): the go to land Q8: ff-merge kernel d9cb6c18 and runtime c5172db, `ppm
install -r anfs/agm` (loads `io.anfs.agm-watch`), then rebuild and restart anfsd (its watch ends).
Rec: go, in that order, so a watch runs throughout.

**Decided:** (the person, 2026-12-28) go (no worry about the gap: dev mode). Landed by the coordinator: kernel d9cb6c18, runtime c5172db ff-merged; `ppm install -r anfs/agm` loaded `io.anfs.agm-watch`; anfsd rebuilt and restarted. `agm validate installed`: session watch ok.

## Log

### 2026-12-28

- Q11 landed (kernel ed28ce74): core's anfs_bus_ok (paths.sh, beside anfs_host_ok) refuses in one line, in a job's sandbox, what the host's anfsd must see; agm calls it for message answer, send --ask, dispatch pause and resume, route apply, session create --event and a headless session remove. Reads and -n go on. Tests: host.bats, message.bats, headless.bats.
- Q7 b landed: anfsd publishes its state as keys in its bucket (summary, unhandled, run, approval, anfsd), agm's watch keeps a copy (agm __mirror) that agm reads; requests are session.create/session.remove keys answered by anfsd; anfsd log; anfsd's library and agm's stubs gone. runtime 63547c1, events e034401, kernel 771f46b3, extensions ee7d08c. Live: anfsd rebuilt and restarted, ppm install -r anfs/agm (the watch runs the mirror). The prompt hook: agm message count --json 30 ms a call (29 before), its file read 0.02 ms (0.16). The ~/.local/lib/anfsd link stays dangling until anfs/anfsd is installed again (by hand: the person's).
- Q8 built, not merged (a live service moves): kernel d9cb6c18, runtime c5172db on cowbell-routes; needs the person's go (the item's Q8 section).
- Q13's validate landed: agm validate installed has a projection row a space (ok, fail when not on the bus or not as space.yml says, warn for a space gone) and wsm projection validate the same for wsm's; each owner's apply and validate share one plan. kernel cb24e2f3. Live: every projection ok.
- Q6 landed: wsm projection apply publishes the installed spaces into wsm's bucket (space.<host>.<id>: each row, its blocks as sections, its policy rows; spaces.<host>: the list), on install/remove, anfs bus up/restart/reload and anfsd's clock; wsm is a KV owner (nats reloaded, SIGHUP); anfsd's Discover reads them, no wsm ls or policy ls; the list missing loads no space. kernel b6ad0cad, runtime 1ddb9f9, events 2620af2; anfsd rebuilt and restarted: 11 spaces, 3 notify routes, dispatch paused.
- Q9 landed: agm message send --ask's message.sent carries job_dir and the job's repos (every repo when none asked; the job must exist); anfsd's RequestManual reads the job there (absolute, clean, ending in the job's name), no agm job path, Lander.Agm gone; an ask without it is approval.failed. kernel 58c9f91b, runtime 9a17f97, events 7161f0a.
- Q5 (with Q13, Q14) landed: agm publishes each space's coordinator and routes into its bucket (agm route apply: on wsm install/remove, agm job merge, anfsd's clock every 5 min, anfs bus up/restart/reload via meta.projection, on request); anfsd watches the keys and reloads on a change; a missing projection loads nothing of the space. SPEC.md §13/REGISTRY.md list the keys. kernel 46d9ce39, runtime 57b4158, events 145514c.
- Q10 built: anfs/anfs 41b460c narrows pocket's message.sent notify route to kinds note and report (two routes: on: data: is one glob each), approval.requested unchanged; kernel 295f6634 the dashboard-app guide's example likewise. Checked with anfsd's own matcher (space.Load + NotifyRule.Matches, a scratch overlay test): before, an ask matched 2 rules (message.sent kind approval, approval.requested), after 1; note and report 1 each. anfs bus reload: notify.json rules 2 -> 3, no warnings. No notification sent. agm route check / anfsd match show dispatch rules only, not notify rules: no CLI lists them.
