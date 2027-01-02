---
type: item
id: anfs-9gzap
title: "cc remembers its Claude Code session per shell: cc-resume with no argument resumes it"
kind: task
state: done
unit_id: 4oxn1ouk65
created_at: "2026-12-18T10:16:58+08:00"
generated: {by: claude-code, at: "2026-12-18T10:16:46+08:00"}
---

# cc remembers its Claude Code session per shell: cc-resume with no argument resumes it

stack/claude's `cc` shortcuts (`home/.config/sh/20-tools/claude.sh`, zsh and bash). Today the person
copies the uuid Claude Code prints on exit and pastes it after `cc-resume`. The wrapper should remember
the session it just ran, in the shell that ran it, so `cc-resume` / `cc-yolo-resume` with no argument
resume it.

## Requirements

- `cc` (and every variant) records the session's id after claude exits, in a shell variable
  (`CC_SESSION_ID`, not exported): per shell, never a file shared between shells. Claude's terminal UI,
  output and exit status are untouched.
- `cc-resume [id]` / `cc-yolo-resume [id]`: the argument, else the recorded id, else today's picker
  (`--resume` with none). The continue variants stay as they are.
- A resumed (or continued, or picked) session's id is recorded too, so resuming twice in a row works.

## Design

No scraping of claude's output. The id is known up front where it can be, and found on disk only
where it cannot:

- **New session**: the wrapper makes a uuid (`uuidgen`, lowercased; else
  `/proc/sys/kernel/random/uuid`) and passes `--session-id <uuid>`.
- **`--resume <uuid>`**: that id (claude keeps it unless `--fork-session`, per `claude --help`).
- **`--continue`, the picker, `--resume <name>`, `--fork-session`**: after exit, the newest transcript
  `<CLAUDE_CONFIG_DIR or ~/.claude>/projects/<cwd, every non-alphanumeric a ->/<id>.jsonl` modified since
  the wrapper started (a marker file keyed by the shell's pid, removed after). Names and mtimes only.
- Subcommands (`cc doctor`, `cc mcp ...`), `--help` and `--version` pass through unrecorded.

## Tasks

- [x] claude.sh: `cc` and its variants as functions; `_invoke_claude` records `CC_SESSION_ID`
- [x] bats tests (a stub claude), under bash and zsh
- [x] README; package.yml 0.2.0
- [x] merged into stack main, live on this host through ppm
