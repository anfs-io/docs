---
type: item
id: anfs-dvzsb
title: "A job's sandbox still writes HOME and launchd: agm apply, psm, anfs-updater are unguarded"
kind: bug
state: done
unit_id: 65cb1y2n5d
name: doorway
created_at: "2026-12-29T08:22:05+08:00"
closed_at: "2026-12-29T10:06:31+08:00"
generated: {by: claude, at: "2026-12-29T08:21:56+08:00"}
---

# A job's sandbox still writes HOME and launchd: agm apply, psm, anfs-updater are unguarded

An audit of what a job's sandbox (dowel, anfs-1v8a2; `agm help sandboxes`) still lets reach the
host. The sandbox moves the XDG and ANFS homes into the job; HOME, `~/Library/LaunchAgents`,
`~/.claude`, `~/.agents`, launchd and the terminal's session host stay the host's. Core's guards
(`kernel/distro/lib/anfs/paths.sh`: `anfs_host_ok`, `anfs_host_command_ok`, `anfs_bus_ok`) are
called by service.sh, rpc.sh, ppm, pcm, tsm, pmm (and tart.sh), anfs-bus, and `anfs`'s implode
and service up/down/restart. Read only; proven where marked by a probe in a temp HOME with fakes
first on PATH (`probe.bats` in the auditing agent's scratch, not kept).

## The three suspected gaps

1. **agm and wsm call no host guard: confirmed for agm and psm, refuted for wsm but one
   command.** wsm's writes are its spaces tree, its state and the spaces' `.mcp.json`, all
   under the moved homes: in a sandbox it sees no installed spaces and changes only the job's.
   agm's `apply` writes HOME outright (proven), and psm, which it calls, writes HOME's skill
   folders from a record the sandbox has emptied (proven: `prune` takes every live npx skill
   for unrecorded).
2. **`anfs_bus_ok` is called by no tool: refuted.** agm wraps it (`_agm_bus_ok`, dispatch.sh) for
   `dispatch pause|resume`, `route apply`, `message answer`, `message send --ask`, `session
   remove`, `session create --event`. Not wrapped: `wsm projection apply` (fails closed: the
   bus's port file is in the sandbox's state, so "NATS is not set up here", a misleading
   message); `agm message send` (fails "no space X": the sandbox has no spaces; misleading);
   `agm coordinator claim|release` (a lease in the sandbox's state: harmless, but a claim anfsd
   never sees). There is no `wsm event`.
3. **Direct commands bypass the guards: confirmed, by design.** `brew`, `launchctl`, `git push`,
   `podman`, `tart` typed at the sandbox's prompt reach the host. Q4.

## Findings

| Tool | Command | Writes what | Guarded? | Proposed fix |
|---|---|---|---|---|
| agm | `apply` | `~/.claude/CLAUDE.md` link (when missing); `~/.claude/settings.json` (the adapter's `hooks sync`, proven); then `psm apply` | no | `--host` on the command (Q1, Q2) |
| psm | `skill install/remove/apply/upgrade/prune`, `implode`, `agent remove` | links in `~/.agents/skills` and each harness's folder (`~/.claude/skills`), `~/.agents/.skill-lock.json`; its record is the sandbox's, so `prune` would remove the live npx skills (proven with -n) and `install` links a skill into the job's sandbox, dangling once the job goes | no | `--host` on each (Q2) |
| claude (ext) | `wsm.d/claude/settings install/remove`, `agm.d/claude/adapter hooks sync` | `~/.claude/settings.json` (proven) | no | refuse in the adapter too, as agm apply's backstop (Q3) |
| anfs | `migrate` | runs each package's `meta.migrate`; claude's rewrites `~/.claude.json` keys | no | `--host` (Q2) |
| anfs-updater | `service install/remove`, `submit` | `~/Library/LaunchAgents/io.anfs-updater.plist` with the sandbox's PATH (the job's tools first) and its queue as WatchPaths; `launchctl bootstrap/bootout/kickstart` | no (it sources nothing of anfs, on purpose) | an inline check of its own (Q3) |
| anfs-updater | `run` | `anfs service down --all --save` first | yes, indirectly: `anfs` refuses, so nothing is applied | none |
| wsm | `projection apply` | the bus's `wsm` bucket | no (fails closed, misleading) | `--bus` (Q1) |
| agm | `message send` (a note), `coordinator claim/release` | the sandbox's event log, lease | no (fails or stays in the job) | `--bus` on message send, for the message (Q1) |
| agm | `session send`, `session create` | the host's session host (tmux, herdr): a live session's input | no | accepted (Q4) |
| firstmate (ext) | its writes to `~/.claude.json` | HOME | no | `--host` (Q3) |
| claude-import (ext) | an import | `~/.claude/projects` | no | `--host` (Q3) |
| git-account (ext) | its account writes | `git config --global` (`~/.gitconfig`) | no | `--host` (Q3) |
| ssh-key (ext) | `create` | `~/.ssh` (only when no key) | no | `--host` (Q3) |
| opm (ext) | its creates | 1Password, an outside service | no | `--host` (Q3) |
| cim (ext) | `apply`, `destroy` | real infrastructure; its sites are in its config home, so the sandbox finds none and fails closed | no | `--host`, for when a site is pointed at (Q3) |
| dvm, hrm, vrm, fleet, iso, wsm (rest) | | their records and homes, the sandbox's | n/a | none |
| ppm, pcm, tsm, pmm, anfs-bus, ui, anfs service/implode | | | yes | none |

## Questions

**Decided:** (the person, 2026-12-29) Q1 yes, after asking what --host and --bus do: they are labels in a command's declaration, not options a person types; Q2 yes, all (agm apply, psm's seven, anfs migrate --host; wsm projection apply, agm message send --bus); Q3 yes; Q4 a (accepted and documented in agm help sandboxes and the sandbox page: the sandbox isolates anfs's tools, not the commands a person types; no shims, which would shadow system commands; revisited only as an item of its own). Closed once Q1-Q3 are built.

1. **One declaration, checked by cli.sh.** A command that changes the host says so in its
   table, `cli_cmd ... --host` (HOME outside the XDG homes, launchd, systemd, the keychain, an
   outside service) or `--bus` (an act anfsd must see), and cli.sh refuses it in a sandbox
   (`anfs_host_ok`, `anfs_bus_ok`) before dispatch, -n allowed. It replaces the hand-written
   lists: `anfs`'s and pmm's `case` in `cli_before_command`, ppm's, pcm's, tsm's and anfs-bus's
   blanket `anfs_host_command_ok` over `--changes` (most of their `--changes` are host-wide
   anyway: they mark every one), and agm's `_agm_bus_ok` calls. `anfs tool validate` then lists a
   tool's host commands. Rec: yes.
2. **The kernel commands that get `--host` or `--bus`:** agm `apply`; psm's seven changing
   commands; `anfs migrate`; wsm `projection apply` (`--bus`); agm `message send` (`--bus`, so
   it says "the sandbox" instead of "no space"). Rec: yes, all.
3. **The extensions and the updater.** The claude adapter's settings writer and `hooks sync`
   refuse in a sandbox themselves (a backstop: they are called by path, not through a table);
   firstmate, claude-import, git-account, ssh-key create, opm and cim apply/destroy take `--host`;
   anfs-updater, which sources nothing of anfs, checks `ANFS_AGM_SANDBOX` and HOME itself
   before `service install|remove` and `submit`. Rec: yes.
4. **Direct commands (brew, launchctl, git push, podman, tart, the session host).** (a) Accepted:
   the sandbox keeps anfs's own tools off the host; it is no jail, and a command the person types
   is theirs (a push stays the person's tier anyway). Said in `agm help sandboxes`. (b) A
   `bin/` of shims first on the sandbox's PATH refusing launchctl's and systemctl's changing
   verbs only. (c) Shims for all of them. Rec: a; b only if a tool outside anfs is found to
   call launchctl on anfs's labels.

## Plan

Written 2026-12-29 before any code (padlock Q12), against kernel main 520008cf, extensions
d1f35dd, anfs/anfs 619449f; job `guards` (`agm job path guards kernel|extensions|anfs`).

1. **cli.sh** (kernel `distro/lib/anfs/cli.sh`): `cli_cmd ... --host` and `--bus` set
   `CLI_HOST[name]`, `CLI_BUS[name]`; `cli_dispatch` refuses such a command in a sandbox after
   the line is read and before `cli_before_command` (`cli_guard host|bus [what]`: `anfs_host_ok`,
   `anfs_bus_ok`, -n allowed), exit 1; `__hosts` lists each labelled command (`<name> TAB
   host|bus`), and `__schema` carries `x-anfs-host: host|bus`. `cli_guard` is also what a
   command calls when only its arguments say the act is the bus's (agm's headless `session
   remove`, `session create --event`).
2. **The lists go**: `anfs_host_command_ok` leaves paths.sh; every `--changes` of ppm, pcm, tsm,
   anfs-bus and anfs-ui is labelled `--host`; anfs's `case` (implode, service up|down|restart) and
   pmm's (network create|install|remove, implode) become labels; agm's `_agm_bus_ok` goes (dispatch
   pause|resume, route apply, message answer labelled `--bus`; message send `--bus`, which takes
   `--ask` with it).
3. **New labels** (Q2): agm `apply`, psm's skill install|remove|apply|upgrade|prune, implode, agent
   remove, `anfs migrate` (`--host`); wsm `projection apply`, agm `message send` (`--bus`).
4. **Extensions** (Q3): the claude adapter's `wsm.d/claude/settings install|remove` and `agm.d/claude/adapter
   hooks sync` call `anfs_host_ok` themselves; `--host` on claude-import's import run|remove,
   git-account create|remove, ssh-key create, opm create|rotate|remove, cim apply and every
   `<x> apply` and `<x> destroy`; firstmate (no cli.sh) calls `anfs_host_ok` before its write to
   `~/.claude.json`.
5. **anfs-updater** (kernel `packages/updater/anfs-updater`, bootstrap set, sources nothing):
   its own check before `service install|remove` and `submit`: ANFS_AGM_SANDBOX set and HOME the
   user's own (`~$(id -un)`, `_ANFS_UNIT_USER_HOME` in tests) refuses in one line, exit 1.
6. **Validate** (anfs/tool `anfs tool validate`): a `host` row listing the tool's host and bus
   commands (ok, or skip when none). **Q4 a**: `agm help sandboxes` says "the sandbox isolates
   anfs's tools, not the commands a person types". Docs: core AGENTS.md's services row and agm's
   README name the labels; kernel docs/architecture is job sandbox-docs' (left alone).

**Tests.** core `host.bats` (a `--host` and a `--bus` command refused, -n allowed, `__hosts`,
`anfs_host_command_ok` gone; ppm/pcm/tsm/anfs/pmm refusals as before), psm's and agm's bats for
the new labels, the claude package's settings test, updater.bats (service install and submit
refused), anfs/tool's validate test; `anfs tool validate` for each tool touched;
`tests/ownership.sh`, `tests/layering.sh`, `tests/calls.sh`. All in a temp HOME, fakes first.

**Undo.** Revert the `guards` commits in kernel, extensions and anfs/anfs (`git revert`); no
state, config or service is touched. **Smoke** (the person, after the merge): in a job's sandbox
(`agm job cd <job>`) `agm apply` and `psm skill prune` say "left alone: this shell is in job
<job>'s sandbox", `psm skill prune -n` still prints its plan, and outside a job they run as before.

## Log

### 2026-12-29

- state: ready → done (claude)
- Built and merged ff-only (kernel e3e29eb3, c4e82173, 2c2f84eb; extensions 2a8f407): cli_cmd --host/--bus refused by cli.sh in a sandbox (cli_guard, -n allowed), __hosts, x-anfs-host, validate's host row; anfs_host_command_ok, anfs's and pmm's case and _agm_bus_ok gone; Q2's labels; Q3's extensions, firstmate up and anfs-updater's own check; Q4 a in agm help sandboxes. Tests: host.bats 17/17, agm headless/message/sandbox/upgrade, wsm projection, ui, pcm up, ppm backup, updater (self-test 35/35 under bash 3.2), schema, table, tool.bats, claude settings/agm/import, ssh-key, git account, opm, firstmate browser all ok; psm skills.bats 36 and scope.bats 1 fail on main too; anfs tool validate rows the same as main's; ownership, layering, calls ok
- Plan written before code (padlock Q12): labels --host/--bus in cli.sh, the hand-written lists removed, the new labels, the extensions' and the updater's own checks; undo and smoke in the Plan
- state: draft → ready (claude)
