---
type: item
id: anfs-72pd1
title: "anfsd's and nats's state read around them: agm, wsm, anfs bug, anfs-bus, the ui, a hook"
kind: plan
state: draft
unit_id: 4oxn1ouk65
name: smokestack
created_at: "2026-12-24T05:14:33+08:00"
generated: {by: claude-code, at: "2026-12-24T05:03:35+08:00"}
---

# anfsd's and nats's state read around them: agm, wsm, anfs bug, anfs-bus, the ui, a hook

## Spec

One tool keeps each kind (core AGENTS.md, "One tool keeps each kind"; anfs-860hm): anfsd's state
(`$ANFSD_STATE_HOME`: its runs, agents, pid, inbox), nats's (`$XDG_STATE_HOME/nats`: config, link
files, users) and the event log (`$ANFS_STATE_HOME/events`, anfs's) are read through their tools'
commands. The ratchet (core's `tests/ownership.sh`) lists these as debts with this item, 11 lines
of `.ownership-allow`:

- agm's bin and runs.sh (anfsd's runs, agents and pid: research 5, 14 lines), wsm's implode (deletes
  anfsd's state directory), anfs bug's report.sh (anfsd's pid, nats's `link.env`), anfs-bus (nats's
  server config and the event log's files), nats's bus piece (anfsd's log), the ui's compose.yml
  (mounts nats's reader credentials and the event log).
- extensions: the claude adapter's wsm hook (anfsd's inbox summary).

When this is done:

- When a tool needs a run, an agent, the inbox or the bus's state, it shall call `anfsd`'s,
  `anfs inbox`'s, `anfs bus`'s or `anfs event`'s commands; `.ownership-allow` shall have no
  `:anfsd:`, `:nats:` or `:anfs:events` line, unless the item that removes it is a contract (a
  mount the ui is given, declared by its keeper).

Asked (answered below):

1. agm and anfsd (`bin/agm`, `lib/agm/runs.sh`: 20 hits). agm writes anfsd's control files
   (`agents/<id>/<role>/up|down`, `paused`, `redispatch/`) and reads its records (`runs/*/run.json`,
   `out.log`, `prompt.md`, `agents/*/state.json`, `anfsd.pid`): anfs-1msga moved anfs agent's
   commands into agm, and the rule now sends them through anfsd's. Recommended: now, a library of
   the anfsd package (`home/.local/lib/anfsd/`, `meta.keeps.library`) whose public functions do the
   operations rather than hand out paths (`anfsd_paused`, `anfsd_pause`, `anfsd_resume`,
   `anfsd_agent_wish <id> <role> up|down <by>`, `anfsd_agent_state`, `anfsd_runs` as TSV,
   `anfsd_run_read <id> record|event|prompt|log`, `anfsd_redispatch_request`), which agm sources: a
   library, not commands, because anfsd reads `agm status --json` at each start and SIGHUP and
   agm's run commands read every record. It needs `ppm install anfs/anfsd` once to link
   `lib/anfsd` (that restarts anfsd: yours). Later, the same in Go (`anfsd run ls|show --json`,
   `anfsd pause|resume`, `anfsd agent up|down`): one parser, but a release and a restart before agm
   can switch. The pid reads can use `anfs bus status anfsd --json`'s pid (below) either way.
2. wsm home move (`bin/wsm`): it rewrites anfsd's state files that name a moved path (agm's too:
   anfs-3l4nz). Which contract a keeper's records join a home move by? Recommended: the home
   adapter wsm already runs for harnesses (`wsm.d/<package>/home plan|move <old> <new>`), for any
   package; anfsd's adapter calls anfsd's own code (`anfs bus __home plan|move`), since a `wsm.d/`
   drop-in counts as wsm's code. Or a `home.moved` event each keeper handles (anfs-9h15d's
   handlers). Either is a new link: `ppm install anfs/anfsd` once.
3. The ui's compose.yml (2 lines): it mounts nats's reader credentials and the event log. The Spec
   keeps them as a contract, a mount the ui is given, declared by its keeper. Recommended: the
   declaration in the keepers' package.yml (nats: `users/reader`, core: the event log, each naming
   the container given it) and `ownership.sh` skipping a declared mount in that container's
   compose.yml; the other way, the ui reads both through the toolkit API (`anfs event ls` and a
   follow over rpc, the reader's credentials from an `anfs bus` read) and mounts nothing. Your
   call on the declaration's shape; until then the lines stay.

## Log

### 2026-12-24

- wsm home move deleted (the person, 2026-12-25: the move to XDG was a one-off; spaces and jobs are XDG's, a standard; elsewhere is a link); merged, not pushed:
  - kernel `5569f10d` (−979 lines): `wsm home move` (`--to`, `--back`, `home.moves`, implode's note),
    agm's `__home_move`, the old places `anfs_spaces_home` and `anfs_work_home` read (`~/spaces`,
    `~/work`: status `old`), the shell snippet's `WSM_SPACES_HOME_SHELL` mark and move wrapper, the
    guide "Move your spaces and jobs", wsm's `anfsd:state` ownership line and `home.bats`'s layering
    line; `home.bats` and `core/tests/work.bats` (a job now in the XDG work home) cover what is left.
  - extensions `1f4112c` (−215): anfs/claude's `wsm.d/claude/home` (the project folders and
    `.claude.json` keys a move renamed, anfs-dnde2's link fix) and its `home.bats`; the hook's
    `wsm config get` fallback for a wsm without `wsm home path`.
  - Left: `wsm home list` and `wsm home path` (the shell snippet and the claude hook read path);
    `WSM_SPACES_HOME` and `ANFS_WORK_HOME` (read by the libraries, the hook's gate and ~55 test
    files). Recommended: they go too (tests set XDG_DATA_HOME, the hook computes the path), a
    follow-up. The SDK (anfs-io/sdk's schema, the ui's vendored copy) still lists `wsm.home.move`
    until it is generated again.
- Made by anfs-860hm step 1 (the check, kernel 0e5c9235, extensions 56bf855): its anfsd, nats and
  event log debts.

- Six of the 11 lines gone (kernel `b0abd614`..`d09f25be`, extensions `b956e2e`), one commit per
  caller:
  - `anfs-bus:anfs:events`: the shipper row reads the log through core's new
    `anfs_event_backlog` (a shipper's offsets on stdin; what they leave unread per scope). A
    library function, not a command: it counts bytes and lines past anfsd's cursor map, where
    `anfs event ls` would parse every pending event. `anfs bus --time status shipper`: 58 ms
    (the row alone, below; the whole status was 3.0 s either way).
  - `anfs-bus:nats:state`: nats's bus.sh publishes `anfs_bus_link_text`, `anfs_bus_link_seen`,
    `anfs_bus_nats_shape` (was anfs-bus's `_bus_leaf_shape`) and `ANFS_BUS_NATS_SETTINGS` (for
    messages).
  - `bus.sh:anfsd:state`: the anfsd unit's log and its 0700 state directory are set by anfs/anfsd's
    own code (anfs bus, its install) before `anfs_bus_anfsd_unit`; bus.sh keeps the unit's shape.
  - `report.sh:anfsd:state` and `report.sh:nats:state`: anfs bug asks `anfs bus status anfsd nats
    --json` once a command. anfs bus status gained: service names alone read only their rows
    (0.1 s, was 3 s), and `--json`'s `pid` (anfsd's row, while it runs) and `role` (nats's row:
    hub, leaf or alone). report.bats stubs anfs bus.
  - `claude/hook:anfsd:state`: the inbox line from the new `anfs inbox summary` (`--grant read`;
    `--json` is anfsd's summary line as kept, answered before the other libraries load: 15 ms).
    Slower: the prompt hook 39 ms before, 55 ms after (20 runs each): one fork of anfsd's command
    is the price of not reading its file; a library would need `lib/anfsd` linked first.
- Left (5): agm's two, wsm's, the ui's two: the decisions above. No false positive among the 11.
- Tests: `bus.bats` 29 (one new: names alone, pid, role), `inbox.bats` 10 (one new: summary),
  `anfsd.bats`, `nats.bats`, dvm's `bus.bats`, `report.bats` 53, `ownership.bats` 10, claude's
  `hook.bats` 22: all pass but `inbox.bats`'s show and `hook.bats` 19 to 22, which fail the same
  on main (an `mcp` directory left among a session's files). `anfs tool check` anfsd, nats, core,
  claude: no new fail (anfsd's 6 as on main). `tests/ownership.sh` 0 on both checkouts. Merged
  `--ff-only`; nothing to reinstall.

**Decided:** (the person, 2026-12-25) question 1 as recommended: the anfsd package ships a library of operations (`anfsd_pause`, `anfsd_resume`, `anfsd_agent_wish`, `anfsd_runs`, `anfsd_run_read`, ...) that agm sources instead of anfsd's paths; later the same as anfsd's Go commands.

**Decided:** (the person, 2026-12-25) question 2: `wsm home move` is deleted. The move to XDG was a one-off: spaces live at `$XDG_DATA_HOME/anfs/spaces`, a standard; a person who wants them elsewhere links that path, and the other machines get fresh installs, so no one moves a spaces home again. Its rewrites of anfsd's and agm's files go with it.

2026-12-24 (Claude): question 1 built and merged (fast-forward), not pushed: kernel `64c0f656`,
`8cb686ae`.
- anfs/anfsd ships `~/.local/lib/anfsd/anfsd.sh` (`links:`, `meta.keeps.library`): `anfsd_pid`,
  `anfsd_reload` (SIGHUP), `anfsd_wake` (SIGUSR1), `anfsd_paused`, `anfsd_pause`, `anfsd_resume`,
  `anfsd_agent_wish <id> <role> up|down <by>`, `anfsd_agent_state` (one TSV line, the pending
  wish last), `anfsd_agent_log`, `anfsd_runs` (TSV), `anfsd_run_find`, `anfsd_run_read <id>
  record|event|prompt|log [--follow]`, `anfsd_run_has`, `anfsd_run_pending`, `anfsd_run_cancel`,
  `anfsd_redispatch_request`. agm's bin, runs.sh and upgrade.sh source it and name none of
  anfsd's files; the two agm lines of `.ownership-allow` are gone (3 left: wsm's, the ui's two).
- Claude's choices: two functions name a directory, never to read: `anfsd_run_where` (run show's
  `Files:`, for a person) and `anfsd_agent_home` (the directory anfsd gives `agm __exec` as
  `AGM_AGENT_DIR`: agm's own agent.json, attach's; status's `dir`). Without anfs/anfsd (agm's
  base: anfsd is not its dependency) there is no state to read and what asks anfsd is 69; with an
  anfs/anfsd older than its library (its anfs bus, no `lib/anfsd`: this Mac until the install)
  what reads or asks anfsd is 69, `agm status` lists the agents as `unknown` (anfsd reads it), the
  upgrade's before hook pauses nothing and says so. pause's help no longer names the flag's path
  (the one text change: "The flag is anfsd's (anfs bus status says it)").
- Behaviour: a diff of main's and the branch's agm on the same fixture state (run ls, show, logs,
  unhandled, paused, pause, resume, stop, the files written): identical but the times and that
  help line. Tests: agm's `runs.bats` 21, `upgrade.bats` 8, `agm.bats` 28 (pause and resume, up,
  down, status, attach against files the tests make; new: without anfsd, an older anfsd, agm
  names none of anfsd's files), anfsd's new `lib.bats` 5: all ok after the rebase; anfsd's
  `inbox.bats` show fails the same on main. `tests/ownership.sh` and `tests/layering.sh` 0;
  `anfs tool check agm, anfsd`: no new fail.
- Live: `ppm install anfs/anfsd` (the person's: it restarts anfsd) links `~/.local/lib/anfsd`;
  until then agm here says anfs/anfsd is older than agm (69). Later: the same in Go (`anfsd run
  ls|show --json`, `anfsd pause|resume`, `anfsd agent up|down`), not built.

**Decided:** (the person, 2026-12-25) question 3 is deferred until further notice: the ui no longer ships as a container (anfs/ui runs on the host's Ruby as the user service io.anfs.ui, 127.0.0.1:9292), so its `containers/ui/compose.yml` mounts are not what runs. They matter only if the ui goes back into a container, which the person keeps as an option; then this question comes back. The two allow lines stay until then.

2026-12-24 (Claude): the follow-up to question 2 built and merged (fast-forward), not pushed:
`WSM_SPACES_HOME` and `ANFS_WORK_HOME` are gone, the homes a standard (the person, 2026-12-25).
Kernel `d4459d98`, `dcfeec60`, `0a9d03c5`; extensions `99950be`; anfs/anfs `022a5e6`; runtime
`be98bec`; sdk `da14f37`.
- What reads the path: paths.sh's `anfs_spaces_home` and work.sh's `anfs_work_home`,
  `$ANFS_DATA_HOME/{spaces,work}` (`$XDG_DATA_HOME/anfs/`), nothing else; `anfs_conf_env_only`
  drops `ANFS_WORK_HOME`; agm's work.sh holds the path as `AW_HOME`; dsm's stores.sh's fallback
  the same. The claude hook's gate is `${ANFS_DATA_HOME:-${XDG_DATA_HOME:-~/.local/share}/anfs}/spaces`
  without a fork or wsm (a GUI-started Claude Code finds it too), and a directory below the home's
  link target counts (the person's link at that path). The shell snippet's export is gone:
  nothing needs it. anfsd: `config.Paths.Work` (its match plan named `$ANFS_WORK_HOME`, else the
  old `~/work`).
- `wsm home list` and `path` are `wsm home show` (`Spaces`, `Work`; `--json {spaces, work}`).
- Claude's choice: ppm show's kinds say a kind's class as `type` (anfs-y7xwg's `class` stopped
  the SDK's generator: a word Ruby's objects have; its one consumer reads only the name). The ui
  vendors sdk `da14f37`; fleet-ui stays at `4ddeab8`: the newer SDK's typed results break its views
  (its own job).
- Tests: the touched bats files (wsm's 20, agm's work, interaction and agm, core's conf,
  organization, push, scope, work, source*, ppm's and pcm's scope, anfsd's inbox, hrm's, dvm's,
  claude's hook and failsafe, dev's hooks) set the XDG tree, not either variable: all pass but
  ones that fail the same on main (core work.bats's ANFS_LIB test, anfsd inbox's show, dvm's
  `anfs device`, claude hook.bats 19 to 22). Go config, postmerge, cmd/anfsd ok; the SDK's 81 and
  RuboCop ok; the ui's 3 failures as on main. `tests/ownership.sh`, `tests/layering.sh` 0;
  `anfs tool check` wsm, agm, core, dsm, claude: no new fail.
- The wsm coordinator.bats snippet test (exported `WSM_SPACES_HOME`) is now "exports no spaces'
  home, asks wsm nothing"; it passed on main here.
- Left to the person: a new shell (this one's `WSM_SPACES_HOME` and `WSM_SPACES_HOME_SHELL` are the
  old snippet's, read by nothing now); anfsd rebuilt or released for its plan's work path.
- `wsm home` deleted (the person, 2026-12-25: the paths are a standard, `$XDG_DATA_HOME/anfs/{spaces,work}`,
  so a command to say where they are has no use); merged, not pushed:
  - kernel `50998b8b`: `wsm home show`, its group, help and `home.bats` (its fresh-machine check,
    nothing in home outside XDG and `~/spaces` not read, moves to `install.bats`); the help's
    epilogue prints the spaces' home whatever its length (it fell back to `wsm home show`); wsm's
    README "The homes", core AGENTS.md and the architecture overview say the path and that
    elsewhere is a link at it. `wsm ls --json` and `wsm show <space> --json` give each space's
    `dir` already (null for one not installed; `manage.bats`, `install.bats` hold it).
  - sdk `f924400`: the schema and the Ruby stubs from kernel main, `wsm.home.show` gone; kernel
    `f200b230`: the ui's vendored copy (sdk `f924400`). fleet-ui's pinned SDK left (its own fix).
    Extensions: no mention.
  - Tests: wsm's install, manage, list (92 ok); the SDK's 81 and RuboCop ok; `tests/ownership.sh`,
    `tests/layering.sh` 0; `anfs tool check` wsm: no new fail. The ui's suite not run (its gems
    are the container's): it calls no `wsm.home` method; the vendored SDK loads.
