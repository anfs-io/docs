---
type: item
id: anfs-4ekph
title: "claude-port: import a project's Claude Code sessions from another Mac, as a claude package tool"
kind: task
state: done
unit_id: cwsm3qeznf
needs: person
name: kerchief
created_at: "2026-12-25T15:33:47+08:00"
closed_at: "2026-12-25T15:50:59+08:00"
generated: {by: claude-code, at: "2026-12-25T15:32:51+08:00"}
---

# claude-port: import a project's Claude Code sessions from another Mac, as a claude package tool

## What

The person's `~/claude-port` (a ~430-line bash script written by an agent on another Mac,
notes in `~/claude-port.md`) imports one project's Claude Code memory, conversations and
uploaded files from another Mac over ssh, and writes a BOOTSTRAP.md for the agent that resumes
there. Make it an anfs tool shipped by the claude package (extensions `packages/claude`), on
core's libraries and today's grammar (anfs-gptfs), with bats tests for every case the notes
list as tested. The original stays as it is: it keeps working until the new one passes the same
cases.

## Behaviour to keep (from the notes)

- The old Mac is never written to.
- Everything lands in a staging folder and is checked first; any failure or conflict before the
  final step changes nothing.
- `-n` is a full rehearsal (connect, copy, handoff note, checks), not a printed plan.
- What differs here is never replaced without `--force`; MEMORY.md is merged by line.
- A session already present under another project is refused, even with `--force`.
- Undo restores the exact prior state, and refuses if the files were used since.
- Local-only files are listed by name, never by content; credentials are stripped from remote
  URLs.
- The handoff note comes from a throwaway copy of the session (`claude -p --resume ID
  --fork-session --no-session-persistence --safe-mode --tools ""`, the prompt on stdin); its
  failure never fails the import.

## What anfs already has

