---
type: document
kind: research
created_at: "2026-12-28T10:16:14+08:00"
description: "anfs owns its contracts and its coordinating layer, wraps one engine where the engines differ only in settings (NATS, Podman, Tailscale's client), and plugs where a second implementation is real and differs in code (secrets, harnesses, task backends, model providers, forges, chat); the bus stays NATS inside, met at the edge by bridges; one declaration shape generalises vsm's and lamb's backends."
generated: {by: claude-code, at: "2026-12-28T12:00:00+08:00"}
---

# Research: the architecture as it stands, and where anfs wraps, plugs or owns

For [silver (anfs-t11yo)](anfs-t11yo-architecture-review-how-every-tool-fits.md).

Read 2026-12-28, nothing changed: kernel AGENTS.md (layering, ownership, calls), `tests/layering.sh`,
`tests/ownership.sh`, `tests/calls.sh`, core's `paths`, `kinds`, `verbs`, `paths.sh`, `cli.sh`,
`tool.sh`; the package manifests of kernel and extensions (every `meta:`, read with yq); vsm, agm,
pmm, pcm, ppm, psm, tsm, dvm, nats, anfsd, cim, telemetry and the ui; the runtime (`go/internal/*`),
the sdk and the events repo (SPEC.md, REGISTRY.md); kernel `docs/architecture/*.md` and both
glossaries; the items haven (anfs-1e99h), planet (anfs-384f5), cowbell (anfs-gptfs), shebang
(anfs-s6ld2), lamb (anfs-gbdqc), bosun (anfs-y3c91), silo (anfs-4tfzx), sprinkle (anfs-xa748),
diner (anfs-qhu8q), figure (anfs-todoh), anfs-mwz3 (Orca), anfs-y4jla (Paperclip), anfs-3cvx (the
bus survey), anfs-6g8un (the layering debts), anfs-t1eky, and the units vsm, harnesses, chorus;
`records/op6dkcqdek-orchestrators-eval.md`. Line counts and call counts are approximate (`rg`).

## 1. The layers, and each tool's place

Two mechanisms hold the layers, and they are different things:

- **Who may name whom** (kernel AGENTS.md, "Core never calls or names anything in stack, and core
  knows no specific agent"; "Core defines the contract; stack provides the adapter, which core
  discovers"). `tests/layering.sh` greps core's tracked files for every extensions package, every
  command those packages ship, a list of harnesses and `cim ctm vsm ovm opm fnox`; only that
  direction is checked. Debts are listed, never hidden: kernel `.layering-allow` 35 lines, runtime's
  65 (claude 30, pi 11, opencode 10, antigravity 8), each pointing at anfs-6g8un.
- **Who may depend on whom**: each package's `meta.layer` (anfs-k61py; 99 packages carry one),
  checked by `ppm validate` against `depends:`: core on core; agents on core, common, agents;
  common on core, common; agents-extensions on those and agents; fleet on core, common, fleet;
  fleet-extensions on those and fleet; person on anything. "Repos do not move: the layer is a mark."
- Beside them, `tests/ownership.sh` ("one tool keeps each kind": nothing reads or writes what
  another package declares in `meta.kinds`, `meta.keeps`, `meta.section`) and `tests/calls.sh` ("a
  package calls what it declares": a tool run is in `depends:`, no other package's library by
  directory). These two are what make a plug possible at all: a consumer can only reach a kind
  through its owner.

What every tool shares, owned by core and never plugged:

- **The anfs-tool convention**: `home/.local/bin/<tool>` on core's libraries (`bash.sh`,
  `paths.sh`, `log.sh`, `cli.sh`, `table.sh`, `config.sh`), checked by `anfs tool validate`
  (help, settings in `<tool>.env`, `-n --json`, list headers in `columns.yml`, the keeps scan, the
  grammar row). The bash floor is 5.2 (`tool.sh`, `paths.sh`), `roots.sh` the one 3.2 exception;
  shebang (anfs-s6ld2, being built) makes children keep it.
