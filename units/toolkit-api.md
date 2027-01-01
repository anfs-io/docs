---
type: unit
id: toolkit-api
objective: "The toolkit has one API on a host, so everything built on it ships as a container — anfs-ui first, part of a default install"
state: active
---

Draft. The plans are written once the open questions are settled and the macOS transport has
been tried by hand.

anfs-ui (`~/spaces/user/dev/apps/anfs-ui`, plan in `~/spaces/user/dev/products/anfs-ui.md`) is a
dashboard over the tools: it runs their list commands with `--json`, follows `anfs.log` to know
when something changed, and runs `ppm install`, `pcm up`, `pmm up` and the like from its rows. It
does all of that by executing the tools on the host it runs on.

It should ship as a container, as every app built on the toolkit should: no interpreter on the
host, the same artifact wherever it is deployed. A container cannot reach the tools, their state
or the sources, and on macOS it is inside podman's VM. So the toolkit needs what docker has in
its daemon socket: one endpoint on the host that containers talk to.

Depends on: nothing. Independent of `machine-images`; its request examples use that unit's
command names.

## The shape

```
 container (anfs-ui, any app)            host
 ───────────────────────────             ─────────────────────────────────────────────
  one JSON line  ───────────────▶  socket (launchd / systemd --user)
                                     └─ starts `anfs rpc` for the connection
                                          └─ runs  <tool> --json <args...>
  JSON lines     ◀───────────────  result, or a stream of output and events
```

- **`anfs rpc`** is a command of `anfs`: bash, no new interpreter, no build. It reads one request
  from stdin and writes its answer to stdout. It is not a server.
- **Socket activation** does the listening. launchd on macOS and a systemd user unit on Linux
  each own a socket and start `anfs rpc` per connection with the connection as its stdin and
  stdout. Nothing runs between requests. `core/anfs` stows the two unit files and its
  `post_install` loads them.
- **It is the toolkit's, not the app's.** One endpoint per host, whoever the callers are:
  anfs-ui, a dashboard watching several hosts, the deploy tool, an agent.

## The protocol (to be fixed in plan 01)

One JSON object per line, each way.

| Request | Answer |
| --- | --- |
| `{"run": ["pmm", "list"]}` | `{"exit": 0, "data": [...]}`: the tool's `--json` output, parsed. On failure `{"exit": 1, "error": "pmm: ..."}` |
| `{"run": ["pmm", "image", "build", "debian-13"], "stream": true}` | `{"out": "..."}` per line of output as it happens, then `{"exit": 0}`. For what takes minutes |
| `{"watch": true}` | `{"event": "start", "tool": "pcm", "args": [...], "id": ...}` and `{"event": "end", "id": ..., "exit": 0}` for every tool invocation on the host, until the caller hangs up |
| `{"version": true}` | the toolkit's version and the tools installed |

- **Only the toolkit's tools run**: the first word is checked against the installed tools, and
  the rest is an argument array handed to it as it is. No shell string is ever evaluated.
- **`watch` is the log.** Every invocation already writes a `start:` line to `anfs.log`. This unit
  adds the matching `end:` line with the exit status (`cli.sh`, on exit), because a caller in a
  container cannot watch a pid the way anfs-ui's log follower does now. `watch` follows the file.
- **The API's own read calls stay out of the log** (`ANFS_LOG=off` for a `run` that is a list),
  as anfs-ui does today, or every poll would be an event.

## Decisions

- **Apps are containers; the toolkit has one API.** The alternative, each app as a host service,
  needs an interpreter on the host per app and a deployment per app. That is the edge case this
  avoids, at the cost of one small host service that is part of `core/anfs`.
- **bash and socket activation, not a daemon in another language.** The tools already answer in
  JSON, so there is nothing to translate; a compiled agent would add a toolchain and a release
  per architecture to a project that has neither.
- **A `Containerfile` lives with the app's code.** The app's repo builds and publishes the image
  (`ghcr.io/anfs-io/anfs-ui:<version>`); a source ships the service that pulls it
  (`containers/anfs-ui/compose.yml`). A default install builds nothing.
- **What anfs-ui found missing is fixed in the tools, not papered over in the API.** Its notes
  list: `--json` works for lists only (`show`, `validate`, `status` print text), and errors are
  never JSON. The API reports an error as the tool's stderr line for now; making `show --json`
  real is each tool's own work and is listed below.

## Settled 2026-10-19

- **Who may call (question 2)**: a container asks in its `container.yml`, `toolkit: read|write`;
  pcm gives it the socket (Linux) or the address and that grant's token (macOS). Nothing for a
  container that does not ask.