Nothing moves an agent session between machines. `wsm` moves spaces on one machine (`wsm
move`, `wsm home move`), `ppm move`/`anfs move` move resources between sources, the
"handoff" items (anfs-1fws) are a design handoff, and agm's harness contract (`agm help
harnesses`: `mcp list`, `hooks`, `guard`) has no session export or import. Core never names a
harness, so the tool is the claude package's.

**Needs the person:** a generic contract for moving an agent session to another machine
(`agm session import HOST --from DIR`, say, with each harness's adapter doing the copying and
the handoff note: `adapter session stage|install` behind it). Rec: not now. One harness needs
it today, and the rule is a contract when a second wants it. `claude-port` is built so it can
sit behind one later: the harness-specific parts (where Claude Code keeps a project's sessions,
memory and uploads; the handoff prompt) are separate from the generic ones (ssh, staging, the
checks, the undo record, BOOTSTRAP.md's facts).

## Log

### 2026-12-28

- Alias hammer renamed jigsaw (pasture Q13's note, walnut anfs-wzp7s: an alias is never reused): hammer was given again to anfs-olgam, which keeps it, this item being closed.

### 2026-12-26

- Linux, either side (claude 0.10.0, extensions af12d36): what assumed a Mac is gone; the conversations' directories rewritten to here's
  What assumed a Mac: the wording (another Mac, the old Mac), BOOTSTRAP.md's machines (no system;
  `hostname -s` with no fallback), `CLAUDE_IMPORT_PATH` (no Linuxbrew), ssh asking for a tty with
  the script on stdin, the source directory always its physical path, and the conversations kept
  the old machine's directories (`/home/ansible/spaces` in every `cwd` and path). Already per side
  and portable: each home (`~/...` in the plan), `CLAUDE_CONFIG_DIR`, the project folder's encoded
  name (worked out there), the tools the scripts use (`date -r FILE`, `find -mmin`, no `stat` or
  `sed -i`; `shasum` or `sha256sum` here), the control socket in `/tmp`, the handoff's
  `--fork-session --no-session-persistence` (both in claude 2.1.358's help). Nothing of the
  keychain, `~/Library` or credentials is copied.

  Changed: "machine" throughout; BOOTSTRAP.md's table has a System column (`sw_vers`,
  `/etc/os-release`) and says when the operating system changed; `uname -n` when there is no
  `hostname`; Linuxbrew on `CLAUDE_IMPORT_PATH`; `ssh -T`; the logical path when only it has a
  sessions' folder (Claude Code started through a link); the staged `.jsonl` files (subagents' too)
  have the old project, sessions', memory's and uploads' directories rewritten to here's in one
  pass, whole paths only, each file's time kept, so a later import is still the start of the copy
  here. `import.bats` 39 of 39 (six new Linux cases: node2's shape, `uname`, `hostname`, `id` faked
  per side); the claude suite 98 of 103, the five failing on main too (guard.bats 1-4, hook.bats's
  wsm.anfs); `anfs tool validate` 0 fails; ownership and calls pass. GNU sed itself untried here
  (none installed): the first real import from node2 is the end-to-end test,
  `claude-import create ansible@node2 --from ~/spaces --to ~/.local/share/anfs/spaces/rws/technical`
  (or `node2`, its ssh config's User ansible), then `claude-import run NAME -n`.

### 2026-12-25

- state: ready → done (claude-code)
Built: `claude-port` in the claude package (extensions, 0.8.0), on core's libraries, `anfs tool
validate` every row ok; `packages/claude/tests/port.bats`, 28 cases, every one the notes list as
tested and more. The original `~/claude-port` and its notes are untouched.

- **The commands** (the grammar, anfs-gptfs): what the tool keeps is imports (`meta.kinds`:
  `imports`, class state, noun `import`), so the import is `claude-port import create HOST
  --from DIR` (typed `import new`) and undo is `claude-port import remove [ID]` (`import rm`):
  create's inverse in core's verbs file, an import's DELETE. `import list` and `import show` are
  the kind's list and show; `help bootstrap` the topic on BOOTSTRAP.md and the handoff note.
  `session import` was the other shape: it would need a sessions kind with its own list and show,
  and its undo has no verb.
- **Where things live**: undo records `~/.local/state/claude-port/imports/<YYYYmmdd-HHMMSS>/`,
  staging `~/.local/state/claude-port/staging/<random>` (copied into place, never moved, so it
  need not share Claude's filesystem), the dry run's preview
  `~/.local/state/claude-port/preview/BOOTSTRAP.md`, the run lock beside them; the ssh control
  socket stays in `/tmp` (macOS's socket path limit). One setting, `CLAUDE_PORT_PATH`: the folders
  put first on PATH on each side to find claude.
- **What differs from the original, and why**: the plan and the run are THING CHANGE STATUS
  DETAIL rows (`session:<id>`, `uploads:<id>`, `memory:<file>`, `bootstrap:BOOTSTRAP.md`), with
  `--json`, notes on stderr, the next step a `next:` line (core's plan shape); a conflict exits 1
  (a refused row), not 3; `-f` is `--force` (the siblings' meaning) and `--from` has no short
  form, so an old `-f DIR` is a usage error, never a force; undo removes only the folders the
  import made (the original pruned any empty folder under the project's and left an empty
  `uploads/`); undo with `--force` over files changed since asks first (`-y`), a plain undo does
  not; one run at a time (a lock), and a staging folder a killed run left is removed by the next;
  a connection lost while writing BOOTSTRAP.md now stops the run with nothing changed (the
  original would write one with its facts missing); checksums are SHA-256. The checks and the
  install run in the tool (bash 5); the scripts sent to the old Mac are the original's, still
  bash 3.2.
- Not done: a run between two real Macs, resuming there, Linux. The person's first real import
  is the end-to-end test: `claude-port import create <old Mac> --from <dir> -n` first.

### 2026-12-25, the redesign

Before the first real run the person approved a redesign (the plan, as written): built as one
more merge in extensions (claude 0.9.0) and one in the kernel, `anfs tool validate` every row
ok, `tests/import.bats` 32 cases, the claude suite 95 of 96 (hook.bats's wsm.anfs, failing on
main too). The original `~/claude-port` stays as the fallback.

- **Renamed** `claude-import` (the command, `~/.config/claude-import`,
  `~/.local/state/claude-import`, `CLAUDE_IMPORT_PATH`, the completion, the tests), no
  compatibility for the old name. The item's title keeps the old one.
- **The commands**: `import create SOURCE [--from DIR] [--to DIR] [-s ID]... [--name NAME]`
  checks SOURCE with `ssh -G` (nothing connects) and saves a plan, named by a word no import
  here has (`next: claude-import run NAME -n`); `import run NAME [-n] [-f]`, `-n` the whole
  rehearsal with its result recorded on the import, a second run of a made import refused (73,
  `next:` its remove); `import list` (planned, rehearsed, imported, changed, partial), `import
  show NAME` (the sessions with their resume lines), `import remove NAME` (undoes a made import,
  deletes a plan's record). `-i` on create asks for SOURCE, `--from` and the sessions, then
  confirms. The end of `run` and `show` list each session's id, date, the first 60 characters of
  its first prompt (text output only: never the log, a record or `--json`) and its resume line.
- **The names**: dsm's alias words moved to core, `lib/anfs/words`, which any tool may read; dsm
  reads them there. `IMPORT` (a row) and `SESSIONS` (a column) added to core's columns.yml.
- **Differs from the plan**: the state word is `changed`, not "changed since"; `partial` stays
  (a run that stopped part way); FROM and TO are `--json`/`--columns` keys, not shown (80
  columns); two repositories merge, not one (the word list and the column words are core's);
  of two made imports, the later is taken back first (refused otherwise, as before).