- **The grammar** (cowbell, anfs-gptfs; core's `verbs` file, `cli.sh`, `methods.sh`): one name four
  ways, CLI `<tool> [<noun>] <verb>`, RPC `<tool>.<noun>.<verb>`, ui `/<collection>/<id>`, event
  `<noun>.<past>`. It already recognises a wrap: "a wrapper named for the CLI it wraps, its words
  passed on (`anfs bus nats`, `tsm status`)" stays outside the grammar.
- **The registers**: kinds (`anfs kind list`: core declares only its own; "a kind is a declaration,
  never a kernel edit") and paths (`anfs path list`; planet's layout by organisation,
  `organizations/<org>/<kind>/...`, a kind naming its activity with `path:`).
- **The toolkit API**: `anfs rpc`, JSON-RPC 2.0 described by OpenRPC (`sdk/schema/anfs.openrpc.json`:
  461 methods, read 279, write 165, terminal 17), anfsd's resident copy of it, the Ruby SDK over it
  (its transport an adapter already: Socket, Exec, Fake).
- **The events**: CloudEvents 1.0.2 in a profile of anfs's (events SPEC.md §1, REGISTRY.md's
  namespaces), the spool as the way in that needs no bus client (§6), NATS as the binding (§5, §7).
- **space.yml's blocks**: one per tool, read by that tool alone (haven Q5-Q6: any other learns it
  from the owner's bucket).

```mermaid
flowchart TB
  classDef own fill:#dfe9f7,stroke:#3b6db3,color:#111
  classDef wrap fill:#fdf0d5,stroke:#b5832a,color:#111
  classDef plug fill:#e3f3e1,stroke:#3d8b3d,color:#111
  classDef ext fill:#f2f2f2,stroke:#888,color:#111,stroke-dasharray:4 3

  subgraph CLIENTS["Clients: commands only, never files"]
    person["the person: CLI"]
    ui["anfs ui (Roda, Phlex)<br/>plugins: meta.ui.plugin"]
    chat["chat (diner, planned)<br/>a contract, vendor adapters"]
    front["outside front ends<br/>Orca: beside, over RPC"]
  end

  subgraph CONTRACTS["Owned contracts (core)"]
    grammar["grammar and verbs (cowbell)"]
    rpc["toolkit API: anfs rpc, OpenRPC, SDK"]
    events["events: CloudEvents profile, spool"]
    regs["kinds and paths registers (planet)"]
    conv["anfs-tool convention, bash floor (shebang)"]
  end

  subgraph CORE["core layer"]
    anfs["anfs, ppm, stm"]
    ppmmgr["brew, mise, apt, dnf<br/>(internal to ppm)"]
  end

  subgraph AGENTS["agents layer (own)"]
    wsm["wsm: spaces"]
    agm["agm: sessions, jobs, the coordinator, guard"]
    anfsd["anfsd: dispatch, approvals, landing"]
    dsm["dsm: the document store (Quire)"]
    wim["wim: items, units"]
    psm["psm, cxm, rsm, hrm, vrm"]
    nats["anfs/nats: the bus<br/>NATS JetStream, KV per owner"]
  end

  subgraph COMMON["common layer"]
    pcm["pcm"]
    pmm["pmm"]
  end

  subgraph FLEET["fleet layer"]
    fleet["fleet, dvm"]
    tsm["tsm"]
  end

  subgraph EXT["extensions: adapters, discovered, never named"]
    harn["harnesses: claude, pi, opencode, bosun<br/>meta.harness, agm.d/pkg/adapter"]
    herdr["herdr: session host"]
    sec["1password, bitwarden<br/>meta.vsm.backend"]
    vsm["vsm (over fnox)"]
    tb["task backends (lamb, planned)<br/>Backlog.md, Linear"]
    prov["model providers (bosun Q9)<br/>anthropic gem, RubyLLM"]
    cim["cim: OpenTofu, Ansible"]
    tel["telemetry: OTLP collector, Grafana"]
  end

  podman["Podman"]
  qemu["QEMU, tart"]
  tailscale["Tailscale client<br/>(Headscale: a setting)"]
  forge["GitHub (silo: fgm, planned)"]
  orgbus["an organisation's bus<br/>Kafka, AMQP, a cloud queue"]

  person --> rpc
  ui --> rpc
  chat --> rpc
  front --> rpc
  rpc --> anfs
  rpc --> AGENTS
  anfs --> ppmmgr
  agm --> harn
  agm --> herdr
  wim --> tb
  wim --> dsm
  harn --> prov
  vsm --> sec
  pcm --> podman
  pmm --> qemu
  tsm --> tailscale
  fleet -->|"dvm.d/pkg/tailnet"| tsm
  agm -. "events: spool" .-> anfsd
  anfsd --> nats
  ui -. "reads as reader" .-> nats
  nats -. "bridge (when asked)" .-> orgbus
  agm -. "forge credentials (planned)" .-> forge
  anfsd -. "OTLP" .-> tel

  class grammar,rpc,events,regs,conv,anfs,wsm,agm,anfsd,dsm,wim,psm,ppmmgr own
  class nats,pcm,pmm,tsm,cim,tel wrap
  class harn,herdr,sec,vsm,tb,prov,ui,chat plug
  class front,orgbus,forge ext
```

