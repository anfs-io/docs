---
type: item
id: anfs-l2j0l
title: "Evaluate: the ui's test suites before Minitest and the Ruby SDK: what to keep, drop and rewrite"
kind: idea
state: draft
unit_id: 8mw2aomzbf
name: kiwi
created_at: "2026-12-21T11:13:07+08:00"
generated: {by: claude-code, at: "2026-12-21T11:11:30+08:00"}
---

# Evaluate: the ui's test suites before Minitest and the Ruby SDK: what to keep, drop and rewrite
For anfs-87kfs (RSpec to Minitest) and step (c) of anfs-73dj6 (the ui on the Ruby SDK, the gem
vendored): what the ui's three suites test, how much of that the SDK and the tools' own tests now
hold, and what the ui should test once it talks to the API through the gem. Read at core@ccc6d3e,
stack (`chorus`'s ui, now agm's) and sdk@57363b1. Code unchanged.

**Decided:** (the person, 2026-12-21) Ruby tests are built-in Minitest only.

## The run (once, timed)

| Suite | Examples | Time | Notes |
|---|---|---|---|
| core/containers/ui/spec | 370 (5,527 lines) | 16.2 s (17.1 s wall) | 8 pending, every run |
| core/packages/dsm/ui/spec | 118 (1,670 lines) | 3.4 s (7.8 s wall, with RuboCop) | 0 pending |
| stack/packages/chorus/ui/spec | 3 (54 lines) | 0.08 s (1.8 s wall) | |

The 8 pending never run in the documented command: 6 of bus_spec's "against nats-server" (no
nats-server in the dev image), kinds_spec's "a meaning for every status core AGENTS.md lists" (no
AGENTS.md in the container) and sort_spec's wrapper of `node --test spec/js` (no node), so the
ui's 58 JavaScript tests (12 files in spec/js) never run either. Poller's 20 examples take 8.6 s,
over half the suite: real sleeps (poller_spec.rb:207-324); the slowest single ones are "uses next to
no CPU" (2.2 s), plugin_spec's stale-while-revalidate (2.05 s) and cli_spec's hung tool (1.0 s).

## 1. What each suite tests

How the ui reaches the tools today: `Anfs::CLI#run|read(tool, *argv)` sends `anfs.run {argv}`
through `Anfs::RPC` (lib/anfs/rpc.rb: a connection per request, tcp:// or unix://, the token
line first), or with no `ANFS_RPC_URL` runs `$ANFS_BIN/<tool> ... --json` itself (Open3). Jobs
stream `anfs.run` with `yes: true`; Restart uses `anfs.detach|detached`; About `anfs.version`. A
plugin reads with `read(tool, *argv)` and writes with an `action` that returns an argv.

core/containers/ui (370):

| Group | Files (examples) | Total |
|---|---|---|
| The rpc client and its transport, CLI's two modes | rpc_spec (15), cli_spec (7) | 22 |
| Jobs (the runner) | jobs_spec (7) | 7 |
| Kinds, the poller, the store (reads, reconcile, events) | kinds (10), poller (20), store (4) | 34 |
| Tailnet and Open on your phone (`tsm serve list`) | tailnet (6), phone (8) | 14 |
| About and Restart (anfs.version, anfs.detach) | about (10), restart (11) | 21 |
| Pages and rendering | app (54), spaces (21), skills (13), events (22), help (9), crumbs (5), notice (5), rail (8), markdown (6), time (4), event_description (3), event_stream (4), resources (4+7), stale (6), styles (7), telemetry (7) | 185 |
| Filters, facets, tables, paging, sorting | facets (6), list_page (8), pager (10), server_sort (11), sort (6) | 41 |
| Plugins' loading, routes, cache, writes | plugin_spec (30) | 30 |
| The bus (NATS, not the toolkit API) | bus_spec (16, 6 never run) | 16 |

