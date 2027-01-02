---
type: item
id: anfs-1msga
title: "An agents command: every harness and what each gets (instructions, skills, MCP, hooks)"
kind: idea
state: draft
tags: [christmas-2026]
name: crackle
created_at: "2026-12-23T04:22:25+08:00"
generated: {by: claude-code, at: "2026-12-23T04:22:25+08:00"}
---

# An agents command: every harness and what each gets (instructions, skills, MCP, hooks)

The person (2026-12-23), a blind spot: MCP is agent-neutral, and there is no agents command.
What is agent-related is spread out: a space's `mcp:` (wsm reads it and hands it to each harness's
adapter; extensions' claude package is Claude Code's adapter, writing .mcp.json), skills (psm,
for every harness), instructions (rjayroach/agents: AGENTS.md linked per harness), hooks
(anfs-hook), the harness abstraction (anfsd, runtime). Nothing answers in one place which
harnesses are installed, what each gets, and whether they agree.

Proposed (Claude, not decided): a neutral `agents` tool in the kernel, with an adapter per harness
(Claude Code, OpenCode, Codex, Pi, ...) plugged in by its package: `agents ls` (the harnesses and
their adapters), `agents show <harness>` (its instructions, skills, MCP servers, hooks, per space),
`agents check` (drift: a space's declarations against what each harness has). It would own the
agent sections of space.yml (mcp:, and how skills reach each harness) as a contributor when `wsm
new` asks each tool for its section (the space-sections contract). CLI first, then a ui page.
Related: anfs-xt1ee (wsm new by directory), anfs-zu0n9 (harness enforcement), anfs-g5i69
(OpenShell: runs in a box), anfs-rlvxb (which MCP servers a dispatched run gets).

The person (2026-12-23), more: a huge gap. The agents package (rjayroach/agents) was the first
thing that messaged between tools (a new skill installed: install it across harnesses; a new
harness: install every skill), and has had no attention since. anfs needs an agents command, and
a catalog kind for agents (what it stores to be worked out: perhaps which harnesses are available
in an organisation or space). Creating a space (e.g. marketing) it would ask which agents run in
it. Every space should have a coordinator, started automatically, listening on the bus (events,
GlitchTip, Grafana) and handling things, instead of the person starting a session by hand.

Claude's proposal (not decided):
- Two catalog kinds. Harnesses: software (Claude Code, OpenCode, Codex, Pi), installed by
  packages, each with an adapter (instructions, skills, MCP, hooks). Agents: roles (coordinator,
  operations, a marketing writer, a reviewer), a definition each: role and instructions, harness
  and model, skills and MCP servers, the events that wake it, its grants or levels, where it runs
  (the host, or a box: anfs-g5i69). Organisations ship their own definitions.
- A space declares its agents in space.yml (`agents:`; the coordinator by the organisation's
  policy).
- `agents ls` (definitions, scoped by directory), `agents harness ls`, `agents sync` (the agents
  package's first behaviour, done properly), `agents check` (drift), `agents up|down|status
  <space>` (a space's long-running agents), `agents attach <space>/coordinator` (the person joins
  the running session).
- Coordinators started by anfsd and kept running: the role, its lease, its wake events (`wsm
  wait`) and anfsd's supervision exist; starting a space's declared agents does not.
- `wsm new -i`: the agents contributor asks which agents run (the organisation's default, from
  the catalog).
Open: "harness" and "agent" as the names; a budget per agent or space (always-on agents spend
tokens idle); whether auto-start waits for OpenShell (dispatch is paused on this Mac until the
sandbox lands) or starts on the host first.

**Decided:** (the person, 2026-12-23)
1. "Harness" (the software) and "agent" (a role run on a harness) are the names.
2. A budget per agent or space is supported, optional (not required to be set).
3. Auto-starting agents does not wait for OpenShell; OpenShell stays a separate piece of work (anfs-g5i69).

Correction (Claude, 2026-12-23): not a blind spot. records/mwuwe6que9-chorus.md designed it on 2026-12-15:
decision 12 (`chorus` wraps the harnesses, owns their hooks, instructions and status line, sees every
session; the drop-ins of records/cwsm3qeznf-harnesses.md), plan 03-harness-layer and 05-agent-tooling (the
coordinator, the inbox and approvals), deferred to the end of the roadmap and not built. Since
anfs-hgiui (2026-12-20) dispatch's capability is core: `anfs agent` (runs, rules, show, logs,
stop, pause, resume) with budgets already (bus status: "0.00 of 5.00 USD spent in 24 h"); on this
Mac dispatch is paused by hand since 2026-12-16 (`anfs agent resume` is the person's). The
coordinator exists in part (the role, its lease, `wsm wait`, the hook naming the coordinator);
starting it does not.
Open for the person: harness management in core (this item, the person's ask today: an agents
command in anfs, a catalog kind) superseding `chorus`'s decision 12, or in `chorus` as designed; and
whether it joins `anfs agent` (`anfs agent harness ls`, `anfs agent up <space>`) rather than a
second tool named `agents`.
Related: records/mwuwe6que9-chorus.md (decisions 12, 16, 18; plans 03, 05), anfs-hgiui, anfs-604g
(coordinator), anfs-81u2 (the base and the `chorus` stack, now core's `bus` and `ui` stacks: what is left).

**Decided:** (the person, 2026-12-23)
1. Harness management is core: a new tool `agm` (the agent manager), superseding records/mwuwe6que9-chorus.md's
   decision 12 and plans 03 and 05 (the harness layer; the coordinator, the inbox and approvals
   move to agm).
2. `anfs agent`'s run commands make room for it: folded into agm (`agm run ls|show|logs|stop`,
   `agm rules`, `agm pause|resume`).
3. Two things: agents are a catalog kind (definitions, in a source, declared by spaces);
   harnesses are packages (installed by ppm) that fulfil a contract (an adapter agm uses), shown
   by agm as a view, not a second catalog.
4. "chorus" is reserved for future use.
5. The workflow (the guard, skip, the reports and their timer, the skill, the trailer method) is
   revisited once agm lands: anfs-1cmao; it may well spread into existing tools and
   configurable policies.
6. Build it now: the CLI, then a ui plugin over RPC, and the SDK re-exported.

**Decided:** (the person, 2026-12-23) herdr first: herdr-core (`hc`) is agm's default session host, its adapter built first; tmux is the fallback (the person moves from tmux to herdr).

## Build (Claude, 2026-12-23)

Branches `agm`, not pushed, not merged: kernel ~/work/agm-kernel (d0ba18d, 9 commits),
extensions ~/work/agm-extensions (7ee1624, 5), runtime ~/work/agm-runtime (17d34c1, 1), sdk
~/work/agm-sdk (cc92333, 2). Nothing live was started, changed or resumed; no token spent.

**Phase 1, the model** (kernel, extensions)
- The catalog kind `agents/` (`agents/<name>/agent.yml`, `anfs catalog list agents`), its schema
  `~/.local/share/agm/agent.schema.yml` (description, harness, role, instructions, model, skills,
  mcp, wake, tools, toolkit, run always|event, session interactive|headless, where host,
  budget_usd).
- The harness contract: `meta.harness` and `~/.local/lib/agm.d/<pkg>/adapter` (interactive, turn,
  attach, mcp list, hooks check|sync). claude has an adapter (spend from its status line's
  `cost.total_cost_usd` in a session, `total_cost_usd` per headless turn); opencode and pi declare
  `meta.harness` only (no-adapter).
- The session host contract (`agm help hosts`): `meta.session_host {name, title, priority}` and
  `agm.d/<pkg>/session-host` (start with an env file, list, status running|idle|blocked|exited|
  unknown, deliver 0/75/1, attach, logs, stop, events optional), keyed by agm's id as a label.
  herdr-core (anfs/herdr, priority 20, the default by priority, not by name: the kernel names
  none) through `hc connect`, `terminal.run` env, `--if idle`, events with resync; tmux (anfs/tmux,
  10) on agm's own `tmux -L agm`, status unknown and blind delivery. `AGM_SESSION_HOST` overrides.
- space.yml `agents:` takes `agent:`, `run:`, `session:` (wsm's schema, anfsd's parser).
- `extensions/agents/coordinator` (claude, run always, interactive, budget 5).

**Phase 2, the CLI** (kernel `packages/agm`, `anfs tool validate agm` passing)
- `agm ls|show`, `harness ls|show`, `host ls`, `sync [-n]`, `check`, `up|down|status [space]`,
  `attach <space>/<role>`, `__exec` (anfsd's), and anfs agent's commands: `run ls|show|logs|stop`,
  `rules`, `match`, `unhandled`, `redispatch`, `pause`, `resume`, `paused`. `anfs-agent` removed;
  anfs inbox, anfs bus, wsm, docs, skills and tests moved to agm. wsm gained `mcp ls|sync`.
- sync reuses psm sync, wsm skill install, wsm mcp sync and the adapters' hooks; instructions are
  linked from `AGM_INSTRUCTIONS` (a file of the person's own is left, `replaced`).
- Claude Code attach: interactive is the session host's attach (herdr/tmux); headless has no
  running session, so `agm attach` stops it, runs `claude --resume <id>` here, and starts it again.
- Tests: agm.bats 16, runs.bats 19, wsm mcp.bats 5, anfsd inbox.bats 9 and bus.bats 25, anfs
  resolve 33, sources 33: all pass. layering: no new hits (its test 8 fails as on main: psm
  scope.bats, ppm anfs-upgrade.bats, a stale sources.sh entry); isolation.bats 9 and 10 fail on
  suites agm does not touch (scope.bats in anfs, pcm, ppm; tsm's).

**Phase 3, runtime** (anfsd `internal/resident`)
- anfsd reads `agm status --json` at start and SIGHUP, starts `agm __exec` (setsid, the run
  allow-list plus AGM_AGENT_DIR, ANFS_AS; never ANFS_RUN) only after `agm up`; backoff, crashed
  after 5 ends in 10 min, down, off (`ANFSD_AGENTS=off`, `dispatcher: none`), paused, budget (24 h
  of `spend.jsonl`, and residents count in the daily ceiling); adopts live agents on restart.
  Settings ANFSD_AGENTS, ANFSD_AGENTS_TICK, ANFSD_AGM (kernel anfsd.env). `go test ./...`, `go
  vet` clean; e2e.bats not run.

**Phase 4, the ui plugin** (kernel `packages/agm/ui`, routes all in `AgmUi::Paths`,
`packages/agm/ui/lib/paths.rb`): agents of a space (`/agents?space=`, `/agents/<space>/<role>`
with up and down), definitions, harnesses, hosts and drift under /admin, rail entries. Only agm's
RPC methods. plugin-test 20/20, RuboCop clean, a trial ui (a throwaway dev-image container) in
Playwright's headless shell 56/56. After r569a only `AGENT` changes (to `/agents/<role>`).

**Phase 5, the SDK**: schema and client regenerated (26 agm methods, wsm.mcp.*, anfs.agent.*
removed), rake 76 runs 0 failures, RuboCop clean; kernel's vendored SDK refreshed. The temp HOME
it was exported from: `/private/tmp/claude-501/s/890545998482/scratchpad/sdkhome.sh`.

**End to end** (macOS, temp HOME): `agm __exec` with a stub harness on the real tmux adapter
(private socket) and the real herdr-core adapter (scratch HC_SESSION, stopped after): started,
the start prompt and two wake batches delivered, nothing of the caller's env, TERM stopped the
session and released the lease. It found an env bug in both adapters' wrapper (fixed, 7ee1624).
anfsd's own supervision was proven with a fake agm (TestRunSupervisesAgents).

**Open** (the person's)
1. The organisation's default agents (a coordinator by policy, organization.yml) and whether agm
   up is ever automatic; ANFSD_AGENTS defaults on but nothing starts without `agm up`.
2. Agent lifecycle events (agent.started, agent.crashed ...) belong in the events registry.
3. `wsm new -i` asking which agents (the space-sections contract).
4. Which MCP servers a dispatched run gets (anfs-rlvxb); a resident gets its definition's `mcp:`.
5. `anfs bus status` has no agents row yet.
6. On Debian under systemd's default KillMode an anfsd restart kills its residents
   (KillMode=process or a unit per agent).
7. After r569a: the reserved-names line for `agents` (r569a's format); the plugin assumes `agents`
   and `harnesses` stay free as URL words.
8. anfs/anfs `spaces/space.yml`'s comments still say `anfs agent` (no worktree of it here).
9. Smoke (a) of anfs-zx2g6, real Claude Code reporting working/idle/blocked to herdr, is the live
   proof's.

**Debian VM step** (herdr and tmux): in a pmm debian-13 VM, `ppm install anfs/herdr anfs/tmux`,
`sudo loginctl enable-linger <user>`, `timeout 300 bats packages/herdr/tests/session-host.bats
</dev/null` (9) and `packages/tmux/tests/session-host.bats` (5); then `systemctl --user
list-units 'herdr*'` shows none left.

**The live proof** (the person, with Claude)
1. Review and merge the four `agm` branches; `anfs source update`; `ppm install anfs/agm`
   (anfsd, herdr, claude upgraded); install the runtime build.
2. `agm harness ls`, `agm host ls` (herdr-core current), `agm sync -n`, `agm sync`, `agm check`.
3. In the anfs space.yml: `agents: {coordinator: {agent: anfs/coordinator}}`; `agm ls`, `agm status`.
4. `agm resume` (dispatch is paused since 2026-12-16), then `agm up anfs`; `agm status anfs`
   running; `agm attach anfs/coordinator` joins the Claude Code session; `agm run logs
   anfs/coordinator -f` follows it.
5. An event the coordinator wakes on (e.g. `anfs report`), delivered when it is idle; the spend
   in `agm status`; `hc server stop` and back: agm resumes the conversation.
6. `agm down anfs`; `agm pause` if dispatch should stay paused.

## Coordinators per space: the organisation's policy (2026-12-23)

The person: torn on whether a space automatically gets a coordinator: each costs money, and a
small organisation may use spaces only to organise its documents. Leave it to the organisation's
policy; a child space with no coordinator gets its parent space's coordinator (the nearest
ancestor's, since spaces nest), not the default one. Found in the e2e run: `wsm new marketing`
gave anfs/marketing its own coordinator role by wsm's default (coordinator: absent = claude hooks,
a lease keyed by its own id), which nobody chose.

Claude (proposed, not decided):
1. The organisation sets the policy in its root space.yml, e.g. `coordinators: inherit` (the
   default: only spaces that ask get their own) or `coordinators: own` (every space).
2. A space overrides it: `coordinator: own | inherit | none` (none: no one coordinates; events wait
   in the inbox).
3. Inherit walks up to the nearest ancestor that has one (anfs/marketing/outreach: marketing's if
   it has one, else anfs's).
4. Every event keeps its own space: the ancestor's coordinator is told which space each event came
   from, and the event log still files it by that space's id.
5. Cost is visible: agm's budgets per coordinator; `agm status` shows which spaces each covers.
Open: must the root always have one (Claude: no; an organisation may run with none and read its
inbox)? wsm's default changes from "claude hooks" to the organisation's policy.

**Decided:** (the person, 2026-12-23) coordinators per space, points 1 to 5 as proposed above; the root need not have one: an organisation may set none everywhere. Built after agm merges and its live proof.

## Lifecycle hooks, declared in space.yml (2026-12-23)

**Decided:** (the person, 2026-12-23) hooks are declared, not coded:
1. space.yml's `agents: hooks:` is keyed by the lifecycle: `start` (session started: herdr's
   created/restarted; the harness injects the text), `idle` (turn ended), `waiting` (blocked on the
   person, with herdr's reason), `before-edit` (inside a turn: harness adapters only), `stop`
   (session finished). One vocabulary, agm's session-host contract built on herdr's events
   (anfs-zx2g6), plus the in-turn events agm's harness adapters translate; a harness that cannot
   support an event says so and `agm check` reports it.
2. Each hook is a list of actions from a small set: `read` (a file, or a tool's read command),
   `run` (read-grant commands only), `deliver`, `notify`, `guard`; with a size `limit` where it adds
   to the session. One shared runner checks grants and budgets.
3. Today's special cases become entries: the coordinator's `wake:` (idle: deliver), the guard
   (before-edit: guard), the session brief (start: read, e.g. CONTEXT.md, the latest report, the
   repos' state, the most recent active items; anfs-rcld0), cxm's trigger.
4. It cascades in five layers: the machine's defaults → the organisation → ancestor spaces → the
   space → the machine's overrides (all hooks off, one hook off, or a forced value, as
   AGM_GUARD_LEVEL), through the layers library (anfs-5pzvj); `show` names each value's layer. The
   same order for every cascade.
5. A pattern for every tool: a hook is an event plus a declared list of reads or actions (anfs-x11ls).
Example:
    agents:
      hooks:
        start: {read: [CONTEXT.md, {run: rsm latest}, {run: dsm list --recent 5 --state ready}], limit: 8k}
        idle: {deliver: wake}
        waiting: {notify: person}
        before-edit: {guard: block}
        stop: {run: [{run: cxm gather}]}

**Decided:** (the person, 2026-12-23, agm's open questions)
- Agent lifecycle events go in the events registry.
- `anfs bus status` gets an agents row.
- The Debian bug is fixed: systemd's default kill mode kills the agents when anfsd restarts.
Deferred until the person is back: `wsm new -i` asking which agents a space runs, and which MCP
servers a dispatched run gets.

## Lifecycle hooks: built (Claude, 2026-12-23)

Kernel 4acc49c and its follow-up (lib/agm/hooks.sh, `agm help hooks`), extensions (anfs/claude
0.6.0, anfs/opencode 0.5.0, anfs/pi 0.4.0), runtime (`agents.hooks` is no role).

- The shape is the decided one: `agents.hooks.<event>` is a map of actions, or `off`. The guard is
  `before-edit: {guard: block}`, or `{guard: {level: block, except: [events]}}` for its except
  list. `before-edit` takes only `guard`, and `guard` goes only in `before-edit`. `run` takes a
  command or a list of them; `read` takes files (relative to the space's directory) and
  `{run: <command>}`.
- The five layers:
  - the machine's defaults: agm's shipped `~/.config/agm/hooks.yml`, then the machine's own
    `hooks.local.yml`;
  - the organisation;
  - each ancestor;
  - the space;
  - the machine's overrides: `hooks.override.yml`, `AGM_HOOKS=off`, `AGM_HOOKS_OFF="<event> ..."`,
    and `AGM_GUARD_LEVEL`.

  A list overrides the one below it. The guard's `except` is the one union. `agm hook show
  <space>` names each value's layer.
- The machine default for `start` (cxm, anfs-rcld0) is `{read: [CONTEXT.md, {run: cxm show
  --json}], limit: 8k}`. A space that declares its own `start.read` replaces that list.
- `wsm migrate` moves the old top-level `guard:` into `agents.hooks.before-edit.guard`, and
  `wsm validate` warns about the old key. `chorus` read the old key, so the person ran `wsm migrate`
  after `agm sync` (the cutover).

### The runner's interface (for cxm and every other caller)

One command; nothing else runs a hook:

    agm hook run <event> [--space S | --dir D] [--json] [-- <path>]

- The space is `--space`, else the deepest installed space holding `--dir` (or the current
  directory). In no space, the answer is empty and the exit is 0.
- The actions run from the space's directory. Read grant.
- `--json` returns:

      {event, space, dir, decision, reason, text,
       actions: [{action, from, status, detail}]}

  - `decision` is `deny` (before-edit's guard blocks; exit 1), `note` (text for the agent), or
    `none`.
  - `text` is what the event adds to the session: `read`'s output, capped at the event's `limit`
    (default `AGM_HOOK_LIMIT`, 8k).
  - Each action's `status` is one of `ok`, `refused`, `failed`, `truncated`, `unsupported` or
    `off`. `from` is the layer that stated the action.
- Without `--json`, the command prints the text.
- `run`, and `read`'s `{run:}`, run only an anfs tool's command whose `<tool> __grant <words>` is
  `read`. Anything else is refused, and the refusal is recorded as the action's status. The
  event's runs share `AGM_HOOK_TIMEOUT` seconds (default 10).
- `deliver` and `notify` are recorded as `unsupported`: the runner does not run them. They belong
  to the harness adapter (the coordinator's wake) and to the session host.
- A harness lists the events its adapter runs in `meta.harness.hooks.events`: Claude Code has
  start and before-edit; opencode and pi have before-edit. `agm check` reports any declared event
  a harness cannot run, as `unsupported`; this does not fail the check.
- For cxm:
  - `stop: {run: [cxm gather]}` is refused, because `cxm gather` takes the write grant. Gathering
    stays with anfsd's schedule (`cxm gather --due`).
  - To make a `stop` or scheduled entry write, the runner needs a grant of its own. That is the
    person's call, not built.
  - The runner is the place to add one: a scheduled entry is `agm hook run <event>` called by
    anfsd's schedule.

## Session names and labels in herdr-core (2026-12-23)

**Decided:** (the person, 2026-12-23; Claude's refinements agreed in the same exchange as asked)
1. One herdr-core session for everything anfs runs: `HC_SESSION=anfs`.
2. A terminal's name comes from its space: the space's name in wsm (its path under
   WSM_SPACES_HOME: org, then the space's path), slashes to hyphens: anfs/marketing →
   `anfs-marketing`. agm asks wsm (the scope library) for the space, never computes from paths or
   assumes ~/spaces, so moving WSM_SPACES_HOME breaks nothing.
3. The coordinator takes the bare name; another agent with a role in space.yml gets the role as
   suffix (`anfs-marketing-writer`); an ad-hoc session with no role gets the lowest free number
   (`-1`, `-2`), reused once that terminal ends.
4. Labels: `org` (the first segment), `space` (the rest of the path), `harness`, `agent` (the
   definition, when one), `role` (when one).
5. herdr's 32-character limit: shorten the middle and add a short hash; labels carry the full
   values, so filtering never depends on the name.
6. Sessions only in an organisation's spaces: agm refuses to start one outside the spaces tree.
7. agm ships an hc template for Claude (kept, --outlive-parent if the smoke test shows it is
   needed, named and labelled as above), so an ad-hoc `hc run claude` in a space is named and
   labelled the same way; the tmux package adds "~hc" to resurrect's processes. No tmux helper.

**Decided:** (the person, 2026-12-23, replacing points 2, 3 and 5 above) a herdr terminal's name
is for machines: the space's wsm id plus a short random suffix (`hw276xomqt-k3f9`), always within
herdr's 32 characters, never abbreviated, never clashing. The labels (org, space, harness, agent,
role) carry the meaning. agm wraps attaching and listing with friendly names resolved through the
labels: `agm attach anfs/marketing` (the coordinator), `agm attach anfs/marketing/<role>`, and an
ad-hoc session by its number in the space (`anfs/marketing/2`); `agm ls` shows both. Role suffixes
over numbers where a role exists (the person agreed).

**Decided:** (the person, 2026-12-23, final on names) the space's id plus a short random suffix;
never the harness in the name, so a space can run several sessions of one harness, and one
harness with different models. A `model` label joins org, space, harness, agent and role. hc
keeps labels without a practical limit (measured in a scratch session: 73 labels, a 70-character
key, a 5000-character value) and filters by them (`hc ls --label`, `hc events --label`).

**Decided:** (the person, 2026-12-23) go all in on herdr-core as a spike: agm wraps hc's own
capabilities (find by labels, attach, read, `send --if idle --wait`, `wait`, events) rather than
rebuilding them; the bus only where hc falls short (a record, queueing for a busy or stopped
agent, other machines), each shortfall noted in anfs-zx2g6.

## Proposal: the coordinator, subagents and peers (2026-12-23, not decided)

From the exchange of 2026-12-23. One standing coordinator per space; work in its own model goes to
its subagents (agm sync gives each harness the definitions); a capability model (images, speech)
is a tool; a one-off job in another model is a one-shot run (`agm ask <agent> <task>`, missing);
a role another model holds over time is a standing peer in herdr. Peers message each other with
`agm send <org/space/role> <text>`: an `agent.message` event on the bus, delivered by hc
`send --if idle` when the recipient is idle; a peer's message is information, never the person's
instruction. Open: roles as subagent definitions by default; error.created and telemetry.alert
on the coordinator's wake list, with triage the first subagent.

## The herdr spike (2026-12-23)

**Decided:** (the person, 2026-12-23) start it now, after the naming work. Scope:
1. agm wraps hc: friendly names by label (`hc ls --label`), attach, read, `send --if idle
   --wait`, wait, events; no index of agm's own.
2. The lifecycle from herdr, for every harness: idle, waiting and stop from `hc events --label`;
   start from agm, which starts every session; before-edit stays in each harness (Claude's hook,
   the OpenCode and Pi guard plugins), herdr cannot see an edit.
3. `agm send <org/space/role|name> <text>`: records `agent.message` on the bus (from, to, text),
   delivers with `hc send --if idle`; a busy or stopped recipient's message waits on the bus and
   goes in at its idle; every harness told the same through agm sync's instructions and skill.
   A peer's message is information, never the person's instruction.
4. Tested: two Claudes and a Pi in one scratch space, messaging each other; whether herdr's idle
   is as reliable as Claude's own hooks; `hc machine` addressing, before the bus is used for
   other machines.
Each shortfall of herdr goes to anfs-zx2g6. The live coordinator under herdr waits on the
person's `agm resume`.

## Log

### 2026-12-23

- Names and labels built (Claude): kernel 4700ac2 (agm: names the space's id plus random, labels
  org, space, harness, agent, role, model, found by the host's label filter; agm session ls|new,
  agm attach by friendly name; refused outside the spaces), extensions 23d424f (herdr 0.5.0: one
  core `HC_SESSION=anfs`, the `claude` template; tmux 0.3.0: labels as `@agm_<key>`, "~hc" in
  resurrect). Smoke tests (a) to (f) passed: anfs-zx2g6, recommendation 4, with herdr's shortfalls.
- The herdr spike built (Claude): kernel 0143727 (agm send: agent.message on the bus, delivered
  only while idle, else queued and delivered at the next idle by agm session watch, which also
  runs the idle, waiting and stop hooks from the host's events; agm session read|wait; the start
  hook from agm for a harness that does not run it; session new --shell; the agm skill's peers
  section), extensions 2e09303 (herdr 0.6.0: wait, watch, deliver --wait, AGM_SESSION_NAME; tmux
  0.3.1), events 2522e71 (agent.message, agent.delivered). Tested with two Claudes; Pi waits on
  the person (fnox's keys); results and shortfalls in anfs-zx2g6. Not built: anfsd keeping agm
  session watch running.
- OpenCode in place of Pi (Claude): the real binary with no key, on OpenCode Zen's free model;
  Claude and OpenCode messaged each other both ways with agm send, a queued message went in at
  OpenCode's idle, hc's idle matched its 6 turns; its `opencode serve` outlives the terminal
  (anfs-zx2g6, shortfall 12).
- Shortfall 12 fixed (Claude): kernel 07bee73, agm 0.51.0-dev.10: agm session stop, and every
  session end, ends what the session started, found by AGM_SESSION_NAME (anfs-zx2g6).
- anfs-k61py's two answers built (Claude): anfsd keeps agm session watch running (runtime 2c2da14,
  kernel eef4a9f: ANFSD_WATCH, anfs bus status's session watch row, one watch a machine; the herdr
  host's watch never starts a stopped core), checked live: a bare hc kill swept a daemon; agm's tmux
  session host removed (extensions 734e916; tmux.conf untouched).
- Debian (anfs-zx2g6 recommendation 5, Claude): herdr and agm proved in a pmm debian-13 VM with
  OpenCode's free model, every smoke test yes; fixed on the way: kernel 57bd940 and 0788baa (agm
  0.51.0-dev.12: adapters in the package root, agm check's session host row, a quiet sweep),
  extensions d8f2344 (herdr 0.7.0: the linger check), homebrew-tap 1336444 (stm in the formula).
