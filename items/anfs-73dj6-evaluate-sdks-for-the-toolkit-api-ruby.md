---
type: item
id: anfs-73dj6
title: "Evaluate: SDKs for the toolkit API (Ruby, Python, TypeScript) from one schema derived from cli_cmd"
kind: idea
state: draft
unit_id: toolkit-api
needs: person
name: ladle
created_at: "2026-12-21T09:41:16+08:00"
generated: {by: claude-code, at: "2026-12-21T09:39:13+08:00"}
---

# Evaluate: SDKs for the toolkit API (Ruby, Python, TypeScript) from one schema derived from cli_cmd

## Spec

The person, 2026-12-21: anfs owns and ships the SDKs for its toolkit API, so higher layers (cnfs's
Rails apps, Partitia's engine, anfs-g61vs) and outside developers never call the wire protocol
directly. Ruby first (cnfs, and anfs's own ui should use it too), then Python and probably
TypeScript. Evaluate how: the schema, generated or hand-written, the repos and the release, the
order, the ui, the MCP server's place, transport and auth to remote access, and the first slice.
Focus: incorporate (which outside tools to adopt) and lift.

## Plan

The survey, the tables and the sources: [the research](anfs-73dj6-evaluate-sdks-for-the-toolkit-api-ruby.research.md).

**Verdict.** Nothing off the shelf fits: every SDK generator worth having (OpenAPI Generator,
Kiota, Fern, Speakeasy, Stainless, Smithy) assumes HTTP, and the good ones are closed or priced
(Stainless is now Anthropic's, hosted). Our API is JSON Lines over a socket, a token line or a
pipe, with streams and `needs: terminal`, and its verbs are declared by packages at install time.
But we hold most of a schema already: every command's `cli_cmd` declaration (options, arguments,
`--table` and `--detail` keys with types), and `meta.rpc` for which verbs the API serves. So:
derive the schema from the declarations (anfs-y5g4's slice e, the same contract work), publish it
as an OpenRPC document from `anfs rpc` itself, and generate thin typed stubs with our own
templates over a small hand-written runtime per language. That is Dagger's pattern (SDKs
generated from the engine's own description, in the engine's repo, released with it) without its
GraphQL. The runtime for Ruby is already written: the ui's `Anfs::RPC`.

| Area | Others | Us (unit, item) | Gap | Verdict | Why |
|---|---|---|---|---|---|
| Schema format | OpenAPI, protobuf, Smithy, GraphQL, OpenRPC | none published; `cli_cmd` declarations in bash (toolkit-api, anfs-y5g4) | medium | adopt OpenRPC + JSON Schema | methods over a stream, not resources; JSON Schema is our precedent |
| Schema source | hand-written IDL, or types (k8s, Dagger) | `__tables`, `__details` plumbing, `CLI_OPTSPEC` | small | build `__schema` | the declaration is the one source; nothing written twice |
| Generator | OpenAPI Generator, Kiota, Fern, Speakeasy, Stainless | none | medium | build (templates) | all HTTP-only or closed; our output is a few dozen stubs |
| Runtime | docker-py, Tailscale `local.Client` hand-written | ui's `Anfs::RPC` + `Anfs::CLI` (core/containers/ui) | small | lift into the gem | written and specced already |
| Discovery | OpenRPC `rpc.discover`, GraphQL introspection | `{"version":true}` only | small | lift | `{"describe":true}`, filtered by the grant |
| Versioning | Docker path version and negotiation | lockstep release, `{"version":true}` | small | lift negotiation | the SDK checks the server's minor |
| MCP | Stainless generates MCP servers from the same spec | none (toolkit-api Q6) | medium | integrate, in stack | tools are OpenRPC methods; harness-facing |
| Remote access | Docker `ssh://`, mTLS; Tailscale WhoIs; OAuth | localhost and a token (toolkit-api, anfs-g61vs) | large | lift, in steps | ssh first, tailnet identity next |
| Publishing | trusted publishing (rubygems, PyPI, npm) | vrm parts and act-stage plugins (anfs-s1gc3) | small | integrate | a stack plugin, core names none |

**Ideas to lift**

1. Dagger: SDKs generated from the server's own description, living in the server's repo,
   released with it (toolkit-api; core `sdk/`).
2. OpenRPC's `rpc.discover`: `{"describe":true}` answers the document for this caller's grant,
   with the declared tools (dsm, tsm) included, so a consumer can generate for what is
   installed (toolkit-api).
3. Docker's version negotiation and `DOCKER_HOST=ssh://`: `ANFS_RPC_URL=ssh://host` runs
   `ssh host anfs rpc`, nothing listening (toolkit-api Q5).
4. Tailscale's per-method stability marks: each verb's `since:` and `stable:` in the contract
   (anfs-y5g4's named features).
5. Tailscale's WhoIs and serve's identity headers: a caller's identity maps to a grant, the
   tailnet as the first identity provider (stack/tailscale's adapter; hrm seats).
6. 1Password's two auth modes: a person's session (approved interactively) vs a machine's token
   (our read/write tokens today), the seam hrm's seats will need (anfs-ox8dn).

**Our distinct ground**: one API for every tool on a host, verbs declared by the packages that
are installed, a grant model per container, lockstep releases. **Behind**: no published
description at all, typed params nowhere (argv only), no remote story beyond the unit's notes.

**Risks**: our own generator is code to keep (bounded: templates, no parser, the document is
ours); a schema derived from bash declarations is only as typed as they are (option kinds are
words today; enums and action outputs need adding); a pre-1.0 lockstep version means every minor
may break an SDK user, so the check on connect matters; MCP's Ruby SDK licence is not a
recognised SPDX id (read the file first); publishing needs registry accounts the person holds.

**Needs the person:** reply with the numbers you change; the rest stand as recommended.

1. **Schema**: derive it from `cli_cmd` (a `<tool> __schema` plumbing command: params from
   `--opt`/`--arg`, results from `--table`/`--detail`, exits 64/69/77/124 as errors), published as
   an OpenRPC 1.x document by `anfs rpc` (`{"describe":true}`), JSON Schema inside (the subset
   Draft 07 and 2020-12 share). Folds anfs-y5g4's slice e (tool contracts) into this work: one
   contract system, not two. Options: OpenRPC (recommended), plain JSON Schema per command,
   OpenAPI. Recommendation: OpenRPC.
2. **Wire**: keep `run` (argv) and add a method form, `{"id":1,"method":"dsm.show","params":{...}}`
   in JSON-RPC 2.0 framing, which `anfs rpc` maps to argv from the same declaration. The SDKs and
   the MCP server use the method form; `run` stays for the ui's transition and for scripts.
   Recommendation: yes, in slice 2 (slice 1's SDK maps to argv client-side).
3. **Generated vs hand-written**: a hand-written runtime per language (transport, token,
   version check, streams as an enumerator, errors as classes: `NeedsTerminal`, `Refused`,
   `Unauthorized`) plus typed stubs generated by our own templates (ERB, run by a Ruby script in
   the SDK tree), checked in, a test failing when they drift from the declarations (as
   `registry.bats` does). No outside generator (all HTTP-only or closed). Recommendation: yes.
4. **Repos and the release**: the SDKs live in core, `sdk/{ruby,python,typescript}` (anfs-io/system),
   so core's ui uses the gem by path and a declaration change regenerates the stubs in the same
   commit: no ordering problem between parts. Versioned with the release (`vrm freeze` sets the
   version, as for every resource); published by an act-stage vrm plugin in stack (trusted
   publishing to rubygems, PyPI, npm), named in `releases/anfs/release.yml`'s `steps:`. Option: a
   separate repo `anfs-io/sdk` as a part after core (a part of its own, but the ui then depends on
   a later part). Recommendation: in core.
5. **Names**: `anfs-sdk` on all three registries (free on each, 2026-12-21; plain `anfs` is taken
   on PyPI). Ruby `Anfs::SDK`, `require "anfs/sdk"`. Recommendation: yes.
6. **Order**: Ruby (the ui, then Partitia), Python (scripts, agents, outside developers), then
   TypeScript (web front ends; MCP's own ecosystem). Recommendation: yes.
7. **The ui first**: yes, as the SDK's first consumer and its proof: `Anfs::RPC` and
   `Anfs::CLI`'s remote path move into the gem; the ui keeps `Anfs::CLI` as a thin adapter
   (its `Result`), its host mode becomes the SDK's `exec:` transport (a pipe to `anfs rpc`).
   Partitia second, by AppWork's agents, once slice 1 is merged (anfs-g61vs Q5). Recommendation: yes.
8. **MCP**: a stack package (`stack/anfs-mcp`, a placeholder name), harness-facing, on the Ruby SDK
   and the official Ruby MCP SDK; its tools generated from the `describe` document (reads under the
   read grant; writes only with a write grant and an explicit flag); stdio, launched by the harness,
   no listener. After slice 2. Recommendation: yes.
9. **Transport and auth path**: (a) now: unix socket / loopback and token / `exec:`; (b) next:
   `ssh://host` (ssh is the auth; nothing new listens); (c) then a tailnet listener whose caller's
   identity (WhoIs, serve's headers, app capabilities for tagged nodes) maps to a grant: the
   contract in core, the adapter stack/tailscale's, hrm's seats the policy; (d) OAuth 2.1 client
   credentials or mTLS only when RWS needs callers off the tailnet. Recommendation: yes, each step
   its own item.
10. **The first slice**: (a) `__schema` in `lib/anfs/cli.sh` and `{"describe":true}` in `anfs rpc`
    (OpenRPC, filtered by grant and `meta.rpc`), bats tests; (b) `core/sdk/ruby`: the runtime lifted
    from the ui, generated stubs for dsm's declared verbs and core's tools' reads, the drift test,
    rspec against a stub `anfs rpc`; (c) the ui on the gem by path, its rspec and rubocop green. No
    publishing, no wire change, no remote. Proof: `Anfs::SDK.from_env.dsm.list(state: "draft")` from
    the ui container returns typed rows. Recommendation: yes.

**Follow-ups proposed** (not filed):

- plan, toolkit-api: slice 1 (recommendation 10).
- plan, toolkit-api: the method form on the wire and the Python and TypeScript SDKs.
- task, toolkit-api: `ssh://` transport in `anfs rpc`'s clients.
- plan, toolkit-api: caller identity to grant, the tailnet adapter in stack/tailscale.
- task, audit: vrm's publishing plugin (trusted publishing to rubygems, PyPI, npm) in stack.
- idea, toolkit-api: the MCP server in stack over the Ruby SDK.

**Follow** (for anfs-pu32, proposed): follow OpenRPC (spec and generator): whether its tooling
grows (Ruby, Python generators) so ours can be dropped.

## The person's answers (2026-12-21)

**Decided:** (the person, 2026-12-21)

1. **JSON-RPC 2.0 now, a clean cut** (recommendation 2): the toolkit API's wire becomes JSON-RPC
   2.0 in this release, with the schema (recommendation 1) that maps a method's params to its
   argv. The old `{"run":[...]}` form is not kept. Proposed (Claude): `anfs.run` with `params:
   {argv: [...]}` as a temporary method for tools that declare no schema yet, under the same grant
   checks, dropped when every tool has one; streaming as notifications before the final response,
   as LSP does.
2. **The SDKs in a repository of their own**, not in core (recommendation 4). Proposed (Claude):
   one repo, `anfs-io/sdk` (`ruby/`, `python/`, `typescript/`, one generator, one drift test),
   the schema exported from core into it as a file, a part of the anfs release ordered events,
   runtime, sdk, core, with core pinning the SDK for the ui as it pins anfsd.

**Decided:** (the person, 2026-12-21) one contract system for tools: the OpenRPC schema derived from
each command's declaration (anfs-73dj6) is the tool contract anfs-y5g4's slice (e) planned. The
rest of anfs-y5g4 (contract.yml for hooks and settings, `uses:`, `anfs used-by`) stays open until
the schema is done. Order (the person): the schema, then the Ruby SDK as soon as possible, then the
ui refactored onto it.

**Decided:** (the person, 2026-12-21) a clean cut: each command's grant (read or write) is declared
in its own `cli_cmd`, read by the schema and by `anfs rpc`; `meta.rpc` in package.yml is only
`meta: {rpc: true}`, the owning package's opt-in that its tool is reachable through the API.

## Delivered: JSON-RPC 2.0 and the schema (2026-12-21)

core@5eb0ed9 and stack@db3e443 (both merged to main; not pushed). Recommendations 1-3 and 10 as
the person answered them, and the grant in `cli_cmd`:

- **The schema**: `<tool> __schema` (cli.sh's plumbing, lib/anfs/methods.sh) is each command as
  an OpenRPC method, `<tool>.<the command's words>`, params by name from its options, arguments,
  `--table` keys (filters, `sort`, `columns`) and `yes`; a result schema from `--table` and
  `--detail`. `<tool> __argv <words>` maps params (JSON on stdin) to the argv; `<tool> __grant
  <argv>` answers read, write, unknown or plumbing. `rpc.discover` is one OpenRPC 1.3.2 document:
  the API's methods and every reachable tool's, with `x-anfs-grant`.
- **The wire**: JSON-RPC 2.0, one request per line. A result is the run's data (a text answer a
  string); a stream is `run.output` notifications carrying the request's id, then `{"exit":0}`;
  `anfs.version`, `anfs.detach` (runs as method and params, or argv), `anfs.detached`, and the
  temporary `anfs.run` `{argv}`. A run's exit N is error N, `data` `{exit, command}`, 77 with
  `needs: terminal`. `{"run":[...]}` answers -32600 naming the new form. Grants, the timeout and
  the listener are unchanged.
- **The grant is the declaration**: `cli_cmd --read`, `--write-if <long>` (`logs --follow`); every
  other command a write. Marked in every core and stack tool, matching the old verb rule's reads.
  `meta: {rpc: true}` in dsm, stack/chorus and stack/tailscale; the cache is `rpc/declared`
  (`tool<TAB>package`), so an old `rpc/tools` is never read.
- **The clients**: core/ui (`Anfs::RPC#call(method, params)`; lists and jobs through `anfs.run`,
  the Restart through `anfs.detach` of `pcm.down` and `pcm.up`, About through `anfs.version`),
  dsm's and `chorus`'s ui plugins, tsm; core AGENTS.md ("The toolkit API", cli.sh's `--read` and
  plumbing, package.yml's meta keys), core/docs' overview, the READMEs.
- **Tests**: rpc.bats (41), rpc-declared.bats (10), listener.bats (12), registry.bats' new
  "every core tool's __schema" test, tool, detail, table, config, interaction, events, anfs-work,
  hooks, iso, report; the ui's rspec (370, 0 failures) and RuboCop; plugin-spec for dsm (118) and
  `chorus` (3); stack's tailscale tests (54), `chorus help` and `chorus.bats`. The live checks in
  a temp HOME passed (`chorus check`, `brief`, the Claude hook, `chorus show anfs-hgiui`,
  `chorus lint`).
- **Layering**: no new hits and no allow lines; tests/layering.sh fails on main as before this
  change, now that stack has a `github` package (anfs-s1gc3) and core names github in many
  files. The core commit went in with `-c anfs.layering=warn` for that reason.

Proposed (Claude), for the person to confirm or change:

1. Error codes: JSON-RPC's -32700/-32600/-32601/-32602; anfs's -32001 unauthorized, -32002
   refused, -32003 busy (a detached run of that name is running), -32004 no such detached run; a
   run's exit 1-255 as the code itself (124 a timeout, 77 a terminal).
2. A batch is refused (-32600), a notification (no id) neither run nor answered.
3. Param names: an argument whose name an option has too gets `_arg`; a passthrough command takes
   a `passthrough` array; `stream` is the API's own, on every method in discover.
4. `rpc.discover` lists every reachable method with its grant, not only those the caller's grant
   may run.
5. A tool that serves no schema (answers no `__grant`) cannot be run, through `anfs.run` either:
   its grant would be a guess, which the grant decision rules out. Every core and stack tool
   serves one; anfs.run is the argv form only.
6. The ui stays on argv through `anfs.run` until the Ruby SDK (the person's order: the schema,
   the SDK, then the ui onto it).
7. Grants marked by the old verb rule's parity; so `chorus notice` (no reads declared) became a
   write. Through rpc:true every command of tsm and dsm is reachable under the write
   grant, where the old lists named a few (`tsm join`, `tsm set`, `tsm serve apply`, `dsm new`):
   the person may want some of them marked unreachable.
8. anfs-y5g4 overlap: this is its slice (e) as decided above; `__schema` is the contract, no
   contract.yml and no contract versioning were added, and "meta keys: the reader publishes the
   key's schema" was not touched.

## Delivered: the Ruby SDK (2026-12-21)

**Decided:** (the person, 2026-12-21) the SDK's Ruby tests are Minitest.

sdk@57363b1, a new local repository at ~/spaces/anfs-dev/sdk (main; no remote: anfs-io/sdk is
the person's to create; not pushed). Recommendations 3 and 5, and the repo of decision 2:

- **Layout**: `schema/anfs.openrpc.json` (`bin/export-schema`: the installed `anfs rpc --grant
  read`'s `rpc.discover`, kept to core's tools, keys sorted; 260 methods), `generator/` (the
  model, `lib/anfs_sdk_generator.rb`, no language in it; `ruby.rb` and `templates/ruby/*.erb`;
  `bin/generate`), `ruby/` (the gem `anfs-sdk`), README.md, AGENTS.md (regenerate, test,
  release), `mise.toml` (Ruby 4.0), the gems in `ruby/vendor/bundle`.
- **The runtime** (hand-written, lifted from the ui's `Anfs::RPC`): `Anfs.client(url:, token:,
  token_file:, exec:, listener:, grant:, timeout:, env:)`; transports `tcp://`, `unix://` (a
  connection per request, the token line first) and `exec:` (one `anfs rpc --grant <g>` process
  per client, requests in turn, restarted after a timeout or its end); ids counted per client;
  errors by code (`Refused`, `Unauthorized`, `MethodNotFound`, `InvalidParams`, `Busy`,
  `NoDetachedRun`, `RunFailed` with `exit_code` and `command`, `UsedWrongly`, `Missing`,
  `NeedsTerminal`, `TimedOut`; `ConnectionError`, `Timeout`); a block makes a stream, each
  `run.output` of the request an `Output` (`out`, `data`, `line` as the tool prints it).
- **The stubs** (generated, checked in): a class per tool (`Anfs::SDK::Tools::Dsm`), one per
  command group (`Tools::Pmm::Image`), a method per command, its params as keywords (required
  ones required), docs from the summary, description, grant and params; `client.dsm.list`;
  `Anfs::SDK::GRANTS` and `SCHEMA_VERSION`.
- **Tests**: `bundle exec rake` in `ruby/`: 35 Minitest tests, 121 assertions, 0 failures (a fake
  `anfs rpc` over a pipe and over a listener as core's; the drift of the stubs from the schema;
  the schema from the installed anfs; live under the read grant: `anfs.version`, `ppm.list`,
  `dsm.list` of this store, a stream, the listener, a write refused), RuboCop clean (bin/ and
  generator/ too). `ANFS_SDK_LIVE=0` skips the 7 that need an installed anfs.
- Core, stack and the ui unchanged.

Proposed (Claude), for the person to confirm or change:

1. Names: the gem `anfs-sdk`, `require "anfs/sdk"`, the classes under `Anfs::SDK` (beside the
   ui's `Anfs::RPC`, no clash), the entry `Anfs.client`. The gem's version is the release's with
   `.` for `-` (0.51.0.dev.1: RubyGems' pre-release form); a test holds `VERSION` to the schema's
   `info.version`.
2. The stubs cover core's tools only; a tool another source opens (`meta: {rpc: true}`) is
   reached by `client.call("<method>", ...)`, so the SDK names no stack tool. `--source` (or
   `ANFS_SDK_SOURCES`) adds a source's.
3. With nothing given, a client is a pipe to the installed anfs under the read grant
   (`ANFS_RPC_URL` first, as pcm gives a container): the safe default.
4. Results stay the parsed JSON (rows as Hashes); typed row classes wait for typed results
   (below). A version check on connect (the research's negotiation) is left for later.
5. LICENSE: core has none (nor any anfs-io repo, anfs-orrt), so none was added; the person
   decides one for all of them.
6. The sdk repo is not in anfs-dev's space.yml `repositories:` yet: add it with its remote.

Proposed (Claude) for core's discover (written here, core not changed):

1. Each method's tool and package (`x-anfs-tool`, `x-anfs-package`, or OpenRPC `tags`): the
   export now infers a method's source from where `~/.local/bin/<tool>` links.
2. Param names that are identifiers: `anfs.events.validate`'s `spec|file`, `wsm.repo.install`
   and `wsm.repo.id`'s `spec|repository` (from `<spec|file>`); the SDK spells them `spec_or_file`.
3. Whether a value option repeats: every value option is `string, number or array of them`, so
   no SDK can tell `--to SPEC` from a repeatable one.
4. An action's result schema (182 of 260 are `{}`), and a tool's own summary (none per tool).

**Decided:** (the person, 2026-12-21) one repository holds every SDK (`ruby/` now, a directory per
language later, one schema and one generator shared); the ui vendors the gem for now; the
license question is deferred.

**Decided:** (the person, 2026-12-21) the Ruby SDK is published to RubyGems (rubygems.org) as a
part of anfs's release; how (vrm's step, the gem's name, who holds the push credential) is open.

**Decided:** (the person, 2026-12-21) the gem is `anfs-sdk`, published by the sdk repo's CI with RubyGems trusted publishing when a release tag lands, vrm waiting for it; see anfs-bjxsp.

## Delivered: core's discover gaps (2026-12-21)

The four gaps the Ruby SDK found (Proposed for core's discover, above), and the layering
check's one failure. core@1e5b1e9 (tests only), core@5bcb414, sdk@0d22e0a; stack unchanged (its
tools' params and summaries already pass). Live at the merge: the installed tools link into
core's checkout and the listener starts `anfs rpc` per connection, so nothing to install.

- **Layering**: `tests/layering.sh` failed on main only on hooks.bats's `"${!CLAUDE@}"`.
  hooks.bats now unsets `AI_AGENT` and every variable under the prefixes `ANFS_TEST_UNSET`
  names; isolation.bats takes that form as the harness's variables. Passes, no allow line.
- **Tool, package, source**: each method has `x-anfs-tool` (its `__schema`'s tool: `anfs
  work` for `anfs.work.*`; the API's own are `anfs`'s), `x-anfs-package`, `x-anfs-source`, from
  ppm's tracker (the package that made `~/.local/bin/<executable>`; null when none did);
  `x-anfs-tools` has each tool's summary, description, version, package and source.
  `__schema` carries the tool's summary (`CLI_DESCRIPTION`, else package.yml's; anfs hooks,
  work, agents, bus and inbox got their own).
- **Identifiers**: `[spec-or-file...]` (events validate), `[spec-or-repository]` (wsm repo
  install, repo id), iso's `url-or-file`. registry.bats holds every core tool to identifiers.
- **Repeats**: `--opt "--link REF..."` declares a repeatable value option (`"x-anfs-repeat":
  true`, a scalar or an array); any other takes one value, and `__argv` refuses an array for it.
  Marked from the code that reads several: interaction note --link, dsm --trailer and migrate
  --item, pmm run/up --volume --publish --media, wsm listen --type, anfs inbox request --repo,
  hrm --git.
- **Results**: 259 of the 260 core methods have a result schema (was 78); anfs.run's is its
  command's, so it stays `{}`. `--table` rows and `--detail` objects as before; `--detail-json
  records` an object, `--detail text` a string or an object; new `cli_cmd --result
  text|messages|records` for the 24 reads that declared neither; every other action
  `{"$ref":"#/components/schemas/Messages"}` (its JSON Lines as an array, or its text), with
  Messages and Message in components.schemas. registry.bats holds every core read to one.
- **The SDK**: export keeps methods by `x-anfs-source` (the link inference is gone), the
  generator uses tool, package, summaries (class docs), `$ref` and repeats (sent as arrays).
- Tests: rpc (42), rpc-declared, listener, registry (77; its 3 failures are main's too: list
  kinds, summaries without anfs.d, dsm notice show's --detail), hooks, interaction, iso,
  events, anfs-work, tool, hrm, wsm ids/install/listen, dsm write/qa/notices/migrate, anfsd
  agents/bus pass; anfsd inbox.bats test 9 fails on main too (it still sends the old
  `{"run":[...]}` form); isolation.bats's 2 failures are main's too (dsm and hrm suites). The
  ui: 370 examples, 0 failures, RuboCop clean. The SDK: 37 runs, 128 assertions, RuboCop clean.

Proposed (Claude), for the person to confirm or change:

1. `ANFS_TEST_UNSET` is the contract for a harness's variables in tests: a harness's stack
   package exports it (stack/claude: `CLAUDE`); then setup_suite.bash could unset them for
   every suite and the `"${!CLAUDE@}"` debts in .layering-allow go.
2. A one-value option given twice at a terminal still reaches the command as two lines; cli.sh
   could refuse it (64) now that the declaration says which repeat. Left as is: a command
   reading several values that no declaration marks would break live.
3. `chorus`'s 10 reads that pass through to dsm (list, show, docs, ...) have `{}` results; stack's
   to declare (`--result records`, or the table it prints). opm --host, remotefs --option and
   vsm --add read several values and could be marked `...` (not rpc-opened today).
4. An action's `result` object (`anfs_result`'s keys) could be declared too (`--result-keys`), so
   an action's schema says more than Messages.

**Decided:** (the person, 2026-12-21) on the schema-gaps proposals: (1) `ANFS_TEST_UNSET` is the
standard way tests clear a harness's variables, and the `.layering-allow` lines it replaces go;
(2) a one-value option given twice is refused at the terminal too, after a sweep marks every
repeating option in core and stack; (3) stack declares `chorus`'s pass-through reads' results and
marks opm's, remotefs's and vsm's repeating options; (4) actions' result keys are later, when an
SDK user needs them.

## Delivered: the schema-gaps decisions (2026-12-21)

Decisions 1 to 3 above. stack@aa7b47d, core@0e13dc8, sdk@da39c14 (merged in that order, so no
tool of stack's was refused live while its repeats were unmarked). Nothing installed: the new
`stack/claude` file (`.config/sh/00-env/claude.sh`) reaches the shell after `ppm install -r
stack/claude`; until then `ANFS_TEST_UNSET` is empty and core's tests clear only AI_AGENT and a
run's variables.

- **`ANFS_TEST_UNSET`**: every core test that cleared a harness by name (`"${!CLAUDE@}"` in 74
  files, `CLAUDECODE` in anfsd's inbox.bats) uses `unset ... $(for _p in ${ANFS_TEST_UNSET:-};
  do compgen -v "$_p"; done)`; `anfs tool new`'s test template has it. isolation.bats reads that
  form as `HARNESS*` (with test-fixes' `"${!<P>@}"` prefixes, merged) and names no harness.
  stack/claude 0.2.1 exports `CLAUDE` into it. 66 `.layering-allow` lines go, none added;
  `tests/layering.sh` passes. Core AGENTS.md, "Testing", has the rule.
- **Repeats swept, then the refusal**: newly marked in core: `dvm invite --spaces`, and `anfs
  onboard`'s `multi` questions (`--install`, a package's multi question: `<KIND>...`); in stack:
  `opm --host`, `remotefs -o/--option`, `vsm init --add` (which read only its first value given;
  now each). Already marked (5bcb414): interaction note --link, dsm --trailer and migrate --item,
  pmm --volume --publish --media, wsm listen --type, anfs inbox request --repo, hrm --git. cli.sh
  now refuses a one-value option given twice (64, `<tool>: --to takes one value, and was given
  more than once`, then the usage). registry.bats fails an option whose help says it repeats and
  is not declared `...`; rpc.bats and registry.bats test a repeating option taking several, and a
  one-value one given twice refused (separate, `=`, short, run together).
- **`chorus` 0.36.2**: its 10 pass-through reads declare `--result records`.
  opm 0.7.4 (1password), remotefs 0.3.2, vsm 0.9.1.
- **SDK**: re-exported and regenerated; `bundle exec rake`: 37 runs, 128 assertions, 0 failures,
  RuboCop clean. The diff is others' (dsm.notice.show's result, anfs.bus.reload's summary): none
  of this change's options is in a method of the installed core tools the schema covers (dvm is
  not installed; onboard's questions are not in its `__schema`).
- Tests (temp HOME, ANFS_TEST_UNSET=CLAUDE): rpc, rpc-declared, hooks, listener, tool,
  interaction, conf, config, events, anfs-work, iso, dvm, bus, dsm write/qa/notices/migrate/
  records/docs, hrm, wsm ids/install/listen, anfsd agents/bus/inbox, rsm, vrm, ppm check, psm
  skills, nats pass. Failing as on main: registry 40 (the lists' STATE check, main's newest),
  onboard 3, settings 1/4/5, layering.bats's gather. Stack, on this core: `chorus`'s bats files,
  opm, remotefs, vsm, claude, bash portable pass, but for `chorus`'s two timing tests and vsm's
  files 2 and init 13 (all failing on main too). Live `chorus` in a temp HOME (live core, then this
  core): check, brief, the hook's session-start and pre-edit, show, list, lint pass.

Proposed (Claude), for the person to confirm or change:

1. `chorus`'s reads say `--result records` (dsm's JSON as written), not dsm's `--table`/`--detail`
   copied: those would drift from dsm's. Its reads still declare no options, so `chorus.list`
   through anfs rpc takes no params (`repo`): declaring them is for when the ui needs it.
2. Comma lists stay one value (`dsm new item --after`, `new doc --items`, `questions --state`,
   `anfs interaction note --layers`): their code happened to take a repeat too, and now refuses it.
3. A multi question's help no longer adds "; may be repeated": its `<KIND>...` says so.
4. The clearing could move into the guard (setup_suite.bash), once for every suite, and the
   per-file line go; left per file, as isolation.bats checks it.
5. Only stack/claude exports a prefix: opencode and pi set no variable core's tests are known to
   read; each adds its own when one does.

**Decided:** (the person, 2026-12-21) the JSON-RPC proposals: (1) the error codes as delivered;
(2) a batch is refused and a notification is neither run nor answered, a deliberate departure
from JSON-RPC, written down as one; (3) `_arg`, `passthrough` and `stream` as delivered; (4)
`rpc.discover` lists every reachable method with its grant, whatever the caller's; (5) a tool with
no schema cannot be called through the API; (6) done; (7) a declaration may mark a command never
reachable through the API ("needs a terminal"), and tsm's `join`, `set` and `serve apply` are
marked; (8) the schema carries anfs's version and the SDK checks it on connect.

## Delivered: the JSON-RPC decisions 7 and 8 (2026-12-21)

core@985c2ac, stack@c207eae (tailscale 0.7.1), sdk@aca44b1, core@24d4702 (the ui's vendored
SDK), merged in that order. Live at once (`anfs rpc` starts per connection): live `tsm.join`
answers 77, `anfs.version` has `version`. The ui picks up the SDK's check at its next restart.

- **(7) `cli_cmd --terminal`**: the command's grant is `terminal` (`__grant`, `x-anfs-grant`);
  `anfs rpc` answers it with error 77, `{"exit":77,"needs":"terminal","command":[...]}`, under
  either grant, by method, `anfs.run` and `anfs.detach` (before any run starts). `--read` and
  `--terminal` together are a declaration error. stack's tsm `join`, `set` and `serve apply` are
  marked. Core AGENTS.md ("The toolkit API", "The Command Line"), cli.sh's and methods.sh's
  headers, `anfs help rpc`, core/anfs's README and docs/architecture say so; AGENTS.md writes down
  the two deliberate departures from JSON-RPC 2.0 (a batch refused, a notification neither run
  nor answered).
- **(8) The contract's version**: `anfs.version`'s new `version` and `rpc.discover`'s
  `info.version` are one value, anfs's release (`releases/anfs/release.yml`; core/anfs's own
  version without one). The SDK compares it with `SCHEMA_VERSION` (generated from the schema)
  lazily, before a client's first call, once per client: `Anfs::SDK::Compatibility`, same
  MAJOR.MINOR, a pre-release and a leading `v` compared on the base; `Anfs::SDK::Incompatible`
  (`anfs-sdk 0.51.0-dev.1 needs anfs 0.51.x; this anfs is 0.50.0`), raised again on every later
  call; a ConnectionError is not kept (the next call asks again). An anfs without `version` is
  read by `release`, then `anfs`; one that says none, or has no `anfs.version`, is incompatible.
  `version_check: false`, or `ANFS_SDK_VERSION_CHECK=0`, skips it (the option wins).
  `Transport::Fake` answers the check itself with the SDK's version (`version:` another; `nil`:
  an `anfs.version` request, recorded), so the ui's FakeTools and every Fake test are unchanged.
- Tests (temp HOME, XDG inside, PCM_* unset, `ANFS_TEST_UNSET=CLAUDE`): rpc 43, rpc-declared
  12 (2 new), registry 77 pass (rpc's test 40 failed once under load and passed alone three
  times); `tests/layering.sh` passes, no allow line added. tsm.bats and tailnet.bats 57 pass on
  this core (tsm's access-denied tests 11 and 12 each failed once in other runs, pass on rerun: a
  timing flake, not this change). SDK `bundle exec rake`: 61 runs, 202 assertions, 0 failures
  (version_test.rb 9 new; the live tests ran against this core), RuboCop clean. The ui in its
  dev image: 360 runs, 0 failures, 5 skips, RuboCop clean; plugins dsm 116 and `chorus` 11 runs
  pass. Live `chorus` in a temp HOME (this core with live stack, then live core with this stack):
  check, brief, the hook's session-start and pre-edit, show, list, lint as on main.

Proposed (Claude), for the person to confirm or change:

1. The name is `--terminal` beside `--read`: a declaration says what the command is (as
   `--read`, `--asks`), and 77 is "needs a terminal"; the grant's value is the same word.
2. `rpc.discover` lists such a method, marked `"x-anfs-grant":"terminal"`, rather than leaving it
   out: a UI can map params to the exact command line (the 77's `command`) and say "run this in a
   terminal", and an SDK's method documents and raises NeedsTerminal instead of being absent.
3. The refusal is the API's only: a tool running under `ANFS_RPC` that runs another's such
   command itself (cim runs `tsm serve apply` in its playbooks) is not stopped. A guard in
   cli_dispatch was tried and taken out for that reason.
4. A terminal command is 77 under the read grant too (not Refused): what to do is the same.
5. The rule after 1.0: the same MAJOR and the server's MINOR at least the SDK's (minors
   additive); until 1.0, the same MAJOR.MINOR as decided.
6. stack/tailscale's `meta.anfs.min` stays 0.45.0: a core without `--terminal` refuses tsm's
   declarations (`cli_cmd join: unknown declaration '--terminal'`), so raise it to the core/anfs
   version vrm gives this change at its push (0.51.0-dev.N), once known; until then a host must
   update core before stack.
7. The check costs one `anfs.version` per client (it runs each tool's `--version`); a cheaper
   `rpc.version` (the version alone) could replace it if a short-lived client notices.

**Decided:** (the person, 2026-12-21) what makes the SDK stable: (1) read commands declare their
results' fields and the SDK returns typed objects, with a drift test on the keys, done after the
split's core changes land (anfs-vlxf0); (2) every method is marked `stable` or `experimental` in
the schema, all experimental to start, promoted as they settle; (3) the SDK covers exactly the
`anfs` formula's tools, extensions reached through `client.call` (add-on gems later, from the same
generator); (4) `anfs.run` is removed now; (5) before 1.0 a stable method may break only with a
release note, semver from 1.0.

## Delivered: the stability decisions 2, 4 and 5 (2026-12-21)

core@63bcdd4, sdk@34bae13, core@d60f071 (the ui's vendored SDK). (1) waits for the split; (3)
is as the SDK already is (core's tools; others through `client.call`), now written down.

- **(4) `anfs.run` is gone**, a clean cut: a call to it is `-32601` (no such method), and
  `anfs.detach`'s runs are methods only (an argv run is `-32602`, "each a {method, params}").
  Callers changed: none outside core/anfs's own tests and the SDK. The ui and its plugins (dsm's,
  `chorus`'s) and stack already called typed methods; the SDK's generated `anfs.run` stub and its
  test go. rpc.bats and rpc-declared.bats call methods where they called `anfs.run` (the stub
  ppm gained an `implode`, so the method's refusal is still tested). The ui's README said a
  plugin's action returns an argv: it returns a typed call, and says so now.
- **(2) Stability**: `cli_cmd ... --stable` (a bare flag, beside `--read`, `--terminal`,
  `--asks`); `rpc.discover` gives every method `"x-anfs-stability": "stable"|"experimental"`
  (methods.sh from the declaration; anfs rpc defaults a tool's method without one to
  experimental; the API's own methods experimental). None is stable: 259 core methods, all
  experimental. The generator reads it (`Method#stability`) and each generated method's docs
  have a line `Experimental: it may change or go in any release.` (a stable one's: `Stable:
  before 1.0 it breaks only with a release note, then only in a major release.`).
- **(5) The policy** is in core AGENTS.md ("The toolkit API": stability and the compatibility
  policy, "The Command Line": `--stable`), core/anfs's README, docs/architecture/overview.md, and
  the SDK's README.md and ruby/README.md ("Stability and compatibility"): an experimental method
  may change or go in any release without a note; before 1.0 a stable method changes
  incompatibly only with a release note saying what to do; from 1.0, semver; a new method,
  optional param or result field is compatible in any release.
- Tests (temp HOME, XDG inside, PCM_* unset, `ANFS_TEST_UNSET=CLAUDE`): rpc 42, rpc-declared 12,
  registry 77, listener 12 pass; `tests/layering.sh` passes, no allow line added. The schema
  re-exported from this core in a temp HOME (`bin/export-schema`; the diff: `anfs.run` gone, the
  detach runs' schema, `x-anfs-stability` on every method). SDK `bundle exec rake`: 62 runs, 202
  assertions, 0 failures, 2 skips (the live listener and docs-store tests, which a temp HOME
  has neither of), RuboCop clean. The ui in its dev image: 360 runs, 0 failures, 5 skips,
  RuboCop clean; plugins dsm 116 and `chorus` 11 runs pass. Live `chorus` in a temp HOME, this core
  against live core with live stack: show, list, lint, check, brief, the hook's session-start and
  pre-edit answer the same.
- Live at once for `anfs rpc` (a process per connection): a live `anfs.run` is now -32601. The
  running ui needs no restart for this: it never called `anfs.run`, and the re-vendored SDK
  differs only in docs and the removed stub; it picks the SDK up at its next restart.

Proposed (Claude), for the person to confirm or change:

1. `anfs.detach`'s argv runs went with `anfs.run` (the same argv-in-place-of-a-method bridge; its
   only caller, the ui's Restart, sends methods).
2. The marker is a bare `--stable`, not `--stability stable|experimental`: experimental is the
   default and the only other value, as a command is a write unless `--read`.
3. The SDK shows stability in each method's docs only; a runtime table (`Anfs::SDK::STABILITY`
   beside `GRANTS`), or a warning on calling an experimental method, can come when a consumer
   wants one.
4. The API's own methods (`rpc.discover`, `anfs.version`, `anfs.detach`, `anfs.detached`) are
   experimental too, hard-coded in anfs rpc's built-ins; they are the first candidates for
   stable, with `anfs.version` (the version check depends on it).
5. Removing `anfs.run` goes in 0.51's release note (docs/releases/, none yet for 0.51), though
   an experimental method needs none: it is the first break after the policy.

**Decided:** (the person, 2026-12-21) the SDK keeps the commands' names, grouped by tool and
command group (`anfs.dsm.list`, `anfs.pmm.image.list`); no resource names, in the SDK or on the
wire. Method names mirror the commands, so the commands' help, errors and skills carry over.

## Delivered: stability step 1, typed results (2026-12-21)

Every method's result is declared in `rpc.discover` already (core's `methods.sh`: a list's
`--table` columns as an array of objects, a detail's `--detail` keys as an object, with the
declared types and nested objects; `--result text|messages|records`; a read with no declaration
`{}`). No core change was needed. 261 methods; about 77 typed (62 lists, 15 details), about 160
actions answer `Messages`, a few are open.

- SDK (sdk 3d1ac1d, 0.51.0-dev.2): the generator makes a result class per typed method (Ruby
  `Data.define`, frozen, keyword-built, `to_h`, unknown fields ignored, missing ones nil, nested
  objects and lists of objects as classes of their own) and a `RESULTS` table by method name;
  `Client#call` types the answer through it however the method is called (a typed stub,
  `call("dsm.list")`, a `Request`), except a stream. A list is an Array of results; a method
  with an open `result`, or outside the schema (a stack tool), stays a Hash. No hash mode
  beside it. `Transport::Fake` types its canned answers the same way, and accepts result
  objects. `Anfs::SDK::Result.define(**Klass.specs, extra: nil)` extends a result class.
- core (core 187550c): the ui's seam `Anfs::CLI` returns typed rows; every call site (kinds,
  facets, coordinators, panels, the spaces/skills pages) and the dsm plugin read `row.title`
  instead of `row["title"]`; the SDK is vendored again. A row the plugin adds a repo to is an
  extended class (`DsmUi::Item`, `Found`; `Coordinators::Row` for the holder).
- Tests: SDK 76 runs, 0 failures (8 skips, live ones with ANFS_SDK_LIVE=0), live 75 runs 0
  skips; ui 361 runs, dsm plugin 116 runs, RuboCop clean; rpc, rpc-declared, registry, detail
  and layering bats pass (rpc's stream tests flaked once under load, passed on rerun). The live
  ui restarted: /, /items, /about and /items/anfs-73dj6 answer 200.

Proposed (Claude), for the person to confirm or change:

1. `bin/export-schema` counts a null `x-anfs-source` as the first source's (core's): this Mac's
   `anfs` and `ppm` are linked from `distro/bin`, so they have no package or source, and the
   export dropped them (193 methods instead of 261).
2. Reads with no declaration stay Hashes: `dsm.questions`, `dsm.notice.show` and the like. Giving
   them a `--table` or `--detail` declaration in core would type them; the ui plugin reads them
   as Hashes until then.
3. The ui plugins outside core (stack's `chorus` ui plugins) that read `row["x"]` of a typed
   method (`dsm.list`, ...) break: a result has no `[]` (clean cut). They move to fields; none
   was found in core.
4. A list read with `columns:` leaves the other fields nil; callers that need a field name it.
5. A runtime table of result classes beside `RESULTS` for the other languages' SDKs follows the
   same schema; nothing Ruby-specific is in the schema.