Blue is owned, amber a wrap over one engine, green a contract with adapters, dashed outside anfs.
The diagram is the dependency picture, not the call graph: agm writes events to the spool and anfsd
ships them; nothing in agm holds a bus client (part 4).

## 2. What is there today: wrap, plug and own, as the code stands

### Plugged already

| Contract | Declared by | Adapter | Chosen by | Implementations |
| --- | --- | --- | --- | --- |
| vsm's secrets backends | `meta.vsm.backend: <type>` (1password, bitwarden) | `lib/vsm.d/<pkg>/<type>.sh`, `vsm_plugin <type>`, required functions (`plugin.sh`: `VSM_PLUGIN_REQUIRED`, capability ops) | the account's `type:` in `accounts.yml` | 2 |
| agm's harnesses | `meta.harness: {name, command, instructions, mcp, hooks, contracts: [coordinate], priority, start}` | `lib/agm.d/<pkg>/adapter` (`mcp list`, `hooks check|sync`, `guard check`; exit 69 for what it does not do) | the space's `agm.coordinator.harness`, then `AGM_COORDINATOR_HARNESS`, then priority (`coordinator.sh`: "agm names no harness") | 4 (claude, pi, opencode, bosun) |
| agm's session hosts | `meta.session_host: {name, title, priority}` | `agm.d/<pkg>/session-host` (start, list, status, deliver, attach, logs, stop) | priority, `AGM_SESSION_HOST` | 1 (herdr), the plain process planned (anfs-t1eky) |
| dvm's tailnet | nothing in `meta` | `dvm.d/<pkg>/tailnet` (facts, approve, remove) | the one found | 1 (tsm, Tailscale's API) |
| pmm's provisioners and installers | a step's file extension; `meta.pmm.installers` | an executable with `check|fingerprint|run` | the step | sh, anfs; truenas |
| ui pages | `meta.ui.plugin: <dir>`, `meta.ui.collection` | `plugin.rb` (`Anfs::Plugin.define`) | `ppm list --meta ui.plugin` | 6 (agm, dsm, fleet, pcm, pmm, wim) |
| dsm's record types | `meta.kinds[]` with `store: dsm` | none: the declaration is the contract | `anfs_kinds_stored dsm` | wim's items and units |
| skills' targets | `meta.agent`, `meta.skills.{user,project}` | none | every installed harness | 4 |
| core's secret read | `ANFS_SECRETS_CMD` (notify, Web Push) | a command: `get NAME` | a setting | the person's |
| notifications | `ANFS_NOTIFY_CMD`, Web Push (RFC 8291/8292) | a command; a standard | a setting; the browser's subscription | any |

Core's one discovery helper is `anfs_lib_ext <tool>` (`paths.sh`): every contributor's
`~/.local/lib/<tool>.d/<pkg>/`. The directories in use: `agm.d`, `wsm.d`, `anfs.d`, `dvm.d`,
`pmm.d`, `ppm.d`, `vsm.d` (the last two partly helper libraries, not backends).

### Wrapped

| Wrap | Over | How the engine is reached |
| --- | --- | --- |
| pcm | Podman | directly: about 175 lines in 19 files (`podman machine` ~77, `podman compose` ~50), no engine variable; a shell `podman()` function intercepts `podman compose --pcm` |
| pmm | QEMU and tart | `backend:` in an image (`img_backend`, default qemu), a closed set in `image-validate.sh` (`qemu|tart`), and `== tart` checks in about 14 files (`machine.sh` 19, `snapshot.sh` 10, `registry.sh` 9) |
| anfs/nats, anfsd | NATS JetStream | anfsd: `internal/bus` plus 8 files importing `jetstream`, its small interfaces typed in NATS's types (`jetstream.PubAckFuture`, `jetstream.ConsumerConfig`); bash: `anfs.d/nats/bus.sh` and `kv.sh` (`anfs_kv_get|put|del|keys` over the `nats` CLI), `anfs bus` (72 mentions); the ui: nats-pure as `reader`; dvm: the CLI for a leaf's key |
| tsm | Tailscale's client and API | directly; Headscale decided (sprinkle D2: "a per-tailnet setting") and not built (a pcm container only, `extensions/containers/headscale`) |
| psm | the skills CLI (`npx skills`) | a source's skill linked live, every other address npx's |
| cim (extensions) | OpenTofu and Ansible | engine by the kind's files (`variables.tf` or `playbook.yml`); Proxmox's provider hard-coded in the root module; Linux only |
| telemetry (extensions) | otel-collector, Tempo, VictoriaMetrics, VictoriaLogs, Grafana, GlitchTip | OTLP: "any process that speaks OTLP can export to it" |

