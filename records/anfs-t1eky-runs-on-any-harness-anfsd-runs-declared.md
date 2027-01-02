---
type: item
id: anfs-t1eky
title: "Runs on any harness: anfsd runs declared work; agm pairs each harness's adapter with herdr's host"
kind: plan
unit_id: 4oxn1ouk65
refs: [anfs-6g8un, anfs-1e99h, anfs-umsto, anfs-zx2g6, anfs-1msga]
created_at: "2026-12-24T12:23:52+08:00"
generated: {by: claude-code, at: "2026-12-24T12:23:26+08:00"}
state: ready
blocked_by_ids: [anfs-1e99h]
name: hockey
---

# Runs on any harness: anfsd runs declared work; agm pairs each harness's adapter with herdr's host

The person's question (2026-12-25) on anfs-6g8un question 5 (item 13, and item 14 with it): can
herdr carry how anfsd runs agents across harnesses, or what is its role? Under the principle
decided the same day (anfs-1e99h): anfsd knows no tool; it runs declared work. The two answers
offered there: (a) an adapter command per harness package (run, resume, sign-in status; one
output shape), or (b) a declaration only (argv templates, output-reading rules).

Read 2026-12-24 (nothing started, nothing changed): `hc 0.1.23` on this Mac (its core 0.1.23 and
`hc schema`, the OpenRPC of protocol generation 1), `hc --help`, `hc <command> --help`, `hc
--skill`; herdr-core's README, CHANGELOG (latest 0.1.23, 2026-12-01), docs/security.md,
docs/machines.md, docs/commands.md and schema/README.md on GitHub (master); herdr's (the TUI)
README, CHANGELOG (0.9.5, 2026-10-14) and herdr.dev's socket-API and agents pages (`herdr` is not
installed here). Also records/sn52t8b51p-herdr-eval.md (2026-12-11; its chorus parts are history), anfs-zx2g6,
anfs-1msga, anfs-b5z1z, anfs-koe9, anfs-umsto, agm's `help hosts` and `help harnesses`, the
adapters in `~/.local/lib/agm.d/` (claude, opencode, pi, herdr) and runtime's
`go/internal/harness`, `resident`, `sessionwatch`. The requirement-by-requirement table is the
research attachment.

## What herdr is for this

herdr-core runs programs in terminals that outlive their caller; it "does not guess from screen
text or recognize agent brands". Everything it knows about an agent is what the program reports
(OSC 7501: idle, working, done, blocked with a kind, error) and what a process does (live,
finished, exit code, signal, reason). So it is harness-neutral by design, which is what the
principle wants, and for the same reason it cannot know anything harness-specific.

What it does well, for every harness at once: start a program unattended in a directory with an
environment (`terminal.run`: argv, cwd, env, labels), its end and exit (`finished`: exit_code,
signal, reason), stop (`terminal.kill`), its screen and history (`terminal.read`), the person
watching or taking over (`terminal.attach`, `observe`), state for the harnesses that report it
(Claude Code, OpenCode and Pi do, interactively), events (`events.subscribe`), other machines over
SSH (`on`, `machine.add`). What it does not do at all: build the run's command line, confine a run
(tools, read and write paths, the sandbox, denied commands), usage and cost, a harness's session id
for resume (only OSC 7577, terminal-loss recovery, which Claude Code does not send), sign-in
status, a structured transcript. Its socket has no authentication: anything running as the person
can run commands, edit files and type into any agent through it.

So herdr cannot replace the per-harness adapter: the parts that make anfsd's harness code
harness-specific (claude.go's settings and sandbox, usage.go's stream-json, the summary, `--bare`,
`--max-budget-usd`) are exactly what herdr leaves to the program. It can replace anfsd's own
process handling for a run, and adds watching, stepping in and (later) other machines.

## Where herdr sits

agm already has both halves, built for long-running agents (anfs-1msga): a harness adapter per
harness package (`~/.local/lib/agm.d/<package>/adapter`: interactive, turn, attach, its spend in
spend.jsonl) and a session host per host package (`agm.d/herdr/session-host`: start, list,
status, deliver, attach, logs, stop, wait, watch). anfsd already runs long-running agents only as
`agm __exec <space>/<role>`, knowing neither the harness nor the host. Dispatched runs are the
part that still goes the old way: anfsd builds each harness's argv itself and runs it as its own
child.

The shape recommended: dispatched runs go the same way.

