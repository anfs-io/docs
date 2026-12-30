---
type: item
id: anfs-lhj86
title: "How a tool calls other tools and containers: the best practice, from cnfs-2r0u"
kind: plan
state: draft
unit_id: toolkit-api
name: turret
created_at: "2026-12-30T16:50:40+08:00"
generated: {by: claude, at: "2026-12-30T16:50:40+08:00"}
---

# How a tool calls other tools and containers: the best practice, from cnfs-2r0u

## Why

cnfs/technical's coordinator asked for the person (message e24ae75c), after its review cnfs-2r0u
(`cnfs/technical/docs/items/cnfs-2r0u-cnfs-as-an-anfs-tool-what-the-compliance.review.md`) found
that the cnfs command runs pcm's commands, never RPC, logs no event, writes telemetry's
`local.env` itself, runs code inside other containers with `pcm exec`, and greps Authentik's
`bind` to learn its settings. Its sections 2, 4 and 5 list the gaps on anfs's side. The person's
question is not whether cnfs's way is allowed but what the best practice is, since no skill
covers it: where cnfs's way is not the best practice, the skill teaches it, and the rules are
tightened where that is necessary and practical. Five points, plus which skill carries them.

Paths: `K:N` is the kernel's `AGENTS.md`; `S:N` `kernel/skills/anfs-tool/SKILL.md`; `P:N`
`kernel/skills/pcm-containers/SKILL.md`; `pcm/` is
`kernel/packages/pcm/home/.local/lib/anfs/tools/pcm/`; `X/` is `extensions/containers/`;
`events.sh` is `kernel/distro/lib/anfs/events.sh`.

## Findings

**1. A command or RPC.** The rule allows either: "that tool's commands (`--json`) or the toolkit
API" (K:53-56). A package calls only the tools it declares in `depends:` (K:143-145, held by
`tests/calls.sh`). The toolkit API is "for a program (anfs-ui) rather than a person" (K:2346);
a container gets it by its `container.yml` grant `toolkit: read|write` (K:721-727). It serves the
toolkit's tools and, opted in, a package's own (`meta: {rpc: true}`, K:2403-2412); it adds a grant
check (the verb's, K:2384-2397). Each call runs with stdin `/dev/null`, `ANFS_RPC=1`, a 60 s timeout
(`ANFS_RPC_TIMEOUT`; a streaming call none) and the server's environment: a request carries a method
and its params, never the caller's environment (K:2351, K:2423-2426). Every kernel package's shell
code runs the command (agm, cxm: `ppm ... --json`, `wsm ... --json`); none calls `anfs rpc`. cnfs's
Rails apps reach anfs through the SDK over the socket (partitia/anfs). The skill says to read
another tool's list with `--json`, never by column (S:246-247), but not which channel to use when.

**2. Events.** Tools hold no bus client: they log, anfsd ships (K:47). The spec gives every
organisation its own namespace, `io.<namespace>.…`, and source `/<layer>/spaces/<id>`
(K:4146-4153; `events/SPEC.md` §2, §3.2; `events/REGISTRY.md`: `io.cnfs` is cnfs's). But
`anfs_event_log`, "the one way to write an event", always writes `io.anfs.<type>` and
`/anfs/...` (`events.sh:392-407`, `_anfs_ev_envelope`) and refuses a type whose first segment is
another layer's (`events.sh:442-444`; K:4187-4192). That list is core's own constant,
`ANFS_EVENT_NAMESPACES="cnfs lgat rws roteoh"` (`events.sh:92`): core naming other organisations.
So a bash tool of another organisation has no way to log its own events but to write the spool
lines itself, which duplicates the one envelope (`events.sh:387`: "built here and only here"). What is logged has no rule;
the practice is in "Who logs" (K:4202-4260): one event per completed change to what the tool
keeps (ppm: "one per package layer, never per file", nothing for `-n`, K:4241-4245), a read never
(a poll is not an event, K:2425), and nothing another already logs (container lifecycle is
anfsd's, from podman, K:4229-4240).

**3. Putting things into another's container.** A container's hooks are pcm's to run and no
ownership breach (K:71-73). `pcm bind|unbind <service> --as NAME key=value...` runs the
container's own hook for a consumer outside pcm, as `up` does for a dependent (K:808-813;
`pcm/bind.sh`; P:276-294), idempotent, undone by `unbind` (P:357-374). Authentik's users and
GlitchTip's projects already come this way. A container's settings (`local.env`) are CONFIG:
"what the person declares: by hand, or by an explicit `set`/`add` command; never as a side
effect of another command" (K:2685); pcm writes one only for `pcm upgrade`'s pin (K:750-754,
K:828); `pcm config update` takes only pcm's own settings (K:2810-2829). Telemetry's `bind`
takes `host=`, `scrape=` (a file per dependent in `scrape.d/`, removed by `unbind`), `metrics_path=`,
`interval=`, `token=read` (`X/telemetry/bind:7-29`), no dashboards; its dashboards are one
setting, `GRAFANA_DASHBOARDS_DIR`, one project's (anfs-9rxb's research, line 41). pcm takes an
`--as` with `/` (`pcm/bind.sh:27-29`); telemetry's hook refuses it (`X/telemetry/bind:98`), so
`pcm bind telemetry --as cnfs/<app>` fails.

