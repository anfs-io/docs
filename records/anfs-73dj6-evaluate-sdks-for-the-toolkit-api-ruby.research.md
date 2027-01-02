---
type: document
kind: research
created_at: "2026-12-21T09:41:16+08:00"
description: "No off-the-shelf generator fits a JSON-lines API over a socket whose verbs packages declare: derive the schema from cli_cmd, publish it as OpenRPC, generate thin typed stubs with our own templates over a hand-written runtime per language"
generated: {by: claude-code, at: "2026-12-21T09:39:16+08:00"}
---

# Research: Evaluate: SDKs for the toolkit API (Ruby, Python, TypeScript) from one schema derived from cli_cmd

For [anfs-73dj6](anfs-73dj6-evaluate-sdks-for-the-toolkit-api-ruby.md).

Baseline: the toolkit-api unit (its Open Question 5, `ssh host anfs rpc`, and 6, an MCP server
over the same requests), anfs-g61vs (Partitia's engine: "a plain Ruby client shipped by anfs"),
anfs-y5g4 (contracts: `contract.yml` in JSON Schema, tool contracts **derived** from `cli_cmd`,
its slice e), anfs-s1gc3 (vrm: parts in order, `publishes:`, act-stage plugins), anfs-3u87v
(tailnet identity headers for the ui), anfs-ceeb (NATS accounts per owner). No earlier evaluation
of SDK generators in the store (`grep -ril openrpc\|openapi items notes`: only passing mentions).

## Our side today (read 2026-12-21)

- **The wire** (core AGENTS.md "The toolkit API (anfs rpc)"): JSON Lines, one connection per
  request, `{"token":...}` first on macOS. The request is an **argv**, `{"run":["dsm","show","x"]}`,
  plus `stream`, `yes`, `version`, `detach`/`detached`. Answers: `data`/`out`, `exit`, `error`,
  `needs: terminal` (77). No method names, no typed params, no description endpoint.
- **The grant**: read verbs by name (`list|ls`, `show`, `status`, `path`, `validate`, `version`,
  `logs` without `-f`), everything else write. Tools outside the toolkit declare their verbs in
  package.yml `meta.rpc` (`core/dsm`: 15 reads, 5 writes; `stack/chorus`; `stack/tailscale`:
  `tsm serve list`), cached in `$ANFS_STATE_HOME/rpc/tools`.
- **The declarations already are a schema, in bash** (`lib/anfs/cli.sh`): every command is
  `cli_cmd "<name>" "<summary>" --opt "-y --yes: help" --opt "--to SPEC: help" --arg "[snapshot]"
  --table "DEVICE:device TAGS:tags[] :serial" --detail "<key[shape]>..." --detail-json array|records`.
  Kept in `CLI_OPTSPEC`, `CLI_ARGSPEC`, `CLI_TABLE_KEYS`, `CLI_TABLE_TYPES` (`#` number, `?`
  boolean, `[]` list, `{}` object); plumbing already prints part of it: `<tool> __summaries`,
  `__tables`, `__details` (e.g. `dsm __details` gives `show`'s 60-odd keys with shapes). Missing:
  option and argument kinds as types (`SPEC`, `KIND` are words, not types), enums, the shape of an
  action's JSON Lines, and one command that prints the whole thing.
- **The one client**: core/containers/ui `lib/anfs/rpc.rb` (`Anfs::RPC`, 120 lines: tcp/unix,
  token line, streaming, timeouts, errors) and `lib/anfs/cli.rb` (`Anfs::CLI#run/#read`, a
  `Result` with `needs_terminal?`; falls back to running `$ANFS_BIN/<tool> --json` on the host).
  Callers build argv by hand: `["dsm","show",...]` 16 times, `["dsm","list",...]` 11 times, etc.
  This is the SDK's runtime, already written and specced; it has no typed layer.
- **Versioning**: lockstep, one version for the release (core `releases/anfs/release.yml`, parts
  events, runtime, core = anfs-io/system). `{"version":true}` answers anfs's and every tool's.

## Schema formats

| Format | What it describes | Fit for us | Verdict |
|---|---|---|---|
| OpenRPC 1.4 (Apache-2.0, spec repo active 2026-10) | JSON-RPC 2.0 methods; params and result as JSON Schema (Draft 07); errors with codes; `rpc.discover` returns the document | Close: our API is methods over a stream, not resources. Method `dsm.show`, params from `--opt`/`--arg`, result from `--table`/`--detail`, errors 64/69/77/124 | **adopt** as the published document |
| JSON Schema (2020-12 / Draft 07) | values only | Already our precedent (wsm `space.schema.yml`, anfs-y5g4 `contract.schema.yml`) | **adopt** inside OpenRPC (keep to the subset both drafts share) |
| OpenAPI 3.x | HTTP resources, paths, verbs | Needs an HTTP gateway we do not have; streaming and the argv model fit poorly | ignore now; **watch** if a remote HTTP front is ever wanted |
| protobuf + gRPC / Connect (Apache-2.0) | typed messages, services, streams | Adds protoc/buf and an HTTP/2 server; Connect has no Ruby implementation (Go, TS, Swift, Dart stable; Python beta) | ignore |
| Smithy (Apache-2.0, AWS) | protocol-agnostic IDL | Java toolchain to generate; smithy-ruby still a developer preview ("all interfaces are subject to change") | ignore |
| GraphQL (Dagger) | a typed graph, introspection | Elegant for Dagger's chained API; ours is flat verbs. Would mean a server we do not have | lift the pattern, not the format |
| MCP tools | name, description, inputSchema (JSON Schema) | A consumer of the schema, not a source: tools fall out of OpenRPC methods | integrate (below) |

## Generators

| Generator | Licence, maturity (GitHub API, 2026-12-21) | Ruby / Python / TS | Fit | Verdict |
|---|---|---|---|---|
| OpenAPI Generator | Apache-2.0, 26.9k stars, v7.28.0 2026-11-26 | yes / yes / yes | OpenAPI and HTTP only; generated code is heavy and generic (Kubernetes' Python client is generated with it, kubernetes-client/gen) | ignore (wrong input) |
| Kiota (Microsoft) | MIT, 3.9k, v1.40.0 2026-12-17 | listed / yes / yes (Ruby's maturity *unsure*) | OpenAPI and HTTP only | ignore |
| OpenRPC generator | Apache-2.0, 98 stars, 2.1.1 2025-10-22 | TS only in its docs | Right input, too thin and quiet to depend on | lift the idea (`rpc.discover`) |
| Fern | Apache-2.0 core, 3.8k; self-hosted generation is an enterprise feature (its docs) | yes / yes / yes | OpenAPI or its own IDL, HTTP; generators run as containers from its registry | ignore |
| Speakeasy | proprietary (repo NOASSERTION); free tier: one SDK, 50 methods (its docs; third-party figures differ) | Ruby GA 2026-03 / yes / yes | Closed, priced, HTTP | ignore |
| Stainless | proprietary, hosted; acquired by Anthropic (announced 2026-05-18) | yes (*unsure* for Ruby's state) / yes / yes | Closed, hosted, HTTP; best-in-class output | ignore (lock-in, not open) |
| Smithy codegen | Apache-2.0 | preview / yes / yes | Java at build time | ignore |
| **Our own templates** | ours | all three | The input is our own document; the output is a few dozen method stubs over a runtime we already have | **build** |

Every off-the-shelf generator assumes HTTP. Ours is JSON Lines over a unix socket, a loopback
port with a token line, or a pipe; with streams, `needs: terminal` and detached runs. Wrapping it
in HTTP to suit a generator would be a new server for the generator's sake.

## How comparable local daemons ship SDKs

| Project | Schema | SDKs | Transport, auth | What we take |
|---|---|---|---|---|
| Docker Engine | OpenAPI (`moby/api/swagger.yaml`), version in the path (`/v1.57/...`), negotiation | Go and Python official (docs); docker-py hand-written (Apache-2.0, 7.2k) | unix socket; remote by `DOCKER_HOST=ssh://` or TCP 2376 with mTLS (client certs; "anyone holding the keys has root") | version negotiation; `ssh://` as the first remote; mTLS's warning |
| Tailscale LocalAPI | none published; the Go client is the contract | Go only (`tailscale.com/client/local`); methods individually marked stable or not | unix socket; macOS a token (`OmitAuth`: only macOS uses one) | per-method stability; `WhoIs` for identity on the tailnet |
| 1Password SDKs | not published | Go, JS, Python (MIT) | desktop-app integration (the app prompts) or a service-account token | two auth modes: a person's session vs a machine's token (our read/write grants, later hrm seats) |
| Kubernetes | OpenAPI from Go types | Go by client-gen; Python etc. by OpenAPI Generator (kubernetes-client) | kubeconfig: certs, tokens, OIDC | generated stubs plus hand-written config/auth layers ("Non-generated packages" in their coverage) |
| Temporal | protobuf (temporalio/api) | TS, Python, .NET, Ruby on a shared Rust core (sdk-core, MIT) | gRPC, mTLS, API keys | a shared core is worth it only for heavy client logic: ours is thin |
| Dagger | GraphQL schema of the engine | Go, Python, TS official, more in `sdk/` (dotnet, elixir, java, php, rust); generated from the schema in the main repo | a session: `127.0.0.1:$DAGGER_SESSION_PORT/query`, the session token as HTTP Basic user (`dagger api with-session`) | **the pattern**: SDKs in the main repo, generated from the engine's own description, released with it |

## MCP beside the SDKs

MCP (spec 2025-11-25) is JSON-RPC over stdio or Streamable HTTP; a local HTTP server must check
`Origin`, bind to 127.0.0.1 and authenticate; HTTP auth is OAuth 2.1. Its tools are a name, a
description and an `inputSchema` (JSON Schema): exactly an OpenRPC method's params. So an MCP
server is a generated adapter over the SDK: read verbs as tools under the read grant, writes only
under write, `needs: terminal` returned as a tool error naming the command. The official Ruby SDK
(modelcontextprotocol/ruby-sdk, v1.14.0 2026-12-15, licence file not a recognised SPDX id: read it
before depending) makes it Ruby on the Ruby SDK. It is harness-facing, so stack's (core AGENTS.md
"Layering"); stdio launched by the harness is the default, no listener.

## Transport and auth, local to remote

1. **Same host** (today): unix socket, mode 0600 (Linux); loopback TCP plus a 64-hex token per grant
   (macOS); a pipe to `anfs rpc` (no listener: tests, the host itself). The SDK reads
   `ANFS_RPC_URL`/`ANFS_RPC_TOKEN` as the ui does, and adds `exec:` (spawn `anfs rpc`).
2. **Another host, an operator**: `ssh://host` runs `ssh host anfs rpc --grant <g>` (Docker's
   `ssh://`, the unit's Q5): ssh is the auth, nothing listens. Grant by the remote user's config.
3. **Another host, an app** (Partitia on RWS): a tailnet listener whose caller is known by
   `WhoIs` (Tailscale's LocalAPI) or serve's `Tailscale-User-Login`/`Tailscale-App-Capabilities`
   headers (kb/1312; absent for tagged devices: an app on a tagged node needs app capabilities from
   the tailnet policy, `--accept-app-caps`, v1.92+). The core contract is "a caller's identity
   maps to a grant" (hrm's seats); the tailnet adapter is stack's (stack/tailscale).
4. **Off the tailnet, many tenants**: OAuth 2.1 client credentials against the org's IdP
   (authentik), or mTLS; only when RWS needs it. The bus with per-owner NATS accounts (anfs-ceeb)
   is the path for events across hosts, beside the request API.

## Versioning and publishing

- One version: the SDK's is the release's (0.51.0); its generated document carries the anfs
  version it was made from. On connect (lazily, first call) it asks `{"version":true}`; a server of
  another minor (pre-1.0: a minor may break) is an error naming both, unless `strict: false`; a verb
  the server does not have answers `refused` as today.
- Names: `anfs-sdk` is free on rubygems, PyPI and npm (checked 2026-12-21); plain `anfs` is free on
  rubygems and npm, taken on PyPI (an async NFS client, 0.1.0). Use `anfs-sdk` everywhere (Ruby
  `require "anfs/sdk"`, Python `import anfs_sdk`, npm `@anfs-io/sdk` or `anfs-sdk`).
- Publishing: rubygems.org, PyPI and npm each take trusted publishing (OIDC from a CI workflow, no
  long-lived token; *unsure* for npm's exact GA date). That is a vrm act-stage plugin in stack
  (stack/github already holds vrm's artifacts adapter), named by core's release definition only as
  a plugin name; core names no registry's CI.

## Sources (read 2026-12-21)

- https://spec.open-rpc.org/ ; https://github.com/open-rpc/generator ; https://github.com/open-rpc/spec
- https://learn.microsoft.com/en-us/openapi/kiota/overview ; https://github.com/microsoft/kiota
- https://github.com/OpenAPITools/openapi-generator ; https://github.com/kubernetes-client/python ; https://github.com/kubernetes-client/gen
- https://connectrpc.com/docs/introduction/ ; https://github.com/smithy-lang/smithy ; https://aws.amazon.com/blogs/developer/developer-preview-smithy-code-generated-ruby-sdk
- https://buildwithfern.com/learn/sdks/deep-dives/self-hosted/llms.txt ; https://github.com/fern-api/fern
- https://www.speakeasy.com/blog/ruby-ga-release ; https://www.speakeasy.com/docs/sdks/introduction
- https://www.anthropic.com/news/anthropic-acquires-stainless
- https://docs.docker.com/reference/api/engine/sdk/ ; https://docs.docker.com/engine/security/protect-access/ ; https://raw.githubusercontent.com/moby/moby/master/api/swagger.yaml
- https://pkg.go.dev/tailscale.com/client/local ; https://tailscale.com/kb/1312/serve
- https://www.1password.dev/sdks/ ; https://github.com/1Password/onepassword-sdk-python
- https://github.com/temporalio/sdk-core
- https://github.com/dagger/dagger (sdk/), https://docs.dagger.io/api/http (via search), https://github.com/dagger/dagger/blob/v0.6.4/sdk/CONTRIBUTING.md (via search)
- https://modelcontextprotocol.io/specification/2025-11-25/basic/transports ; https://github.com/modelcontextprotocol/ruby-sdk
- GitHub API (`api.github.com/repos/<o>/<r>`, `/releases?per_page=1`) for the licence, stars, last push and release of each repo above; rubygems.org, pypi.org and registry.npmjs.org APIs for the names.
