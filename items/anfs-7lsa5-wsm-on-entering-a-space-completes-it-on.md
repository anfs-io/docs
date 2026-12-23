---
type: item
id: anfs-7lsa5
title: "wsm on entering a space completes it: on_enter auto, ask or off, a setting that cascades"
kind: plan
state: ready
unit: wsm-spaces
after: [anfs-46eb9]
created: 2026-12-24
needs: person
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
  default, the root space, a subspace, the machine's override). Never touches the person's data:
  it only adds what is missing or re-applies what changed.

**Decided:** (the person, 2026-12-24) the default is `ask`.

**Needs the person:** there is no `wsm run` (the Decided names it as a hook point): entering is
`wsm enter [SPACE]`, which `wsm cd` and agm's start hook run. Recommendation: no `wsm run`; if a
command that runs something in a space is wanted, `wsm run [SPACE] -- <cmd>` is `wsm enter`, then
the command in the space's directory (as `agm work run`), a small item of its own. Also: an agent's
start runs `wsm enter` inside the start hook's 15 s (anfs/claude's START_TIMEOUT), so with `auto`
a slow clone can be cut off; recommendation: keep it (ask, the default, never clones there), and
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
  the cascade root to subspace and a subspace's own, the machine's default and override, validate,
  wsm cd), install.bats, list.bats, validate.bats; anfs/claude guard.bats (a start test) and
  failsafe.bats: all pass. core's cd.bats fails on main before and after (anfs-p1yzv). `anfs tool
  check packages/wsm`: no new fail; help-time unchanged (91 ms before and after, the same run).
  The events repository's `tools/check --no-schema` ok (check-jsonschema is not on this machine).