- **What a caller may do (question 3)**: read by default (lists, `show`, `status`, `path`,
  `validate`, `version`, `watch`); everything else needs `write`. `core/ui` declares `write`.
- **Commands that ask (question 4)**: a request may carry `"yes": true` (`-y`); a command that
  needs a person at a terminal (a confirm without `-y`, sudo that cannot run unattended) exits
  **77**, and the API reports it as `needs: terminal`.
- The app's code lives in core, `containers/ui/`, for now (not its own repo): the `dev` target
  builds the gems and the code is mounted from the source; `release` copies it in.

Plans: `../items/anfs-tz42-rpc.md`, `02-socket`; then anfs-ui's client (plan 04, reduced).

## Open Questions

1. ~~Does a container on macOS reach a socket on the host's loopback?~~ **Yes** (tested
   2026-10-13, podman 6.1.1, applehv). A listener bound to `127.0.0.1` only is reached from a
   container at `host.containers.internal:<port>`, and refused on the Mac's LAN address. The
   listener sees the caller as `127.0.0.1`, so it cannot tell a container from any other local
   process: the token in question 2 is needed. Transport: TCP on loopback on macOS, a unix
   socket on Linux.
2. **Who may call it?** On Linux, a unix socket with the user's permissions, mounted into the
   container. On macOS, TCP on loopback is open to every local process, so a token: generated at
   install, kept in `$ANFS_STATE_HOME`, given to a container by pcm. How pcm hands it over
   (an `x-pcm` key that says "this service uses the toolkit's API") is the convention to design.
3. **What may a caller do?** Everything the user can, or read-only unless a service is granted
   more (anfs-ui has `ANFS_UI_REMOTE_ACTIONS` for the same reason). A default install that
   listens for commands deserves a conservative default.
4. **Commands that ask.** `ppm install` can need sudo, and several commands confirm without
   `-y`. With no terminal they fail. A UI needs to tell "needs a terminal" from any other
   failure; check whether the tools' exit codes already distinguish it, and give it one if not.
5. **More than one host.** A dashboard over several machines, or the deploy tool reaching a
   remote toolkit, is the same protocol over ssh (`ssh host anfs rpc`), with no listener at all.
   Note it; build nothing for it here.
6. **Is this the surface agents use?** An MCP server over the same requests is a thin layer.
   Out of scope here; the protocol should not make it harder.

## Out of Scope

- Authentication beyond one host's own user (no accounts, no TLS: nothing leaves loopback).
- `show --json` and JSON errors in every tool. Listed as a follow-up unit; this one works with
  what the tools print today.
- Rewriting anfs-ui's views or polling model beyond swapping how it reaches the tools.

## Plans (outline)

1. `01-rpc` — `anfs rpc` (`run`, `stream`, `watch`, `version`), the `end:` log line, bats tests
   that pipe requests into it. No socket yet: it is a filter, and tested as one.
2. `02-socket` — the launchd agent and the systemd user socket in `core/anfs`, loaded by
   `post_install`, removed by `post_remove` and `anfs implode`; the token; the round trips check
   that an install leaves the endpoint answering and an implode leaves nothing.
3. `03-pcm-convention` — how a service declares that it uses the API, and what pcm gives it
   (the address, the socket mount or the token).
4. `04-anfs-ui-client` — in the app's repo: `lib/anfs/cli.rb` calls the API instead of executing
   tools; the log follower becomes a `watch` connection; a `Containerfile`; CI publishes the image.
5. `05-default-install` — `containers/anfs-ui/` in core, pulling the published image; whether
   `ppm install core/anfs` starts it or `anfs onboard` offers it.

## Completion Criteria

- On a fresh machine after `install.sh`, a browser on that machine shows the dashboard, served
  by a container, with no Ruby on the host.
- Starting a machine from the dashboard starts it on the host, and the row changes without a
  reload.
- `echo '{"run":["ppm","list"]}' | anfs rpc` prints one line of JSON, on macOS and Linux.
- Nothing is listening that the user's own account cannot explain: `anfs implode` removes the
  socket units, and the round trips' `$HOME` diff is clean.
- A request naming anything but a toolkit tool is refused, and no request can run a shell string.

## Items