**4. `pcm exec` into another's container.** `pcm exec` is declared for any running service, no
grant beyond the verb's (`pcm/commands.sh:111-116`; P:244). No rule says who may use it for what.
Authentik's README documents one use for a person: `pcm exec -s server authentik -- printenv
AUTHENTIK_BOOTSTRAP_PASSWORD` (`X/authentik/README.md:40-50`). cnfs smoke runs its own Python on
GlitchTip's internal models (cnfs-2r0u, cnfs:3371), where GlitchTip's `bind ... token=read`
gives an API token.

**5. A bind hook's settings.** Nothing declares them. The hook rejects unknown keys (P:359) and
documents them "in the header comment" (P:367); pcm passes any `key=value` through
(`pcm/bind.sh:30-34`). `container.yml`'s keys are fixed (`PCM_MANIFEST_KEYS`,
`pcm/manifest.sh:31`: version description upstream license url memory toolkit depends plugins
requires lifecycle); none describes a hook. What anfs already publishes as schemas: a tool's
commands, from their `cli_cmd --arg/--opt` declarations, as `rpc.discover`'s OpenRPC methods with
JSON Schema params (K:2356, K:2361-2371; `methods.sh:55`); a container's environment as its
`.env.schema` (varlock: `@type`, `@sensitive`, `@optional`; P:300-350). Neither covers a hook's
arguments or its output keys. So cnfs greps Authentik's `bind` file (cnfs:1550-1551), a read of
another's file the checker cannot see (K:85-86). The person (relayed by cnfs, 2026-12-30): "the
container should publish a schema or an API description".

**The skills.** anfs-tool covers what a tool keeps and reads (S:313-341) and "Ask the tools
first" (S:85-93), not how it calls another tool or a container, nor events. pcm-containers
covers the hooks (P:352-374), `pcm bind` (P:276-294) and `pcm exec` (P:244). Per mountain
(anfs-fk39q, 2026-12-30), `skill.yml` gets `audience: user|developer` and skills reach agents
through a space's `psm.skills`; anfs-tool has no `skill.yml` yet.

## Questions

**Needs the person:** Q7 below (Q1-Q6 decided), the best practice and the rule it would become.

**Q1. A command or RPC between tools.** Decides the channel a tool uses to call another.
- a. **By where the caller runs.** A program on the host (a tool, a hook, a script, an agent
  session) runs the other tool's command with `--json`, declared in `depends:`. The toolkit API
  is for a caller that cannot run the command: in a container (its `toolkit:` grant), the ui, an
  app through an SDK, another host. Rule: K:53's sentence gains "on the host, its command; from
  where the command cannot run, the toolkit API".
- b. RPC for every program, the command for a person. Reverses the kernel's practice (agm, cxm,
  wsm call `--json` commands), adds the 60 s limit and loses the environment (cnfs ci), and needs
  `meta: {rpc: true}` on every tool called.
- c. Either, no preference (today's rule).
- To do (a): one sentence in K:53-56 and a block in the skill. Reverses nothing.
- Rec: a.

**Q2. Which events a tool outside anfs logs, and how.**
- What (the rule, for every tool, anfs's too): an event for each completed change to what the
  tool keeps or makes that someone else may act on (a release made, a record filed), once per
  thing, past tense; never for a read, a `-n`, a poll, or what another already logs (containers'
  lifecycle is anfsd's). cnfs: `release` first; `ci`/`test` failed once something reacts.
- How:
  - a. **`anfs_event_log` writes the calling package's organisation's namespace**: a tool of
    cnfs's package writes `io.cnfs.<type>` and `/cnfs/spaces/<id>`, never another's; the
    registered namespaces come from the organisations (`anfs organization list`), not core's
    constant `ANFS_EVENT_NAMESPACES` (events.sh:92). The envelope stays one function.
  - b. An explicit `anfs_event_log --namespace <ns>`, checked against the caller's
    organisation. One more option every caller must pass right.
  - c. Another organisation's tool writes the spool lines itself (the spec allows it): a second
    envelope, which events.sh keeps in one place.
- To do (a): events.sh's envelope and check, the namespaces from the organisations; K "Events"
  and the skill. Reverses events.sh:442-444's refusal for the caller's own namespace, and core's
  naming of cnfs, lgat, rws and roteoh.
- Rec: a.

**Q3. Putting things into another's container.**
- a. **Always through `pcm bind <container> --as <consumer> key=value` and the container's own
  `bind`**, undone by `unbind`: a consumer never writes a container's settings, files or volumes.
  A container that lacks the key gets it: telemetry's `bind` takes `dashboards=<dir>` per
  dependent, as `scrape=` does (its own folder of Grafana's provider, removed by `unbind`), which
  also ends the one-slot limit. Every hook accepts any `--as` name pcm accepts (telemetry's
  refuses `/`). Rule: K "Binding a consumer outside pcm" gains "the only way a consumer puts
  anything into a container"; `local.env` stays the person's (K:2685).
- b. pcm gains `pcm container config update <container> KEY=VALUE`, which tools may call.
  Reverses K:2685 (CONFIG never a side effect of another command); keeps the one slot.
- c. Leave it: cnfs writes `local.env` under an `.ownership-allow` debt.
- To do (a): telemetry's `dashboards=` and its name check (extensions), the rule, the skills;
  then cnfs deletes its write (cnfs:3148-3170). Reverses nothing in anfs's rules.
- Rec: a.

**Q4. `pcm exec` into another's container.**
- a. **For a person, and for that container's own hooks; a tool runs only what the container
  documents for consumers** (its README's heading for them; today Authentik's `printenv` of the
  bootstrap password). Anything else is a `bind` key (GlitchTip's `token=read`) or the service's
  published API. Rule: the skill's; no check (grep cannot tell a documented command).
- b. Never from a tool: only hooks and published APIs (the bootstrap password becomes a `bind`
  output too).
- c. Fine as it is, no rule.
- To do (a): a block in each skill, a "For consumers" heading in pcm-containers' README
  template. Reverses nothing.
- Rec: a.

**Q5. How a caller learns a bind hook's settings.**
- a. **The container publishes its hooks' schema in `container.yml`**: `bind: {settings: {<key>:
  {type, description, required, default, enum|pattern, sensitive}}, outputs: {<KEY>: {description,
  sensitive}}}` (one more of `PCM_MANIFEST_KEYS`), JSON Schema's words, as `rpc.discover`
  describes a command's params. `pcm show <container> --json` gives it as `bind` (so the toolkit
  API's `pcm.container.show` too); `pcm bind`, `unbind` and `up` refuse an undeclared or invalid
  key before the hook runs; `pcm validate` fails a hook with no schema and keys the hook's `case`
  does not take. The header comment keeps the prose. Rule: P:367's "Document the keys in the
  header comment" becomes "declare them in `container.yml`'s `bind:`"; a caller reads them from
  `pcm show --json`, never the hook.
- b. A varlock schema beside the hook (`bind.schema`, `.env.schema`'s format, read by pcm's
  `schema_env`): one format container authors know, but it describes an environment, not
  arguments, and has no place for the output keys.
- c. The hook answers `bind --schema` with JSON: runs code under varlock to read a declaration.
- To do (a): pcm's manifest, show, bind and validate; each extensions container with a `bind`
  gets its schema; the skills. Reverses P:367.
- Rec: a.

**Q6. Which skill carries it.**
- a. **anfs-tool (`audience: developer`) gains a block "Calling other tools and containers"**
  (Q1, Q2, the caller's side of Q3-Q5); pcm-containers gets the container's side (Q3's hook keys,
  Q4's consumer heading, Q5's schema); K gets the rules. No new skill.
- b. A new developer skill for tool interoperability: a third place for the same rules.
- c. AGENTS.md only, no skill change.
- To do (a): the two skills' blocks and anfs-tool's `skill.yml` with `audience: developer` when
  mountain's delivery lands. Reverses nothing.
- Rec: a.

**Q7. How a secret a bind hook returns travels to an RPC caller.** Decides where a value such
as postgres's `PASSWORD` or the `URL` holding it goes when cnfs calls `pcm.container.bind`
through the toolkit API (Q1 c), instead of a host command's stdout. Today the hook's `KEY=VALUE`
lines are the result (`{"result":{...}}`, the value in it), over the socket (Linux: its file's
permissions) or 127.0.0.1 with the write token (macOS); pcm logs only the keys' names; a run's
output is no longer on disk by name (anfsd: unnamed files; anfs rpc: removed once answered,
2026-12-30); Q5's `bind.outputs.<KEY>.sensitive` says which keys are secrets. The security review
(merlin, anfs-n5phd) checks the answer.
- a. **The value in the result, the transport its guard**: only under the write grant; never
  logged, cached (anfsd's read cache never holds a write) or written to disk on the way; a key
  `sensitive` in `bind.outputs` is masked by the SDK's and the ui's logs and display; the caller
  keeps it in its own secret store at once. What exists today, made a rule.
- b. **Never in the result: a reference.** The hook's sensitive keys go into the organisation's
  secrets under a name (`<org>/pcm/<container>/<consumer>/<KEY>`), the result carries
  `{"PASSWORD":{"secret":"<name>"}}`, and the caller reads the value by name with its own grant
  (vsm, the organisation's secrets: not serving yet, it waits for fleet).
- c. A one-time handle: the result carries a handle anfsd serves once (`secret.read`), expiring
  in a minute. A second secret store, anfsd's, for one purpose.
- To do (a): the rule in the skills and K's toolkit API block; the SDK's and ui's masking from
  `bind.outputs`; a test that a bind's result is in no log. Reverses nothing. (b) later: vsm's
  secrets, pcm writing them, the result's reference form, cnfs reading by name.
- Rec: a now, b when vsm serves the organisation's secrets (fleet): the value never leaves the
  host, the grant guards it, and a caller moves to the reference once there is a store to name.

**Decided:** (the person, 2026-12-30, given in cnfs/technical: message 026cd381) Q1 c: a layer that consumes anfs (cnfs, products, another organisation's tools) calls anfs's tools through RPC; anfs's own tools go on calling each other's commands. RPC's gaps are fixed in anfs, never worked around in a consumer (report 7764e3b0): a run's settings as a declared param, a per-call time limit for a non-streaming call, how a secret in a bind result travels. Q2-Q6 open.

**Decided:** (the person, 2026-12-30, given in cnfs/technical: message f8947ab0) Q2-Q6 a, each the Rec: events per completed change in the calling package's organisation's namespace (Q2); into another's container only through pcm bind and its hook, telemetry's bind taking dashboards= and any --as pcm accepts (Q3); pcm exec for a person and the container's own hooks (Q4); container.yml's `bind:` schema, shown by pcm show --json, undeclared keys refused (Q5); anfs-tool and pcm-containers carry it, the rules in the kernel's AGENTS.md (Q6). cnfs gets a note as each lands.

## Log

### 2026-12-30

- kernel edfcde80: AGENTS.md's toolkit API section (rpc_timeout and x-anfs-timeout, pcm run's setting, no files left and anfsd's sweep, streams, a refusal's data stderr/field/code/next, --sensitive and the log's masking, rpc.discover {method}, -- before a passed command) and container.yml's bind:. The pcm-containers skill line was 8a8a40a5.
- Landed: kernel 1e9f7c6e (cli_cmd --sensitive: x-anfs-sensitive, the log masks it; rpc.discover {method}), b174b87e (pcm container.yml bind:, checked by bind/unbind/up, show --json, validate bind and bind.settings), 8a8a40a5 (pcm-containers skill line); extensions bdb9a19, aeee2e1 (every bind hook's bind: declared); sdk 3b9c89f, 4504678 (bin/generate runs, rpc_timeout as a client option, RemoteError field/next/stderr, Output#stream, WRITE_IF). anfsd restarted earlier; rpc check on, ui answering. Open: AGENTS.md toolkit docs (limit, rpc_timeout, setting, leak, stream, errors, sensitive, discover filter); pcm up/bind still read the caller's env; telemetry needs a recreate for the dashboards mount.
- cnfs (report 41500ab8, 2026-12-30, detail cnfs-i5vx), RPC gaps from partitia-anfs, none blocking: (1) no param marked sensitive in rpc.discover's schemas (anfs.subscription.create's auth): a consumer can mask only by name; (2) rpc.discover takes 8-14 s (1.6 MB): a lookup of one method would do; (3) the SDK's GRANTS leaves out x-anfs-write-if, so 9 conditional writes (pcm.container.logs with follow) count as plain reads. Queued after the current RPC gaps (job turret-rpc).
- turret-events landed (kernel a1376bd1, 2a9aa764; not pushed): anfs_event_log writes the calling package's organisation's namespace, the namespaces from the organisations list (Q2); the rules in AGENTS.md, anfs-tool's block Calling other tools and containers, pcm-containers' container side (Q1, Q3-Q6). Left: Authentik's README gets a For consumers heading, telemetry's bind dashboards= and any --as (extensions); bind: schema is turret-rpc's. cnfs noted (f0736288).
- cnfs (report 7764e3b0, 2026-12-30), relaying the person: RPC's gaps are fixed in anfs, not worked around in cnfs. (1) pcm.container.run takes a run's settings in the request (a declared param; the shape ours). (2) A longer or per-call time limit for a non-streaming call (pcm.container.bind starting its service); streaming calls have none. cnfs's migration to RPC is on a branch (job fudge-rpc), calls RPC can't carry deferred until these land. cnfs asks Q1 not be settled before the person's answer reaches them (the coordinator's revised Q1 c, RPC for layers consuming anfs, already matches the person's cnfs decision).
- cnfs (message 77f92a6a, 2026-12-30): the person decided in cnfs-2r0u that cnfs migrates to RPC for its calls to anfs's tools (not started). RPC's gaps it needs: pcm.container.bind's setting is free text in rpc.discover (Q5); no way to pass settings to pcm.container.run (calls carry no environment; cnfs ci uses it); how a secret in a bind result travels. Q1 to be put again with this.