```
anfsd (runtime): the run's spec, the guards, run.* events; runs the declared command
  -> agm (kernel): the run's command: pairs the harness adapter with the session host
       -> harness package's adapter (extensions): argv, confinement, usage, summary, resume, sign-in
       -> session host (extensions/herdr; or agm's own plain process): the process, state, end, attach
```

- anfsd writes the run's spec (`run.json` in the run's directory: prompt, model, the harness as an
  opaque word, tools, the read and write paths, the denied commands from `Denied`, the secrets, the
  budget, the timeout, the directory) and runs the command declared for a dispatched run (under
  anfs-1e99h, a declaration agm's package makes; anfsd reads it with the other declarations and
  never names agm). It keeps what is not a harness's: the timeout (it ends the command), the
  budget and the daily ceiling (from the run's usage file), pause and the breaker, the run's
  record and its `run.*` events. The harness-neutral policy (`Never`, `Denied`, `Secrets`,
  `ProtectedWrite`) stays in anfsd, as the spec's content; the per-harness files go.
- agm's run command (`agm run __exec <run.json>`, beside `agm __exec`) asks the harness's adapter
  for the program, starts it on the session host with the spec's environment, waits for its end,
  asks the adapter for the usage and the summary, writes them to the run's directory (usage.json:
  model, input_tokens, output_tokens, cost_usd, the fields anfs-io/events' "Run usage" already
  names) and exits with the harness's exit code. Ended by anfsd, it stops the session.
- Each harness package's adapter gains the verbs runs need: `run <run.json>` (the argv, the
  environment and the files: the package's own translation of the access rules, today's claude.go,
  opencode.go, pi.go, antigravity.go), `usage` and `summary` (its output read), `render` (`agm run
  logs`), `login status|start|finish` (item 14, anfs-umsto), and capabilities in its meta (limits
  tools, budget, sandbox, a read/write split) in place of `LimitsTools`.
- herdr's session host stays harness-blind. It supplies state across harnesses, the end and the
  exit, stopping, the screen, and the person's way in (`agm attach`, the Herdr app, later the
  phone); the harness package supplies only what herdr cannot (the command, confinement, usage,
  cost, resume, sign-in). Sign-in uses it too: `login start` runs `claude auth login` in a session
  the ui reads and sends the code to (anfs-umsto step 4).

Against (a) as item 13 wrote it (`~/.local/lib/anfsd.d/<package>/harness`, called by anfsd): the
same per-package code, but a second adapter beside agm's for the same harness, anfsd still owning
the process, and no watching or stepping in. This shape is (a) with agm's adapter as the one
adapter, and anfsd one level further from the harness. Against (b): a declaration cannot say
claude's confinement (a generated settings file with per-path rules, the sandbox, the MCP config)
without a template language of anfsd's, which would make anfsd know a harness's shape after all;
herdr does not rescue it (state yes, command and usage no). Declarations stay for what is data:
capabilities, `meta.agent.actor_env` (decided on anfs-6g8un question 3). Herdr alone (no adapter):
no, for the gaps above; and hc's own manual says never to run an agent in a print mode, which is
how anfsd's runs are budgeted today.

## Security, before a run goes through herdr

