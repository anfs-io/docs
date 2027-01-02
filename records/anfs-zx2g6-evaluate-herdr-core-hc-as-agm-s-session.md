---
type: item
id: anfs-zx2g6
title: "Evaluate herdr-core (hc) as agm's session-host adapter: the contract against tmux and herdr"
kind: idea
state: draft
tags: [christmas-2026]
name: geode
created_at: "2026-12-23T05:03:48+08:00"
generated: {by: claude-code, at: "2026-12-23T05:02:48+08:00"}
---

# Evaluate herdr-core (hc) as agm's session-host adapter: the contract against tmux and herdr

The person, 2026-12-23: agm (anfs-1msga) needs a "session host" contract, with an adapter per
host; tmux now (old school), herdr the way forward, designed from AI-first principles for managing
agents. This evaluates herdr against the contract, beside anfs's tmux package. Earlier work:
records/sn52t8b51p-herdr-eval.md (2026-12-11), records/o4o7nbggje-herdr-tui.md, and anfs-koe9's log (herdr-core and the app
installed and smoke-tested on the laptop, 2026-12-12). Read from herdr's repos at 2026-12-23
(herdr-core main of 2026-12-22, its OpenRPC schema 0.1.23); nothing was run.

## Which herdr

- herdr-core (`hc`): the headless runtime, "core draws nothing". Its own terminal server (a core
  plus holder processes that own the PTYs, Ghostty's VT parser vendored); not tmux, no tmux
  inside. This is the one an adapter targets: anfsd starts terminals in it, and the Herdr desktop
  app (anfs/herdr-app) and the phone show the same terminals. Already packaged: anfs/herdr 0.3.0
  (vendor installer, a minimum pin `HERDR_CORE_MIN=0.1.23`, `upgrade_check`/`upgrade`), installed
  on this Mac (`~/.local/bin/hc`).
- herdr (the TUI, 0.9.5): its own server too (not tmux, not yet on herdr-core), with tmux-style
  prefix keys, a socket API and screen-based status. Its agents are invisible to herdr-core and the
  app. Not the adapter's target; records/o4o7nbggje-herdr-tui.md stays optional.

## The contract, operation by operation

| Operation | tmux (anfs/tmux 0.1.3) | herdr-core | Gap |
| --- | --- | --- | --- |
| Start, detached, named, with command, cwd, env | `tmux new-session -d -s <name> -c <cwd> -e K=V -- <cmd>` | `terminal.run {name, argv, cwd, env, labels, keep}` on the socket; CLI `hc run --bg --name <name> --cwd <cwd> --label agm.space=<s> -- <cmd>` | The CLI has no `--env` (only `hc exec` has); use the API or `env K=V <cmd>`. The core's base environment is the login shell's, never the caller's (0.1.23), so anfsd must pass every variable it needs. Names: 1-32 of `a-z 0-9 - _`, unique among live terminals only |
| List (name, state) | `tmux ls -F '#{session_name} #{session_attached}'`; `#{pane_dead}`, `#{pane_current_command}` | `hc ls --json [--all] [--label k=v]` (`terminal.list`): address, name, labels, cwd, argv, state, exit code, status | None; labels filter agm's own terminals |
| Attach | `tmux attach -t <name>` | `hc attach <name>` (Ctrl+\ detaches), `--observe` to watch only; or the Herdr app, or the phone | None; more ways in than tmux |
| Deliver input to a running session | `tmux send-keys -t <name> -l '<text>'` then `Enter`, blind | `hc send <name> '<text>' --if idle` (`terminal.send`): pasted then Enter, held while the person has an unfinished draft (up to `draft_wait`, 60 s), refused when blocked (`--force` overrides), `--wait` for the turn it started | None. Better: harness-neutral, so the per-harness wake hook (Claude's async hook today) is no longer needed |
| Stop | `tmux kill-session -t <name>` | `hc kill <name>` (hangup, terminate, kill; reports what happened), then `hc rm <name>`; `hc interrupt` presses the stop key | None |
| Status: running, idle, waiting on the person, exited | Not known. Inferred from hooks (`pane-died`, `alert-silence`), `capture-pane` scraping, or the harness's own hooks | `hc get <name> --json`: `state` live/finished with `exit_code`; `status.state` working, idle, done, blocked, error, as the program reports it through OSC 7501, with `kind` permission, question or auth when blocked | hc never infers: a harness that does not emit OSC 7501 has no status. pi tested; Claude Code and opencode shown in the app (anfs-koe9's smoke test), not yet checked headless. `done` (turn ended, not yet seen) has no place in the contract |
| Events on a change | Control mode (`tmux -C`: `%sessions-changed`, `%exit`, `%output`) or `set-hook`; no agent state | `hc events --json --label agm.space=<s>` (`events.subscribe`): a snapshot, then ordered `created lost restarted finished removed status turn title labels` events with `seq`, a heartbeat every 15 s, `missed` plus a fresh snapshot when the subscriber falls behind | Not durable: changes while disconnected are not replayed; agm reconciles from the snapshot |
| Survive the host's restart | tmux server dies, sessions with it | The core restarts and updates with programs running (holders); after a reboot or `hc server stop`, a `--keep` terminal comes back as a shell in its folder, or as its program if the program sent OSC 7577 (pi does; Claude Code does not) | agm restarts the agent itself (e.g. `claude --continue`) on `restarted`/`lost` |
| macOS and Debian | brew, apt | Static Linux builds and macOS (x86_64, aarch64). Starts on demand: launchd one-shot on macOS, `systemd-run --user` on Linux; a server needs `loginctl enable-linger` | Debian not yet exercised by anfs/herdr (its README: "later") |

Beyond the contract, herdr-core also has: reading a screen without attaching (`hc read <t>
--lines N`), `hc wait` (until a turn ends, or `--output X`), labels, parent and child agents with
notes to the parent, templates (a command and a role), remote machines over SSH (`hc run --on
<machine>`, one list across machines), small versioned JSON documents (`doc.get`/`doc.set`), and
an OpenRPC schema (`hc schema`) whose API "only grows" within a protocol generation. The app adds
the sidebar of agents with their state, and desktop notifications.

## Can the adapter be seamless

Yes, for every operation, and with less adapter code than tmux: status, safe input and events are
the host's, not agm's. Three things are not seamless and belong in the contract:

1. Status is the harness's to report. A harness without OSC 7501 shows "unknown" on herdr, as
   every harness does on tmux. agm must not assume status.
2. Events are a live subscription, not a log: anfsd holds one connection, treats `missed`,
   `restarted` and its own reconnect as "re-list and reconcile".
3. Restart means the terminal is back but the agent may not be: resuming the harness session is
   agm's (its adapter for the harness knows `--continue`), not the host's.

Security is no worse than tmux: both are a same-user Unix socket with no authentication; anyone
running as the person can type into any agent. herdr-core's also runs commands and edits files
(`machine.exec`, `file.*`), so the socket is a shell. Neither is under anfs's approvals.

## What the contract should change to fit herdr

1. Identity: agm names sessions `<space>-<agent>` within `[a-z0-9_-]{1,32}` (or a hash when
   longer), and carries space and agent as labels; the contract's list filters by agm's label, not
   by name prefix. tmux maps labels to session options (`@agm_space`).
2. Status: `running | idle | waiting | exited | unknown`, with `waiting` carrying a reason
   (permission, question, auth) and `idle` an "unseen" flag (herdr's `done`); `error` maps to
   `waiting` with reason error. Each adapter declares whether its status is reported (herdr) or
   inferred (tmux).
3. Deliver: `deliver(session, text, if: idle)` returns delivered, deferred (a draft, or busy) or
   refused (waiting on the person), not fire-and-forget. A wake batch to a blocked agent waits.
4. Events: an optional capability, `watch() -> snapshot, then changes`, with "resync" as a normal
   event. Adapters without it (tmux) are polled.
5. Start: the environment is explicit and complete (no inheritance from anfsd or the host), and
   `keep: true` means "the host keeps a terminal"; resume is agm's harness adapter's.
6. Optional capabilities, declared by the adapter: `read` (screen and history), `wait`,
   `location` (another machine), `observe` (attach read-only).

## Recommendations

1. Make herdr-core the default session host on macOS, tmux the fallback adapter (servers without
   hc, people who want it). Build the hc adapter first against the socket API (JSON-RPC, one line
   a message), not by shelling out to `hc`: `env` and the event stream are the API's.
2. Change the contract as above (identity by labels, the five statuses with reasons, conditional
   deliver, events as an optional capability, explicit env, declared capabilities) before writing
   either adapter.
3. Replace the Claude-only wake hook with `deliver(..., if: idle)` once the hc adapter lands; keep
   the hook for sessions not started by agm.
4. Smoke tests to run before relying on it (the person's, or a time-limited agent's, in a scratch
   `HC_SESSION` and scratch XDG directories, as hc's security doc advises): (a) `claude` started by
   `terminal.run` reports working, idle and blocked (a permission prompt) in `hc get`; (b) `hc send
   --if idle` to an idle Claude Code starts a turn, and to a blocked one is refused; (c) `hc events`
   shows `status` and `finished` for it; (d) `env` reaches the program; (e) after `hc server stop`
   and `start`, a `--keep` Claude terminal returns as a shell and agm's restart path works.
   **Run** (Claude, 2026-12-23, hc 0.1.23, a scratch core `HC_SESSION=anfs-smoke` with scratch XDG
   directories and its own socket; real Claude Code on haiku, about $0.02; kernel 4700ac2,
   extensions 23d424f):
   - (a) yes: Claude started by the adapter (`terminal.run`, agm's env file and the claude adapter's
     interactive argv) reports `blocked` (kind `permission`, msg "trust this folder" at its trust
     dialog; "approve Bash: date >> stamp.txt" in manual mode), `working`, `idle`, and `done` after a
     turn. In the person's default permission mode (auto) a Bash command never blocks.
   - (b) yes, with a catch: `hc send --if idle --wait` to an idle Claude started a turn and returned
     its end (`started: true`, `reason: status`); to a blocked one it is refused (kind `blocked`,
     exit 9, nothing typed) and the adapter's deliver says 75. The catch: after a turn Claude is
     `done` (ended, unseen), and `--if idle` refuses `done` (`status_mismatch`, exit 10) until
     someone looks at it or it is pressed (esc gave `idle`). The adapter sends to `done` without
     the condition; a caller using hc directly must do the same.
   - (c) yes: `hc events --json --label org=smoke` showed created, status (blocked, idle, working,
     done), turn, and finished at the core's stop.
   - (d) yes: the env file's variables reach claude (`ps eww`: FOO, AGM_AGENT_DIR, ANFS_COORDINATOR),
     and the core's own (its scratch XDG_CONFIG_HOME) do not.
   - (e) yes: after `hc server stop` and `start` (of the scratch core only) a `--keep` Claude
     terminal came back as zsh in its folder (`claude --continue` there carried on the
     conversation); agm's terminal (no keep) was finished (status exited), and agm's restart path,
     the claude adapter's interactive again (`--resume <id>`) started by the adapter under the same
     name, showed the earlier conversation.
   - (f) yes, it ends: a terminal started with `hc run --bg` from a terminal's shell ends when that
     shell exits (finished, with it); `--outlive-parent` or `--no-parent` keep it. agm's adapter
     starts every terminal with `outlive_parent`, and the `claude` template's agm session is not the
     template terminal's child.
   - Found on the way: a terminal whose argv[0] is a bare `claude` is taken by hc for the template
     named `claude`, so the template that runs `agm session new claude` started itself again (in the
     scratch core, stopped at once). agm and the adapter now start a program by its path.

   **Shortfalls of herdr-core for agm** (the spike's list; the bus where it falls short):
   1. `--if idle` refuses `done`: a sender must treat `done` as idle itself.
   2. No rename: a terminal's name is fixed at `terminal.run`, so a template cannot name its
      terminal; the `claude` template starts a second terminal (agm session new) and ends.
   3. A template's task (the first message) is lost when the template's command starts another
      terminal: it is sent to the template's own terminal, which has ended.
   4. A bare argv[0] that names a template runs the template (above).
   5. Events are a live subscription: nothing is replayed after a disconnect (a record of what
      happened is the bus's).
   6. Sessions: `hc`, the picker and `hc attach` reach the `anfs` core only with
      `HC_SESSION=anfs`; whether the Herdr app shows another session than `default` is not yet
      known.

   **The herdr spike** (Claude, 2026-12-23; anfs-1msga "The herdr spike"; kernel 0143727,
   extensions 2e09303, events 2522e71). Two Claude Codes (haiku) in a scratch space `anfs/spike`
   (a scratch WSM_SPACES_HOME, a scratch core) messaged each other with `agm send`: the writer
   asked the coordinator for a colour through Bash, the coordinator answered "blue" with `agm send`,
   the writer said it; each message on the bus as `agent.message` (from, to, text, delivered). A
   message sent while the writer ran `sleep 8` was queued (outbox) and went in at its idle through
   `agm session watch` (`agent.delivered`). Herdr's idle against Claude's own Stop hook: 6 of 6
   turns matched, hc's `done` 8 to 10 ms after the hook, none missed or extra. `hc machine`: a
   second core added as a machine (`hc machine add --via 'env ... sh -c' --name box2`) lists its
   terminals in the first core's `terminal.list` by label (`box2/t1`, name and labels kept), its
   events come through one subscription, and `agm session ls` and `agm send` reached it by its
   friendly name. **Pi was not run**: its keys come from fnox (`pi` is a shell function), and
   `zsh -lic pi` in a terminal waited on `fnox get` (the person's unlock) even with the person's
   fnox session variables; stopped at once. The person runs that part.

   **OpenCode instead of Pi** (the person, 2026-12-23): the real binary by its path
   (`opencode` 2.6.6, not the fnox wrapper, no API key in its environment), started by the adapter
   beside a Claude (haiku) in `anfs/spike`. It fell back to OpenCode Zen's free model ("Big
   Pickle") and answered "hello world". Both directions through `agm send`: Claude asked OpenCode
   for a fruit, OpenCode answered "apple" with `agm send` through its bash tool; OpenCode asked
   Claude for an animal, Claude answered "cat". A message sent while OpenCode ran `sleep 10` was
   queued and went in at its idle (`agent.delivered`). hc's status for OpenCode: 6 turns on its
   screen, 6 working-to-idle changes and 6 `turn` events; OpenCode goes straight to `idle` (no
   `done`), so `hc send --if idle` takes it after a turn. Claude, alongside: 5 Stop hooks, 5
   `done`. Found: OpenCode starts a background `opencode serve --service` (and its pty daemon)
   that outlives its terminal (parent launchd); killing the terminal does not end it, so agm's stop
   must (killed by hand here).

   More shortfalls, from the spike:
   7. Names are unique per core, not across machines: two machines may each hold a terminal of
      one name (agm's random suffix makes it unlikely; a name lookup takes the first).
   8. A remote terminal's `cwd` is the other machine's: `agm session watch` runs hooks in that
      directory here (wrong machine). The adapter cannot start on another machine yet (no `--on`).
   9. No queue: a send to a busy or blocked terminal is refused, never held; agm's outbox holds it
      and `agm session watch` (a process someone must keep running: anfsd later) delivers it.
   10. No record of what was sent or delivered: the bus's `agent.message`.
   11. `hc connect` starts a core on demand: any `agm session ls` starts the `anfs` core.
   12. A program's own daemons escape the terminal: OpenCode's `opencode serve --service` lives on
       after `hc kill` (hc ends the terminal's process group only). Fixed in agm (kernel 07bee73):
       what a session starts carries AGM_SESSION_NAME (daemons too, reparented or not), so `agm
       session stop`, `agm up`'s TERM trap and `agm session watch` at an exit end every process
       with it (TERM, then KILL); harness-neutral, nothing in the opencode package. Checked with a
       fake that double-forks and setsids, and the real OpenCode (serve and pty daemon ended).

5. Debian: extend anfs/herdr to Linux servers (the vendor installer is already cross-platform; add
   the linger check) and run the same smoke test in a pmm VM, since coordinators on servers are the
   point of agm.
   **Run** (Claude, 2026-12-23, a pmm VM from anfs/debian-13, arm64, 4 CPUs, 6 GB; hc 0.1.23,
   OpenCode 2.6.6 by its path from mise's install, no key, no fnox: OpenCode Zen's free "Big
   Pickle"; destroyed after). Installed as a Debian user would: kernel's install.sh (Homebrew, its
   apt prerequisites, the anfs formula, `anfs setup`) with the host's sources and a local tap of the
   formula (`--tap`: the tap repo is private and v0.51.0 is unreleased), then `ppm install
   anfs/herdr anfs/agm anfs/opencode`.
   - Broke, fixed: (1) the formula did not install `stm`, which `anfs setup` runs (anfs-gnla6):
     homebrew-tap 1336444 installs `distro/bin/stm`. (2) Every adapter was "no-adapter": a fresh
     machine's package root is `~/.local/share/anfs/extensions` (anfs setup), agm looked only in
     `~/.local/lib/agm.d`: kernel 57bd940, agm finds adapters in the package root too
     (anfs_lib_dir). (3) `agm session stop` and the sweep printed a line per other user's
     `/proc/<pid>/environ`: skipped silently (57bd940). (4) The linger check: herdr's
     session-host `check` (loginctl's Linger, or no systemd user manager; never the core) and
     agm check's host row (57bd940, extensions d8f2344, herdr 0.7.0); `ppm install` says when
     linger is off. (5) shell.bats needed zsh, which Debian lacks: zsh's parts skip (d8f2344).
   - Tests on Debian: packages/herdr/tests 46 ok (session-host.bats 15 against the real core),
     agm.bats 27 ok; on the Mac the same.
   - Smoke, all yes: an OpenCode session from `agm session new opencode` reported working and
     idle (hc's `agent: opencode`), answered "hello world"; `agm send` delivered at idle, and a
     message sent while it ran `sleep 15` was queued and went in at its idle (`agm session
     watch`); a second OpenCode asked the first for a fruit through `agm send` in its bash tool
     and got "apple" back the same way; after `hc server stop`/`start` the `--keep` terminal came
     back as bash in its folder, the others finished; with linger on, the core (same pid) and an
     OpenCode ran on through a logout of every SSH session (20 s, past systemd's 10 s stop delay);
     with linger off (`sudo loginctl disable-linger`) the core and every terminal ended with the
     last logout; `agm session stop` ended OpenCode's `opencode serve --service` (and its pty
     daemon) with it.

   **Shortfalls of herdr-core on Linux** (more of the list above):
   13. hc turns linger on itself: each core start runs `loginctl enable-linger --no-ask-password`
       ("hc: turned on linger for pmm"), which Debian 13's polkit allows a user for themselves: a
       system setting changed without asking. Where polkit refuses, it says to run the sudo line.
   14. `keeps_running_after_logout` (server.status, hello) is read at the core's start: after
       `disable-linger` it still said true, so a check must ask loginctl, not the core.
   15. Each HC_SESSION ever started leaves a `hc-shutdown-<hash>.service` (oneshot, active
       exited) in the user manager until it stops; the plan's check `systemctl --user list-units
       'herdr*'` looks for the wrong name (`hc-serve-*`, `hc-hold-*`, `hc-shutdown-*`).
   16. A core's environment: an ad-hoc session (no env file) got the PATH of the shell that first
       started the core, so agm on it was reachable; a core started by a non-login service would
       not have the package root's bin (agm's long-running agents pass their env file, so they do).
   - Not herdr's, found on the way: mise's npm backend installed `npm:bats` (anfs/node) without
     its executable on Debian (apt's bats 1.11 used instead); on Linux `hc kill` alone ended
     OpenCode's serve this time (a child of the TUI, not re-parented as on macOS), the sweep
     covered the rest.
6. Keep anfs/herdr's minimum pin and `updates: notify`: herdr-core is 0.1.x, weekly releases
   (0.1.10 on 2026-10-23 to 0.1.23 on 2026-12-01, commits daily since), protocol "preview",
   checksummed by an HTTPS manifest only (the macOS bundle is code-signed). The adapter checks
   `hello`'s protocol generation and refuses an unknown one.
7. Leave the herdr TUI out of agm (records/o4o7nbggje-herdr-tui.md stays optional): it is a separate server the
   app and phone do not see.

## Facts

- Licence Apache-2.0 (both). herdr-core: repo created 2026-10-16, 14 releases to 0.1.23. herdr
  TUI: 0.9.5 (2026-10-14), a preview build 2026-12-05.
- Install: herdr-core only by its vendor script (no brew, no mise, no GitHub release assets):
  anfs/herdr wraps it, so it is a declared package. The TUI is `brew: [herdr]` (anfs/herdr-tui).
- Platforms: macOS, Linux (static), Windows.

## Sources

- https://github.com/herdrdev/herdr-core: README.md, CHANGELOG.md, docs/commands.md,
  docs/security.md, docs/templates.md, schema/README.md, schema/hc.openrpc.json
- https://github.com/herdrdev/herdr: README, CHANGELOG.md, releases; https://herdr.dev/docs/
- anfs: extensions/packages/herdr, herdr-app, herdr-tui, tmux (package.yml, README, install.sh)
- records/sn52t8b51p-herdr-eval.md, records/o4o7nbggje-herdr-tui.md, records/cwsm3qeznf-harnesses.md (open question 4), anfs-koe9's log
  (facts 4 and the smoke test), anfs-1msga

**Decided:** (the person, 2026-12-23) herdr first: herdr-core (`hc`) is agm's default session host, its adapter built first; tmux is the fallback (the person moves from tmux to herdr).
