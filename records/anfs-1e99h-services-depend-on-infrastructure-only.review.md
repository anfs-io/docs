---
type: document
kind: review
created_at: "2026-12-27T14:21:32+08:00"
description: "Before the build: haven's decisions and spec against main since 2026-12-25; the library and anfsd's tool calls remain, Q33's agm.routes and pocket's notify routes raise Q5-Q11"
generated: {by: claude-code, at: "2026-12-27T16:00:00+08:00"}
---

# Review: haven (anfs-1e99h) against main, before the build

For [anfs-1e99h](anfs-1e99h-services-depend-on-infrastructure-only.md). Read only: no code,
branch or item changed.

Read against kernel `882e3c43`, runtime `abb15b2`, anfs/anfs `8a2c084`, events `550db8c`, sdk
`43c26dd`, extensions `2558440`, with cowbell (anfs-gptfs) decided through Q36.

**Verdict:** partly stale. Two of the spec's four bullets were done another way. Q1 to Q4 still
hold. The rest (the reads, the library, anfsd's tool calls) is not built, and cowbell's Q33, pocket,
dowel and griddle each change part of it.

## (a) Still right

- **The principle** (2026-12-25): no change on main reverses it. Ledger (anfs-l0jgc) applies it to
  the lander, post-merge and the webhook sources.
- **Q1** (subjects follow the grammar's bus mapping): what was built is grammar-shaped.
  `message.answered`, `message.sent` (kind approval), the KV keys `dispatch.pause` and
  `handler.<org>.<name>`. Cowbell's later answers (Q28 one noun, Q34, Q36) rename commands, not
  these subjects. `session.input` (12-24) replaces `agent.message`, which is `agm session send`'s
  event, not the inbox's, so haven's `message.sent` is unaffected.
- **Q2** (KV, one bucket per owner): built (kernel abbb2aa3, runtime 6a83a99). The state moved
  under `<base>/anfs/tools/<tool>` (runtime abb15b2, kernel 39440c85), and `kv.sh` follows it
  through `anfs_tool_paths nats`.
- **Q3** (the pause in KV alone, failing closed): built, with the test it asked for (runtime
  `TestPauseWhileStoppedHoldsAfterStart`).
- **Q4** (after cowbell's names): cowbell is decided, so nothing waits on it.
- **The 12-25 fold-in**: herdr (anfs-t1eky) still holds anfs-0y7yr and anfs-rbutu. Swallow
  (anfs-9h15d) has only its clock built: no event handlers. anfs-98gdy is done. Trolley
  (anfs-d3bd6) still waits on tugboat (anfs-lgdqk).
- **`anfsd inbox` removed**: done (runtime 18b2bcb).
- **The open ask (agm and the bus)**: main still matches what the item describes. agm's
  package.yml depends on core, wsm, psm and wim, never nats. `agm dispatch pause|resume` use
  `kv.sh` when it is installed, otherwise 69.

## (b) Done some other way

- **Spec bullet 1** (agm publishes each agent's declaration): the declarations are gone. Roles were
  retired (anfs-5biq8: kernel 2515632b, runtime f32bff3, where anfsd's `agm status --json` and
  internal/resident went). anfsd reads `agm.coordinator` from `wsm ls --json`'s `sections` (kernel
  f5661a59, runtime `space/discover.go`). Q5 below brings a bus form back for agm's block.
- **Spec bullet 2** (pause and resume as `dispatch.pause.requested` events): agm writes the
  `dispatch.pause` key directly (kernel 50dd81b6), as Q3 decided.
- **Names in the item's text**: `agm pause|resume|paused` became `agm dispatch pause|resume|show`
  (kernel 1e19666b, cowbell (B)). `agm work path|new|env` became `agm job ...` (runtime 9280fc3).
  The sweep makes `job new` into `job create` and `job add` into `agm worktree create` (Q24), and
  `agm dispatch route list` into `agm route list|check` (Q25).

## (c) Not built, or contradicted

What main still has, against the item's result ("neither depends on the other; the library goes"):
- anfsd's library is there: `kernel packages/anfsd/home/.local/lib/anfsd/anfsd.sh`, 18 functions.
  agm sources it (`bin/agm:111`, `:160`), including `anfsd_inbox_summary` on every prompt
  (`agm message count --json`).
- anfs/anfsd still has `depends: [nats, agm, linger]`.
- runtime calls tools:
  - `agm job new|path|env` (`supervise.go:768-784`): herdr's, with the run supervisor.
  - `agm job path` (`land.go:465`, RequestManual): an ask's job.
  - `agm session watch` (`sessionwatch`, anfs-k61py).
  - `wsm ls --json` and `wsm policy ls --json` (`space/discover.go`, `policies.go`).
  - ppm and pcm in the lander, post-merge and the hooks: ledger's.
- `agm dispatch route list` runs `anfsd routes --json` (`dispatch.sh:57`; "one parser: anfsd's").

The questions, each worded so yes takes the recommendation:

5. Q5: Cowbell Q33 puts dispatch routes in agm's block (`agm.routes`, beside `agm.coordinator`).
   But a block is read only by its package (the consumers' glossary, "block"), and today anfsd
   reads agm's block through `wsm ls --json`. The proposal: agm reads its own block and publishes
   each space's routes and coordinator into agm's KV bucket whenever the block changes. anfsd
   watches that bucket, as it watches the pause. This is the spec's bullet 1, for routes in place
   of agent declarations. `agm route check` keeps anfsd's one matcher through its command
   (`anfsd routes`; 69 without anfsd). Rec: yes, built with cowbell's routes job (its landing
   step 4), not before it.
6. Q6: The spaces themselves, anfsd's own block and the merged policies reach anfsd from wsm's KV
   bucket. wsm publishes each installed space's row when the bus is installed, as agm does for the
   pause. Today anfsd calls `wsm ls --json` and `wsm policy ls --json` at start, at SIGHUP and on
   `source.updated`. The build's log already named this ("wsm's bucket"); the person never
   decided it. Rec: yes.
7. Q7: anfsd's reads (approvals, unhandled work, runs, the inbox summary, redispatch's request).
   a) anfsd publishes them as state in its own bucket (the build's next step), so agm and the ui
      read the last-known state even with anfsd down, as the library does today.
   b) NATS request/reply, as the spec says: with anfsd down, every `agm message ls` fails.
   c) Calls through anfsd's RPC socket.
   With a, redispatch's request becomes a KV key, not a file plus SIGHUP, and the library goes
   with agm's 18 stubs. Cost to measure: the prompt hook's summary becomes a KV read, a `nats`
   fork. Rec: a.
