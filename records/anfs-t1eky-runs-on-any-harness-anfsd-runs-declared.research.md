---
type: document
kind: research
created_at: "2026-12-24T12:23:52+08:00"
description: "herdr-core does a run's lifecycle, state, exit, stop, screen, attach and remote for every harness; not usage, cost, sign-in, confinement or resume ids"
generated: {by: claude-code, at: "2026-12-24T12:23:29+08:00"}
---

# Research: Runs on any harness: anfsd runs declared work; agm pairs each harness's adapter with herdr's host

For [anfs-t1eky](anfs-t1eky-runs-on-any-harness-anfsd-runs-declared.md).
## herdr-core's API against a dispatched run's needs

Read 2026-12-24: `hc 0.1.23` on this Mac (core 0.1.23, `hc schema`: OpenRPC "herdr-core" 0.1.23,
protocol generation 1), `hc --help`, `hc <command> --help`, `hc --skill`; on GitHub (master)
herdr-core's README, CHANGELOG.md (latest 0.1.23, 2026-12-01), docs/security.md,
docs/machines.md, docs/commands.md, schema/README.md; herdr's README and CHANGELOG.md (0.9.5,
2026-10-14), herdr.dev/tui/docs/socket-api and /agents. Not read: herdr-core's docs/templates.md
and docs/via/, herdr's security and integrations pages. Nothing was started.

Does: herdr-core does it. Partly: with a gap said. Not: nothing in herdr-core; who supplies it in
the recommended shape is the last column.

| Need | herdr-core | Method, field | The gap; who supplies it |
| --- | --- | --- | --- |
| Start unattended, with a prompt, in a directory and an environment | Does | `terminal.run {argv, line, cwd, env, labels, name, outlive_parent, no_parent, no_notify, size}`; CLI `hc run --bg --name --cwd --label` (the CLI has no `--env`: the API's `env` sets variables over the core's, which are the login shell's). A prompt is the program's argument, or a template's first message (`first_message.sent`) | The core's base environment is the login shell's, not the caller's: agm's session host already wraps with `--env-file` (a fixed `sh` unsets the rest but `TERM*`, `COLORTERM`, `HC_*`). The argv itself (the prompt, the model, the flags) is the harness adapter's |
| Resume a session | Partly | `run --keep` / `terminal.keep`: after terminal loss, the program's OSC 7577 resume command, else a shell. No harness session id, no resume method | Claude Code sends no 7577 (pi does). The conversation id and `--resume <id>` are the harness adapter's (agm's claude adapter keeps `AGM_AGENT_DIR/session`) |
| State: working, blocked, done, idle | Does, when the program reports it | `Terminal.status` (OSC 7501 root record: idle, working, done, blocked, error), `status_ms`, `turn`, `records`, `reported`; `Status.kind` permission, question or auth when blocked; `terminal.wait` | "Does not guess from screen text or recognize agent brands": a program that never reports has none. Claude Code, OpenCode and Pi report it interactively (anfs/herdr's README); whether their print modes do is not documented (hc's manual: never run agents in a print mode). A headless run's progress stays the harness's output |
| When it ended, its exit | Does | `Terminal.state` live/finished, `exit_code`, `signal`, `finished_ms`, `reason` (exited, killed, server_stop, host_shutdown, signaled, holder_lost, stopped_by_restart); the `finished` event; `terminal.wait` returns `exit_code` | agm's session-host `status` says `exited` without the code: add it |
| Usage and cost (tokens, money) for budgets | Not | none in the schema or the docs | The harness adapter (`usage`: claude's stream-json result, total_cost_usd and modelUsage; an interactive session's status line into spend.jsonl, as agm's claude adapter does) |
| Stop it | Does | `terminal.kill` (hangup, terminate, kill; returns what was observed), `terminal.interrupt` (the stop key, never escalates), `terminal.rm` | On Unix, deliberately detached children of the program can survive (the manual) |
| Its log or transcript | Partly | `terminal.read {lines}` (screen plus history as text, live or finished), `attach --history`; screens and history kept in `~/.local/state/herdr-core/<session>/` | A screen, not a structured transcript: wrapped, escape-stripped, and while working only the screen. The harness's own output file (out.log) and transcript stay the harness adapter's |
| Sign-in status | Not | (`machine login` is SSH's, not a harness's) | The harness adapter's `login status|start|finish` (anfs-umsto); herdr hosts the interactive `claude auth login` the ui reads and sends to |
| On another machine | Does | `terminal.run {on}`, `hc run --on <m>`; `machine.add {target, via, name}` over SSH (`--install` copies hc there), `machine.list`, `machine.connect`; addresses `machine/t7`; `machine.exec`, `file.*` with `on` | The job's worktree, the run's directory and a signed-in harness must be on that machine: a later item. Linux needs linger (anfs/linger) |
| The person watching or stepping in | Does | `terminal.attach {observe, history}` on a framed connection, `hc attach [--observe]` (Ctrl+\ detaches), the Herdr app; `terminal.send {if: idle}`, held while the person has a draft (`draft_wait`, 60 s), refused when blocked unless `force` | A headless run takes no input: stepping in is resuming the conversation afterwards (the adapter's `attach`) |
| Events | Does, live only | `events.subscribe {labels, terminal, children_of}`: a snapshot, then created, lost, restarted, keep, finished, removed, status, turn, title, labels; heartbeat every 15 s; `missed` plus a fresh snapshot | Not durable: anfs's event log stays the record (agm session watch already turns these into lifecycle events) |
| Security: the socket's authentication | Not | Unix socket (`$XDG_RUNTIME_DIR/herdr-core/<session>.sock`; on macOS under `~/.local/state/herdr-core/`), directories made 0700 (existing ones not fixed); no password, token or per-client check; `HC_SESSION` is not a boundary | Anyone connecting can run commands (`machine.exec`, `terminal.run`), read and write files (`file.*`) and type into any terminal. A run inside a terminal inherits `HC_*`: a sandbox escape unless removed (the item's question 4) |
| Anything local can type into an agent | Yes (a risk) | `terminal.send`, `terminal.keys`; `blocked` is "not an access boundary", `force` sends anyway | Same user boundary as today; outside anfs's approvals |
| Stability and pinning | Partly | 0.1.N, weekly-ish (0.1.10 on 2026-10-23 to 0.1.23 on 2026-12-01); API "preview, protocol generation 1"; "the API only grows" (their test fails on removed methods, params or fields, new required inputs); `released.openrpc.json` per release; errors carry a stable `data.kind`; `hello {generation}` | Only a minimum can be pinned (`hc update --version X` is "at least X"; the app updates it): anfs/herdr's `HERDR_CORE_MIN=0.1.23`; the session host refuses another generation |
| A harness declared to it | Not in hc | templates (`~/.config/herdr-core/templates/<name>.md`: command, description, a first message) only; herdr (the TUI) has `pane.report_agent` and `~/.config/herdr/agent-detection/<agent>.toml` | Nothing to declare: status is the program's own report |

## herdr (the TUI), for completeness

Not the target (records/o4o7nbggje-herdr-tui.md): its own server, not on herdr-core; newline JSON on
`~/.config/herdr/herdr.sock`; `agent.list|get|read|prompt|wait|start|send_keys`,
`pane.report_agent`, `events.subscribe`; agent state read from the screen, or hooks its
`integration install` writes into each harness. Its agents are invisible to herdr-core and the
Herdr app.