### Owned

wsm, agm, anfsd, dsm and wim (Quire, lamb's placeholder), psm's linking, cxm, rsm, hrm, vrm, fleet,
dvm, ppm's resolver (its managers `brew`, `cask`, `mise`, `hook`, `system` a closed `case`, apt or
dnf by platform), the registers, the grammar, the events spec, the toolkit API, the ui's app.

### Where code and decisions disagree

1. **Headless runs name four harnesses.** runtime `go/internal/harness/{claude,opencode,pi,antigravity}.go`,
   `LimitsTools(h) == "claude"`; against "core knows no specific agent". It is the layering's largest
   debt (65 lines) and anfs-6g8un item 13; anfs-t1eky ("runs on any harness") is its fix. agm has
   the contract (`agm.d/<pkg>/adapter`) that anfsd's runs bypass.
2. **Defaults still name claude**: agm `sessions.sh:245` (`${1:-claude}`), `job.sh`'s
   `.claude/.cc-writes`, wsm's schema default (anfs-6g8un items 4, 8), allowlisted.
3. **Three shapes for one secrets contract.** Core reads `ANFS_SECRETS_CMD` (notify.sh, Web Push);
   tsm has its own `TSM_SECRETS_CMD`; silo proposes `FGM_SECRETS_CMD` and asks (Q4, open) whether one
   setting serves all; anfs-6g8un item 10 proposes a discovered `anfs.d/<pkg>/secret` (get, exec,
   exit codes for not found and locked); and core still runs `fnox` in nats's `bus.sh`, `anfs-bus`
   and pcm (item 10's list).
4. **Four shapes of declaration.** vsm's is under the tool (`meta.vsm.backend`); agm's are
   top-level (`meta.harness`, `meta.session_host`); dvm's tailnet has none; `contracts:
   [coordinate]` is a list with no versions, where figure Q5 (open) proposes a map of versions
   (`capabilities: {coordinate: [1]}`) and lamb Q7 proposes `meta.wim.backend` with capabilities
   and the version range wrapped.
5. **pmm has two real engines and no seam.** QEMU and tart are a plug in fact and a wrap in code:
   the choice is re-made in about 14 files.
6. **The ansible provisioner is named and absent**: the pmm-images skill speaks of a provisioner
   such as ansible; extensions' ansible package is only a mise toml, and no
   `provisioners/ansible` exists.
7. **Headscale** is decided (sprinkle D2) and absent from tsm and dvm.
8. **Chorus's decision 17 and dsm FORMAT 6** ("no adapter until a project adopts a tool") still
   stand in the text; lamb Q10 asks to reverse them. This review's rule (part 3) replaces them.
9. **haven's body** still carries a `**Needs the person:**` on Q12 though the person answered Q5-Q14
   (2026-12-28, "y all"): a stale marker, haven's to clear.

None of the wraps contradicts a decision: the bus is NATS by decision (anfs-3cvx, 2026-12-16:
"keep ours (NATS + JetStream, the star)"; sprinkle D1, 2026-12-21: "anfs's network is a tailnet,
as its bus is NATS: a choice of concrete infrastructure").

## 3. The rule: own, wrap or plug

Three relations, and a fourth form of the third:

- **Own**: anfs is the thing; no third party under it. The contracts themselves (grammar, events,
  registers, the toolkit API, space.yml's blocks), and what anfs is for (spaces, agents' sessions
  and jobs, the coordinating layer, dispatch, the document store).
- **Wrap**: one engine, chosen on purpose, with anfs's opinions over it and its own CLI passed
  through (cowbell's "wrapper named for the CLI it wraps"). The engine may change; it does not
  multiply.
- **Plug**: a contract fronted by one anfs tool, with an adapter package per engine, which core
  discovers and never names (the glossary's contract and adapter).
- **Plug by protocol**: the contract is an open standard, so any engine that speaks it works with no
  adapter at all: OTLP (telemetry), CloudEvents and its bindings (events), JSON-RPC and OpenRPC (the
  toolkit API), Web Push (notifications), MCP (agents' tools, anfs-3cvx), git and Markdown (the
  document store), compose files (containers). Preferred to a package contract wherever one exists.

### The tests

A thing is **plugged** when all of these hold; otherwise it is wrapped (or owned):

1. **A second implementation is real**: someone will use it, named: a project, an organisation, a
   partner, or a platform strategy the person has stated (lamb: "Our way of doing things could be
   the first plugin. Their way ... the second"). "Someday" is not real. This replaces chorus 17 and
   FORMAT 6's "until a project adopts", adding the partner and the strategy.
2. **The engines differ in code, not settings** (silo's test: "pcm wraps one engine; forges differ
   in code"). Headscale's client is Tailscale's with another login server: a setting of tsm's wrap.
   Headscale's API for approving a node is different code: a second adapter of dvm's tailnet.
3. **The contract can be said in anfs's nouns**, not the engine's: vsm's accounts, vaults and items;
   wim's items with their categories; a harness's instructions, hooks and `coordinate`. When the
   only honest contract is the engine's own feature list (JetStream's KV watches, leaf nodes,
   sourcing; Podman's machine and compose), it is a wrap.
4. **One tool fronts it**, and every consumer asks that tool (CLI, RPC, events), never a backend:
   vsm, agm, wim (lamb: "wim alone knows which task backend a store uses"). ownership.sh and
   calls.sh already enforce the half that matters.
5. **It can be tested without the engine**: a fake adapter on PATH and a conformance suite every
   adapter passes.

A wrap still keeps a **seam**: the engine reached from one module, the engine's types kept out of
anfs's interfaces, so that a plug, if test 1 ever holds, is a change in one place. That is cheap
hygiene done at the next touch, never a job of its own and never a contract with one
implementation.

### What a contract costs

Measured on the two that exist (vsm, agm's harnesses) and the two designed (lamb, silo):

- a written contract, versioned; with bosun's rule (Q9, decided): **written with the first adapter,
  settled when the second exists**;
- a conformance suite and a fake (vsm's required-function check at load; lamb's suite);
- capabilities, because engines differ: vsm's `<type>_capabilities` (D11: "a capability the type
  does not declare is unsupported: vsm does not imitate it"), lamb's per-backend capabilities and
  the overlay (Q3: what a backend lacks, kept once in anfs's own store);
- the **union, not the intersection** (lamb Q2), or the weakest engine lowers the rest;
- every new feature decided once per engine (native, generic in anfs, or unsupported);
- each adapter's upstream churn, pinned in its package (Backlog.md: nine releases in nine days);
- docs and a validate row that a declared adapter is really there.

Sizes from the items (*unsure*): vsm's contract and two backends took a unit; lamb sizes the
contract with Quire behind it at 1-2 weeks, a second backend at about a week. A wrap costs none of
this; that is the reason to keep wrapping where test 1 fails.

### What a backend package declares: one shape

vsm's `meta.vsm.backend`, lamb's `meta.wim.backend`, silo's `fgm.d/<pkg>/<type>.sh`, anfs-6g8un's
`anfs.d/<pkg>/secret`, agm's `meta.harness` and `meta.session_host`, and dvm's undeclared tailnet
are one pattern. Generalised:

```yaml
meta:
  <tool>:                      # the fronting tool: vsm, wim, agm, dvm, fgm, anfs
    <contract>:                # backend, harness, session_host, tailnet, forge, secret
      name: bitwarden          # the type a record names (accounts.yml type:, store.yml backend:)
      title: Bitwarden
      wraps: {command: bw, versions: ">=2025.1 <2026"}   # the engine and the range it is tested on
      speaks: {1: [item_move, vault_stamp]}              # contract versions and the capabilities held
      priority: 10             # the default where nothing names a type
```

- The adapter is `~/.local/lib/<tool>.d/<package>/<contract>`, found by `anfs_lib_ext <tool>`, listed
  by `ppm list --meta <tool>.<contract>`.
- **An executable with verbs**, `--json` out, exit 69 for a verb it does not do: agm's adapters,
  dvm's tailnet, pmm's provisioners and `ANFS_SECRETS_CMD` are already this; vsm's sourced functions
  are the exception. An executable needs no bash (a Backlog.md adapter can call its pinned CLI, a
  Linear one Ruby) and is faked by a script on PATH.
- **The choice is in the consumer's record**: the account (vsm), the store or the space's block
  (wim), the space's `agm.coordinator.harness`, the forge file (silo); else the highest priority
  installed; a machine's setting overrides (`AGM_COORDINATOR_HARNESS`).
- `speaks` folds figure Q5's shape (a map of versions; an unknown name or version refused, never
  read optimistically) into the same declaration, so `contracts: [coordinate]` becomes
  `speaks: {coordinate: [1]}` under `meta.agm.harness`.

It fits all six without loss; what changes is names: `meta.harness` and `meta.session_host` move
under `meta.agm`, dvm's tailnet gains a declaration, vsm's adapter becomes an executable. Nothing is
in production, so the change is one job and no shims.

## 4. The bus, and a mixed fleet

"The bus" is three things, and each has its own answer:

| Part | Today | Relation |
| --- | --- | --- |
| The envelope | CloudEvents 1.0.2 in anfs's profile; types `io.<ns>.<noun>.<verb>`; actor attested by the publisher (SPEC §4: "cnfs's outbox relay, lgat's indexer, a bridge") | own; transport-neutral already |
| The way in | the spool, one line per event, shipped by anfsd: "The producer needs no NATS client" (SPEC §6) | own |
| The transport | NATS JetStream: stream `ANFS` (90 days, 1 GiB), durable consumers (`anfsd-recorder`, `-dispatch`, `-notify`, `-inbox`, the ui's), KV per owner (`anfsd`, `agm`, `ppm`: haven Q2, Q13), dedupe by `Nats-Msg-Id`, a user per publisher with subject permissions, leaf nodes, a JetStream domain per host and sourcing for several hosts | wrap |

**Who touches NATS**: anfsd (Go), the ui (as `reader`), `anfs bus`, `kv.sh` (agm's pause, anfsd's
ppm callback) and dvm's key. agm's messages, every tool's events and every agent write the spool
(`anfs_event_log`); no agent holds a bus client.

**Why the transport is not plugged**: tests 1 and 3 fail. No organisation has asked; and the honest
contract is JetStream's feature list (KV with watch and history 1, durable filtered consumers updated
live, replay from the start, dedupe windows, per-publisher subject permissions, domains, sourcing).
Kafka covers some with compacted topics and no equivalent watch; RabbitMQ's streams and a cloud's
queue cover less. A contract over them is the intersection lamb's rule forbids, or a contract with
one implementation. The person's earlier decisions say the same (anfs-3cvx, sprinkle D1).

**How anfs meets an organisation's bus: a bridge at the edge.** The organisation's production bus is
not anfs's; anfs's hosts keep NATS among themselves, as they keep a tailnet, and a **bridge
package** per foreign bus carries events across:

```mermaid
flowchart LR
  subgraph HOSTS["anfs hosts (one organisation's fleet)"]
    tools["tools and agents<br/>write the spool"] --> anfsd["anfsd ships"]
    anfsd --> nats[("NATS: stream ANFS,<br/>KV per owner")]
    nats --> consumers["anfsd's dispatch, the ui"]
  end
  nats <-->|"events only:<br/>CloudEvents binding,<br/>dedupe by id"| bridge["a bridge package<br/>(kafka, amqp, a cloud's queue)"]
  bridge <--> org[("the organisation's bus")]
  org --> apps["its apps (cnfs, lgat in production)"]
```

- It maps `anfs.<scope>.<type>` to the foreign bus's topics or routing keys through CloudEvents'
  own protocol bindings (Kafka, AMQP, MQTT and HTTP exist alongside NATS's); a direction and a filter
  per space; dedupe by the event's `id` (SPEC §8: at least once, consumers idempotent).
- Inbound, the bridge is the attesting publisher SPEC §4 already names: a NATS user of its own
  that publishes only its layer's subjects (§7.2), setting `actor` from its authenticated context.
- **Events cross; state never does.** KV holds state whose only home is the bus (the pause, the
  breaker) and projections of files (routes, spaces, handlers: haven Q13); both are anfsd's own
  business on its host or fleet, so a foreign bus never needs a KV.
- Agents and tools are unchanged: they write the spool. A bridge, or even a change of the transport
  one day, touches anfsd, the ui's reader, `anfs bus`, `kv.sh` and dvm only. Keeping it so is a rule
  worth writing (anfs-3cvx's "keep a subject prefix free for interop" is its start).
- The seam hygiene for the wrap: anfsd's small interfaces (`shipper.Bus`, `dispatch.Consuming`,
  `kv.putter`) in anfs's types, not `jetstream`'s; `kv.sh` reached by its role. At the next touch
  (haven's remaining build), not a job.

## 5. The agent orchestrator layer, FirstMate the test case

The consumers' glossary already has the word (kernel 6fc2b07b, 2026-12-28): an **agent
orchestrator** is "a tool between a person's intent and the agents doing the work ... anfs is one
(agm, each space's coordinator, and dispatch); FirstMate, Paperclip and Orca are others." The
question is whether that layer is a contract with backends.

**It is owned.** Against the tests: (1) nobody asks to run FirstMate *as* anfs's orchestration;
figure's verdict was "beside, not part of it" (deferred, `ecosystem`). (3) The contract would be
the whole of agm and anfsd as a space sees them: the coordinator's lease (`agm coordinator
claim|release`), listening and answering messages, jobs and worktrees, the guard, dispatch waking a
coordinator, approvals and landing. FirstMate keeps its own versions of each (its first mate, crew in
treehouse worktrees, its watcher, tasks-axi) and runs inside a harness. An "orchestrator backend"
would be a contract with one implementation, and a space with two coordinating layers (figure's
rule: one per space). Cost: every agents-layer command behind an interface, for no second user.

**The seams that are real**, each already a contract or close to one:

| Where | Seam | State | An outside orchestrator ... |
| --- | --- | --- | --- |
| Below the coordinator | the harness, `meta.harness` with `coordinate` | built, 4 harnesses; bosun is the proof that a new coordinator plugs in here | may hold a space's coordinator if it speaks `coordinate`: then it is a harness, not a replacement (FirstMate does not: figure Q3) |
| Below that | the session host (herdr; the plain process) | built, 1 | runs agents' sessions |
| Below that | the model provider (bosun Q9) | decided | — |
| Above | the toolkit API, the CLI | built | is a front end, like the ui (Orca: anfs-mwz3, "integrate as an optional front end") |
| Beside | its own project with anfs's doors, ppm, psm's skills, dsm's documents (figure Q4's guide); the 8-point orchestrator contract of `records/op6dkcqdek-orchestrators-eval.md` §2 as its conformance list | written, not tested | runs next to anfs, one coordinating layer per space |
| Its tasks | wim's task backends (lamb) | planned | brings its backlog: Paperclip's issues (REST) or FirstMate's tasks-axi are candidate task backends, the one part of an orchestrator that does plug |

What would make it a plug later: an outside orchestrator that adopts `coordinate` (claims the lease,
answers through agm's messages, works in agm's jobs). Then it is already in, as a harness. So the one
piece worth doing now is figure Q5's: write `coordinate` down and version it, so the door is
specified rather than implied.

## 6. Every candidate

Priority: **now** (with its item), **asked** (when a project, an organisation or a partner asks),
**never** (on purpose), **built** (nothing to decide).

| What anfs stands on | Today | Relation | Priority | Why | Item |
| --- | --- | --- | --- | --- | --- |
| Task store (items) | wim, native files only | plug | now | the person's platform strategy; Backlog.md a real second | lamb (anfs-gbdqc) |
| Documents (glossaries, ADRs, guides, marketing) | dsm, git and Markdown | own (plug by protocol: any editor reads them) | never as backends; an export when asked | the store's value is its tree, refs, Q&A, validate; lamb plugs items only | lamb (scope) |
| Record types in a store | `meta.kinds` `store: dsm` | plug | built | | |
| Harness, interactive | `meta.harness`, `agm.d/<pkg>/adapter` | plug | built; the declaration's shape now | 4 adapters | anfs-6g8un, figure Q5 |
| Harness, headless runs | runtime's Go table of 4 | plug (onto agm's adapter) | now | the largest layering debt; any harness | anfs-t1eky, anfs-6g8un item 13 |
| Session host | herdr, `agm.d/<pkg>/session-host` | plug | built; the plain process with t1eky | | anfs-t1eky |
| Model provider | bosun's provider library | plug | now (bosun's stage 2) | decided, 2 adapters | bosun (anfs-y3c91) Q9 |
| Agent orchestrator (coordinator, dispatch) | agm, anfsd | own | never as a backend; `coordinate` written down now | a contract with one implementation; one coordinating layer per space | figure (anfs-todoh), anfs-mwz3, anfs-y4jla, new task (coordinate) |
| Outside orchestrators' tasks | none | plug (a task backend) | asked | Paperclip's issues, tasks-axi through lamb's contract | lamb |
| Secrets store | vsm: 1password, bitwarden | plug | built; KeePass, OpenBao asked | | vsm |
| Core's secret read | `ANFS_SECRETS_CMD`, `TSM_SECRETS_CMD`, fnox in core | plug (one contract) | now | three shapes; silo, Web Push, tsm, the bus need it | anfs-6g8un item 10, silo (anfs-4tfzx) Q4 |
| Bus transport | NATS JetStream | wrap | never as a core plug | the contract is JetStream's features; no second user | haven (anfs-1e99h), anfs-3cvx |
| Bus bridge to an organisation's bus | none | plug (a bridge package per bus) | asked | events cross at the edge; state never | new (idea) |
| Event envelope | CloudEvents profile, events repo | own (plug by protocol) | built | | events repo |
| Toolkit API | `anfs rpc`, OpenRPC, the SDK's transports | own (plug by protocol) | built; Python and TypeScript SDKs asked | | |
| Telemetry | OTLP into Grafana, Victoria*, GlitchTip | plug by protocol over a wrapped stack | built | any OTLP backend, no adapter | anfs-3cvx |
| Notifications | `anfs notify`: the OS, Web Push, `ANFS_NOTIFY_CMD` | plug by protocol and command | built; routes with diner | | diner (anfs-qhu8q) |
| Chat | none | plug (a chat contract, a package per vendor) | with diner's stage 3 (Slack first) | a client like the ui, vendor-free core | diner |
| Forge | GitHub in fleet, vrm, sources (curl, URL parsing) | plug (fgm, vsm's shape) | now with silo, GitHub's adapter only; GitLab asked | forges differ in code (tokens, APIs) | silo (anfs-4tfzx) |
| Tailnet client | tsm over Tailscale | wrap; Headscale a setting | now (sprinkle's step 3) | the same client, another login server | sprinkle (anfs-xa748) |
| Tailnet control API | `dvm.d/<pkg>/tailnet`, tsm's | plug | with Headscale | a second real (decided) and different code | sprinkle |
| Container engine | pcm over Podman, direct | wrap | never (Docker, Kubernetes) | Podman speaks Docker's API; compose files are the open format; Kubernetes is a deploy target, not pcm's | |
| Hypervisor | pmm: QEMU, tart, `== tart` in ~14 files | plug inside pmm (a driver per engine), not packages | at the next touch; packages when a third (Proxmox, a cloud) is asked | two real engines, no seam | new (task, pmm) |
| Image provisioners, installers | by file, `meta.pmm.installers` | plug | built; ansible's provisioner missing | | new (bug, pmm) |
| OS packages | ppm: brew, cask, mise, apt, dnf | own, an internal seam | never as packages | the resolver is anfs's; managers are few and fixed | |
| Infrastructure | cim over OpenTofu, Ansible; Proxmox hard-coded | wrap (tofu's providers are the plug) | asked (blueprints) | tofu already plugs providers | anfs-mnbg |
| Skills | psm over the skills CLI; targets by `meta.skills` | wrap; targets plug | built | | |
| ui pages | `meta.ui.plugin` | plug | built | | |
| Remote execution targets (a box per job) | none | plug (Orca's recipe: create, suspend, resume, destroy) | asked | | anfs-mwz3 (idea 5) |
| Identity (people, seats) | hrm | own; an identity provider asked | asked | | new when asked |
| Spaces, jobs, paths, kinds, the grammar | wsm, agm, core | own | never | they are the contracts | planet, cowbell |
| The language floor | bash 5.2, Ruby for apps, Go for anfsd | own | never | | shebang (anfs-s6ld2) |
| git | stood on directly | own the choice | never | the medium of record | |
| Search index | dsm's | own | never | | |

**Plug first**: task backends (lamb), headless harness adapters (anfs-t1eky, anfs-6g8un item 13),
and one secrets contract for core (anfs-6g8un item 10, silo Q4). Model providers and the forge are
already on their items' paths.

## 7. Sources

- kernel: `AGENTS.md` (layering, ownership, calls; harnesses 4098+, runtime's table 4577),
  `tests/{layering,ownership,calls}.sh`, `.layering-allow`, `distro/lib/anfs/{paths,kinds,verbs,paths.sh,cli.sh,tool.sh,events.sh,notify.sh}`,
  `distro/lib/ppm/{software,platform,validate}.sh`, `packages/{agm,anfsd,dsm,wim,nats,pcm,pmm,psm,tsm,dvm,ui}`,
  `containers/ui/lib/anfs/bus.rb`, `docs/architecture/{overview,communication}.md`,
  `docs/concepts/glossary.md` (agent orchestrator, harness, the bus).
- extensions: `packages/{vsm,1password,bitwarden,claude,pi,opencode,bosun,herdr,firstmate,telemetry,cloud-infrastructure-manager,git,ansible}`.
- runtime: `go/internal/{bus,kv,harness,dispatch,recorder,notify,shipper,land,rpc}`, `go.mod`.
- sdk: `ruby/lib/anfs/sdk/transport.rb`, `schema/anfs.openrpc.json`.
- events: `SPEC.md` §1, §4-§8; `REGISTRY.md`.
- docs: `GLOSSARY.md` (core, stack, contract, adapter, meta, layer mark), units vsm (D1, D10, D11,
  D13), harnesses (D1-D3), chorus (D2, D12, D17); `records/op6dkcqdek-orchestrators-eval.md`; the items named above.