Auth and tokens have no group of their own: the guard on writes (same origin, the CSRF token,
local unless ANFS_UI_REMOTE_ACTIONS) is tested in app_spec's actions (4), plugin_spec's write (4),
restart (1) and again in each dsm page that writes (items 1, questions 1, register 1); the RPC
token line in rpc_spec (2).

dsm's ui (118): items_spec 72 (the list, board, grouping, paging, sorting, breadcrumbs, the
filter sidebar, stores above, search, an item, the unit catalog, waiting on you, the project
setting, ?repo=, writes, ids), docs 13, questions 12, register 10, graph 8, space 3. All through
plugin_helper's `plugin_app`: a FakeAPI on a real socket answering `anfs.run` argv from recorded
`--json` fixtures (16 files, recorded 2026-12-16); writes asserted as the argv of a recorded job.
Why 118: it is the biggest plugin (4,063 lines: plugin.rb, 10 lib files, 12 views, 3 JS
controllers), the ui's whole Work place, and each page repeats the shared list's behaviours
(filters, sort, pages, the project carried in every link) because they are dsm's wiring of them.

`chorus`'s ui (3; its guard section is agm's ui's now): one space_section (the guard), 120 lines in all; three page tests: own store,
inherited, none.

Transport or the tools' own behaviour, which the SDK (35 tests: transports, token, errors by
code, streams, `Output#line`, a live read-only run) and the tools' bats tests now hold: about **24
of 370** (rpc_spec 13 of 15, cli_spec 7, kinds' command strings 1, the AGENTS.md status check 1,
jobs' process-running 2). `Anfs::RPC.line` is `Anfs::SDK::Output#line` word for word, and its
test (rpc_spec "shows an action's JSON lines") is the SDK's `test_output_lines_as_the_tool_prints_them`.
The other **~346 test the ui's own behaviour**; dsm's 118 and `chorus`'s 3 are all the plugins' own.

## 2. How tied each group is to the way the ui talks to the API now

- **Meaningless on the gem (22):** rpc_spec and cli_spec. rpc.rb goes (the SDK's runtime was lifted
  from it); CLI's local mode (Open3 on ANFS_BIN, 6 examples with shell scripts) goes if the ui uses
  the SDK's `exec:` transport (a pipe to `anfs rpc`) on the host. What survives is the ui's mapping
  of an answer to a `Result` that never raises (the 77 command, the read-grant message, list vs any
  shape): about 5 behaviours.
- **Break mechanically, assertions survive (~110):** they fake the API at the wire or at
  `Anfs::RPC::Reply`: tailnet 6 + phone 4 (FakeAPI sockets, `tsm serve list` argv), about 2
  (anfs.version through FakeAPI), restart 11 (FakeRestartAPI returns `RPC::Reply`; the SDK raises
  `NoDetachedRun`/`Refused` instead), jobs 7 (shell scripts in a bin dir), poller 20 and kinds 2
  (`instance_double(Anfs::CLI)` with `receive(:run).with("pmm", "list")`), spaces 21 and skills 13
  (a hand-made `read(*argv)` fake), app_spec's actions 11 (a job's argv), plugin_spec ~8 (reads
  through the FakeAPI). Every fixture and `let` result is parsed JSON, and the SDK's results stay
  parsed JSON (anfs-73dj6 proposal 4), so the data survives; only the keys and fakes change.
- **Unaffected (~240):** pages from `store_with(ROWS)`, facets, pager, sort, markdown, rail,
  crumbs, styles, telemetry, stale, events, the bus.
- **Plugins (121):** if a plugin keeps `read(tool, *argv)` and `action` → argv (the SDK has
  `anfs.run`, `client.anfs.run(argv:)`), nothing in dsm's or `chorus`'s specs changes: only
  plugin_helper's insides. If plugins move to the typed methods (`client.dsm.list(repo:)`;
  `chorus`, a stack tool, by `client.call("chorus.store.show", ...)`), every fixture key (about 70
  across the 7 spec files) is rewritten from an argv to a method and params, the HTML assertions
  unchanged. That is a decision of the plugin contract, not of the tests (question 1).