- A confined run in an hc terminal can reach the core: the session host keeps `HC_*` in the
  program's environment, and `machine.exec`, `terminal.run` and `file.*` on that socket run as the
  person, outside the run's sandbox. Today's runs (anfsd's direct children) have no such way out.
  So a run gets no `HC_*`, the core's socket and state directories join the run's secrets (claude
  denies them; harnesses that cannot deny a read keep today's recorded gap), and `hc` joins
  `Never`.
- Anything running as the person can type into a run (`terminal.send`, `keys`, `--force` past
  blocked): the same boundary as a run's pid and out.log today, not under anfs's approvals.
- The core's state directory keeps screens and history unencrypted: a run's output with a secret
  in it stays there until the terminal is removed (agm stops and removes it).

## Stability and pinning

herdr-core is 0.1.x, about weekly (14 releases from 2026-10-23 to 2026-12-01), protocol
generation 1, and "the API only grows" within a generation (a test of theirs fails on a removed
method, parameter or field); the session host checks the generation at `hello`. anfs/herdr pins a
minimum (`HERDR_CORE_MIN=0.1.23`), not an exact version: `hc update` and the app move it forward.
That is enough for a session host, and anfsd's correctness never depends on it: with agm's own
plain-process host a host without herdr runs work as today.

## Plan

1. runtime: anfsd writes `run.json`, runs the declared command, reads `usage.json`; deletes the
   per-harness files of `internal/harness` (claude, opencode, pi, antigravity, usage's parsing,
   the golden files), `space.go`'s harness ids and binaries, `env.go`'s credential variables,
   `ClaudeBare`; tests with a fake declared command. Its `.layering-allow` lines go. A release
   (core/anfsd's pin); its push is the person's.
2. kernel agm: `agm run __exec`; the harness contract (`agm help harnesses`) gains run, usage,
   summary, render, login and the capabilities; the session-host contract gains the exit code and
   a run's environment (no `HC_*`); a plain-process host (priority 0), so runs never need herdr;
   `agm run logs` through the host and the adapter's render. core/anfsd's `ANFSD_CLAUDE_BARE` and
   the bash side's harness names go (anfs-6g8un item 12).
3. extensions, each harness package: the verbs, ported from runtime's Go with its tests (claude
   first; opencode and pi; antigravity gets an adapter or its runs stop).
4. extensions herdr: the exit code in `status`; a run's environment without `HC_*`; the socket's
   and state's directories said for the run's secrets.
5. anfs-umsto (item 14) on the adapter's `login` verb, its terminal on the session host.
6. Later, its own item: runs on another machine (`hc run --on`), which needs the job's worktree,
   the run's directory and a signed-in harness there.

Asked (answered below):

1. The shape: anfsd runs a declared command for a dispatched run, agm's run command pairs the
   harness package's adapter (agm's existing one, extended) with the session host, and there is
   no separate anfsd adapter: yes? A yes replaces anfs-6g8un item 13's `anfsd.d/<package>/harness`
   with this plan and answers its question 5; runtime's `internal/harness` per-harness code moves
   to the harness packages' agm adapters.
2. The command for a dispatched run is declared by agm's package and read by anfsd with the other
   declarations (anfs-1e99h), so anfsd never names agm; long-running agents' `agm __exec` (today
   `ANFSD_AGM`) is declared the same way: yes? A yes puts this after anfs-1e99h's design and
   removes anfsd's last tool name.
3. Dispatched runs run headless (the harness's print mode) in a session-host terminal: the person
   watches live (`agm attach`, the Herdr app) and steps in by resuming the conversation after it
   ends or is stopped, not by typing into a running headless run: yes? A yes keeps the budgets as
   they are (the harness's `--max-budget-usd` and anfsd's ceiling); interactive, steerable runs
   become a later item.
4. Before any run goes through herdr, a run gets no `HC_*`, herdr-core's socket and state
   directories are among its secrets, and `hc` joins `Never`: yes? A yes makes plan step 4 a
   precondition of step 2's herdr path, closing a sandbox escape that runs through hc would
   otherwise have.
5. agm gets a plain-process session host of its own (priority 0) beside herdr's (20), so a host
   without herdr runs dispatched work as today: yes? A yes means herdr is the way runs are watched,
   never a dependency of running them.
6. Remote runs (`hc run --on`) are a later item of their own, not this plan: yes? A yes keeps this
   plan to one machine.

**Decided:** (the person, 2026-12-25) questions 1, 2, 3, 5 and 6 as recommended: anfsd runs a declared command for a dispatched run, agm's run command pairing the harness package's adapter (extended with run, usage, summary, render and login, moved from runtime's `internal/harness`) with the session host, no anfsd adapter; that command declared by agm's package and read by anfsd with the other declarations (after anfs-1e99h); dispatched runs headless in a session-host terminal, watched live, stepped into by resuming; a plain-process session host beside herdr's, so herdr is how runs are watched, never needed to run them; remote runs a later item. This answers anfs-6g8un question 5. Question 4 (the sandbox and herdr-core's socket) is deferred until this is implemented: anfs-97sld; until it is settled, dispatched runs use the plain-process host.

## Log

### 2026-12-24

- Research on plugins in herdr ([anfs-t1eky-herdr-plugins.research.md](anfs-t1eky-herdr-plugins.research.md), claude-code): herdr-core has no plugin system (labels, documents, events, templates only); the Herdr app has JS mods; FirstMate ships a backend, not a plugin (the community's Captain's Deck and two app mods are). Recommended: `herdr.space`/`herdr.tab` labels on agm's sessions, then an anfs mod calling only anfs's commands; `~/.config/herdr-app/`, `~/.config/herdr/` and herdr-core's templates join anfs-97sld's list. Nothing decided.
