---
type: document
kind: note
id: b9jp836k47
name: job-sandbox-for-developers
title: "A job's sandbox, for developers"
description: "What agm's job sandbox moves into the job (the XDG and ANFS homes) and what stays the host's (HOME, launchd, the bus), how to use it, the guards, and its limits today."
unit_id: 65cb1y2n5d
item_ids: [anfs-bh2q9, anfs-1v8a2, anfs-xdfw1, anfs-dvzsb]
created_at: "2026-12-29T09:33:20+08:00"
---

# A job's sandbox, for developers

Since 2026-12-27 (dowel, anfs-1v8a2; anfs-xdfw1; anfs-1e99h Q11). For the person's side, `agm
help sandboxes` and agm's README ("Trying a job's commands in its sandbox"); for how anfs sits on
a host as a whole, kernel's [Architecture overview](https://github.com/anfs-io/system/blob/main/docs/architecture/overview.md#on-one-machine)
("On one machine").

**In one line:** a job's sandbox protects the host from the job. It lets the person try a job's
tools in an interactive shell against empty homes of the job's own, so the job's code never reads
or rewrites the live settings, sources and records; and where a command would still reach the host
(HOME, launchd, the bus), core refuses it, saying so, rather than letting it change the live one
or vanish into the job's event log. It is no jail: the sandbox isolates anfs's tools, not the
commands a person types. What it does not cover is listed under [Limits today](#limits-today).

## What it is

A job (`agm job`) is one piece of work in its own git worktrees, on one branch. Its sandbox is a
state of the person's interactive shell, not a process or a container: agm's shell snippet
(`~/.config/sh/20-tools/agm.sh`: zsh's `chpwd`, bash's `PROMPT_COMMAND`) turns it on when the
shell goes into the job's directory (`organizations/<org>/jobs/<job>`, or below) or its scratch,
and off when it leaves. It changes environment variables, nothing else:

| Variable | In the sandbox | Out of it |
| --- | --- | --- |
| `XDG_CONFIG_HOME`, `XDG_DATA_HOME`, `XDG_STATE_HOME`, `XDG_CACHE_HOME` | `<scratch>/sandbox/{config,data,state,cache}`, made on the first entry | the live ones (`~/.config`, `~/.local/share`, ...) |
| `ANFS_*_HOME` (anfs's homes, and every exported `ANFS_<TOOL>_<CLASS>_HOME` under the real XDG homes) | inside the sandbox's homes | the live ones |
| `MISE_*_DIR` | the real ones: mise's tools and trusts stay | the same |
| `PATH` | the job's worktrees' `distro/bin` and each `packages/*/home/.local/bin` first | as it was |
| `ANFS_LIB` | the job's library, when a worktree has one | as it was |
| `agm job env` | the job's variables set; `ANFS_JOB` unset | as they were |
| `ANFS_AGM_SANDBOX` | `<job>`: the marker every guard reads | unset |
| `HOME` | **the same**: the person's own | the same |

`<scratch>` is `agm job path <job> scratch` (`~/.cache/anfs/organizations/<org>/jobs/<job>/scratch`).
Nothing is written in the job's directory: what the sandbox changed is in the shell's own
environment (`ANFS_AGM_SANDBOX_CHANGED`, `ANFS_SANDBOX_WAS_<NAME>`, `ANFS_AGM_SANDBOX_DIR`), so
leaving puts every variable back exactly (one that was unset, unset), and going into another job
switches.

It never runs where it would surprise someone:

- **Not in an agent's shell.** A harness's Bash tool and every script are not interactive, so the
  snippet never runs there, nor where `ANFS_ACTOR` is set. An agent's tests isolate themselves
  another way (below).
- **Not under an agent at work.** While an agent session edits in the job (agm's lifecycle hooks
  note it, `$ANFS_AGM_STATE_HOME/presence/<job>/`, until the session's stop, or for
  `ANFS_AGM_JOB_AGENT_IDLE` seconds after one that died without one) or a headless agent session
  of the job's is not ended, the person's shell keeps it off and says which session, in one line.

## Using it

```sh
agm job cd <job> [repo]       # into the job (agm's shell function): the sandbox comes on
ppm list                      # the job's ppm, against the sandbox's empty homes
agm sandbox show              # on in this shell?, where, the agents in the job, NAME BEFORE AFTER
cd ~                          # out of the job: every variable back as it was
agm sandbox remove --job <job>    # delete its homes; the next entry starts clean (-n: the plan)
agm job remove <job>          # takes the sandbox with the job's scratch
```

`agm sandbox ...` typed in a sandboxed shell runs as the installed agm with the real homes, told
the sandbox's, so it can show and remove what it is in.

What to expect inside: the sandbox's homes start empty, so the job's tools see no installed
sources, spaces or packages, and tools that read XDG for their own config (git's, gh's, nvim's)
see the sandbox's empty one. That is the point: the job's code runs against nothing of the
person's. What lives under the homes alone (a source added with `anfs source`, a space wsm
installs) can be set up there to try against; what ppm, pcm and the services change is refused,
since their links, containers and units are the host's. Remove the sandbox when done.

## The boundary

What the sandbox moves is drawn inside its zone; everything else is the host's, shared with the
live shell. A crossed edge is refused by core; a thick one crosses today with nothing in the way.

```mermaid
flowchart LR
  subgraph HOST["Trust zone: this host (the person's user)"]
    subgraph LIVE["the live XDG homes: ~/.config, ~/.local/share, ~/.local/state, ~/.cache"]
      LREC["sources, spaces, jobs,<br/>settings, records"]
      LLOG[("the host's event log")]
    end
    subgraph HOMEDIR["HOME outside XDG: never moved"]
      HF["~/.claude, ~/.agents, ~/.gitconfig,<br/>~/.ssh, ~/anfs-updater"]
      UNITS["~/Library/LaunchAgents,<br/>~/.config/systemd/user"]
    end
    subgraph SVC["services: launchd (macOS), systemd user units (Linux)"]
      D["anfsd"]
      NATS{{"the bus: nats<br/>NATS account HOST"}}
      UI["the dashboard,<br/>the toolkit API"]
    end
    ENG["podman, tart's VMs,<br/>the tailnet, brew"]
    subgraph SB["Trust zone: a job's sandbox (the person's interactive shell, in the job)"]
      SH["the shell<br/>ANFS_AGM_SANDBOX=&lt;job&gt;<br/>PATH: the job's tools first"]
      SX["the sandbox's homes<br/>&lt;scratch&gt;/sandbox/{config,data,state,cache}"]
      SLOG[("the job's event log")]
      WT["the job's worktrees"]
    end
  end
  SH --> SX
  SH --> WT
  SH -->|"events"| SLOG
  SH -. "not seen: the XDG variables point away" .- LREC
  LLOG -->|"shipped"| D
  D <--> NATS
  NATS --> UI
  SLOG -. "never shipped" .-x D
  SH -->|"reads and -n: allowed"| SVC
  SH -. "refused: services written, loaded, stopped<br/>(anfs_host_ok in service.sh, rpc.sh)" .-x UNITS
  SH -. "refused: ppm, pcm, pmm, tsm, anfs-bus,<br/>anfs ui changes (anfs_host_command_ok)" .-x ENG
  SH -. "refused: acts anfsd must see<br/>(anfs_bus_ok)" .-x NATS
  SH ==>|"crosses today: agm apply, psm, anfs migrate,<br/>the updater's service (planned: refused, anfs-dvzsb)"| HF
  SH ==>|"crosses, by design: brew, launchctl, podman,<br/>tart, git push typed directly"| ENG
```

## The guards

Three functions in core's `distro/lib/anfs/paths.sh`, each refusing in one line on stderr and
returning 1. Each is a no-op unless `ANFS_AGM_SANDBOX` is set **and** `HOME` is the user's own home
(the password database's, `_anfs_home_own`): a test's temp HOME started from a sandboxed shell is
no sandbox's, since its files are not the live ones (and `anfs_unit_home_ok` keeps launchd and
systemd from it anyway). Reads (status, show, logs, lists) and `-n` never ask. There is no
override: a job's own instances of the host's services are tailor's (anfs-f0rz0).

| Guard | Refuses | Called by |
| --- | --- | --- |
| `anfs_host_ok <what>` | a change to a host service or a host-wide resource: a launchd agent or systemd unit, podman's containers, tart's VMs, the tailnet node, HOME's links | `lib/anfs/service.sh` (every service written, loaded, stopped, removed, restarted or signalled, so a package's hook too), `lib/anfs/rpc.sh` (the toolkit API's socket, `io.anfs.rpc`), pmm's `tart.sh` (tart's changes and `tart run`) |
| `anfs_host_command_ok` | a command its tool declared `--changes` (`cli_cmd ... --changes`), unless `-n` | the `cli_before_command` of ppm, pcm, tsm, `anfs-bus` (`anfs bus`), `anfs-ui` (`anfs ui`); pmm's for `network create|install|remove` and `implode`; `anfs`'s for `implode` and `service up|down|restart` |
| `anfs_bus_ok <what>` | an act the host's anfsd must see: an event it acts on (which would go to the job's event log, never shipped) or a key on the bus (whose NATS the sandbox does not reach) | agm's `_agm_bus_ok` (dispatch.sh), unless `-n`: `message answer`, `message send --ask`, `dispatch pause|resume`, `route apply`, `session create --event`, `session remove` of a headless agent session |

**Writing a tool**, today: a tool whose changes are all the host's calls `anfs_host_command_ok ||
exit 1` from its `cli_before_command` (as pcm does); one with only some, a `case` on
`CLI_COMMAND` first (as `anfs` and pmm do); an act on the bus, `anfs_bus_ok "<tool> <command>" ||
exit 1` before it; a service, only through `lib/anfs/service.sh`, which guards itself. A change
under the XDG homes needs nothing: in a sandbox it lands in the job's. Planned (anfs-dvzsb Q1): a
`--host` or `--bus` label on the command's `cli_cmd` declaration, which cli.sh refuses
in a sandbox before dispatch (`-n` allowed) and `anfs tool validate` lists; it replaces the
hand-written `case`s, the blanket calls over `--changes` and `_agm_bus_ok`.

## Limits today

The audit in doorway (anfs-dvzsb) lists what still reaches the host from a sandbox. In short:

- **HOME outside XDG is unguarded in agm and psm.** `agm apply` writes `~/.claude` (the
  `CLAUDE.md` link, the adapter's `hooks sync` into `settings.json`) and calls `psm apply`; psm's
  changing commands write `~/.agents` and each harness's skills folder from a record the sandbox
  has emptied, so a `psm skill prune` there would take every live skill for unrecorded. `anfs
  migrate` runs each package's `meta.migrate`, which may rewrite HOME's files. Planned
  (anfs-dvzsb Q2): `--host` on each.
- **The updater and the extensions.** `~/anfs-updater service install|remove` and `submit` write
  and load its launchd agent (`io.anfs-updater`) with the sandbox's `PATH`; it sources nothing of
  anfs, so no guard reaches it (its `run` is refused indirectly: its first step, `anfs service
  down --all --save`, is). The claude adapter's settings writer and `hooks sync`, and the
  extensions that write HOME or an outside service (firstmate, claude-import, git-account,
  ssh-key, opm, cim), are unguarded. Planned (anfs-dvzsb Q3): the updater checks
  `ANFS_AGM_SANDBOX` and HOME itself, the adapter's settings writer and `hooks sync` refuse on
  their own, and firstmate, claude-import, git-account, `ssh-key create`, opm and cim's `apply`
  and `destroy` take `--host`.
- **Misleading failures.** `wsm projection apply` and a note's `agm message send` fail closed, but
  saying "NATS is not set up here" and "no space X" (the sandbox has neither), not that the
  sandbox refused. `agm coordinator claim|release` writes a lease into the sandbox's state that
  anfsd never sees. Planned (anfs-dvzsb Q2): `--bus` on `wsm projection apply` and `agm
  message send`.
- **Commands typed directly reach the host, by design.** The sandbox isolates anfs's tools, not
  the commands a person types: `brew`, `launchctl`, `podman`, `tart` and `git push` at the
  sandbox's prompt act on the host, and so do `agm session send|create` (the live session host).
  No shims wrap them, since a shim on `PATH` would change the person's own commands (anfs-dvzsb
  Q4, decided: a).
- **No job instances of the services.** The sandbox cannot run its own anfsd, nats or ui; a job's
  ui is tried in the foreground (anfs/ui's README, "A job's ui, in the foreground"), and a job's own instances are
  tailor's (anfs-f0rz0).

## Not the same thing

- **A harness's sandbox** (Claude Code's: what the agent may read, write and reach on the network;
  kernel's `docs/architecture/security.md`) confines an agent. A job's sandbox confines nothing:
  it is the person's shell, pointed away from the live homes.
- **A job's test isolation** (`agm job run`, `agm job env`: `TMPDIR`, `_PMM_SOCK_DIR`, the ports
  by the job's number; the bats helpers' temp HOMEs) is what an agent's tests use; agm's README,
  "Isolation".
- **`ANFS_JOB=<job> <tool>`** runs a job's copy of a tool against the live sources, settings and
  data, on purpose: everything it changes is changed for real.
