---
type: item
id: anfs-7lsa5
title: "wsm on entering a space completes it: on_enter auto, ask or off, a setting that cascades"
kind: plan
state: ready
unit_id: 5lzols7sd3
blocked_by_ids: [anfs-46eb9]
name: spiral
created_at: "2026-12-24T03:45:14+08:00"
generated: {by: claude-code, at: "2026-12-24T03:45:14+08:00"}
---

# wsm on entering a space completes it: on_enter auto, ask or off, a setting that cascades

**Decided:** (the person, 2026-12-24) as the guard reads space.yml live, wsm completes a space when
it is entered (`wsm cd`, `wsm run` in or into a space, a session's start through agm's start hook):
what `wsm ls` would call incomplete or stale is done then, by `wsm install`'s own code scoped to
that space. A setting (it inherits; any space may change it): `wsm: {on_enter: auto | ask | off}`.
`auto`, not "fix": an incomplete space is not a broken one.

- `auto`: does all of it and says what it did ("cloned rws-io/infra").
- `ask`: links (skills, sources, the space's files) silently; asks at a terminal before a clone or
  a change to a harness's settings (the coordinator's setup), showing it; with no terminal (an
  agent's start) does the links and names the rest in its brief.
- `off`: nothing (today's behaviour); `wsm ls` shows it.
- Each completion logs an event with what it did; the cascade as every setting (the machine's
  default, the root space, a child space, the machine's override). Never touches the person's data:
  it only adds what is missing or re-applies what changed.

**Decided:** (the person, 2026-12-24) the default is `ask`.

**Decided:** (the person, 2026-12-25) `wsm run` replaces `wsm enter`, for its larger scope:
`wsm run [SPACE] [-- CMD...]` completes the space as `wsm.on_enter` says, then runs CMD in the
space's directory with its environment (no CMD: the completion alone); SPACE defaults to the space
at `.`; the exit status is CMD's. `wsm enter` goes, with no alias (nothing in production); `wsm cd`
and agm's start hook run `wsm run`.

The start hook's 15 s (anfs/claude's START_TIMEOUT) stays: `ask`, the default, never clones there;
raise it only if a space using `auto` hits it.

## Log

### 2026-12-24

- state: draft → ready (claude-code)

- built and merged (fast-forward), not pushed (claude-code): kernel 6f7f99a6, extensions b44e25c,
  events 010ec9e.
- `wsm enter [-n] [SPACE]` (kernel `packages/wsm`): what `wsm ls` calls incomplete or stale,
  done by install's own steps for that space (`_install_space`, `_space_links`,
  `_space_skill_links`; `_space_repositories`, `_space_coordinator`): the links silently; a clone
  or the coordinator's setup by `on_enter` (auto does it and says it; ask asks at a terminal and
  names it with none; off nothing); in the way never. One run per space at a time (a lock).
  `--json` one object. `wsm help enter`; README "Entering a space"; AGENTS.md.
- The setting: space.yml's `wsm: {on_enter: auto|ask|off}`, the first of wsm's settings
  (`_settings_merged`, layers.sh, no yq of its own: each space's `wsm:` comes with its manifest):
  wsm's default `ask`, the machine's default `WSM_ON_ENTER`, the root space down to the space, the
  machine's override `WSM_ON_ENTER_OVERRIDE` (wsm.env). `wsm show` prints the settings merged,
  each value's layer (`--json settings`). The schema has `wsm.on_enter` (label, help, default,
  choices).
- The hook points: the shell's `wsm cd` runs `wsm enter` once there (not `-s`); agm's start hook
  (anfs/claude's `agm.d/claude/hook start`) runs it in the session's directory with no terminal,
  what it said first in the session's context. `agm hook run start` does not: it is a read.
- The event: `space.completed` (data `on_enter`, `did`, `left`), in the events registry's new
  "Spaces" section.
- Tests: wsm enter.bats (10: auto, ask without and with a terminal, stale, off, in the way and -n,
  the cascade root to child space and a child space's own, the machine's default and override, validate,
  wsm cd), install.bats, list.bats, validate.bats; anfs/claude guard.bats (a start test) and
  failsafe.bats: all pass. core's cd.bats fails on main before and after (anfs-p1yzv). `anfs tool
  check packages/wsm`: no new fail; help-time unchanged (91 ms before and after, the same run).
  The events repository's `tools/check --no-schema` ok (check-jsonschema is not on this machine).

### 2026-12-25

- built and merged (fast-forward), not pushed (claude-code): kernel 606c1d80, extensions df90104,
  events 7aaf914. `wsm run [-n] [SPACE] [-- CMD...]`
  (kernel `packages/wsm`, `cmd_run`): the completion (`_space_complete`, what `wsm enter` did),
  then CMD exec'd in the space's directory with `ANFS_SPACE` its id (the events CMD logs are the
  space's), what the completion said on stderr, CMD's exit status; a failed completion still runs
  CMD. No CMD: the completion alone, its output and status as before. `-n` and `--json` are the
  completion's (64 with a CMD); a CMD with no SPACE outside every installed space: 1. `wsm enter`
  gone (64). The help topic is `wsm help entering` (`wsm help run` shows the command: a command
  shadows a topic of its name, as `enter`'s did). The lock is `$WSM_STATE_HOME/run/`. `wsm cd`
  (wsm.sh) and anfs/claude's start hook run `wsm run`; README, AGENTS.md, the schema's
  description, the events registry's text. The event stays `space.completed` (its data names no
  command).
- Tests: wsm `run.bats` (was enter.bats; 12: plus CMD from elsewhere with SPACE, its directory,
  ANFS_SPACE, stderr and exit status; no SPACE from a subdirectory, outside every space, the usage
  errors), `skills.bats`, anfs/claude `guard.bats`: all pass. core's `cd.bats` fails on main
  before and after (anfs-p1yzv). `anfs tool check packages/wsm`: no new fail; `tests/ownership.sh`
  0.