## 3. Efficacy

- **Near-duplicates (~30):** the write guard, 11 times in five files (above); "the shared list
  page: the title, the count, the facets, a sort per column" in list_page and again in skills,
  spaces, dsm items, questions and register; paging in pager (10), app's long lists (5), items (4),
  docs (1); server sorting in server_sort (11), items (7), questions, register. Each kind's test
  that it uses the shared part is worth one example; the second through fifth checks of the same
  facet counts or the same 403 are not.
- **Implementation details:** kinds' "asks each tool for its current list" (the command strings);
  restart's exact `anfs.detach` params; rpc_spec's token-line wire; poller's argv doubles; styles'
  cascade layer; removal tests "has no /<name>/action any more", dsm's "has no POST /items/action
  any more", app's old /jobs redirects (moving fast with no compatibility windows, these guard
  nothing).
- **Slow or brittle:** poller's sleeps (8.6 s, timing windows of 0.1-0.4 s: flaky under load);
  plugin_spec's stale-while-revalidate (2 s); cli_spec's `sleep 30` tool and jobs_spec's `sleep
  0.3` (real processes); event_stream's `sleep 0.01 until`; every FakeAPI is a real TCP or Unix
  server on a thread (tailnet, phone, about, cli, rpc, every plugin spec).
- **Never run:** the 8 pending and the 58 JS tests (above): the documented command passes without
  them.
- **Gaps:** no test of the ui against a live anfs at all (the SDK has 7); no check that the
  recorded fixtures still match what the tools print (the SDK's schema has a result schema for 78
  of 260 methods, so it cannot yet); `chorus`: a failed `chorus store show` (an older `chorus`, not
  opened to rpc) leaving no section, "this machine's CHORUS_LEVEL" (level_from not file), "no
  repository here" (no repos), and an empty level are untested, and `ChorusUi::Guard.of` is pure
  and has no unit test; dsm: its JS (items_controller's keys, the palette) and lib/texts.rb's age
  and recency have no direct tests.

## 4. What the ui should test on the SDK

- **One seam, the ui's own:** `Anfs::CLI` (renamed or not) is the only file that requires
  `anfs/sdk`: it holds an `Anfs::SDK::Client` and turns its results and errors into `Result`
  (never raising), and streams for Jobs. Restart and About call through it, not the client. 6-8
  tests of it, against the SDK's own fake transport: a list, any shape, a failed run (exit and
  command), 77, Refused under read, ConnectionError, a stream's lines.
- **Everything else fakes the seam in process:** a `FakeTools` keyed by `[tool, *argv]` (or by
  method and params, after question 1) answering from the recorded fixtures, recording writes.
  No sockets, no threads; plugin_helper's `plugin_app` built on it.
- **Page and component tests:** the ~240 unaffected as they are; one example per kind that it
  uses the shared list, the guard tested once at the app and once in plugin_helper for a plugin's
  writes.
- **Time injected:** the poller's and the plugin cache's clocks and windows passed in, so their
  20 + 1 examples run in milliseconds.
- **A few end-to-end checks (4-6),** gated like the SDK's (`ANFS_UI_LIVE=0` skips): the app on
  a real client under the read grant: Home, a kind's page, /items and a space's page answer 200
  with rows; a write is refused; a stream reaches a job's page.
- **The dev image declares** nats-server and node (ppm or the Containerfile), so the bus's 6 and
  the 58 JS tests run in the documented command.

Size: converting everything as it is is 491 examples, ~7,250 lines, ~1,400 expectations (574
`eq`, 523 `include`/`not_to include`, 98 `match`) to rewrite as asserts, then ~110 of them and all
of plugin_helper rewritten again at the gem move and 22 thrown away. The mix below ends at about
**440 tests** (core ~315, dsm ~115, `chorus` ~8, plus 6-8 seam and 4-6 live): the same coverage,
half the wall time (poller and sockets gone), the transport left to the SDK. A rewrite from
nothing would lose the ~346 examples that state the ui's behaviour as the person agreed it; not
worth it.

## Recommendations (Claude, proposed)

1. **A mix, not a rewrite:** convert the ~240 unaffected examples and dsm's and `chorus`'s as they
   are; drop rpc_spec and cli_spec at the gem move (the SDK holds them); rewrite the ~110 tied ones
   on the seam fake; merge the ~30 near-duplicates; drop the removal tests.
2. **Order, step one (anfs-87kfs):** convert to Minitest and, in the same step, move every fake
   to the seam (`FakeTools` at `Anfs::CLI`, plugin_helper on it), keeping rpc.rb and its 22 tests
   converted 1:1 as they still guard the code; the poller's clock injected. The ui's code changes
   only where a clock is injected.
3. **Step two (anfs-73dj6 (c)):** vendor the gem, put `Anfs::CLI` on `Anfs::SDK::Client`, delete
   rpc.rb, rpc_spec and cli_spec, add the 6-8 seam tests; Restart and About on the SDK's errors.
   Only the seam and its tests change; every page and plugin test passes unchanged, which is the
   proof the move kept behaviour.
4. **Step three:** the live checks, the `chorus` ui's gaps (4 tests, `Guard.of` as a unit; agm's ui now), the dev
   image's nats-server and node so nothing stays pending.
5. Questions for the person: (Q1) do plugins keep `read(tool, *argv)` and argv actions over
   `anfs.run`, or move to the SDK's typed methods (and `client.call` for a stack tool's)? It sets
   whether ~70 fixture keys are rewritten; (Q2) does the ui keep running tools itself on the host
   (CLI's local mode), or use the SDK's `exec:` pipe to `anfs rpc` everywhere (proposed: `exec:`,
   one path)?

**Decided:** (the person, 2026-12-21) the mix as proposed, in its order: convert to Minitest moving
every fake to one seam at `Anfs::CLI`, then move the ui onto the vendored Ruby SDK. Q1: plugins
move to the SDK's typed methods (`client.dsm.list(state: "draft")`), and their fixtures are
re-keyed by method and params. Q2: the ui reaches the tools only through the SDK (the listener in
its container, the `exec:` pipe to `anfs rpc` on the host); its own way of running tools goes.

## Delivered: the plan, both stages (2026-12-21)

Stage one is anfs-87kfs's (core@2fee41f, stack@59d6b9a). Stage two, core@84c4baa and stack@697e9d8
(`chorus` 0.37.0), merged to main; not pushed:

- The SDK is vendored at `containers/ui/vendor/anfs-sdk` from sdk@da39c14 (0.51.0-dev.1, schema
  0.51.0-dev.1; `VENDORED` records it), re-vendored after the schema re-export landed;
  `bin/vendor-sdk <sdk checkout> [<ref>]` vendors it again.
- `Anfs::CLI` is the one seam, over `Anfs::SDK::Client`: the listener in the container
  (`ANFS_RPC_URL`), `exec:` to `anfs rpc --grant write` on the host. `lib/anfs/rpc.rb` and the
  ui's own runs (`ANFS_BIN`'s tools, About's local mode) are gone.
- Kinds list by method and act by typed write (each verb's subject param); jobs run an
  `Anfs::Request`, streamed with `yes`, each line `Output#line`. Plugins read with typed methods
  (`plugin.read { it.dsm.list(repo:) }`), a stack tool's by name (`chorus.store.show`); an action
  returns its typed call. Errors map from the SDK's classes (code, exit, command; `Refused`).
