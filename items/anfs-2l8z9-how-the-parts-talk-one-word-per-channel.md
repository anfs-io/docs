---
type: item
id: anfs-2l8z9
title: "How the parts talk: one word per channel, noun-then-verb code names, a page in core/docs"
kind: plan
state: done
unit_id: docs-cleanup
blocked_by_ids: [anfs-25m4x]
created_at: "2026-12-22T13:15:01+08:00"
closed_at: "2026-12-22T18:26:34+08:00"
generated: {by: claude-code, at: "2026-12-22T13:14:53+08:00"}
---

# How the parts talk: one word per channel, noun-then-verb code names, a page in core/docs

The person, 2026-12-22: "sends an event" made a local callback sound like the bus. ppm both invokes
callbacks and logs an event under the same name (`package.installed`), and the code called the
callback "emitting an event". One word per thing, in prose and in code.

**Decided:** the vocabulary (the person, 2026-12-22):

| Channel | What it is | We say | Code |
|---|---|---|---|
| Callbacks | a tool runs the handlers other tools registered with it; synchronous, on this machine | a tool **invokes callbacks**; a listener **registers a handler** | `anfs_callback_invoke` (was `_emit`); a tool's own runner `<tool>_callback_run` (was `<tool>_callback_invoke`) |
| Event log | a CloudEvent appended to a space's or the host's log; the record of what happened | a tool **logs an event** | `anfs_event_log` (was `anfs_publish`) |
| The bus | NATS JetStream, stream `ANFS`; pub/sub across processes and hosts | anfsd **publishes** events to the bus; a program **subscribes** | `anfs_bus_publish` / `anfs_bus_subscribe` if the library ever has them |
| RPC | the toolkit API: JSON-RPC 2.0, described by OpenRPC | a client **calls a method**: request, params, response, result, error, notification; a **streaming call**; read and write are grants; a ui **job** tracks one streaming call | unchanged |
| Signals | logs, metrics, traces over OTLP | a service **emits signals** | `anfs_signal_emit` if ever |
| Hooks | a script a program runs at a fixed point of its lifecycle (pcm's bind and upgrade hooks, an agent harness's) | a program **runs a hook** | unchanged |
| Records | items, questions, notices, reports, interactions | to settle (below) | |

So "publish" is the bus's only, "emit" telemetry's only, and a callback and an event may share a
name (the same moment, told two ways) but a callback is never "sent".

**Decided:** library functions are `anfs_<noun>_<verb>`, noun first as the CLI is (`anfs
organization add`), and each family's noun is singular: `anfs_events_*` becomes `anfs_event_*`
(`anfs_event_ls`, `_follow`, `_since`, ...) beside `anfs_callback_*` (the person, 2026-12-22).

**Decided:** the renames are one small cut right after anfs-25m4x's switch-over; the page is written
after it too, with the new commands (the person, 2026-12-22).

## The page

`core/docs/architecture/communication.md`, "How the parts talk" (architecture: how the pieces
connect; concepts is for the shared vocabulary): the table above, a diagram, one worked flow
(`anfs organization new`: a method called, callbacks invoked, events logged, published to the bus),
linking `architecture/signals-events-work.md` instead of repeating it. Listed in core/docs's README.

