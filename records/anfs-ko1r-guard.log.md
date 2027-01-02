---
plan: chorus/01-guard
job: chorus-guard
created_at: "2026-12-11T18:02:24+08:00"
summary: stack/chorus 0.1.0 with projects, chorus check, brief, skip, hooks and the Claude Code adapter; the chorus skill; obsidian 0.8.0 without chorus
---

# Log: records/anfs-ko1r-guard.md

The job was made by hand as git worktrees (`~/work/chorus-guard/{stack,docs}`, branch
`chorus-guard`), not with `anfs work`, which is not installed on this Mac. Nothing was installed,
pushed or merged; the live checkouts under `~/.local/share/anfs/sources/` were not touched.

## What was built

**`stack/chorus` 0.1.0** (`packages/chorus/`), `chorus` in `~/.local/bin`, an anfs tool on core's
libraries (bootstrap header and lib order as before, plus `files.sh`; `anfs_tool_paths chorus`
for `CHORUS_{CONFIG,STATE,CACHE}_HOME`; no settings, so no `chorus.env` and no `config` group).

- **`chorus ls`, `chorus show`**: moved from stack/obsidian unchanged; `chorus.bats` moved with
  them (only its `Run:` line changed) and passes.
- **Projects**: `~/.config/chorus/projects/<name>.yml` (`source: {type: chorus, path}`, `repos:`,
  `level: block|warn`, default block). `chorus project list|show|add|remove` (`cli_group
  project`). `list` is `PROJECT LEVEL SOURCE REPOS` (`repos[]` a list key; `source_type`, `file`
  in `--json` only); `show` gives each repo's git common directory; `add` writes paths absolute
  with `~` for home, as JSON-quoted YAML strings, warns (and writes anyway) for a source that does
  not exist or a repo that is not a git repo yet, refuses an existing project (73); `remove` asks
  (`anfs_confirm`, `-y`) and deletes the file only. A file that cannot be read (not YAML, not a
  map, source not a map or without an absolute path, a type other than `chorus`, a level other
  than block/warn, repos not a list of paths) is a warning naming it, and the project is skipped.
- **The cache**: one yq per project file into `$XDG_CACHE_HOME/chorus/projects.tsv` (with each
  repo's and the source's canonical common directory, from one `git rev-parse` each at build
  time); rebuilt when the projects directory or a file is newer than it, its header line differs,
  or a listed repo that was not a git repo has become one. `check` and `brief` read only that.
- **`chorus check <path>`**: the plan's rule, in order. The path's nearest existing directory,
  then one `git rev-parse --path-format=absolute --git-common-dir --git-dir --show-toplevel`;
  the branch from the worktree's `HEAD` file and the default branch from `refs/remotes/origin/HEAD`,
  else `main`, else `master` (loose or packed refs), else `main`, all read as files (git is asked
  only in a reftable repo). Verdicts `not governed`, `allowed`, `warn`, `block`; exit 1 for block
  only. A person sees one line for block, warn and a skip's reminder, nothing otherwise. `--json`:
  `{path, project, repo, branch, default, verdict, level, reason, brief, skip}`.
- **`chorus brief [dir]`**: about ten lines: the project and level, its source, where this is
  (the repo, branch and what check says; or "its source"; or "the directory that holds its source
  or a repo it governs"), the repos it governs, what the project expects (work off the default
  branch: "a branch"; findings to the source; load the `chorus` skill; a skip is the person's,
  never asked for), and the live skip. Nothing outside every project.
- **`chorus skip <reason> [--project] [--for]`**, `skip list`, `skip end`: `cli_group skip
  --default new`. Default 1h, at most 24h (`25h` is a usage error), durations `30m`, `2h`,
  `1h30m`, `1d`. Appends `{at, project, until, reason, by}` (ISO 8601 UTC) to
  `$XDG_STATE_HOME/chorus/skips.jsonl`; `by` is `agent` with `CHORUS_AGENT` set, else `$USER`.
  `skip end` appends `{at, project, end: true, by}` (the file is append-only). `skip list`:
  `PROJECT STATUS UNTIL REASON BY` (`live`, `ended`, `expired`; `at` in `--json`), the live ones
  and the last 20.