- Tests: `FakeTools` is the real CLI and SDK client over an in-process transport, keyed by method
  and params. rpc_test and the old cli_test are gone (the gem's); the seam's 8 tests and 5 live
  checks (`test/live_test.rb`, under the read grant; `ANFS_UI_LIVE=0` or no anfs skips) added.
- Counts: ui 370 (8 pending) before, 373 after stage one, 360 now (355 run, 5 live skipped without
  an anfs; all 5 pass against this Mac's listener); dsm 118, 116; `chorus` 3, 11. RuboCop clean;
  layering clean with no new allow lines (two paid); the headless check (Chrome, 1440x900 and
  390x844, light and dark; Home, Items, an item, a space, Packages, Register, System; a facet and a
  sort on Items) against a trial copy on the read grant: no errors.
- The live ui needs its image rebuilt (`podman build --target dev -t localhost/anfs-ui:dev .` in
  core/containers/ui: the Gemfile and Containerfile changed) and `pcm down ui && pcm up ui`.

Choices (Claude, proposed):

1. The gem is loaded by `require_relative` from `vendor/`, not a Gemfile `path:` gem, so the
   image and the lock do not change with it.
2. tests/layering.sh does not scan `containers/ui/vendor/anfs-sdk/**`: its generated docs name
   core's own tools' text (harness names in `anfs` commands); the SDK's repo is where to check it.
3. A job's title is its request's words (`ppm.install package_spec=stack/ruby`), not an argv.
4. The live checks reach the listener from the dev image with the read token mounted
   (`ANFS_UI_LIVE_TOKEN_FILE`), never printed (README "Test").
5. Core's package versions were not bumped: core is released in lockstep by vrm.

Gem gaps (for anfs-73dj6, proposed):

1. The SDK has no way to build a request without sending it; the ui records typed calls with its
   own `Recorder` (`Tools::Accessors` over a `call` that returns the request). A public
   `client.request { ... }` or a recording client would replace it.
2. A client cannot be given a transport: `FakeTools` overrides the private `Client#pick`. A
   `transport:` keyword would make that public.

Questions for the person:

1. Remove rspec from stack/ruby and stack/rails (anfs-87kfs's "wherever it is"), or keep it as a
   tool other projects install?
2. Take the two gem gaps into the SDK?

## Delivered: the two gem gaps (2026-12-21)

**Decided:** (the person, 2026-12-21) take both gaps into the SDK; remove rspec from stack/ruby and
stack/rails (anfs-87kfs).

sdk@baecaae (the schema re-exported from core 2515f50, the stubs regenerated) and sdk@b5a3e3d,
merged to the sdk's main; core@f0e0810 merged to main; not pushed:

- Gap 1: `Anfs::SDK::Request` (method, params, `words`) and `client.request { it.dsm.list(repo:) }`
  / `Anfs::SDK.request(...)` build a typed call's request unsent (nil when the block makes none);
  `client.call(request)` sends one.
- Gap 2: `Anfs.client(transport: ...)` takes any object with `request(request, timeout:) { |note| }`,
  `url` and `close` (documented in transport.rb); `Anfs::SDK::Transport::Fake`
  (`require "anfs/sdk/fake"`) is the public in-process fake: answers by method and params, errors
  by code, failed runs, streams, unreachable, and records what it was asked.
- The ui: the SDK re-vendored (sdk@b5a3e3d); `Anfs::Request` is the SDK's, `Anfs::CLI.request` its
  `SDK.request` (the ui's `Recorder` gone); `FakeTools` is the CLI over the SDK client given
  `Transport::Fake` (its own client overriding the private `Client#pick`, and its transport, gone).
- Tests: the SDK's `rake` 51 runs, RuboCop clean (request_test, fake_test new); the ui 360 (5 live
  skipped), RuboCop clean, its 5 live checks pass against this Mac's listener (one run of the
  ppm.list stream check failed once and passed on the next three: a live timing, not this change);
  dsm's plugin 116, `chorus`'s 11; layering clean, no new allow lines.
- The live ui needs only a restart (`pcm down ui && pcm up ui`): the source is mounted, the image
  and Gemfile did not change.