8. Q8: `agm session watch` becomes agm's own user service (launchd or systemd, listed by
   `anfs service ls`, started at agm's install when there is a session host), not a child that
   anfsd keeps alive. Today anfsd starts and restarts it (anfs-k61py, `sessionwatch.go`), which
   is a service running a tool by name. Rec: yes.
9. Q9: An ask (`agm message send --ask`, `message.sent` of kind approval) carries the job's
   directory and its repos in the event's data. anfsd's RequestManual then stops calling
   `agm job path` (`land.go:465`). Ledger covers the lander's ppm and pcm calls but not this one.
   Rec: yes.
10. Q10: Under pocket's routes (anfs/anfs 8a2c084), the person is told twice of every ask. They
    are `{on: message.sent, notify: person}` and `{on: approval.requested, notify: person}`.
    haven made an ask a `message.sent` of kind approval, and anfsd then emits
    `approval.requested` for the same ask. The fix: the `message.sent` route narrows to kinds
    `note` and `report` (`on: {type: message.sent, data: {kind: ...}}`, which runtime's
    `parseOn` takes), so an ask is told once, as its approval. Rec: yes. This is pocket's file,
    and haven's event is unchanged.
11. Q11: A job's sandbox (dowel, anfs-1v8a2) moves `XDG_STATE_HOME`, and with it the event log's
    spool and `NATS_STATE_HOME`.
    - In the person's shell inside a job, `agm message answer` and `send --ask` write an event
      that anfsd never ships. `--strict` still says it was written, so it is lost silently.
    - `agm dispatch pause` fails: "NATS is not set up here".
    Griddle (anfs-xdfw1, kernel dea77021) made the host's services refuse there in one line
    (`anfs_host_ok`). The fix: the events that are the act itself (the `--strict` ones) and
    agm's KV writes refuse the same way, naming the job and the way out. Every other event stays
    the sandbox's. Rec: yes.

## Overlap with other open items

- **Cowbell's sweep** (anfs-gptfs, landing steps 3-4): it changes agm's `dispatch.sh`,
  `job.sh`, the route commands, runtime's space parsing and a `wsm migrate` step. Q5 and Q6
  change the same lines. Haven's agm and runtime work should follow cowbell's step 4, or be done
  inside it.
- **Ledger** (anfs-l0jgc, ready): anfsd's other hard-coded calls (the lander's ppm and pcm,
  post-merge, the webhook sources). Its Q3 (ppm publishes handlers into ppm's bucket) is haven's
  Q2 shape, already built for the clock (kernel 0075e324).
- **Herdr** (anfs-t1eky), **noodle** (anfs-0y7yr) and **gavel** (anfs-rbutu): the supervisor's
  `agm job new|path|env` calls go with run supervision. anfsd's `depends: agm` can only go once
  herdr, Q8 and Q9 are all done.
- **Swallow** (anfs-9h15d): event handlers (a declared event, the event on stdin) are not built.
- **Smokestack** (anfs-72pd1) and **mustang** (anfs-iwpr3): what reads around anfsd and nats. The
  ui's `compose.yml` lines (`anfs:events`, `nats:state`) are their remaining
  `.ownership-allow` debts. Concert's Q5 (no tool loads another's library) is complete only when
  Q7 lands.
- **Latte** (anfs-zkc7z, draft): `agent.stopped` and `agent.stalled` should take the grammar's
  noun, the session (`session.removed`, `session.stalled`, beside `session.input`). A stall seen
  from agm's presence notes is agm's to emit, not anfsd's.
- **Chipmunk** (anfs-6koq4, done): presence ends with the session (kernel d3d73c94). anfsd reads
  no presence, so nothing here changes.
- **Prawn** (anfs-e79i2): the events repo has no commits since 2026-12-25. haven's events are
  registered (events e31f396).
- Cowbell's Q29/Q30 (`anfs.version.show`, `anfs.call.*`) and milestone's models do not touch
  haven.

## Can it start?

Not yet as a whole. It waits on:
- Q5-Q11;
- the open ask on agm and the bus (Q6's wsm and Q7's reads take the same "the bus only when
  installed" shape);
- cowbell's steps 3-4, for the shared lines.

Q8, Q9 and Q11 touch nothing cowbell changes, and could start as soon as they are answered.
Rebuilding and restarting anfsd, and installing anfs/anfsd and anfs/nats, are the person's steps.