- **`chorus hooks status|install|remove`**: one harness, `claude-code`. "Installed" is an
  installed ppm package (its tracker) whose source `package.yml` declares `meta.agent:
  claude-code` (one yq over every installed package's manifest). `status` is `HARNESS STATUS
  PACKAGE` (`settings` in `--json`); `install` writes the adapter of each installed harness and
  says which it skipped; `remove` takes every one out.
- **The Claude Code adapter**, `~/.local/lib/chorus/claude/{hook,settings}` (`links:
  [.local/lib/chorus/]`):
  - `settings install|remove|status [--json]`, stack/claude's writer with its `MERGE` expression
    owning `/chorus/claude/hook$` instead and no statusLine: SessionStart `hook session-start`
    (5 s), PreToolUse matcher `Edit|Write|MultiEdit|NotebookEdit` `hook pre-edit` (5 s), exec form
    (`command` the absolute path, `args`). Everyone else's handlers (the person's, stack/claude's
    `/wsm.d/claude/hook`) are kept in place; a link is refused, a non-object refused; status `ok`,
    `missing`, `outdated`, `invalid`, `refused`.
  - `hook session-start`: `chorus brief` of the input's `cwd` on stdout; also appends `export
    CHORUS_AGENT=claude-code` to `CLAUDE_ENV_FILE` (once).
  - `hook pre-edit`: `tool_input.file_path` or `notebook_path` (relative: joined to `cwd`) to
    `chorus --json check`. block: `permissionDecision: deny` with the reason and the brief; warn,
    or a change a skip lets through: `additionalContext`, no decision; otherwise nothing. Before
    running chorus it exits 0 unless the projects directory exists and a `.git` is at or above the
    path (a walk, no fork). Bash patterns, no jq, no library; runs under `/bin/bash` 3.2 (tested).
- **`install.sh`**: `post_install` runs the package's own `chorus hooks install` (a refusal is
  `ppm_fail`) and says how to declare a project; `post_remove` runs `chorus hooks remove`. Nothing
  is written into `~/.config/chorus`.
- **README** (the tool, the projects, check, brief, skip, the adapters, the documents' section
  moved from obsidian, the tests) and stack's **AGENTS.md** (chorus is chorus's package now; the
  keys of `project list`, `check --json`, `skip list`, `hooks status`; a paragraph on chorus's
  adapters under "Harness adapters").

**The skill**: `skills/chorus/SKILL.md` (when: any change in a managed project, or when a brief or
a block says so; what: `chorus brief` first, the plan before code, off the default branch, never
ask for a skip, findings to the source) and `skills/chorus/references/method.md`, the old
`skills/methodology.md` moved unchanged. `grep -rn methodology` in stack found nothing else that
references it (the only hit was inside the file itself). In docs, `records/mwuwe6que9-chorus.md` (decision 3)
and this plan still name `stack/skills/methodology.md`; they were left as written.
`chorus-hello` is unchanged.

**stack/obsidian 0.8.0**: `chorus`, `chorus.zsh`, `chorus.bats`, the chorus half of
`helper.bash` and the README's chorus section leave it; its description, `install.sh` header and
README intro lose chorus.

### Claude Code's hook protocol, as checked

Checked 2026-12-11 against https://code.claude.com/docs/en/hooks (the page and its `.md`):

- Input on stdin: `session_id`, `transcript_path`, `cwd`, `permission_mode`,
  `hook_event_name`; PreToolUse adds `tool_name`, `tool_input`, `tool_use_id`. `Write`/`Edit`
  have `tool_input.file_path` ("always absolute"). The page lists no fields for `NotebookEdit` or
  `MultiEdit`; `notebook_path` is NotebookEdit's field as the tool defines it, and MultiEdit is
  not among the tools the page names (it stays in the matcher, as the plan says: harmless).
- PreToolUse decisions go in `hookSpecificOutput` (`hookEventName: "PreToolUse"`,
  `permissionDecision` `allow|deny|ask|defer`, `permissionDecisionReason`, `additionalContext`,
  `updatedInput`), read on exit 0. A deny's reason is shown to Claude; an allow's goes to the
  debug log only. **`allow` skips the permission prompt**, and the page describes a
  hookSpecificOutput with no `permissionDecision`. `additionalContext` is added beside the tool
  result. Plain stdout of PreToolUse is not added to context.
- SessionStart: plain stdout on exit 0 is added to Claude's context (or `additionalContext` in
  JSON); `source` is `startup`, `resume`, `clear`, `compact` (or `fork`). `CLAUDE_ENV_FILE` is
  given to SessionStart (and Setup, CwdChanged, FileChanged) hooks; `export` lines appended there
  reach later Bash commands.
- Matchers: only letters, digits, `_`, `-`, spaces, `,` and `|` is an exact name or a list of
  them; anything else is an unanchored JS regex. `Edit|Write|MultiEdit|NotebookEdit` is the list
  form. `timeout` is in seconds (default 600 for a command hook). A command hook with `args` is
  spawned directly with no shell.

## Deviations from the plan, and why

1. **Warn sends no `permissionDecision`** (the plan: "Warn: allow, the message as additional
   context"). The documentation of the day says `allow` skips the person's permission prompt, so
   a warning would have auto-approved edits the person had not approved. With no decision the
   message is still added as `additionalContext` and the person's permission rules apply. The
   same for a change a skip lets through.
2. **The brief also answers in the directory that directly holds a project's source or a
   governed repo** (never `$HOME` or `/`). The plan's rule ("in a governed repo, or in a
   project's source") gives nothing in `~/spaces/anfs-dev`, which is not a git repo and not in
   `docs/`; the plan's Verification expects a session started there to open with the brief. A
   worktree of the source (a job's `docs`) also counts as the source, matched by common directory.
3. **`chorus skip <reason>` is `chorus skip new <reason>`**: cli.sh's `--default` takes an option
   where the sub-command goes, not a word, so the script puts `new` in before `cli_dispatch` when
   the word after `skip` is not a sub-command (`_skip_shorthand`). `chorus skip list` and `chorus
   skip end` are as planned; a reason that is exactly `list`, `ls`, `end` or `new` needs `skip
   new`.
4. **`check --json` for a path that is not governed prints an object** (`verdict: "not
   governed"`, nulls), not nothing: a reader of `--json` always gets JSON. Without `--json` it
   prints nothing, as planned. Keys added beside the plan's: `default` and `skip`.
5. **The "one bash start and a directory walk" fast path is in the hook**, not in `chorus check`:
   `chorus` always loads its libraries (about 25 ms). The hook does the walk and the projects
   directory test before starting chorus, so an edit outside every git repo costs one bash start
   (about 12 ms measured). A governed path through `chorus check` is 33 ms (below).
6. **`references/method.md`**: the plan's Files table name, rather than keeping
   `methodology.md`.
7. **The adapter also writes `CHORUS_AGENT` into `CLAUDE_ENV_FILE`** at SessionStart, so a skip
   run from an agent's Bash is recorded `by: agent`; the plan says `CHORUS_AGENT` is "set by an
   adapter" without saying how it reaches the agent's shell.
8. **`source.type` other than `chorus` makes the project file invalid** (warned, skipped): it is
   the only source in this plan.
9. **obsidian is bumped by hand to 0.8.0** (a minor: a tool leaves the package). anfs-dev's
   pre-push hook, which bumps patch levels at push, leaves a version already raised in the range
   alone; it is not wired on this Mac anyway. chorus starts at 0.1.0.
10. **Times in skips are ISO 8601 UTC and shown as such** (the brief, `skip list`), not local
    time: no fork, and they compare as strings.

## Tests

Run with `timeout ... bats <suite> </dev/null` in `~/work/chorus-guard/stack`, against the
installed core libraries (`~/.local/lib/anfs`, read-only), every test in a temp `HOME`:

| Suite | Result | Time |
| --- | --- | --- |
| `bats packages/chorus/tests` (chorus, project, check, brief, skip, claude: 52 tests, the slow one included) | 52/52 ok | 17 s |
| `bats packages/obsidian/tests` | 101/101 ok | 80 s |

- The timing test (`check.bats`, tagged `slow`): **33 ms** for `chorus check --json` of a governed
  path, best of 5 after a warm run (budget 50 ms). By hand: `chorus check` of a path outside any
  repo about 29 ms, a governed one 35 ms, `git rev-parse` alone 6 ms; the hook's `pre-edit` on a
  path outside git about 12 ms, on a governed path about 50 ms (bash plus chorus plus git).
- `claude.bats` runs the hook once under `/bin/bash` 3.2.
- Also by hand, in a temp HOME: `project add/list/show`, `check`, `brief`, `skip`/`list`/`end`,
  `hooks status/install/remove` against a fake ppm tracker, and the hook with hand-made inputs.

## Not run

- No real Claude Code session: the hook was fed fixture JSON; whether Claude Code accepts the
  output (deny with reason, `additionalContext` with no decision) is from the documentation, not
  observed.
- Not installed (`ppm install` not run), so the links, `post_install` under ppm and `zcomp chorus`
  were not exercised for real; `install.sh`'s hooks were run by sourcing it with stubbed
  `ppm_fail`/`user_message`.
- `anfs work run chorus-guard stack -- ...` (anfs work is not installed here); no other package's
  suite; not cim's. No shellcheck (not installed on this Mac).
- No core checkout beside the stack worktree: the tests used the installed libraries.

## By hand, for the person

1. Install the package once this is merged: `ppm install stack/chorus` (and `ppm install
   stack/obsidian` to take the old chorus link away with obsidian 0.8.0). With stack/claude
   installed, its `post_install` writes chorus's hooks; otherwise run `chorus hooks install` after
   installing a harness. `chorus hooks status` should say `ok`.
2. `ppm install rjayroach/claude` to fix the dangling `~/.claude/CLAUDE.md` (it points into the
   pre-anfs `~/.local/share/ppm/user/...`; the file is
   `rjayroach/packages/claude/home/.claude/CLAUDE.md`), then remove its `CHORUS_PATH=~/spaces`
   line (the Ruby chorus's).
3. Write anfs's project:

   ```bash
   chorus project add anfs --source ~/spaces/anfs-dev/docs \
     --repo ~/.local/share/anfs/sources/core --repo ~/.local/share/anfs/sources/stack \
     --repo ~/.local/share/anfs/sources/anfs-dev --repo ~/.local/share/anfs/sources/runtime
   chorus project show anfs     # each repo with its common directory
   ```

   (`~/.config/chorus/` already holds the Ruby chorus's `hubs.d/` and `repos.d/`; the new tool
   reads only `projects/` and leaves them alone.)
4. The plan's Verification, in Claude Code:
   - a session started in `~/Downloads`, asked to edit a file in core's live checkout: denied,
     with the brief;
   - the same in a job's worktree (on its branch): goes through;
   - a session started in `~/spaces/anfs-dev`: opens with the brief;
   - `chorus skip "..."` (in a terminal) lets one edit through, and `chorus skip list` shows it;
     `chorus skip end` ends it.

## Open questions

1. **A skip run by an agent.** It is recorded as `by: agent` but not refused. Should `chorus
   skip` refuse when `CHORUS_AGENT` is set (or with no terminal), so it is only ever the
   person's?
2. **"Installed" for a harness** is a ppm package declaring `meta.agent`. Installing stack/claude
   after stack/chorus does not write chorus's hooks; the person runs `chorus hooks install`.
   Should stack/claude's install call it, or a ppm callback do it (as ovm listens to wsm)?
3. **Brief above a source** (deviation 2) matches only the directory that directly holds the
   source or a governed repo. Is that the rule wanted, or should a project name its directories
   (a `dirs:` key)?
4. **`MultiEdit`** is not among the tools the hooks page names any more; it is kept in the matcher
   (harmless). Drop it in plan 02?
5. **The table's list cells**: core's `anfs_table` does not put `~` on every item of a list key
   (only the cell's start), so `project list` builds the displayed cell itself and gives whole
   paths only in `--json`. Worth a fix in core's table.sh?
6. `method.md` still describes the old layout (`chorus/units/` inside a project); plan 05 (the
   format) is where it is rewritten.

## Merged and installed (2026-12-11, by Claude at the person's request, the person away)

- Fast-forwarded into main: stack `e4da0f7`, docs `cfccebf`; the worktrees and branches removed.
- `ppm install stack/chorus` refused the package at first: `package.yml`'s description had an
  unquoted `: ` (not YAML), which no test read. Fixed on stack main, `cd12759` (quoted; every
  other `package.yml` in stack parses). Finding: nothing in chorus's suite, or stack's, parses a
  package's `package.yml`; a validator would (dev-process Thread 2, `ppm tool validate`).
- Installed `stack/chorus` 0.1.0 and `stack/obsidian` 0.8.0. `chorus hooks status`: `claude-code ok`.
  `~/.claude/settings.json` gained only chorus's PreToolUse and SessionStart handlers (diffed
  against a copy taken before).
- `~/.claude/CLAUDE.md`: `ppm install -f rjayroach/claude`. Seven links in `~/.claude` into the
  gone `~/.local/share/ppm/user/...` were in the way, all dangling; moved aside to
  `~/.local/state/ppm/backup/files/.claude/`. The `## Environment` section (only
  `CHORUS_PATH=~/spaces`) removed: rjayroach `c2c0496`.
- `chorus project add --source ~/spaces/anfs-dev/docs --repo .../core --repo .../stack --repo
  .../anfs-dev --repo .../runtime anfs` (level block). `runtime` is not cloned on this Mac:
  written, warned. Note: options come before the name, and `--repo` repeats.

Checked in real Claude Code sessions (`claude -p`, Claude Code from mise):

- Started in `~/Downloads`, asked to Write a file in core's live checkout: denied by the PreToolUse
  hook, the reason and the brief in the denial; nothing written.
- Started in `~/spaces/anfs-dev`: the brief is in the session's context (SessionStart).
- A worktree of core on a branch: the Write went through (Claude Code's own rule needs the
  directory added, `--add-dir`, or the session started in it).
- `chorus skip --for 5m` on anfs: the Write to core's main went through and the agent named the
  skip; the file removed, the skip ended, `chorus check` blocks again. The skip is in
  `skip list`, by the person's user (run from a session started before the hooks were written).

Open, for the person: whether an agent's `chorus skip` (CHORUS_AGENT set) is refused rather than
recorded.
