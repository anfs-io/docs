---
status: done
summary: pcm snapshot is a group, pcm ps a list like pmm ps, pcm list ends in FROM; the shared commands' drift fixed (pcm 0.5.0, pmm 0.2.1)
started_at: "2026-12-14"
completed_at: "2026-12-14"
---

# Log: records/anfs-sx8k-cli-parity.md (core c2ab284, pcm 0.5.0, pmm 0.2.1; anfs-dev 531d75b, dev 0.1.19)

Worked in worktrees (`~/work/cli-parity`, `~/work/cli-parity-dev`), fast-forwarded into main, not pushed.
Status is `done`, not `verified`: three tests in the named files failed, all failing on main before
this change (below), and three questions are open.

## Step 1: the two tools side by side, before

From `pcm help <cmd>` / `pmm help <cmd>` at core 7473942 (pcm 0.4.4, pmm 0.2.0).

| Command | pcm | pmm | Drift |
| --- | --- | --- | --- |
| `up` | `up [options] <service>...` (passthrough to compose; detached unless `-d`) | `up [--console] [--gui] [--vnc] [--provision] [--media M] [--share P] [-p PORT] [machine...]` (none: a project's) | none that shares a meaning: `--share`/`-p` are pmm's, compose has its own ports and volumes |
| `down` | `down [-f] [options] <service>...`, `-f` stops dependents first | `down, stop [machine...]` | pcm had no `stop` alias; pmm has no `-f` (no dependents) |
| `list` | `list, ls`; CONTAINER STATUS VERSION; keys container status version description upstream license url memory toolkit | `list, ls [-a]`; MACHINE STATUS IMAGE ADDRESS FROM; `-a`: in a project, every machine | pcm had no FROM; `-a` has nothing to mean in pcm (no projects) |
| `ps` | `ps [options] [service...]`: podman ps passed through (podman's columns, `-a` = stopped too, no `--json`) | `ps [-a]`; NAME ARCH BACKEND PID SSH FROM, list flags, `--json` | different syntax, flags and semantics |
| `show` | `show <service>`; unknown: 1 "unknown service" | `show <machine>`; unknown: 1 "machine 'x' not found (see: pmm list)" | wording |
| `path` | "Print the path of a service definition"; unknown: 1 "Service 'x' not found" | "Print the definition directory"; unknown: 1 | summary, wording |
| `cd` | `cd [service]` | `cd [machine]` | none |
| `validate` | first line "Check services against pcm conventions"; unknown: 1 "unknown service"; nothing to check: 1 | "Check definitions (all if none given); up runs it first"; unknown: 1; nothing: 0 | summary; nothing-to-check exit |
| `install` | `install [-y] <service-spec>...` | `install [-y] <machine-spec>...` | none |
| `remove` | `remove, rm [-y] [-f] <service>...`; unknown: 1 "unknown service" | `remove, rm [-y] <machine>...`; unknown: 1 | wording; `-f` is pcm's (dependents) |
| `implode` | `implode [-y]` | `implode [-y]` | none |
| `config`, `completion` | from lib/anfs | same | none |
| `exec` | `exec [-u USER] [-s NAME] [options] <service> <word>...`; unknown: 64; no command: 1 | `exec [-u USER] [options] <machine> <cmd>...`; unknown: 1; no command: 64 | arg kind; both exit codes |
| `shell` | `shell [-u USER] [-s NAME] <service>`: no command, no passthrough; unknown: 64 | `shell, ssh [-u USER] [options] <machine> [word...]`; `-- cmd` is exec | `--` form; arg kind; exit code |
| `reset` | `reset [-y] <service> [snapshot]`; unknown: 1 printing a `Usage:` line; no snapshot: hint `pcm snapshot <name>` | `reset [-y] <machine> [snapshot]`; unknown: 1; hint `pmm snapshot list` | wording |
| `snapshot` | `snapshot [-y] <service> [snapshot]`: saves, or (no name) lists `* s1` lines | group: `list` (NAME BUILD), `create [-y] <m> [s]` (no name: the time), `remove [-y] <m> <s>` | the form |

Exit codes elsewhere agree (64 usage, 77 a confirm with no terminal, 1 not there). `--json`: only
the lists have it in both; `show` has none in either.

## What changed (user-visible, old → new)

pcm 0.5.0:

- `pcm snapshot <svc> <name>` → `pcm snapshot create <svc> [name]` (no name: named for the time,
  as pmm's; prints `(pcm reset <svc> <name>)`).
- `pcm snapshot <svc>` (list, `* s1`) → `pcm snapshot list <svc>`: a list, `NAME STATUS`
  (`active`), `--json`, the list flags.
- New: `pcm snapshot remove [-y] <svc> <snapshot>` (its images, data, record; refuses the active
  one: reset first). `complete_snapshot` completes snapshot names.
- The old form is exit 64: `pcm: 'pcm snapshot <service> [name]' is now 'pcm snapshot create
  <service> [name]'; 'pcm snapshot list <service>' lists them` (`snapshot_old_form`, called from
  `bin/pcm`; `-h` passes).
- `pcm ps [podman flags] [service...]` (podman ps) → `pcm ps [pattern...]`: a list of running
  containers, `NAME STATUS SERVICE IMAGE PORTS FROM`, `--json` adds `container`, `oneoff`; the list
  flags, not podman's (`pcm ps -a` is now 64). SERVICE is the compose service, or a one-off's own
  name, which is what `pcm logs -s` takes.
- `pcm list`: `CONTAINER STATUS VERSION` → `CONTAINER STATUS VERSION FROM` (`local`,
  `source/<alias>`); `--json` gains `from` (added, nothing renamed). No `-a`.
- `pcm down` gains the alias `stop`.
- `pcm shell <svc>` → `pcm shell <svc> [-- <cmd>...]`: with a command it is `exec`, as pmm's;
  passthrough as pmm's.
- `pcm exec ... <word>...` → `<cmd>...` (usage line); no command is 64 with pmm's message.
- An unknown service in `exec`, `shell`, `snapshot *`, `reset`, `show`, `path`, `remove`,
  `validate`: exit 1, `pcm: service 'x' not found (see: pcm list)` (was 64 in exec/shell/snapshot,
  and various wordings).
- `pcm validate` with nothing to check: exit 0 (was 1). Summaries of `path`, `validate`, `list`
  read as pmm's.

pmm 0.2.1:

- `pmm shell <machine> [word...]` → `[cmd...]` in the usage line; its help says `-- <cmd>` is
  exec. Nothing else in pmm drifted from what pcm now does.

Docs: core AGENTS.md (the verbs paragraph: what pcm and pmm share and what stays each tool's; pcm
section: list/ps/snapshot; the key table: `pcm list` with `from`, new rows `pcm ps` and `pcm
snapshot list`; rule 5's list; the `--passthrough` example), `pcm-containers` skill (exec/shell,
snapshot, workflow), pcm README (logs → ps's SERVICE). `pmm-images` shows no changed command.

Readers outside core (anfs-dev, dev 0.1.19): `ppm container snapshot` (create with a name, `snapshot
list` without), `ppm container` list (`pcm ps <name> --columns=status`), the round trip's pcm checks,
the anfs-test-* compose comments. `containers/ui` reads `pcm list --json` only (a key added).

## Commits

- core c2ab284 `pcm 0.5.0, pmm 0.2.1: the commands pcm and pmm share mean the same`
- anfs-dev 531d75b `dev 0.1.19: pcm 0.5.0's snapshot group and ps list`
- docs: this log, the plan's status, two BACKLOG entries

## Tests

Run in a temp HOME with XDG inside, `ANFS_TESTS_PMM_PCM=1`, `timeout 300 bats <file> </dev/null`.

- New `packages/pcm/tests/box.bats` (13): the group, the old form, list/`--json`, create with no
  name, remove (asks, the images, the active one), reset/exec/shell exit codes and wording, `shell --
  cmd`, the usage lines, `stop`, `complete_snapshot`. All pass.
- `pcm/tests/sources.bats` (18; list with FROM, `-a` refused, ps: columns, one-off, `--json`,
  filters, podman's flags refused, empty, podman failing): pass. `remove.bats` 3, `validate.bats`
  10, `run.bats` 21, `logs.bats` 8, `privileges.bats` 8, `provision.bats` 13: pass.
- `pmm/tests/machine.bats` 16 (one new: usage lines, `stop`, `ssh`), `project.bats` 13: pass.
- `anfs/tests/registry.bats` 69 (the `pcm ps` and `pcm snapshot list` headers added to rule 5's
  list): pass.
- Failing, and failing the same on main at 7473942 (BACKLOG, Toolkit):
  - `pcm/tests/manifest.bats` 20 "machine resize: running containers and no terminal, without -y:
    nothing done": `` `[ "$status" -eq 1 ]' failed ``
  - `pcm/tests/toolkit.bats` 3 "macOS: compose runs with the grant's token in its environment":
    `` `[[ "$output" == *"ANFS_RPC_TOKEN=wtok-secret"* ]]' failed `` (compose_run exits 127)
  - `anfs/tests/pcm-local-env.bats` 2 "a directory with only local.env is no definition: not
    listed, shadows nothing": `` `[ "$status" -eq 0 ]' failed ``

## Open questions

*Answered by the person, 2026-12-15:* 1, no `pmm down -f` (a kill without poweroff would be
`--kill`, if ever wanted); 2, `pcm list -a` comes with pcm's project files (04, decided); 3, the
columns as built (NAME, STATUS, SERVICE; `pcm list` keeps CONTAINER).

1. **`pmm down -f`.** The plan's row names `down -f` as a flag to share. pcm's `-f` stops running
   dependents first; a machine has no dependents, and the only other meaning (skip the guest's
   poweroff, kill at once) is a different one, so by the rule it was not added. Is there a meaning
   the person had in mind?
2. **`-a` in pcm.** pmm's `-a` widens `list`/`ps` from a project to everything; pcm has no projects,
   so it was not added (`pcm list -a` is 64). It comes with pcm project files, if 04's `init` brings
   them.
3. **pcm ps's columns** were chosen here: NAME is the service's name (as pmm ps's NAME is the
   machine's), STATUS podman's text (`Up 2 hours (healthy)`), SERVICE the compose service or a
   one-off's name. The plan's "NAME STATUS ... FROM" leading columns are taken as the resource column
   then STATUS: `pcm list` keeps `CONTAINER` and `pmm list` `MACHINE` (AGENTS.md rule 1,
   `registry.bats`), and `pmm ps` has no STATUS (every row is running). Confirm, or say which.

Also noted, not done: `lib/anfs/cli.sh`'s header comment still gives `pcm ps` as a passthrough
example (anfs package, left alone while the skills work changes anfs); pcm's `run`, `logs` and
`provision` still exit 64 for an unknown service (04's rows; BACKLOG).