**Decided:** records (the person, 2026-12-22):
- notices are **posted**, not published: `dsm notice post`, its column POSTED BY ("publish" is the
  bus's only);
- `anfs interaction note` becomes `anfs interaction new` (`new` creates; "note" is "add a note to",
  as `anfs report note`);
- prose says **create** for every record, as the CLI's `new` (no "file an item");
- the ui's Home notice (anfs-f9uf9) becomes the Home **banner**: a notice is always the register's.
- Unchanged: ask, answer, wait (questions); state, promote (items); respond, final, withdraw
  (notices); close, reopen, note, wait (reports).

## What the cut touches

Kernel's libraries and every caller; the tools' commands and help (`dsm notice post`, `anfs
interaction new`); the OpenRPC schema and the generated SDK (`dsm.notice.post`, `anfs.interaction.new`),
re-vendored into the ui; the ui (the notice panel's form, the Home banner's views and names); the
skills that name them (dsm, anfs-interactions); core/docs; tests.

**Decided:** this cut comes after anfs-25m4x's switch-over and before the person's end-to-end test
of `anfs organization new` from the ui (anfs-fdmwe), so that test runs on the final names (the
person, 2026-12-22).

**Decided:** the cut includes an audit of every channel's naming, RPC above all: kernel, the SDK and
the ui, for anything naming a concept with another word than the table's, renamed to it. Known: the
ui's RPC client is `Anfs::CLI` (`containers/ui/lib/anfs/cli.rb`) though it runs no CLI (its methods
`read`, `list`, `call`, `request`, `stream`: a streaming call is `stream` today); packages' RPC
metadata says `cli_cmd --read`. The audit lists every finding and its new name in this item before
renaming (the person, 2026-12-22).

**Decided:** the SDK is in the cut: its OpenRPC schema (`dsm.notice.post`, `anfs.interaction.new`,
and whatever the audit renames), the generated Ruby client, its own names where the audit finds
them, a version bump, and the ui's vendored copy re-vendored (the person, 2026-12-22).

**Decided:** also in this cut (the person, 2026-12-22):
- `~/.config/anfs/organizations.yml` becomes `~/.config/anfs/machine.yml` (top key `organizations:`
  kept; `policy:` later, anfs-m1y4f): one file per layer, `machine.yml`, `organization.yml`,
  `space.yml`. Kernel's default becomes the default `machine.yml`, the same shape. The anfs `.env`
  settings files stay as they are. "machine", not "host": the layer is already called machine
  (`anfs organization list`/`show`); host is a machine seen from outside (cim).
- The audit: the event log's "host" scope is this machine's; rename it `machine`.
- Runtime: `ANFS_CORE_LIB`'s e2e tests find the kernel's library at `distro/` (one line); kernel:
  wsm's `space.schema.yml` describes `post_merge:` as `{<org>/<source>: [argv...]}`; runtime:
  `Denied` adds `anfs source add|remove|set` and `anfs organization add|remove|set`, and a test
  that Claude Code's sandbox keeps `~/.config/anfs` unwritable to a dispatched run (Antigravity's
  and Pi's gap recorded, not fixed).

## Audit findings (2026-12-22, claude-code)

The audit of every channel's naming, RPC first, over kernel, the SDK and the ui (extensions where
they use the same words). Each finding: what it is called now, where, and the name proposed. None
is renamed yet: they wait on the person's OK. Already done in this cut, so not listed: the event
log's "emit" and "publish" in prose (now "log"), `L_SPATH_EMIT`, `_ppm_emit_*`, and the prose and
`--host` option of the machine scope.

The person answered (below).

