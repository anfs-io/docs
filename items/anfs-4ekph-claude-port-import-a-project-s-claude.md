---
type: item
id: anfs-4ekph
title: "claude-port: import a project's Claude Code sessions from another Mac, as a claude package tool"
kind: task
state: ready
unit: harnesses
needs: person
alias: [hammer]
created: 2026-12-25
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