<!-- dsm:items: generated by dsm unit sync; edits here are lost -->
- [anfs-z9ih](../items/anfs-z9ih-anfs-rpc-runs-a-declared-tool-through.md) task, ready: anfs rpc runs a declared tool through fnox exec (its meta.fnox.wrap)
- [anfs-gptfs](../items/anfs-gptfs-one-command-grammar-for-every-tool-rest.md) plan, ready: One command grammar for every tool: REST methods, standard actions, alike in CLI, RPC, ui and bus
- [anfs-zj4i](../items/anfs-zj4i-reports-and-hosts-in-the-ui-the-first.md) idea, draft: Reports and hosts in the ui: the first operational views
- [anfs-pu32](../items/anfs-pu32-news-what-the-podcasts-say-gathered-once.md) idea, draft: News: what the podcasts say, gathered once, shown in the ui
- [anfs-lm04](../items/anfs-lm04-ui-plugins-in-a-shipped-image-versions.md) task, draft: ui plugins in a shipped image: versions, styles, remote hosts
- [anfs-4ojg](../items/anfs-4ojg-anfs-ui-who-may-write-from-the-tailnet.md) idea, draft: anfs-ui: who may write from the tailnet (phone read-only?)
- [anfs-q196](../items/anfs-q196-chorus-list-page-server-side-limit.md) idea, draft: dsm list: page server-side (--limit/--offset) with git's progress read only for the rows returned
- [anfs-xfws](../items/anfs-xfws-anfs-ui-detail-pages-for-a-package-a.md) idea, draft: anfs-ui: detail pages for a package, a container, a machine, an event (with breadcrumbs)
- [anfs-2ywq](../items/anfs-2ywq-ui-dashboard-create-a-space-add-skills.md) plan, draft: ui dashboard: create a space, add skills, see the agents working
- [anfs-rrmp](../items/anfs-rrmp-skills-search-in-the-ui-skills-sh-s.md) idea, draft: Skills search in the ui: skills.sh's registry as a searchable list, installed through psm
- [anfs-amrf](../items/anfs-amrf-evaluate-a-terminal-on-the-host-from-the.md) plan, draft: Evaluate: a terminal on the host from the web UI
- [anfs-g61vs](../items/anfs-g61vs-partitia-s-engine-on-anfs-cnfs-uses-anfs.md) idea, draft: Partitia's engine on anfs: cnfs uses anfs's tools through one contract, so a business runs on them
- [anfs-73dj6](../items/anfs-73dj6-evaluate-sdks-for-the-toolkit-api-ruby.md) idea, draft: Evaluate: SDKs for the toolkit API (Ruby, Python, TypeScript) from one schema derived from cli_cmd
- [anfs-5hcvl](../items/anfs-5hcvl-sdk-and-api-gaps-from-partitia-anfs-not.md) task, draft: SDK and API gaps from partitia-anfs: not-found, typed writes, actor, speed, exec env, gem server
- [anfs-j9lhn](../items/anfs-j9lhn-cnfs-s-tool-sources-local-lib-anfs-which.md) bug, draft: cnfs's tool sources ~/.local/lib/anfs, which core no longer installs: cnfs does not run
- [anfs-dwzba](../items/anfs-dwzba-a-write-through-rpc-says-who-the-ui-s.md) task, draft: A write through RPC says who: the ui's viewer in each call, and in approval.given's actor
- [anfs-qf7y4](../items/anfs-qf7y4-each-tool-keeps-its-own-sqlite-index-of.md) idea, draft: Each tool keeps its own SQLite index of its records, as dsm does, if a command gets slow
- [anfs-ebmdf](../items/anfs-ebmdf-commands-that-write-where-they-should.md) task, draft: Commands that write where they should print: a writes audit of kernel and extensions (2026-12-25)
- [anfs-g2buy](../items/anfs-g2buy-a-validate-family-in-every-tool-tool.md) plan, draft: A validate family in every tool: <tool> validate <kind>|config|installed, one row shape for all
- [anfs-d955c](../items/anfs-d955c-every-machine-changing-command-takes-n.md) task, draft: Every machine-changing command takes -n: add it where missing, a tool check rule
- [anfs-lgdqk](../items/anfs-lgdqk-a-developers-package-implode-keeps.md) plan, draft: A developers' package implode keeps: standalone tools for when anfs is gone or broken, sweep first
- [anfs-ts6zw](../items/anfs-ts6zw-rebuild-the-sdk-once-the-rest-grammar.md) task, draft: Rebuild the SDK once the REST grammar and validate step 1 have landed
- [anfs-j46zc](../items/anfs-j46zc-anfs-model-s-gaps-from-anfs-console.md) task, draft: anfs-model's gaps from anfs-console: question and document shows, space create's commit
- [anfs-1tf4r](../items/anfs-1tf4r-one-declaration-for-every-adapter-meta.md) plan, draft: One declaration for every adapter: meta.<tool>.<contract> with name, wraps, speaks, priority
- [anfs-2ie2u](../items/anfs-2ie2u-anfs-model-associations-from-quire-s.md) plan, draft: anfs-model associations from Quire's schema, across stores; then an ORM-over-git gem
- [anfs-lhj86](../items/anfs-lhj86-how-a-tool-calls-other-tools-and.md) plan, draft: How a tool calls other tools and containers: the best practice, from cnfs-2r0u
- [anfs-2080u](../items/anfs-2080u-wsm-cxm-rsm-and-the-ui-s-missing-not.md) task, draft: wsm, cxm, rsm and the ui's missing?: not found as 66, core's code (after jackdaw)
- [anfs-rn44y](../items/anfs-rn44y-anfs-model-a-client-per-relation-kept-by.md) plan, draft: anfs-model: a client per relation, kept by its records, associations and writes
- [anfs-l9ep](../items/anfs-l9ep-ui-in-core.md) plan, done: ui-in-core — log
- [anfs-smnb](../items/anfs-smnb-socket.md) plan, done: The socket: `anfs rpc` reachable from containers, and pcm's grant
- [anfs-tz42](../items/anfs-tz42-rpc.md) plan, done: `anfs rpc`: the toolkit's API as a filter
- [anfs-sj57](../items/anfs-sj57-anfs-ui-client.md) plan, done: anfs-ui talks to the toolkit API (reduced)
- [anfs-7mfd](../items/anfs-7mfd-watch-loop.md) plan, done: Log: toolkit-api/06-watch-loop
- [anfs-skck](../items/anfs-skck-a-linear-style-ui-over-chorus-items-for.md) plan, done: A Linear-style ui over chorus items, for people who don't work in chat
- [anfs-xhlj](../items/anfs-xhlj-anfs-ui-ux-review-critique-and-questions.md) plan, done: anfs-ui UX review: critique and questions for the person
- [anfs-i1rk](../items/anfs-i1rk-anfs-ui-pagination-with-pagy.md) plan, done: anfs-ui: pagination with pagy
- [anfs-6vcb](../items/anfs-6vcb-anfs-ui-items-no-default-grouping-a.md) plan, done: anfs-ui Items: no default grouping, a sortable table, breadcrumbs
- [anfs-30d7](../items/anfs-30d7-anfs-ui-a-new-lib-file-needs-a-restart.md) bug, done: anfs-ui: a new lib/ file needs a restart; pcm up after build doesn't give one
- [anfs-cy0m](../items/anfs-cy0m-anfs-ui-show-its-tailnet-address-and-a.md) plan, done: anfs-ui: show its tailnet address and a QR code to install it
- [anfs-vez6n](../items/anfs-vez6n-a-performance-history-benchmarks-timed.md) plan, done: A performance history: benchmarks timed on fixtures, a release step, anfs tool bench
- [anfs-3ba3w](../items/anfs-3ba3w-the-git-hooks-run-nowhere-core-hookspath.md) bug, done: The git hooks run nowhere: core.hooksPath names core's runner at sources/core, gone since anfs-mku3m
- [anfs-0iq1y](../items/anfs-0iq1y-the-gates-fast-static-checks-at-commit.md) plan, done: The gates: fast static checks at commit, the whole at release; versions bumped at release only
- [anfs-fzo46](../items/anfs-fzo46-retire-anfs-dev-builder-commands-to-the.md) plan, done: Retire anfs/dev: builder commands to the kernel, bench to vrm, boxes deleted, e2e to tests/
- [anfs-etut4](../items/anfs-etut4-the-skills-cli-from-homebrew-called.md) task, done: The skills CLI from Homebrew, called directly: no npx, no registry lookup per call
- [anfs-sbfx0](../items/anfs-sbfx0-anfs-model-generated-activemodel-models.md) plan, done: anfs-model: generated ActiveModel models over the SDK, apps keep only routes and permissions
- [anfs-ed871](../items/anfs-ed871-anfsd-s-rpc-quotes-a-sensitive-value-in.md) bug, done: anfsd's RPC quotes a --sensitive value in a failed call's error data, unmasked
- [anfs-772j](../items/anfs-772j-extract-anfs-web-the-shared-roda-base.md) plan, dropped: Extract anfs-web: the shared Roda base gem and base image target in core (anfs-ui unchanged)
<!-- /dsm:items -->