RPC (the toolkit API, the SDK, the ui's client)

1. The ui's RPC client is `Anfs::CLI` (`containers/ui/lib/anfs/cli.rb`), its keyword `cli:` and
   `@cli` in jobs, poller, plugin, restart, about, tailnet, kinds, app.rb; `test/anfs/cli_test.rb`.
   Proposed: `Anfs::RPC` (`lib/anfs/rpc.rb`), `rpc:`, `test/anfs/rpc_test.rb`. It runs no CLI.
2. The streaming call is `stream`: the ui's `CLI#stream`, the SDK's `Transport::Fake.stream`,
   `Fake::Stream`, `Asked#stream`, the generator's `Method#streams`, "(stream)" in the generated
   docs; "a stream" in `anfs rpc`'s help and AGENTS.md. Proposed: `#call_streaming`,
   `Fake.streaming`, `Method#streaming?`, prose "a streaming call" ("stream" is also JetStream's).
3. Question: the wire param `stream: true` (every method's params, `_rpc_call`, the SDK): rename to
   `streaming: true`, or keep the wire name and fix only the prose?
4. Question: the notification `run.output`, `anfs.detach {runs: [...]}`, `RPC_E_NO_RUN`,
   `NoDetachedRun`, `RunFailed`: does "run" stay for the tool process a call starts, or become
   "call" (`call.output`, `calls:`, `CallFailed`)? Proposed at least: `anfs.detach`'s `runs` param
   to `calls`, the ui's restart `COMMANDS` to `CALLS`.
5. "answer" for the response: `anfs rpc`'s help and header (about 31), AGENTS.md "The toolkit API",
   `overview.md` ("one answer per line"); the SDK's `client.rb`, `transport.rb`, `fake.rb`
   (`answers`, `answer(...)`), `errors.rb`, its README; the ui's `plugin.rb`, `restart.rb`,
   `about.rb`, `Tailnet::Answer`. Proposed: "response" for the message, "result" for its value
   (`Fake.new(results = nil)`, `Tailnet::Snapshot`); "answer" stays the questions'.
6. `note` for a notification: the block variable in the SDK's `client.rb` and `transport.rb`.
   Proposed: `notification` ("note" is the records' verb).
7. `_rpc_fail` writes a JSON-RPC error (`distro/bin/anfs`, about 60 calls). Proposed: `_rpc_error`,
   beside `_rpc_result`.
8. "request" or "command" where a call is meant: the refusal "a write request (...) under --grant
   read" (the ui's `Jobs::REFUSED` matches it), `Jobs#command`, `Plugin#command`. Proposed: "a write
   method (...) under the read grant", `Jobs#start_call`, `Plugin#action_call` (as `Kind#action_call`).
9. `cli_call` (`lib/anfs/cli.sh`, 16 uses) runs a declared command in process. Proposed: `cli_run`
   ("call" is RPC's).
10. Question: the RPC metadata in the CLI declaration, `cli_cmd --read` (120), `--write-if` (11),
    `--terminal` (14), `--stable` (6), `meta: {rpc: true}`: become `--grant read|terminal` and
    `--grant-write-if <opt>`, mirroring `anfs rpc --grant`? And `cli_schema` (it builds methods)
    `cli_methods`?
11. Question: `anfs.inbox.request` ("ask for a step of a job worked in by hand"): `anfs.inbox.ask`?
12. "this host" for this machine in RPC code: the SDK's `Listener` ("this host's listener"),
    `transport.rb`; `notify.sh` ("the person at this host"), the schema's summaries. Proposed:
    "this machine".
13. `anfs.bus.notify-test` is the only method with a `-` (the rule: a-z 0-9 _). Proposed:
    `anfs.bus.test_notify` (`anfs bus test-notify`), or `anfs bus notify test`.

Callbacks

14. What a handler registers for is an "event": `anfs_callback_register ... --on <event>`,
    `anfs_callback_invoke <tool> <event>`, the list's events column, `anfs callbacks`'s help ("the
    events it hears"), ovm's `--event EVENT` (extensions' obsidian). Proposed: `--on <callback>`,
    `<callback>` in the usage, "the callbacks it hears", ovm `--callback NAME`.
15. `anfs callbacks` (method `anfs.callbacks`) is a plural noun with no verb. Proposed: `anfs
    callback list`, as the library's `anfs_callback_list`.

Event log

16. The record event `report.filed` (about 260: report.sh, events.sh, lease.sh, wsm and
    `space.schema.yml`'s default wake types, nats's `bus.sh`, anfs-agents, `anfs.env`, the ui, docs,
    tests; the events spec's examples) and "filed", "file a report" in prose. Proposed:
    `report.created` and "create". A spec change too. Question: `report.noted` stays (a note added)?
17. Question: the env vars `ANFS_EVENTS`, `ANFS_EVENTS_SPOOL`, `ANFS_EVENTS_HOME` (events.sh,
    anfsd, tests): `ANFS_EVENT_LOG`, `ANFS_EVENT_SPOOL`, `ANFS_EVENT_HOME`, or leave them (the
    singular rule is the function families')?
18. The command groups `anfs events` and `wsm events` (`anfs.events.list`, `.validate`,
    `wsm.events.list`). Proposed: `anfs event list|validate`, `wsm event list`. Question: does the
    singular rule reach every command group: `anfs agents`, `anfs hooks`, `psm agents`, `dsm
    questions|units|docs|decisions|features`?
19. Question: the machine scope on the wire is still `host`: the log's directory `events/host/`,
    the source `/anfs/host` (and `/cnfs/host`), the bus subject `anfs.host.<type>`, anfsd's scope
    `host` (cloudevent, land, notify, dispatch, podman, recorder, shipper, spool, validate's
    `scopeDirRE`), cursors keyed `host/<month>`. Renaming it is an events spec change (anfs-io/events
    SPEC.md, the schema, its examples), cnfs's producers, and the logs already written (moved, or
    read under both names). Proposed: `machine` everywhere in one spec release, the cutover moving
    `events/host` to `events/machine` and rewriting nothing else (old lines keep `/anfs/host`, read
    as the machine scope); or keep `host` on the wire for good.
20. `ANFS_ORGS_LIST` and `ANFS_ORGS_DEFAULT` (paths.sh, sources.sh) name `machine.yml` and the
    kernel's default of it. Proposed: `ANFS_MACHINE_FILE`, `ANFS_MACHINE_DEFAULT`.

The bus, and pub/sub that is not the bus

21. The ui's in-process `Hub#publish` and `#subscribe` (`hub.rb`; jobs, poller's own `publish`,
    tailnet, config.ru, event_stream, tests) are not the bus. Proposed: `Hub#changed(key)`,
    `#follow` and `#unfollow`, `Poller#changed`.
22. Question: the ui's server-sent page updates, `EventStream`, the `/stream` route, `Views::Stream`,
    the `stream:` layout flag: `PageUpdates` and `/updates`? Today "event" meets the event log and
    "stream" meets both the streaming call and JetStream.

Signals

23. "emit" for printing rows and fields: `detail.sh` ("EMITTING", "the emitters", "a key emitted"),
    `table.sh`, AGENTS.md's lists and details sections, tsm's `common.sh`. Proposed: "adds a field",
    "adds rows", "the field functions".
24. "An app sends to it with OpenTelemetry" (`signals-events-work.md`). Proposed: "emits signals to
    it".
25. `anfs_service_signal <spec> HUP` (`service.sh`) sends a POSIX signal. Proposed:
    `anfs_service_kill`.

In-shell callbacks

26. `anfs_on`, `anfs_off`, `anfs_emit` (kernel's `sh/10-lib/anfs-events.sh`, `shell-events.bats`,
    AGENTS.md "In-shell events"; extensions' ssh, fnox, 1password, ghostty, zsh, `docs/pde.md`) call
    in-shell handlers "events", "emit" and "fire", and its private `_anfs_ev_` prefix meets
    events.sh's. Question: callbacks (`anfs_shell_callback_register|unregister|invoke`, file
    `anfs-callbacks.sh`, prefix `_anfs_scb_`) or hooks (`anfs_hook_add|remove|run`, file
    `anfs-hooks.sh`)? Either way not event, emit or fire.

Records and other words

27. `_ppm_event_on` (ppm's guard: is the event log on) reads as the shell's `anfs_on`. Proposed:
    `_ppm_event_log_on`.
28. Question: `anfs notify` and the OS notification it sends (`notify.sh`'s `_anfs_nf_send`, anfsd's
    notify sink, `anfs.bus.notify-test`): its own channel, a row in the table ("a sink delivers a
    notification"), or renamed (`anfs alert`) since "notification" is JSON-RPC's and "send" is never
    a callback's?
29. "listener" means three things: the callbacks' registrant (the table's), the RPC socket
    (`listener.sh`'s `anfs_rpc_listener_*`, the SDK's `Listener`, the ui's `CLI#listener?`), and
    `wsm listen`'s waiting holder. Proposed: the RPC one the "socket" (`anfs_rpc_socket_*`,
    `SDK::Socket.local`, `#socket?`); `wsm listen` becomes `wsm wait` ("another holder took over").
30. Question: "publish" outside the channels: pcm's `edges_publish`/`edges_unpublish`, vrm's release
    `publishes:`, iso.sh's checksum "publisher" and `columns.yml`'s PUBLISHER, anfs/git's `publish`
    onboarding step, tsm's "what tailscale serve publishes". Proposed if the rule reaches them:
    `edges_add`/`edges_remove`, vrm `releases_to:`, the git step `github`; Docker's and pmm's
    `--publish PORT` stay (upstream's word).
31. Question: confirm that the `host` CloudEvent attribute, `ANFS_HOST` and `anfs_event_host` stay
    `host`: they name this machine as the others on the bus see it ("a machine seen from outside").
32. "this host" or "the host" meaning this machine, about 300 places in about 107 files (report.sh,
    dvm, tsm, nats's `bus.sh`, the schema, AGENTS.md, pmm's `image-transfer.sh` the most). Proposed:
    "this machine" wherever it is the local layer; "host" stays for container and host (pcm, the
    ui's compose), a remote host (cim, pmm) and finding 31.

## Progress (2026-12-22, claude-code)

Branch `2l8z9` in `~/work/2l8z9-{kernel,extensions,anfs,sdk,runtime}`; nothing merged or pushed.
The decided renames are built (the audit's findings above are not): kernel `8599744`, `d51a5ca`,
`c665867`; extensions `6ee043d`; anfs `e1ee99c`; sdk `81fee14` (0.51.0-dev.7, the schema from
the branch's kernel, `dsm.counts` in it); runtime `6126f2b`. Two departures: the column is
`POSTED_BY` (columns.yml's rule for a word of two; the table shows it as written), and the page's
worked flow is `anfs organization add`, since `anfs organization new` is not built yet (anfs-fdmwe):
it is rewritten with `new` when that lands.

Cutover: merge sdk, then kernel, extensions, anfs and runtime; `mv ~/.config/anfs/organizations.yml
~/.config/anfs/machine.yml`; restart the ui (it reads the vendored SDK and the Home banner's cookie
is new, so a dismissed banner shows again once).

**Decided:** the audit, all 32 findings, as proposed, and the questions as Claude leaned (the
person, 2026-12-22: "your leans, I'm all in"):
- the plain proposals (1, 2, 5–9, 12–15, 20, 21, 23–25, 27, 29, 32) as written;
- 3: the wire param `stream: true` becomes `streaming: true`;
- 4: "run" becomes "call" (`call.output`, `calls`, `CallFailed`, `RPC_E_NO_CALL`);
- 10: `cli_cmd --grant read|terminal`, `--grant-write-if <opt>`; `cli_schema` becomes `cli_methods`;
- 11: `anfs.inbox.request` becomes `anfs.inbox.ask`;
- 16: `report.filed` becomes `report.created` ("create"); `report.noted` stays;
- 17: `ANFS_EVENTS*` becomes `ANFS_EVENT_*`;
- 18: the singular rule reaches every command group (`anfs event list`, `wsm event list`,
  `anfs agent`, `anfs hook`, `psm agent`, `dsm question|unit|doc|decision|feature ...`);
- 19: the machine scope is `machine` on the wire too, in one events spec release (anfs-io/events,
  cnfs's producers); the cutover moves `events/host` to `events/machine`; old lines keep
  `/anfs/host` and are read as the machine scope;
- 22: the ui's live page updates are `PageUpdates`, at `/updates`;
- 26: the in-shell handlers are hooks: `anfs_hook_add|remove|run`, `anfs-hooks.sh`;
- 28: `anfs notify` keeps its name (the person's word); the RPC sense is written "JSON-RPC
  notification" in full;
- 30: the rule reaches them: `edges_add`/`edges_remove`, vrm `releases_to:`, the git step `github`;
  Docker's and pmm's `--publish PORT` stay;
- 31: the `host` CloudEvent attribute, `ANFS_HOST`, `anfs_event_host` stay host.

Deferred (the person, 2026-12-22): renaming anfs/git's onboarding step `publish` (`github` is taken; `remote` proposed) waits for the onboarding design, which is not final.

## Log

### 2026-12-22

- state: ready → done (claude-code)
